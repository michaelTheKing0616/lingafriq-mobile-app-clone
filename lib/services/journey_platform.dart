import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/connectivity_service.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart';
import 'package:lingafriq/services/offline/persisted_outbox_service.dart';
import 'package:lingafriq/services/reminder_settings_service.dart';
import 'package:lingafriq/services/telemetry_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

const String _logTag = 'onboarding_v2';
const String _telemetryFeature = 'onboarding_v2';
const String _analyticsConsentKey = 'privacy_analytics_enabled';
const String _ageDeviceKey = 'age_gate_device_key';
const String _outboxType = 'onboarding_sync';
const String _accessTokenKey = 'auth_token';
const int _maxHeldEvents = 100;

/// Records one onboarding event. Never throws.
typedef JourneyTelemetry =
    void Function(String event, Map<String, Object?> props);

/// Sends a birth year to the server. False when it was not accepted.
typedef JourneyAgeSync = Future<bool> Function(int birthYear);

/// Queues onboarding answers for later delivery. Throws when the queue
/// cannot be written.
typedef JourneyOutbox = Future<void> Function(Map<String, Object?> payload);

/// Switches the app language. Throws [ArgumentError] for an unknown code.
typedef JourneyLocaleSetter = Future<void> Function(String code);

/// Request options that hand every HTTP status back to the caller.
///
/// The shared Dio client treats any 401 as an expired session: it signs the
/// learner out and navigates to the login screen, even for a guest. Accepting
/// all statuses keeps that decision with the adapter.
Options journeyStatusOptions() =>
    Options(validateStatus: (status) => status != null);

/// Whether [status] is a 2xx HTTP status.
bool isJourneySuccessStatus(int? status) =>
    status != null && status >= 200 && status < 300;

/// Whether an access token is stored on this device.
bool hasJourneySession(SharedPreferences prefs) {
  final token = prefs.get(_accessTokenKey);
  return token is String && token.isNotEmpty;
}

/// Keeps a guest's 401 on endpoints that onboarding reaches through existing
/// services from forcing a logout and a jump to the login screen.
///
/// Only requests sent without credentials are affected, and the caller still
/// receives the 401. Installing twice on the same [dio] does nothing.
void guardJourneyGuestRequests(Dio dio) {
  if (dio.interceptors.any((i) => i is _GuestUnauthorizedGuard)) return;
  dio.interceptors.insert(0, _GuestUnauthorizedGuard());
}

class _GuestUnauthorizedGuard extends Interceptor {
  static final Set<String> _paths = {
    for (final path in [
      ApiContract.telemetry.events,
      ApiContract.onboarding.save,
      ApiContract.avatar.config,
      ReminderSettingsService.path,
    ])
      _normalize(path),
  };

  static String _normalize(String path) =>
      path.endsWith('/') ? path.substring(0, path.length - 1) : path;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final request = err.requestOptions;
    final isGuest = !request.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 &&
        isGuest &&
        _paths.contains(_normalize(request.uri.path))) {
      // Rejecting here skips the shared logout handler further down.
      handler.reject(err);
      return;
    }
    handler.next(err);
  }
}

/// Holds guest events in memory until a session exists, because the
/// telemetry endpoint refuses anonymous events.
class _JourneyTelemetryBuffer {
  _JourneyTelemetryBuffer(this._ref, this._prefs);

  final Ref _ref;
  final SharedPreferences _prefs;
  final List<(String, Map<String, Object?>)> _held = [];

  bool get _isAllowed => _prefs.get(_analyticsConsentKey) != false;

  void track(String event, Map<String, Object?> props) {
    try {
      if (!_isAllowed) {
        _held.clear();
        return;
      }
      _held.add((event, Map<String, Object?>.of(props)));
      if (_held.length > _maxHeldEvents) _held.removeAt(0);
      flush();
    } catch (error) {
      logger.warn('onboarding telemetry dropped', tag: _logTag, error: error);
    }
  }

  void flush() {
    if (!_isAllowed) {
      _held.clear();
      return;
    }
    if (_held.isEmpty || !hasJourneySession(_prefs)) return;
    final service = _ref.read(telemetryServiceProvider);
    for (final (event, props) in _held) {
      unawaited(
        service.trackEngagement(
          eventType: event,
          feature: _telemetryFeature,
          metadata: Map<String, dynamic>.of(props),
        ),
      );
    }
    _held.clear();
  }
}

/// Sends events through [TelemetryService] with feature `onboarding_v2`.
///
/// Events are dropped when `privacy_analytics_enabled` is false. Age-based
/// filtering stays with the caller. Events recorded before sign-in wait in
/// memory (at most 100) and are sent once a user is signed in.
final journeyTelemetryProvider = Provider<JourneyTelemetry>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider).prefs;
  guardJourneyGuestRequests(ref.read(client));
  final buffer = _JourneyTelemetryBuffer(ref, prefs);
  ref.listen(userProvider, (_, user) {
    if (user != null) buffer.flush();
  });
  return buffer.track;
});

/// Same connectivity check as `onboardingOnlineProvider`.
final journeyOnlineProvider = FutureProvider.autoDispose<bool>(
  (ref) => ConnectivityService.hasInternet(),
);

/// Assigns the server age tier for this device.
///
/// Returns true only when the server accepted the year. Reuses the
/// `age_gate_device_key` pref shared with the v1 age gate.
final journeyAgeSyncProvider = Provider<JourneyAgeSync>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider).prefs;
  final service = AgeTierService(
    post: (path, {data}) async {
      final response = await ref
          .read(client)
          .post<dynamic>(path, data: data, options: journeyStatusOptions());
      final body = response.data;
      if (!isJourneySuccessStatus(response.statusCode) || body is! Map) {
        return <String, dynamic>{'ok': false};
      }
      return Map<String, dynamic>.from(body);
    },
  );
  return (birthYear) async {
    try {
      final result = await service.assignBirthDate(
        birthYear: birthYear,
        deviceKey: await _deviceKey(prefs),
      );
      return result.ok;
    } catch (error) {
      logger.warn('age sync failed', tag: _logTag, error: error);
      return false;
    }
  };
});

Future<String> _deviceKey(SharedPreferences prefs) async {
  final stored = prefs.getString(_ageDeviceKey);
  if (stored != null && stored.isNotEmpty) return stored;
  // Random, so two devices cannot share one server-side age lock.
  final created = 'dg-${const Uuid().v4()}';
  if (!await prefs.setString(_ageDeviceKey, created)) {
    throw StateError('age_device_key_not_saved');
  }
  return created;
}

/// Queues [payload] unchanged as an `onboarding_sync` outbox row.
///
/// The server accepts the row only with a session, so enqueue after sign-in.
final journeyOutboxProvider = Provider<JourneyOutbox>((ref) {
  guardJourneyGuestRequests(ref.read(client));
  return (payload) async {
    final outbox = PersistedOutboxService.instance;
    await outbox.enqueue(
      type: _outboxType,
      data: Map<String, dynamic>.of(payload),
    );
    // The app flushes only on start and resume, so deliver now.
    unawaited(
      outbox.flushPending().catchError((Object error) {
        logger.warn('outbox flush deferred', tag: _logTag, error: error);
        return 0;
      }),
    );
  };
});

/// Applies and persists the app language.
final journeyLocaleProvider = Provider<JourneyLocaleSetter>((ref) {
  return (code) async {
    if (DynamicLocalizationService.languageFromStoredValue(code) == null) {
      throw ArgumentError.value(code, 'code');
    }
    await DynamicLocalizationService.setLanguage(code);
  };
});

/// Upper-case country codes from the device locales, most preferred first.
final journeyDeviceCountriesProvider = Provider<List<String>>(
  (ref) => journeyCountriesOf(PlatformDispatcher.instance.locales),
);

/// Distinct upper-case country codes of [locales], in order.
List<String> journeyCountriesOf(List<Locale> locales) {
  final countries = <String>{};
  for (final locale in locales) {
    final code = locale.countryCode?.trim().toUpperCase();
    if (code != null && code.isNotEmpty) countries.add(code);
  }
  return List.unmodifiable(countries);
}

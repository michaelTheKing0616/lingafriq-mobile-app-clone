import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/providers/api_provider.dart' show apiProvider;
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/journey_age_sync.dart';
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

/// Sends a signed-in request and, after a 401, refreshes the token once
/// and sends it again. A failed refresh leaves the session alone.
Future<Response<dynamic>> journeyAuthedRequest(
  Ref ref,
  Future<Response<dynamic>> Function(Options options) send,
) async {
  final first = await send(journeyStatusOptions());
  if (first.statusCode != 401) return first;
  final token = await ref.read(apiProvider.notifier).refreshAccessToken();
  if (token == null || token.isEmpty) return first;
  return send(journeyStatusOptions());
}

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

/// Holds guest events on the device until a session exists, because the
/// telemetry endpoint refuses anonymous events.
class _JourneyTelemetryBuffer {
  _JourneyTelemetryBuffer(this._ref, this._prefs);

  static const _key = JourneyAccountScope.heldEventsKey;
  static const _kept = 'retention_return';

  final Ref _ref;
  final SharedPreferences _prefs;

  bool get _isAllowed => _prefs.get(_analyticsConsentKey) != false;

  List<Map<String, Object?>> _read() {
    final raw = _prefs.get(_key);
    if (raw is! String) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          Map<String, Object?>.from(e as Map),
      ];
    } catch (error) {
      logger.warn('held events unreadable', tag: _logTag, error: error);
      return [];
    }
  }

  void _write(List<Map<String, Object?>> held) {
    final write = held.isEmpty
        ? _prefs.remove(_key)
        : _prefs.setString(_key, jsonEncode(held));
    unawaited(
      write.catchError((Object error) {
        logger.warn('held events not saved', tag: _logTag, error: error);
        return false;
      }),
    );
  }

  void track(String event, Map<String, Object?> props) {
    try {
      if (!_isAllowed) return _write([]);
      final held = _read()..add({'e': event, 'p': props});
      while (held.length > _maxHeldEvents) {
        // Retention is reported once, so it outlives funnel events.
        final i = held.indexWhere((h) => h['e'] != _kept);
        held.removeAt(i < 0 ? 0 : i);
      }
      _write(held);
      flush();
    } catch (error) {
      logger.warn('onboarding telemetry dropped', tag: _logTag, error: error);
    }
  }

  void flush() {
    if (!_isAllowed) return _write([]);
    if (!hasJourneySession(_prefs)) return;
    final held = _read();
    if (held.isEmpty) return;
    final service = _ref.read(telemetryServiceProvider);
    _write([]);
    for (final h in held) {
      final event = h['e'];
      final props = h['p'];
      if (event is! String || props is! Map) continue;
      unawaited(
        service.trackEngagement(
          eventType: event,
          feature: _telemetryFeature,
          metadata: Map<String, dynamic>.from(props),
        ),
      );
    }
  }
}

/// Sends events through [TelemetryService] with feature `onboarding_v2`.
///
/// Events are dropped when `privacy_analytics_enabled` is false. Age-based
/// filtering stays with the caller. Events recorded before sign-in wait on
/// the device (at most 100) and are sent once a user is signed in.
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

/// Assigns the server age tier for this device. Reuses the
/// `age_gate_device_key` pref shared with the v1 age gate.
class _AppAgeGateway implements JourneyAgeGateway {
  _AppAgeGateway(this._ref, this._prefs) {
    final dio = _ref.read(client);
    _service = AgeTierService(
      post: (path, {data}) async => _body(
        await journeyAuthedRequest(
          _ref,
          (o) => dio.post<dynamic>(path, data: data, options: o),
        ),
      ),
      get: (path) async => _body(
        await journeyAuthedRequest(
          _ref,
          (o) => dio.get<dynamic>(path, options: o),
        ),
      ),
    );
  }

  final Ref _ref;
  final SharedPreferences _prefs;
  late final AgeTierService _service;

  /// A refusal such as `AGE_RETRY_BLOCKED` may arrive with an error status.
  static Map<String, dynamic> _body(Response<dynamic> response) {
    final body = response.data;
    final map = body is Map
        ? Map<String, dynamic>.from(body)
        : <String, dynamic>{};
    if (isJourneySuccessStatus(response.statusCode)) return map;
    final code = map['code'];
    return {'ok': false, if (code is String) 'code': code};
  }

  @override
  Future<AgeTierAssignmentResult> assign(int birthYear) async =>
      _service.assignBirthDate(
        birthYear: birthYear,
        deviceKey: await _deviceKey(_prefs),
      );

  @override
  Future<AgeTierStatus> status() => _service.fetchStatus();
}

final journeyAgeGatewayProvider = Provider<JourneyAgeGateway>(
  (ref) => _AppAgeGateway(ref, ref.watch(sharedPreferencesProvider).prefs),
);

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
    final owner = JourneyAccountScope(
      ref.read(sharedPreferencesProvider).prefs,
    ).owner;
    await outbox.enqueue(
      type: _outboxType,
      data: {
        ...payload,
        if (owner != null) JourneyAccountScope.outboxOwnerField: owner,
      },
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

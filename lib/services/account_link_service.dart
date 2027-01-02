import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart'
    show GoogleSignInException, GoogleSignInExceptionCode;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/device_identity.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/journey_platform.dart'
    show isJourneySuccessStatus, journeyAuthedRequest, journeyStatusOptions;
import 'package:lingafriq/services/passkey_service.dart' show PasskeyApi;
import 'package:lingafriq/utils/api.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:passkeys/exceptions.dart' as passkeys;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart'
    show
        AuthorizationErrorCode,
        SignInWithAppleAuthorizationException,
        SignInWithAppleNotSupportedException;

const String _logTag = 'account_link';

/// Ways a learner can attach on-device progress to an account (P3-083).
enum LinkMethod { passkey, google, apple, email }

/// Result of one account linking attempt.
enum LinkOutcome { linked, cancelled, failed, offline, unsupported, linkSent }

/// Sign-in and merge operations. Implementations report failures through
/// their return values and never navigate.
abstract class AccountLinkGateway {
  bool get isSignedIn;

  bool supports(LinkMethod m);

  /// Signs in with [LinkMethod.google] or [LinkMethod.apple].
  Future<LinkOutcome> linkWithProvider(LinkMethod m);

  /// Returns [LinkOutcome.linkSent] when the server accepted the address.
  Future<LinkOutcome> sendEmailLink(String email);

  Future<LinkOutcome> verifyEmailLink(String token);

  Future<LinkOutcome> signInWithPasskey();

  /// Adds a passkey to the current session.
  Future<LinkOutcome> addPasskey();

  /// True only when the server accepted [payload].
  Future<bool> merge(Map<String, Object?> payload);
}

/// Decides when to offer an account and keeps unmerged progress on device.
class AccountLinkService {
  AccountLinkService(this._prefs, this.gateway, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const String promptedAtKey = 'account_link_prompted_at';
  static const String pendingMergeKey = 'account_link_pending_merge';
  static const Duration promptCooldown = Duration(hours: 24);

  final SharedPreferences _prefs;
  final AccountLinkGateway gateway;
  final DateTime Function() _now;
  Future<bool>? _merging;

  /// False before the first finished lesson, when signed in, and within
  /// [promptCooldown] of the last prompt.
  bool shouldPrompt({required int completedLessons}) {
    if (completedLessons < 1 || gateway.isSignedIn) return false;
    final last = _prefs.get(promptedAtKey);
    if (last is! int) return true;
    final elapsed = _now().difference(
      DateTime.fromMillisecondsSinceEpoch(last),
    );
    // A clock moved backwards also waits, so the cap cannot be skipped.
    return elapsed.abs() >= promptCooldown;
  }

  /// Starts the cooldown. Throws [StateError] when it cannot be stored.
  Future<void> markPrompted() =>
      _store(_prefs.setInt(promptedAtKey, _now().millisecondsSinceEpoch));

  /// The learner chose to stay on device. Starts the cooldown.
  Future<void> decline() => markPrompted();

  /// Sends [payload] to the account. On failure it is kept for [retryMerge].
  Future<bool> mergeProgress(Map<String, Object?> payload) {
    final previous = _merging;
    final next = previous == null
        ? _merge(payload)
        : previous.then((_) => _merge(payload));
    _merging = next;
    return next.whenComplete(() {
      if (identical(_merging, next)) _merging = null;
    });
  }

  bool get hasPendingMerge => _prefs.containsKey(pendingMergeKey);

  /// Resends the kept payload. True when nothing is pending.
  Future<bool> retryMerge() async {
    final running = _merging;
    if (running != null) return running;
    final raw = _prefs.get(pendingMergeKey);
    if (raw == null) return true;
    final Map<String, Object?> payload;
    try {
      final decoded = jsonDecode(raw as String);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('pending_merge_shape');
      }
      payload = decoded;
    } catch (error) {
      logger.warn('pending merge unreadable', tag: _logTag, error: error);
      return false;
    }
    return mergeProgress(payload);
  }

  Future<bool> _merge(Map<String, Object?> payload) async {
    // Stored first so a kill during the request loses nothing.
    try {
      await _store(_prefs.setString(pendingMergeKey, jsonEncode(payload)));
    } catch (error) {
      logger.warn('pending merge not stored', tag: _logTag, error: error);
      return false;
    }
    var merged = false;
    try {
      merged = await gateway.merge(payload);
    } catch (error) {
      logger.warn('merge failed', tag: _logTag, error: error);
      return false;
    }
    if (!merged) return false;
    try {
      await _store(_prefs.remove(pendingMergeKey));
    } catch (error) {
      // The server has the data; a later retry only resends it.
      logger.warn('pending merge not cleared', tag: _logTag, error: error);
      return true;
    }
    return true;
  }

  Future<void> _store(Future<bool> write) async {
    if (!await write) throw StateError('account_link_not_saved');
  }
}

/// Production gateway. Mirrors the token exchange, session storage and user
/// loading of `SignInOptionsScreen` and `PasskeyAccountScreen`.
class AppAccountLinkGateway implements AccountLinkGateway {
  AppAccountLinkGateway(this._ref) {
    if (_passkeyPlatform) unawaited(_probePasskey());
  }

  final Ref _ref;
  PasskeyApi? _passkey;
  bool? _passkeyAvailable;

  Dio get _dio => _ref.read(client);

  static bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get _passkeyPlatform =>
      kIsWeb || _isMobile || defaultTargetPlatform == TargetPlatform.macOS;

  /// A stored token counts, because the app does not load the user on a
  /// restart in the middle of onboarding.
  @override
  bool get isSignedIn {
    final token =
        _ref.read(apiProvider.notifier).token ??
        _ref.read(sharedPreferencesProvider).getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  bool supports(LinkMethod m) => switch (m) {
    LinkMethod.email => true,
    LinkMethod.google =>
      _isMobile || (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS),
    LinkMethod.apple => !kIsWeb && appleSignInOffered(),
    LinkMethod.passkey => _passkeyPlatform && (_passkeyAvailable ?? true),
  };

  @override
  Future<LinkOutcome> linkWithProvider(LinkMethod m) async {
    if (m != LinkMethod.google && m != LinkMethod.apple) {
      return LinkOutcome.unsupported;
    }
    if (!supports(m)) return LinkOutcome.unsupported;
    return _attempt(() async {
      final isGoogle = m == LinkMethod.google;
      final idToken = isGoogle
          ? await DeviceIdentity.googleIdToken()
          : await DeviceIdentity.appleIdToken();
      if (idToken == null || idToken.isEmpty) {
        return isGoogle ? LinkOutcome.failed : LinkOutcome.unsupported;
      }
      final response = await _post(
        isGoogle ? Api.googleSignIn : Api.appleSignIn,
        data: {'idToken': idToken},
      );
      await _enter(response.data);
      return LinkOutcome.linked;
    });
  }

  @override
  Future<LinkOutcome> sendEmailLink(String email) async {
    final address = email.trim();
    if (address.isEmpty || !address.contains('@')) return LinkOutcome.failed;
    return _attempt(() async {
      await _post(Api.magicLink, data: {'email': address});
      return LinkOutcome.linkSent;
    });
  }

  @override
  Future<LinkOutcome> verifyEmailLink(String token) async {
    final value = token.trim();
    if (value.isEmpty) return LinkOutcome.failed;
    return _attempt(() async {
      final response = await _post(Api.magicLinkVerify, data: {'token': value});
      await _enter(response.data);
      return LinkOutcome.linked;
    });
  }

  @override
  Future<LinkOutcome> signInWithPasskey() => _attempt(() async {
    if (!await _probePasskey()) return LinkOutcome.unsupported;
    await _passkeyApi.signIn();
    await _loadUser();
    unawaited(_ref.read(apiProvider.notifier).registerDevice());
    return LinkOutcome.linked;
  });

  @override
  Future<LinkOutcome> addPasskey() async {
    if (!isSignedIn) return LinkOutcome.failed;
    return _attempt(() async {
      if (!await _probePasskey()) return LinkOutcome.unsupported;
      await _passkeyApi.register();
      return LinkOutcome.linked;
    });
  }

  @override
  Future<bool> merge(Map<String, Object?> payload) async {
    if (!isSignedIn) return false;
    try {
      final response = await journeyAuthedRequest(
        _ref,
        (options) => _dio.post<dynamic>(
          ApiContract.url(ApiContract.onboarding.save),
          data: {
            'onboarding_data': payload,
            'timestamp': DateTime.now().toUtc().toIso8601String(),
          },
          options: options,
        ),
      );
      return isJourneySuccessStatus(response.statusCode);
    } catch (error) {
      logger.warn('merge request failed', tag: _logTag, error: error);
      return false;
    }
  }

  /// Same request as the sign-in screen, except that a 401 for a bad
  /// credential comes back as an error and does not force a logout.
  Future<Response<dynamic>> _post(String path, {Object? data}) async {
    final response = await _dio.post<dynamic>(
      path,
      data: data,
      options: journeyStatusOptions(),
    );
    if (isJourneySuccessStatus(response.statusCode)) return response;
    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<void> _enter(Object? body) async {
    if (body is! Map) throw StateError('sign_in_invalid');
    final access = (body['access'] ?? body['token'])?.toString();
    final refresh = (body['refresh'] ?? body['refreshToken'])?.toString();
    if (access == null ||
        access.isEmpty ||
        refresh == null ||
        refresh.isEmpty) {
      throw StateError('sign_in_invalid');
    }
    await _storeSession(access, refresh);
    await _loadUser();
  }

  Future<void> _storeSession(String access, String refresh) async {
    final api = _ref.read(apiProvider.notifier);
    api.token = access;
    api.refreshToken = refresh;
    await _ref.read(sharedPreferencesProvider).storeAuthTokens(access, refresh);
  }

  Future<void> _loadUser() async {
    final api = _ref.read(apiProvider.notifier);
    try {
      final userInfo = await api.getUserInfo();
      final user = await api.getProfileUser(userInfo.id);
      await JourneyAccountScope.claimFor(user.id);
      _ref.read(userProvider.notifier).overrideUser(user);
    } catch (_) {
      // Half a session would read as signed in after a failed attempt.
      api.clearToken();
      await _ref.read(sharedPreferencesProvider).clearAuthTokens();
      rethrow;
    }
  }

  PasskeyApi get _passkeyApi => _passkey ??= PasskeyApi(
    post: _post,
    get: (path) => _dio.get<dynamic>(path),
    delete: (path) => _dio.delete<dynamic>(path),
    storeSession: _storeSession,
  );

  Future<bool> _probePasskey() async {
    if (!_passkeyPlatform) return false;
    final known = _passkeyAvailable;
    if (known != null) return known;
    var available = false;
    try {
      available = await _passkeyApi.canUse();
    } catch (error) {
      logger.warn('passkey probe failed', tag: _logTag, error: error);
      available = false;
    }
    return _passkeyAvailable = available;
  }

  Future<LinkOutcome> _attempt(Future<LinkOutcome> Function() run) async {
    try {
      return await run();
    } catch (error) {
      final outcome = linkOutcomeForError(error);
      if (outcome != LinkOutcome.cancelled) {
        logger.warn(
          'account link failed',
          tag: _logTag,
          context: {'outcome': outcome.name, 'type': '${error.runtimeType}'},
        );
      }
      return outcome;
    }
  }
}

/// Maps an error thrown during sign-in to a [LinkOutcome].
LinkOutcome linkOutcomeForError(Object error) {
  switch (error) {
    case DioException(:final type):
      return switch (type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => LinkOutcome.offline,
        DioExceptionType.cancel => LinkOutcome.cancelled,
        _ => LinkOutcome.failed,
      };
    case GoogleSignInException(:final code):
      return switch (code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted => LinkOutcome.cancelled,
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError =>
          LinkOutcome.unsupported,
        _ => LinkOutcome.failed,
      };
    case SignInWithAppleAuthorizationException(:final code):
      return code == AuthorizationErrorCode.canceled
          ? LinkOutcome.cancelled
          : LinkOutcome.failed;
    case SignInWithAppleNotSupportedException():
    case passkeys.DeviceNotSupportedException():
    case passkeys.PasskeyUnsupportedException():
      return LinkOutcome.unsupported;
    case passkeys.PasskeyAuthCancelledException():
      return LinkOutcome.cancelled;
    default:
      return LinkOutcome.failed;
  }
}

/// Override in tests to swap the sign-in backend.
final accountLinkGatewayProvider = Provider<AccountLinkGateway>(
  AppAccountLinkGateway.new,
);

final accountLinkServiceProvider = Provider<AccountLinkService>(
  (ref) => AccountLinkService(
    ref.watch(sharedPreferencesProvider).prefs,
    ref.watch(accountLinkGatewayProvider),
  ),
);

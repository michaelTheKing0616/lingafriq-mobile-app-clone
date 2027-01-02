import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/avatars/avatar_providers.dart'
    show userAvatarConfigProvider;
import 'package:lingafriq/avatars/social/user_avatar_customizer.dart'
    show UserAvatarConfig;
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/services/journey_platform.dart'
    show
        guardJourneyGuestRequests,
        isJourneySuccessStatus,
        journeyAuthedRequest;
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:lingafriq/avatars/social/user_avatar_customizer.dart'
    show
        AccessoryOption,
        HairStyleOption,
        OutfitOption,
        SkinToneOption,
        UserAvatarConfig,
        UserAvatarDisplay;

const String _logTag = 'journey_avatar';

/// Storage for the learner's avatar (P3-085).
abstract class JourneyAvatarStore {
  /// The saved avatar, or the default when none is readable.
  UserAvatarConfig load();

  /// False when the avatar could not be saved. The previous one then stays.
  Future<bool> save(UserAvatarConfig c);
}

/// Writes the same pref and JSON shape as [userAvatarConfigProvider], then
/// hands the config to [onSaved].
class PrefsJourneyAvatarStore implements JourneyAvatarStore {
  PrefsJourneyAvatarStore(this._prefs, {required this.onSaved});

  static const String storageKey = 'user_avatar_config';

  final SharedPreferences _prefs;
  final void Function(UserAvatarConfig config) onSaved;

  @override
  UserAvatarConfig load() {
    final raw = _prefs.get(storageKey);
    if (raw == null) return const UserAvatarConfig();
    try {
      final decoded = jsonDecode(raw as String);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('avatar_shape');
      }
      return UserAvatarConfig.fromJson(decoded);
    } catch (error) {
      logger.warn('avatar unreadable', tag: _logTag, error: error);
      return const UserAvatarConfig();
    }
  }

  @override
  Future<bool> save(UserAvatarConfig c) async {
    final previous = _prefs.get(storageKey);
    try {
      if (!await _prefs.setString(storageKey, jsonEncode(c.toJson()))) {
        throw StateError('avatar_not_saved');
      }
      onSaved(c);
      return true;
    } catch (error) {
      logger.warn('avatar not saved', tag: _logTag, error: error);
      await _restore(previous);
      return false;
    }
  }

  /// SharedPreferences updates its cache before the platform write, so a
  /// failed write has to be undone there too.
  Future<void> _restore(Object? previous) async {
    try {
      if (previous is String) {
        await _prefs.setString(storageKey, previous);
      } else {
        await _prefs.remove(storageKey);
      }
    } catch (error) {
      // The cache already holds the previous value at this point.
      logger.warn('avatar restore failed', tag: _logTag, error: error);
      return;
    }
  }
}

final journeyAvatarStoreProvider = Provider<JourneyAvatarStore>(
  (ref) => PrefsJourneyAvatarStore(
    ref.watch(sharedPreferencesProvider).prefs,
    onSaved: (config) {
      guardJourneyGuestRequests(ref.read(client));
      ref.read(userAvatarConfigProvider.notifier).setConfig(config);
    },
  ),
);

/// Uploads the avatar made on this device to the signed-in account.
/// An avatar the account already has wins. False when it should be retried.
typedef JourneyAvatarUpload = Future<bool> Function();

final journeyAvatarUploadProvider = Provider<JourneyAvatarUpload>((ref) {
  return () async {
    final local = ref.read(journeyAvatarStoreProvider).load().toJson();
    final dio = ref.read(client);
    final url = ApiContract.url(ApiContract.avatar.config);
    final found = await journeyAuthedRequest(
      ref,
      (options) => dio.get<dynamic>(url, options: options),
    );
    if (found.statusCode != 404) {
      final body = found.data;
      if (!isJourneySuccessStatus(found.statusCode) || body is! Map) {
        return false;
      }
      final remote = body['data'] is Map ? body['data'] as Map : body;
      if (remote['isDefault'] != true &&
          !(body.containsKey('data') && body['data'] == null)) {
        await ref.read(userAvatarConfigProvider.notifier).refreshFromBackend();
        return true;
      }
    }
    final response = await journeyAuthedRequest(
      ref,
      (options) => dio.put<dynamic>(url, data: local, options: options),
    );
    final body = response.data;
    return isJourneySuccessStatus(response.statusCode) &&
        body is Map &&
        body['success'] == true;
  };
});

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart' show Ref;
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/journey_progress_store.dart';
import 'package:lingafriq/services/onboarding_metrics.dart';
import 'package:lingafriq/services/onboarding_state_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps one account's onboarding data apart from the next account's on
/// the same device.
///
/// The active account uses the plain keys. Other accounts wait in an
/// archive. A child lock stays with the device.
class JourneyAccountScope {
  const JourneyAccountScope(this._prefs);
  final SharedPreferences _prefs;

  static const ownerKey = 'onboarding_v2_owner';
  static const archivePrefix = 'onboarding_v2_account_';
  static const agePendingKey = 'onboarding_v2_age_pending';
  static const ageRecheckKey = 'onboarding_v2_age_recheck';
  static const avatarPendingKey = 'onboarding_v2_avatar_pending';
  static const outboxOwnerField = '_journey_owner';
  static const ageRetryAtKey = 'onboarding_v2_age_retry_at';
  static const ageNeededKey = 'onboarding_v2_age_needed';
  static const heldEventsKey = 'onboarding_v2_held_events';

  /// Ticks after the active account's data was swapped or removed.
  static final changes = ValueNotifier<int>(0);

  static const _keys = [
    JourneyProgressStore.key,
    OnboardingStateService.storageKey,
    OnboardingMetrics.firstDayKey,
    OnboardingMetrics.pathKey,
    OnboardingMetrics.returnedKey,
    agePendingKey,
    ageRecheckKey,
    ageRetryAtKey,
    ageNeededKey,
    avatarPendingKey,
    heldEventsKey,
    'account_link_prompted_at',
    'account_link_pending_merge',
    'reminder_decision',
    'reminder_slot_minute',
    'reminder_unscheduled',
    'user_avatar_config',
    'placement_beginner_skip',
    'placement_start_level',
    'onboarding_data',
    'onboarding_account_skipped',
    'learning_language',
    'primary_goal',
    'learning_reasons',
    'self_reported_level',
    'daily_duration',
    'preferred_time',
    'reminders_enabled',
  ];

  /// Rebuilds [ref]'s provider when another account's data takes over.
  static void follow(Ref ref) {
    changes.addListener(ref.invalidateSelf);
    ref.onDispose(() => changes.removeListener(ref.invalidateSelf));
  }

  /// True when an account switch left this account without an age band.
  bool get needsAge =>
      _prefs.get(ageNeededKey) == true &&
      AgeBandService(_prefs).storedBand == null;

  /// Whether any delivery to the server is outstanding.
  bool get hasPendingSync =>
      needsAge ||
      [
        agePendingKey,
        ageRecheckKey,
        avatarPendingKey,
      ].any((k) => _prefs.get(k) == true);

  String? get owner {
    final v = _prefs.get(ownerKey);
    return v is String ? v : null;
  }

  /// Binds the device's journey to [userId]. The first account adopts a
  /// guest's journey. A different account gets its own, or none.
  ///
  /// The in-memory values change before this returns. The future completes
  /// when they are on disk.
  Future<void> claim(String userId) {
    final current = owner;
    if (current == userId) return Future.value();
    final writes = <Future<bool>>[];
    final restored = _prefs.get('$archivePrefix$userId');
    if (current == null && restored == null) {
      return _prefs.setString(ownerKey, userId);
    }
    if (restored == null && !_hasJourney) {
      // Learners from v1 keep the device-wide answers they always had.
      return _prefs.setString(ownerKey, userId);
    }
    final keys = _scopedKeys();
    if (current != null) {
      writes.add(
        _prefs.setString(
          '$archivePrefix$current',
          jsonEncode({
            for (final k in keys)
              if (_prefs.get(k) case final v?) k: v,
          }),
        ),
      );
    }
    for (final k in keys) {
      if (_prefs.containsKey(k)) writes.add(_prefs.remove(k));
    }
    if (restored is String) {
      writes.addAll(_restore(restored, keys));
      writes.add(_prefs.remove('$archivePrefix$userId'));
    }
    writes.add(_prefs.setString(ownerKey, userId));
    writes.addAll(_markAge());
    _announce();
    return Future.wait(writes);
  }

  bool get _hasJourney {
    if (_prefs.containsKey(JourneyProgressStore.key)) return true;
    final state = _prefs.get(OnboardingStateService.storageKey);
    return state is String && state.contains('"flow_version"');
  }

  /// Removes the active account's journey, for account deletion.
  Future<void> forget() {
    final current = owner;
    if (!_hasJourney) return _prefs.remove(ownerKey);
    final writes = [
      for (final k in [
        ..._scopedKeys(),
        ownerKey,
        if (current != null) '$archivePrefix$current',
      ])
        if (_prefs.containsKey(k)) _prefs.remove(k),
    ];
    writes.addAll(_markAge());
    _announce();
    return Future.wait(writes);
  }

  /// [claim] for callers without storage at hand. Never throws.
  static Future<void> claimFor(Object userId) async {
    try {
      final scope = JourneyAccountScope(await SharedPreferences.getInstance());
      await scope.claim('$userId');
    } catch (e) {
      logger.error('journey not bound', tag: 'onboarding_v2', error: e);
    }
  }

  /// The payload of an outbox row without its owner tag, or null when the
  /// row belongs to another account.
  static Future<Map<String, dynamic>?> releaseOutbox(
    Map<String, dynamic> data,
  ) async {
    if (!data.containsKey(outboxOwnerField)) return data;
    final scope = JourneyAccountScope(await SharedPreferences.getInstance());
    if (data[outboxOwnerField] != scope.owner) return null;
    return {...data}..remove(outboxOwnerField);
  }

  List<String> _scopedKeys() => [
    ..._keys,
    if (!AgeBandService(_prefs).isLocked) ...AgeBandService.keys,
  ];

  List<Future<bool>> _restore(String raw, List<String> keys) {
    final writes = <Future<bool>>[];
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      for (final MapEntry(:key, :value) in data.entries) {
        if (!keys.contains(key)) continue;
        switch (value) {
          case String():
            writes.add(_prefs.setString(key, value));
          case int():
            writes.add(_prefs.setInt(key, value));
          case bool():
            writes.add(_prefs.setBool(key, value));
          case List():
            writes.add(_prefs.setStringList(key, value.cast<String>()));
        }
      }
    } catch (e) {
      logger.warn(
        'archived journey unreadable',
        tag: 'onboarding_v2',
        error: e,
      );
    }
    return writes;
  }

  List<Future<bool>> _markAge() => [
    if (AgeBandService(_prefs).storedBand == null)
      _prefs.setBool(ageNeededKey, true),
  ];

  void _announce() {
    changes.value++;
    JourneyProgressStore.changes.value++;
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/onboarding_answers.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/learning/my_plan.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_controller.dart';
import 'package:lingafriq/screens/onboarding/v2/learner_profile.dart';
import 'package:lingafriq/services/account_link_service.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/journey_platform.dart';
import 'package:lingafriq/services/journey_progress_store.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tag = 'my_plan';
const _answersKey = 'onboarding_data';

/// Goal names older onboarding flows stored.
const _legacyGoals = {
  'curiosity': Goal.curious,
  'brain_training': Goal.curious,
  'academic': Goal.school,
  'education': Goal.school,
  'exam': Goal.school,
  'career': Goal.work,
  'culture': Goal.heritage,
  'cultural': Goal.heritage,
  'relationship': Goal.partner,
};

/// Reads the plan answers a learner gave before onboarding v2.
/// Unreadable answers give an empty profile.
LearnerProfile readLegacyPlan(SharedPreferences prefs) {
  final band = AgeBandService(prefs).storedBand;
  final a = _legacyAnswers(prefs);
  Object? pick(String typed, String older, String flat) =>
      a[typed] ?? a[older] ?? prefs.get(flat);

  final reasons = <Object?>[
    pick('primary_goal', 'primaryGoal', 'primary_goal'),
    ..._list(pick('learning_reasons', 'learningReasons', 'learning_reasons')),
    ..._list(a['secondaryGoals']),
  ];
  final offered = Goal.offeredTo(band);
  final goals = <Goal>{};
  for (final r in reasons) {
    if (r is! String) continue;
    final v = r.trim().toLowerCase();
    final g =
        _legacyGoals[v] ??
        Goal.values.where((g) => g.name == v || g.legacy == v).firstOrNull;
    if (g != null && offered.contains(g)) goals.add(g);
  }
  if (goals.isEmpty) {
    final fromPath = _legacyGoals[a['selectedPath']];
    if (fromPath != null) goals.add(fromPath);
  }

  final raw = pick(
    'daily_duration_minutes',
    'dailyDurationMinutes',
    'daily_duration',
  );
  final part = pick(
    'preferred_time_of_day',
    'preferredTimeOfDay',
    'preferred_time',
  );
  final language = pick(
    'learning_language',
    'selectedLanguage',
    'learning_language',
  );
  return LearnerProfile(
    language: language is String ? language : null,
    ageBand: band,
    goals: goals.toList(),
    minutes: raw is int && raw > 0 ? _nearestMinutes(raw) : null,
    dayPart: DayPart.values.where((d) => d.legacy == part).firstOrNull,
    migrated: true,
  );
}

List<Object?> _list(Object? v) => v is List ? v : const [];

int _nearestMinutes(int v) =>
    dailyMinuteOptions.reduce((a, b) => (b - v).abs() < (a - v).abs() ? b : a);

Map<String, Object?> _legacyAnswers(SharedPreferences prefs) {
  final raw = prefs.get(_answersKey);
  if (raw is! String || raw.trim().isEmpty) return {};
  try {
    final loaded = OnboardingAnswers.read(raw);
    return loaded.legacyProvider
        ? Map<String, Object?>.from(jsonDecode(raw) as Map)
        : {...loaded.answers.values};
  } on OnboardingDecodeException catch (e) {
    logger.warn('older answers unreadable', tag: _tag, error: e);
    return {};
  }
}

/// Plan answers kept for one account on this device.
class MyPlanStore {
  MyPlanStore(this._prefs, String? account)
    : _key = 'my_plan_${account ?? 'device'}';

  final SharedPreferences _prefs;
  final String _key;

  Map<String, Object?> _read() {
    final raw = _prefs.get(_key);
    if (raw is! String) return {};
    try {
      final j = jsonDecode(raw);
      if (j is Map<String, Object?>) return j;
    } on FormatException catch (e) {
      logger.warn('plan unreadable', tag: _tag, error: e);
    }
    return {};
  }

  String? targetFor(String path) {
    final t = _read()['targets'];
    final v = t is Map ? t[path] : null;
    return v is String ? v : null;
  }

  /// Answers of a learner from before v2.
  LearnerProfile readOwn() {
    final legacy = readLegacyPlan(_prefs);
    final own = _read()['profile'];
    if (own is! Map) return legacy;
    final saved = LearnerProfile.fromJson({
      ...own,
      'age_band': legacy.ageBand?.name,
    });
    return legacy.copyWith(
      goals: saved.goals,
      minutes: saved.minutes ?? legacy.minutes,
      daysPerWeek: saved.daysPerWeek,
    );
  }

  /// Stores [choice] for [path]. With [own] the goals and pace are kept
  /// here and mirrored for the rest of the app. Returns the full answers
  /// to sync, or null when there is nothing complete to send.
  Future<Map<String, Object?>?> save(
    String path,
    PlanChoice choice, {
    required bool own,
  }) async {
    final data = _read();
    final p = choice.profile;
    final targets = {
      if (data['targets'] case final Map<Object?, Object?> t) ...t,
    }..remove(path);
    if (choice.targetKey != null) targets[path] = choice.targetKey;
    await _check(
      _prefs.setString(
        _key,
        jsonEncode({
          ...data,
          'targets': targets,
          if (own)
            'profile': {
              'goals': [for (final g in p.goals) g.name],
              'minutes': p.minutes,
              'days_per_week': p.daysPerWeek,
            },
        }),
      ),
    );
    if (!own || p.goals.isEmpty) return null;

    final primary = p.goals.first.name;
    final reasons = [for (final g in p.goals) g.legacy];
    await _check(_prefs.setString('primary_goal', primary));
    await _check(_prefs.setStringList('learning_reasons', reasons));
    if (p.minutes != null) {
      await _check(_prefs.setInt('daily_duration', p.minutes!));
    }
    final typed = <String, Object?>{
      'primary_goal': primary,
      'learning_reasons': reasons,
      if (p.minutes != null) 'daily_duration_minutes': p.minutes,
    };
    final before = _legacyAnswers(_prefs);
    if (before.isEmpty) return null;
    final older = before.keys.any(
      const {'ageCategory', 'learningReasons', 'selectedLanguage'}.contains,
    );
    final after = {
      ...before,
      if (older) ...{
        'primaryGoal': primary,
        'learningReasons': reasons,
        'secondaryGoals': <String>[],
        if (p.minutes != null) 'dailyDurationMinutes': p.minutes,
      } else
        ...typed,
    };
    await _check(_prefs.setString(_answersKey, jsonEncode(after)));
    if (!older) return {...after, 'days_per_week': p.daysPerWeek};
    // Only the typed answer fields leave the device.
    return {
      if (before['selectedLanguage'] case final String l)
        'learning_language': l,
      if (before['ageCategory'] case final String c) 'age_category': c,
      if (before['preferredTimeOfDay'] case final String t)
        'preferred_time_of_day': t,
      if (before['remindersEnabled'] case final bool r) 'reminders_enabled': r,
      ...typed,
      'days_per_week': p.daysPerWeek,
    };
  }

  Future<void> _check(Future<bool> write) async {
    if (!await write) throw StateError('plan_not_saved');
  }
}

class MyPlanState {
  const MyPlanState(this.choice, {required this.fromV2});
  final PlanChoice choice;

  /// Goals and pace live in the onboarding v2 plan.
  final bool fromV2;
}

/// Loads and saves the plan for one path.
class MyPlanService {
  MyPlanService(this._ref, this.path);
  final Ref _ref;
  final String path;

  SharedPreferences get _prefs => _ref.read(sharedPreferencesProvider).prefs;

  MyPlanStore get _store {
    final id = _ref.read(userProvider)?.id;
    return MyPlanStore(
      _prefs,
      id?.toString() ?? JourneyAccountScope(_prefs).owner,
    );
  }

  MyPlanState load() {
    final v2 = JourneyProgressStore(_prefs).read().joined;
    final profile = v2
        ? _ref.read(journeyControllerProvider).profile
        : _store.readOwn();
    return MyPlanState(
      PlanChoice(profile: profile, targetKey: _store.targetFor(path)),
      fromV2: v2,
    );
  }

  /// Saves [choice] on the device and queues it for the account.
  /// Throws when the device could not store it.
  Future<MyPlanState> save(PlanChoice choice) async {
    final v2 = JourneyProgressStore(_prefs).read().joined;
    final payload = await _store.save(path, choice, own: !v2);
    if (v2) {
      final c = _ref.read(journeyControllerProvider.notifier);
      final p = choice.profile;
      c.update(
        (old) => old.copyWith(
          goals: p.goals,
          minutes: p.minutes,
          daysPerWeek: p.daysPerWeek,
        ),
      );
      await c.commitEdits();
      if (_ref.read(journeyControllerProvider).saveFailed) {
        throw StateError('plan_not_saved');
      }
    } else {
      _ref.invalidate(onboardingProvider);
      if (payload != null) await _sync(payload);
    }
    return load();
  }

  Future<void> _sync(Map<String, Object?> payload) async {
    try {
      final link = _ref.read(accountLinkServiceProvider);
      if (!link.gateway.isSignedIn) return;
      try {
        await _ref.read(journeyOutboxProvider)(payload);
      } catch (e) {
        logger.warn(
          'outbox unavailable, sending directly',
          tag: _tag,
          error: e,
        );
        unawaited(link.mergeProgress(payload));
      }
    } catch (e) {
      logger.warn('plan kept on this device only', tag: _tag, error: e);
    }
  }
}

final myPlanServiceProvider = Provider.family<MyPlanService, String>(
  MyPlanService.new,
);

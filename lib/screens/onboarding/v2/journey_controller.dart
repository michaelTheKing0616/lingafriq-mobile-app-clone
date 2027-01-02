import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/onboarding_answers.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_flow.dart';
import 'package:lingafriq/screens/onboarding/v2/learner_profile.dart';
import 'package:lingafriq/screens/onboarding/v2/learning_plan.dart';
import 'package:lingafriq/screens/onboarding/v2/starter_content.dart';
import 'package:lingafriq/services/account_link_service.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/guardian_flow_service.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/journey_age_sync.dart';
import 'package:lingafriq/services/journey_avatar_service.dart'
    show journeyAvatarUploadProvider;
import 'package:lingafriq/services/journey_platform.dart';
import 'package:lingafriq/services/journey_progress_store.dart';
import 'package:lingafriq/services/notification_permission_service.dart';
import 'package:lingafriq/services/onboarding_metrics.dart';
import 'package:lingafriq/services/onboarding_state_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

const journeyFlowVersion = 2;
const _tag = 'onboarding_v2';

final journeyClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final _prefsProvider = Provider<SharedPreferences>(
  (ref) => ref.watch(sharedPreferencesProvider).prefs,
);

final ageBandServiceProvider = Provider<AgeBandService>(
  (ref) => AgeBandService(
    ref.watch(_prefsProvider),
    countries: ref.watch(journeyDeviceCountriesProvider),
    now: ref.watch(journeyClockProvider),
  ),
);

final journeyAgeSyncProvider = Provider<JourneyAgeSyncService>(
  (ref) => JourneyAgeSyncService(
    ref.watch(_prefsProvider),
    ref.watch(ageBandServiceProvider),
    ref.watch(journeyAgeGatewayProvider),
    now: ref.watch(journeyClockProvider),
  ),
);

final onboardingMetricsProvider = Provider<OnboardingMetrics>((ref) {
  JourneyAccountScope.follow(ref);
  return OnboardingMetrics(
    ref.watch(_prefsProvider),
    ref.watch(journeyTelemetryProvider),
    now: ref.watch(journeyClockProvider),
  );
});

final journeyProgressStoreProvider = Provider<JourneyProgressStore>(
  (ref) => JourneyProgressStore(ref.watch(_prefsProvider)),
);

@immutable
class JourneyState {
  const JourneyState({
    this.profile = const LearnerProfile(),
    this.step = JourneyStep.welcome,
    this.stack = const [],
    this.progress = const JourneyRecord(),
    this.lessonUnit,
    this.lessonIndex = 0,
    this.fromHome = false,
    this.manual = false,
    this.forward = true,
    this.recovered = false,
    this.saveFailed = false,
    this.finished = false,
  });

  final LearnerProfile profile;
  final JourneyStep step;
  final List<JourneyStep> stack;
  final JourneyRecord progress;
  final String? lessonUnit;
  final int lessonIndex;

  /// The current lesson or prompt was opened from home.
  final bool fromHome;

  /// A single prompt the learner opened on purpose.
  final bool manual;
  final bool forward;

  /// A saved flow could not be read and was restarted.
  final bool recovered;
  final bool saveFailed;

  /// Onboarding is over and the learner belongs in the main app.
  final bool finished;

  bool get canGoBack => stack.isNotEmpty;

  JourneyState copyWith({
    LearnerProfile? profile,
    JourneyStep? step,
    List<JourneyStep>? stack,
    JourneyRecord? progress,
    String? lessonUnit,
    int? lessonIndex,
    bool? fromHome,
    bool? manual,
    bool? forward,
    bool? recovered,
    bool? saveFailed,
    bool? finished,
  }) => JourneyState(
    profile: profile ?? this.profile,
    step: step ?? this.step,
    stack: stack ?? this.stack,
    progress: progress ?? this.progress,
    lessonUnit: lessonUnit ?? this.lessonUnit,
    lessonIndex: lessonIndex ?? this.lessonIndex,
    fromHome: fromHome ?? this.fromHome,
    manual: manual ?? this.manual,
    forward: forward ?? this.forward,
    recovered: recovered ?? this.recovered,
    saveFailed: saveFailed ?? this.saveFailed,
    finished: finished ?? this.finished,
  );

  Map<String, dynamic> toJson() => {
    'flow_version': journeyFlowVersion,
    'step': step.name,
    'stack': [for (final s in stack) s.name],
    'profile': profile.toJson(),
    if (lessonUnit != null) 'lesson_unit': lessonUnit,
    'lesson_index': lessonIndex,
    'from_home': fromHome,
    'manual': manual,
    // v1 keys, so a rollback to v1 still finds the answers.
    ...profile.toLegacy(),
  };
}

/// Owns the onboarding v2 flow and persists every change.
class JourneyController extends Notifier<JourneyState> {
  Future<void> _writes = Future.value();

  SharedPreferences get _prefs => ref.read(_prefsProvider);
  OnboardingMetrics get metrics => ref.read(onboardingMetricsProvider);
  JourneyProgressStore get _store => ref.read(journeyProgressStoreProvider);
  AccountLinkService get _link => ref.read(accountLinkServiceProvider);
  DateTime get now => ref.read(journeyClockProvider)();

  /// Completes when every queued write has landed.
  Future<void> get settled => _writes;

  @override
  JourneyState build() {
    JourneyAccountScope.follow(ref);
    _generation = JourneyAccountScope.changes.value;
    _merged = null;
    _inApp = false;
    final age = ref.read(ageBandServiceProvider);
    _queue(age.ensureSalt);
    final progress = _store.read();
    final read = OnboardingStateService(_prefs).read();
    var s = JourneyState(progress: progress);
    var resumed = false;

    if (read.error != null) {
      s = s.copyWith(recovered: true);
    } else if (read.state != null) {
      final data = read.state!.mergedAnswers();
      if (data['flow_version'] == journeyFlowVersion) {
        try {
          final step = JourneyStep.parse(data['step']);
          if (step == null) throw const FormatException('step');
          s = s.copyWith(
            profile: LearnerProfile.fromJson(data['profile']! as Map),
            step: step,
            stack: [
              for (final v in data['stack'] as List? ?? const [])
                if (JourneyStep.parse(v) case final b?) b,
            ],
            lessonUnit: data['lesson_unit'] as String?,
            lessonIndex: data['lesson_index'] as int? ?? 0,
            fromHome: data['from_home'] == true,
            manual: data['manual'] == true,
          );
          resumed = true;
        } catch (e) {
          logger.warn('snapshot unreadable', tag: _tag, error: e);
          s = JourneyState(progress: progress, recovered: true);
        }
      } else {
        final p = LearnerProfile.fromLegacy(data, age.storedBand);
        s = s.copyWith(
          profile: p,
          step: firstOpenStep(p, const FlowContext()),
          stack: const [JourneyStep.welcome],
        );
        resumed = true;
      }
    }

    // The age service is the authority, whatever the snapshot says.
    // A server decision narrows access in the app (P9-912 AC2) but does
    // not send an existing account back to the guardian route.
    final band = _routeBand(age);
    var profile = s.profile;
    if (band != null) {
      profile = LearnerProfile.fromJson({
        ...profile.toJson(),
        'age_band': band.name,
      });
    } else if (profile.ageBand != null) {
      profile = LearnerProfile.fromJson(
        {...profile.toJson()}..remove('age_band'),
      );
    }
    final ctx = _context(progress);
    var step = guard(s.step, profile, ctx);
    if (step == JourneyStep.preparing) step = JourneyStep.plan;
    if (step == JourneyStep.age && band != null) {
      step = nextStep(step, profile, ctx);
    }
    s = s.copyWith(
      profile: profile,
      step: step,
      stack: [
        for (final b in s.stack)
          if (!step.isOneWay &&
              b.index < step.index &&
              !b.isOneWay &&
              !(b == JourneyStep.age && band != null))
            b,
      ],
    );

    metrics.path = profile.entryPath;
    final effective = age.storedBand;
    if (effective != null) {
      metrics.resolveAudience(isAdult: !effective.isMinor);
    }
    metrics.track(resumed ? OnboardingEvent.resumed : OnboardingEvent.started);
    metrics.entered(step.name);
    return s;
  }

  AgeBand? _routeBand(AgeBandService age) {
    final answered = age.answeredBand;
    final effective = age.storedBand;
    if (answered == null || effective == null) return answered ?? effective;
    return effective == AgeBand.child && answered != AgeBand.child
        ? AgeBand.teen
        : effective;
  }

  /// False while a child answer holds this device.
  bool get maySignIn => !ref.read(ageBandServiceProvider).isLocked;

  FlowContext _context(JourneyRecord progress) => FlowContext(
    guardianConsented: ref.read(guardianFlowServiceProvider).mayContinue,
    lessonsDone: progress.lessonsDone,
    offerSave: _link.shouldPrompt(completedLessons: progress.lessonsDone),
    offerReminder:
        ref.read(notificationPermissionServiceProvider).decision ==
        ReminderDecision.unasked,
    offerAvatar: progress.avatarDue,
  );

  FlowContext get flow => _context(state.progress);
  List<JourneyStep> get steps => stepsFor(state.profile, flow);
  bool get isSignedIn => _link.gateway.isSignedIn;

  void _set(JourneyState next) {
    state = next;
    metrics.path = next.profile.entryPath;
    final snapshot = next.toJson();
    final service = OnboardingStateService(_prefs);
    _queue(() async {
      final r = await service.saveStep(
        step: 1,
        answer: snapshot,
        replace: true,
      );
      if (r.error != null) throw r.error!;
    });
  }

  int _generation = 0;

  void _queue(Future<void> Function() write) {
    final generation = _generation;
    _writes = _writes.then((_) async {
      // Queued for an account that is no longer active.
      if (generation != JourneyAccountScope.changes.value) return;
      try {
        await write();
        if (ref.mounted && state.saveFailed) {
          state = state.copyWith(saveFailed: false);
        }
      } catch (e) {
        logger.error('onboarding write failed', tag: _tag, error: e);
        if (ref.mounted) state = state.copyWith(saveFailed: true);
      }
    });
  }

  void update(LearnerProfile Function(LearnerProfile) change) =>
      _set(state.copyWith(profile: change(state.profile)));

  void _go(
    JourneyStep to, {
    StepOutcome outcome = StepOutcome.completed,
    LearnerProfile? profile,
    List<JourneyStep>? stack,
    bool? fromHome,
  }) {
    final from = state.step;
    final p = profile ?? state.profile;
    final target = guard(to, p, flow);
    metrics.left(from.name, outcome);
    final keep = !from.isOneWay && !target.isOneWay && from != JourneyStep.age;
    _set(
      state.copyWith(
        profile: p,
        step: target,
        stack:
            stack ??
            (target.isOneWay
                ? const []
                : [
                    if (keep || from == JourneyStep.age) ...state.stack,
                    if (keep) from,
                  ]),
        fromHome: fromHome,
        forward: true,
        recovered: false,
      ),
    );
    metrics.entered(target.name);
    if (target == JourneyStep.save) {
      metrics.track(OnboardingEvent.savePromptShown);
      _queue(_link.markPrompted);
    }
    if (target == JourneyStep.home) {
      if (_inApp) {
        _set(state.copyWith(fromHome: false, manual: false));
        _queue(_writeLegacy);
      } else {
        _arriveHome();
      }
    }
  }

  /// True while a prompt is shown over the main app.
  bool _inApp = false;

  /// Opens one prompt over the main app for a learner who already joined.
  void openInApp(JourneyStep step) {
    _inApp = true;
    state = state.copyWith(progress: _store.read(), manual: true);
    _go(step, fromHome: true);
  }

  /// Returns to rest when that prompt is dismissed without an answer.
  void leaveInApp() {
    if (_inApp && ref.mounted && state.step != JourneyStep.home) {
      skip(state.step);
    }
    _inApp = false;
  }

  /// Leaves [from] for the next step. Stale calls from a step that is
  /// already gone are ignored, which absorbs double taps.
  void advance(JourneyStep from, [LearnerProfile? profile]) {
    if (state.step != from) return;
    var p = profile ?? state.profile;
    if (p.skipped.contains(from.name)) {
      p = p.copyWith(skipped: {...p.skipped}..remove(from.name));
    }
    _go(_after(from, p), profile: p);
  }

  JourneyStep _after(JourneyStep from, LearnerProfile p) {
    if (from == JourneyStep.age && p.ageBand == AgeBand.child) {
      return JourneyStep.guardian;
    }
    var next = nextStep(from, p, flow);
    if (next == JourneyStep.age && p.ageBand != null) {
      next = nextStep(next, p, flow);
    }
    return next;
  }

  void skip(JourneyStep from) {
    if (state.step != from || !from.optional) return;
    var p = state.profile.copyWith(
      skipped: {...state.profile.skipped, from.name},
    );
    switch (from) {
      case JourneyStep.firstWord:
        p = p.copyWith(firstWord: FirstWordOutcome.skipped);
      case JourneyStep.experience:
        p = p.copyWith(experience: null, placement: null);
      case JourneyStep.placement:
        p = p.copyWith(placement: const PlacementResult.skipped());
        metrics.track(OnboardingEvent.placementSkipped);
        _queue(() async {
          await _prefs.setBool('placement_beginner_skip', true);
          await _prefs.setString('placement_start_level', 'A1');
        });
      case JourneyStep.goal:
        p = p.copyWith(goals: const [], minutes: null, daysPerWeek: null);
      case JourneyStep.rhythm:
        p = p.copyWith(daysPerWeek: null, dayPart: null);
      case JourneyStep.lesson:
        _go(JourneyStep.home, outcome: StepOutcome.skipped, profile: p);
        return;
      case JourneyStep.save:
        metrics.track(OnboardingEvent.accountDeclined);
        _queue(_link.decline);
      case JourneyStep.reminder:
        final part = p.dayPart ?? DayPart.nearest(now.hour);
        final svc = ref.read(notificationPermissionServiceProvider);
        _queue(() => svc.decline(part.hour, 0));
      case JourneyStep.avatar:
        metrics.track(OnboardingEvent.avatarAnswered, {'created': false});
        _progress((g) => g.copyWith(avatarOffered: true));
      default:
        break;
    }
    _go(
      state.manual ? JourneyStep.home : _after(from, p),
      outcome: StepOutcome.skipped,
      profile: p,
    );
  }

  bool back() {
    if (!state.canGoBack) return false;
    final to = state.stack.last;
    metrics.left(state.step.name, StepOutcome.back);
    _set(
      state.copyWith(
        step: to,
        stack: state.stack.sublist(0, state.stack.length - 1),
        forward: false,
      ),
    );
    metrics.entered(to.name);
    return true;
  }

  /// Sends the learner back when the saved language is no longer offered.
  void resetLanguage() {
    final json = {...state.profile.toJson()}..remove('language');
    _set(
      JourneyState(
        profile: LearnerProfile.fromJson(json),
        step: JourneyStep.language,
        stack: const [JourneyStep.welcome],
        progress: state.progress,
      ),
    );
  }

  void chooseLanguage(String code) {
    if (code == state.profile.language) return;
    _set(
      JourneyState(
        profile: state.profile.withLanguage(code),
        step: state.step,
        stack: state.stack,
        progress: state.progress,
      ),
    );
  }

  Future<AgeCheck> submitAge(String input) async {
    final check = await ref.read(ageBandServiceProvider).submit(input);
    final band = check.band;
    if (band == null) return check;
    final effective = ref.read(ageBandServiceProvider).storedBand ?? band;
    metrics.resolveAudience(isAdult: !effective.isMinor);
    ref.invalidate(agePolicyProvider);
    final p = LearnerProfile.fromJson({
      ...state.profile.toJson(),
      'age_band': band.name,
    });
    advance(JourneyStep.age, p);
    return check;
  }

  void _progress(JourneyRecord Function(JourneyRecord) change) {
    state = state.copyWith(progress: change(state.progress));
    _queue(() async => _store.update(change));
  }

  /// Moves a guest to another language and keeps the lessons done.
  Future<void> switchLanguage(String code) async {
    if (code == state.profile.language) return;
    metrics.track(OnboardingEvent.languageSelected, {
      'language': code,
      'family_speaks': state.profile.familySpeaks,
    });
    chooseLanguage(code);
    await commitEdits();
  }

  void startLesson(String unitId, {bool fromHome = false}) {
    state = state.copyWith(lessonUnit: unitId, lessonIndex: 0, manual: false);
    metrics.track(OnboardingEvent.lessonStarted, {'unit': unitId});
    _go(JourneyStep.lesson, fromHome: fromHome);
  }

  void moveLesson(int index) => _set(state.copyWith(lessonIndex: index));

  void finishLesson() {
    final unit =
        state.lessonUnit ?? ref.read(learningPlanProvider)?.path.first.id;
    final code = state.profile.language;
    if (state.step != JourneyStep.lesson || unit == null || code == null)
      return;
    final id = '$code:$unit';
    final at = now;
    _progress(
      (g) => g.copyWith(
        lessons: g.lessons.contains(id) ? g.lessons : [...g.lessons, id],
        lastLessonAt: at,
      ),
    );
    metrics.track(OnboardingEvent.lessonCompleted, {'unit': unit});
    state = state.copyWith(lessonIndex: 0, lessonUnit: unit);
    _go(JourneyStep.complete);
  }

  void reportWord(String id) => _progress(
    (g) => g.reports.contains(id) ? g : g.copyWith(reports: [...g.reports, id]),
  );

  void openFromHome(JourneyStep step) {
    if (state.step != JourneyStep.home) return;
    state = state.copyWith(manual: true);
    _go(step, fromHome: true);
  }

  /// Leaves a prompt opened from home, or continues the flow.
  void closePrompt(JourneyStep from) {
    if (state.step != from) return;
    _go(state.manual ? JourneyStep.home : _after(from, state.profile));
  }

  void avatarAnswered({required bool created}) {
    if (created && !isSignedIn) {
      final prefs = _prefs;
      _queue(() => prefs.setBool(JourneyAccountScope.avatarPendingKey, true));
    }
    metrics.track(OnboardingEvent.avatarAnswered, {'created': created});
    _progress(
      (g) => g.copyWith(
        avatarOffered: true,
        avatarChosen: created || g.avatarChosen,
      ),
    );
    closePrompt(JourneyStep.avatar);
  }

  /// Everything that may leave the device. No birth year, no free text.
  Map<String, Object?> syncPayload() {
    final p = state.profile;
    final g = state.progress;
    return {
      ...p.toLegacy(),
      ...ref.read(ageBandServiceProvider).syncPayload(),
      if (p.experience != null) 'self_reported_level': p.experience!.legacy,
      'reminders_enabled':
          ref.read(notificationPermissionServiceProvider).decision ==
          ReminderDecision.granted,
      'onboarding_v2': {
        ...p.toJson(),
        'completed_lessons': g.lessons,
        'content_reports': g.reports,
      },
      'completed_at': now.toUtc().toIso8601String(),
    };
  }

  /// Merges local progress into the signed-in account.
  Future<bool> mergeIntoAccount() async {
    await settled;
    await _startAccountSync();
    final print = _fingerprint();
    final ok = await _link.mergeProgress(syncPayload());
    _merged = ok ? print : null;
    if (!ok) metrics.track(OnboardingEvent.mergeFailed);
    return ok;
  }

  Future<void> _startAccountSync() async {
    try {
      await ref.read(journeyAgeSyncProvider).markPending();
    } catch (e) {
      logger.warn('age sync not queued', tag: _tag, error: e);
    }
    unawaited(_deliverAccountExtras());
  }

  /// Age tier and guest avatar. Both stay queued until the server answers.
  Future<void> _deliverAccountExtras() async {
    final prefs = _prefs;
    final generation = _generation;
    try {
      if (await ref.read(journeyAgeSyncProvider).deliver() &&
          ref.mounted &&
          generation == _generation) {
        final age = ref.read(ageBandServiceProvider);
        metrics.resolveAudience(isAdult: age.storedBand == AgeBand.adult);
        ref.invalidate(agePolicyProvider);
        final band = _routeBand(age);
        if (band != null && band != state.profile.ageBand) {
          _set(
            state.copyWith(
              profile: LearnerProfile.fromJson({
                ...state.profile.toJson(),
                'age_band': band.name,
              }),
            ),
          );
        }
      }
    } catch (e) {
      logger.warn('age sync unavailable', tag: _tag, error: e);
    }
    if (!ref.mounted ||
        prefs.get(JourneyAccountScope.avatarPendingKey) != true) {
      return;
    }
    try {
      if (await ref.read(journeyAvatarUploadProvider)() &&
          generation == _generation) {
        await prefs.remove(JourneyAccountScope.avatarPendingKey);
      }
    } catch (e) {
      logger.warn('avatar upload deferred', tag: _tag, error: e);
    }
  }

  /// Runs on launch and resume: retries undelivered data and picks up
  /// notification permission granted in system settings.
  Future<void> catchUp() async {
    try {
      final reminders = ref.read(notificationPermissionServiceProvider);
      if (await reminders.recheck() && ref.mounted) {
        ref.invalidate(notificationPermissionServiceProvider);
        if (state.progress.joined) unawaited(commitEdits());
      }
      if (!ref.mounted || !isSignedIn) return;
      if (state.progress.joined) await _link.retryMerge();
      if (ref.mounted) await _deliverAccountExtras();
    } catch (e) {
      logger.warn('catch-up deferred', tag: _tag, error: e);
    }
  }

  /// Whether an account that took over this device must give its year.
  bool get mustAskAge => ref.read(journeyAgeSyncProvider).mustAsk;

  /// Stores and delivers the year of an account that skipped onboarding.
  Future<AgeCheck> answerAgeInApp(String input) async {
    final age = ref.read(ageBandServiceProvider);
    final check = await age.submit(input);
    final band = check.band;
    if (band == null) return check;
    await _prefs.remove(JourneyAccountScope.ageNeededKey);
    metrics.resolveAudience(isAdult: age.storedBand == AgeBand.adult);
    ref.invalidate(agePolicyProvider);
    await _startAccountSync();
    return check;
  }

  void _arriveHome() {
    final signedIn = isSignedIn;
    _progress((g) => g.copyWith(joined: true, guest: !signedIn));
    _set(state.copyWith(fromHome: false, manual: false));
    _queue(_writeLegacy);
    _queue(metrics.startCohort);
    if (signedIn) unawaited(enterApp());
  }

  /// Hands a signed-in learner to the main app. Unmerged progress goes to
  /// the outbox so it is delivered later.
  Future<void> enterApp() async {
    metrics.track(OnboardingEvent.completed);
    _progress((g) => g.copyWith(joined: true, guest: false));
    _queue(_writeLegacy);
    await settled;
    if (_merged == null) await _startAccountSync();
    // Answers given after the merge, such as the reminder, follow here.
    if (_link.hasPendingMerge || _merged != _fingerprint()) {
      final payload = syncPayload();
      try {
        await ref.read(journeyOutboxProvider)(payload);
        await _prefs.remove(AccountLinkService.pendingMergeKey);
      } catch (e) {
        logger.warn(
          'outbox unavailable, merging directly',
          tag: _tag,
          error: e,
        );
        unawaited(_link.mergeProgress(payload));
      }
    }
    ref.invalidate(onboardingProvider);
    ref.invalidate(agePolicyProvider);
    if (ref.mounted) state = state.copyWith(finished: true);
  }

  String? _merged;
  String _fingerprint() => '${syncPayload()..remove('completed_at')}';

  Future<void> _writeLegacy() async {
    final p = state.profile;
    final prefs = _prefs;
    final reminders =
        ref.read(notificationPermissionServiceProvider).decision ==
        ReminderDecision.granted;
    final data = <String, dynamic>{
      ...p.toLegacy(),
      'reminders_enabled': reminders,
    };
    await prefs.setString(
      'onboarding_data',
      OnboardingAnswers.encodeStored(prefs.getString('onboarding_data'), data),
    );
    await prefs.remove('onboarding_reask');
    if (p.language != null)
      await prefs.setString('learning_language', p.language!);
    if (p.appLanguage != null) {
      await prefs.setString('proficiency_language', p.appLanguage!);
    }
    if (p.goals.isNotEmpty) {
      await prefs.setString('primary_goal', p.goals.first.name);
      await prefs.setStringList('learning_reasons', [
        for (final g in p.goals) g.legacy,
      ]);
    }
    if (p.experience != null) {
      await prefs.setString('self_reported_level', p.experience!.legacy);
    }
    if (p.minutes != null) await prefs.setInt('daily_duration', p.minutes!);
    if (p.dayPart != null) {
      await prefs.setString('preferred_time', p.dayPart!.legacy);
    }
    await prefs.setBool('reminders_enabled', reminders);
    await prefs.setBool('onboarding_account_skipped', !isSignedIn);
    await prefs.setBool('onboarding_seen', true);
    await prefs.setString('onboarding_complete', 'true');
  }

  /// Picks up progress recorded elsewhere in the app.
  void refreshProgress() {
    if (ref.mounted) state = state.copyWith(progress: _store.read());
  }

  /// Saves edits made from settings.
  Future<void> commitEdits() async {
    if (!state.progress.joined) return settled;
    _queue(_writeLegacy);
    await settled;
    if (!ref.mounted) return;
    ref.invalidate(onboardingProvider);
    if (isSignedIn) unawaited(_link.mergeProgress(syncPayload()));
  }

  Future<void> checkReturn() async {
    try {
      await metrics.reportReturn();
    } catch (e) {
      logger.warn('retention not recorded', tag: _tag, error: e);
    }
  }
}

final journeyControllerProvider =
    NotifierProvider<JourneyController, JourneyState>(JourneyController.new);

/// The learner's plan, or null before a language is chosen.
final learningPlanProvider = Provider<LearningPlan?>((ref) {
  final profile = ref.watch(journeyControllerProvider.select((s) => s.profile));
  final language = ref.watch(starterPackProvider).value?.find(profile.language);
  return language == null ? null : LearningPlan.build(profile, language);
});

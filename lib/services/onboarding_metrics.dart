import 'package:shared_preferences/shared_preferences.dart';

enum OnboardingEvent {
  started('onboarding_started'),
  stepEntered('onboarding_step_entered'),
  stepLeft('onboarding_step_left'),
  resumed('onboarding_resumed'),
  languageSelected('language_selected'),
  firstWordSpoken('first_word_spoken'),
  firstWordFeedback('first_word_feedback'),
  micDenied('mic_denied'),
  experienceSelected('experience_selected'),
  placementCompleted('placement_completed'),
  placementFallback('placement_fallback'),
  placementSkipped('placement_skipped'),
  goalSelected('goal_selected'),
  rhythmSelected('rhythm_selected'),
  planViewed('plan_viewed'),
  lessonStarted('lesson_started'),
  lessonCompleted('lesson_completed'),
  savePromptShown('save_prompt_shown'),
  accountLinked('account_linked'),
  accountDeclined('account_declined'),
  mergeFailed('merge_failed'),
  reminderAnswered('reminder_answered'),
  avatarAnswered('avatar_answered'),
  completed('onboarding_completed'),
  retentionReturn('retention_return');

  const OnboardingEvent(this.wire);
  final String wire;
}

enum StepOutcome { completed, skipped, back }

/// How the learner came in. Retention is split by this.
enum EntryPath { beginner, experienced, placed, migrated }

typedef MetricsSink = void Function(String event, Map<String, Object?> props);

/// Funnel events for onboarding v2 (P3-086).
///
/// Events wait in memory until the age band is known. They are dropped for
/// minors and whenever analytics consent is off.
class OnboardingMetrics {
  OnboardingMetrics(this._prefs, this._sink, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _startedAt = _now();
  }

  static const consentKey = 'privacy_analytics_enabled';
  static const firstDayKey = 'onboarding_first_day';
  static const pathKey = 'onboarding_entry_path';
  static const returnedKey = 'onboarding_retention_sent';
  static const _maxHeld = 60;
  static const _retentionDays = [1, 7];

  final SharedPreferences _prefs;
  final MetricsSink _sink;
  final DateTime Function() _now;
  late DateTime _startedAt;
  final _held = <(String, Map<String, Object?>)>[];
  bool? _adult;
  bool _spoke = false;
  EntryPath path = EntryPath.beginner;

  bool get consented => _prefs.get(consentKey) != false;

  /// Seconds since the flow opened in this session.
  int get elapsedSeconds => _now().difference(_startedAt).inSeconds;

  /// Releases or drops held events.
  void resolveAudience({required bool isAdult}) {
    _adult = isAdult;
    final held = [..._held];
    _held.clear();
    if (!isAdult || !consented) return;
    for (final (e, p) in held) {
      _sink(e, p);
    }
  }

  void track(OnboardingEvent event, [Map<String, Object?> props = const {}]) {
    if (!consented) {
      _held.clear();
      return;
    }
    if (_adult == false) return;
    final body = {...props, 'entry_path': path.name};
    if (_adult == null) {
      if (_held.length < _maxHeld) _held.add((event.wire, body));
      return;
    }
    _sink(event.wire, body);
  }

  void entered(String step) =>
      track(OnboardingEvent.stepEntered, {'step': step});

  void left(String step, StepOutcome outcome) =>
      track(OnboardingEvent.stepLeft, {'step': step, 'outcome': outcome.name});

  void firstWordSpoken({required bool recorded}) {
    if (_spoke) return;
    _spoke = true;
    track(OnboardingEvent.firstWordSpoken, {
      'seconds': elapsedSeconds,
      'recorded': recorded,
    });
  }

  /// Remembers the cohort. Stored only for consenting adults.
  Future<void> startCohort() async {
    if (_adult != true || !consented) return;
    await _prefs.setString(pathKey, path.name);
    if (_prefs.getString(firstDayKey) == null) {
      await _prefs.setString(firstDayKey, _day(_now()).toIso8601String());
    }
  }

  /// Reports a day 1 or day 7 return once. Returns the day reported.
  Future<int?> reportReturn() async {
    final first = DateTime.tryParse(_prefs.getString(firstDayKey) ?? '');
    if (first == null || _adult != true || !consented) return null;
    final days = _day(_now()).difference(first).inDays;
    if (!_retentionDays.contains(days)) return null;
    final sent = _prefs.getStringList(returnedKey) ?? const [];
    if (sent.contains('$days')) return null;
    final stored = _prefs.getString(pathKey);
    path = EntryPath.values.firstWhere(
      (p) => p.name == stored,
      orElse: () => path,
    );
    track(OnboardingEvent.retentionReturn, {'day': days});
    await _prefs.setStringList(returnedKey, [...sent, '$days']);
    return days;
  }

  static DateTime _day(DateTime t) => DateTime.utc(t.year, t.month, t.day);
}

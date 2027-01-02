import 'package:flutter/foundation.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/onboarding_metrics.dart';

enum Experience {
  beginner('new', -1.5),
  some('words', -0.8),
  conversational('basic', 0),
  advanced('topics', 0.8);

  const Experience(this.legacy, this.prior);
  final String legacy;
  final double prior;

  bool get offersPlacement => this != beginner;
}

enum Goal {
  family('family'),
  heritage('heritage'),
  travel('travel'),
  work('business'),
  school('school'),
  partner('partner'),
  curious('curious');

  const Goal(this.legacy);
  final String legacy;

  static List<Goal> offeredTo(AgeBand? band) => [
    for (final g in values)
      if (g != partner || band == AgeBand.adult) g,
  ];
}

enum DayPart {
  morning(8, 'sunrise'),
  midday(13, 'midday'),
  evening(18, 'sunset'),
  night(20, 'night');

  const DayPart(this.hour, this.legacy);
  final int hour;
  final String legacy;

  static DayPart nearest(int hour) {
    if (hour < 11) return morning;
    if (hour < 16) return midday;
    if (hour < 20) return evening;
    return night;
  }
}

enum FirstWordOutcome { spoken, saidAloud, skipped }

enum PlacementMode { adaptive, ladder, skipped }

const dailyMinuteOptions = [5, 10, 15, 20];
const weeklyDayOptions = [3, 5, 7];
const suggestedMinutes = 10;
const suggestedDays = 5;

T? _enum<T extends Enum>(List<T> values, Object? raw) {
  for (final v in values) {
    if (v.name == raw) return v;
  }
  return null;
}

@immutable
class PlacementResult {
  const PlacementResult({
    required this.mode,
    this.startUnit = 1,
    this.level = 'A1',
    this.abilities = const {},
    this.knownThemes = const [],
    this.itemIds = const [],
    this.validated = false,
  });

  const PlacementResult.skipped() : this(mode: PlacementMode.skipped);

  final PlacementMode mode;
  final int startUnit;
  final String level;
  final Map<String, double> abilities;

  /// Themes the learner recognised in the unscored warm-up.
  final List<String> knownThemes;
  final List<String> itemIds;
  final bool validated;

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'start_unit': startUnit,
    'level': level,
    'abilities': abilities,
    'known_themes': knownThemes,
    'item_ids': itemIds,
    'validated': validated,
  };

  static PlacementResult? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final mode = _enum(PlacementMode.values, raw['mode']);
    if (mode == null) return null;
    final ab = raw['abilities'];
    return PlacementResult(
      mode: mode,
      startUnit: raw['start_unit'] is int ? raw['start_unit'] as int : 1,
      level: raw['level'] is String ? raw['level'] as String : 'A1',
      abilities: {
        if (ab is Map)
          for (final e in ab.entries)
            if (e.value is num) '${e.key}': (e.value as num).toDouble(),
      },
      knownThemes: _strings(raw['known_themes']),
      itemIds: _strings(raw['item_ids']),
      validated: raw['validated'] == true,
    );
  }
}

List<String> _strings(Object? raw) => raw is List
    ? [
        for (final v in raw)
          if (v is String) v,
      ]
    : const [];

const _keep = Object();

/// Every answer collected in onboarding v2.
@immutable
class LearnerProfile {
  const LearnerProfile({
    this.appLanguage,
    this.language,
    this.familySpeaks = false,
    this.ageBand,
    this.firstWord,
    this.experience,
    this.placement,
    this.startUnit,
    this.goals = const [],
    this.minutes,
    this.daysPerWeek,
    this.dayPart,
    this.skipped = const {},
    this.migrated = false,
  });

  final String? appLanguage;
  final String? language;
  final bool familySpeaks;
  final AgeBand? ageBand;
  final FirstWordOutcome? firstWord;
  final Experience? experience;
  final PlacementResult? placement;

  /// 1-based unit chosen by the learner, overriding placement.
  final int? startUnit;
  final List<Goal> goals;
  final int? minutes;
  final int? daysPerWeek;
  final DayPart? dayPart;
  final Set<String> skipped;
  final bool migrated;

  bool get familyFirst =>
      familySpeaks ||
      goals.contains(Goal.family) ||
      goals.contains(Goal.heritage);

  EntryPath get entryPath {
    if (migrated) return EntryPath.migrated;
    if (placement?.mode == PlacementMode.adaptive) return EntryPath.placed;
    return experience?.offersPlacement == true
        ? EntryPath.experienced
        : EntryPath.beginner;
  }

  LearnerProfile copyWith({
    String? appLanguage,
    String? language,
    bool? familySpeaks,
    AgeBand? ageBand,
    Object? firstWord = _keep,
    Object? experience = _keep,
    Object? placement = _keep,
    Object? startUnit = _keep,
    List<Goal>? goals,
    Object? minutes = _keep,
    Object? daysPerWeek = _keep,
    Object? dayPart = _keep,
    Set<String>? skipped,
  }) {
    T? pick<T>(Object? v, T? old) => identical(v, _keep) ? old : v as T?;
    return LearnerProfile(
      appLanguage: appLanguage ?? this.appLanguage,
      language: language ?? this.language,
      familySpeaks: familySpeaks ?? this.familySpeaks,
      ageBand: ageBand ?? this.ageBand,
      firstWord: pick(firstWord, this.firstWord),
      experience: pick(experience, this.experience),
      placement: pick(placement, this.placement),
      startUnit: pick(startUnit, this.startUnit),
      goals: goals ?? this.goals,
      minutes: pick(minutes, this.minutes),
      daysPerWeek: pick(daysPerWeek, this.daysPerWeek),
      dayPart: pick(dayPart, this.dayPart),
      skipped: skipped ?? this.skipped,
      migrated: migrated,
    );
  }

  /// Switching language drops answers that belonged to the old one.
  LearnerProfile withLanguage(String code) => code == language
      ? this
      : copyWith(
          language: code,
          firstWord: null,
          placement: null,
          startUnit: null,
        );

  Map<String, Object?> toJson() => {
    if (appLanguage != null) 'app_language': appLanguage,
    if (language != null) 'language': language,
    'family_speaks': familySpeaks,
    if (ageBand != null) 'age_band': ageBand!.name,
    if (firstWord != null) 'first_word': firstWord!.name,
    if (experience != null) 'experience': experience!.name,
    if (placement != null) 'placement': placement!.toJson(),
    if (startUnit != null) 'start_unit': startUnit,
    'goals': [for (final g in goals) g.name],
    if (minutes != null) 'minutes': minutes,
    if (daysPerWeek != null) 'days_per_week': daysPerWeek,
    if (dayPart != null) 'day_part': dayPart!.name,
    'skipped': skipped.toList(),
    'migrated': migrated,
    'entry_path': entryPath.name,
  };

  factory LearnerProfile.fromJson(Map<Object?, Object?> j) {
    int? oneOf(Object? v, List<int> allowed) =>
        v is int && allowed.contains(v) ? v : null;
    final band = AgeBand.parse(j['age_band']);
    final offered = Goal.offeredTo(band);
    return LearnerProfile(
      appLanguage: j['app_language'] as String?,
      language: j['language'] as String?,
      familySpeaks: j['family_speaks'] == true,
      ageBand: band,
      firstWord: _enum(FirstWordOutcome.values, j['first_word']),
      experience: _enum(Experience.values, j['experience']),
      placement: PlacementResult.fromJson(j['placement']),
      startUnit: j['start_unit'] is int ? j['start_unit'] as int : null,
      goals: [
        for (final g in _strings(j['goals']))
          if (_enum(Goal.values, g) case final goal?
              when offered.contains(goal))
            goal,
      ],
      minutes: oneOf(j['minutes'], dailyMinuteOptions),
      daysPerWeek: oneOf(j['days_per_week'], weeklyDayOptions),
      dayPart: _enum(DayPart.values, j['day_part']),
      skipped: _strings(j['skipped']).toSet(),
      migrated: j['migrated'] == true,
    );
  }

  /// Carries v1 answers over. The age band comes only from [AgeBandService].
  factory LearnerProfile.fromLegacy(Map<String, Object?> a, AgeBand? band) {
    final reasons = {
      ..._strings(a['learning_reasons']),
      if (a['primary_goal'] is String) a['primary_goal']! as String,
    };
    final level = a['self_reported_level'];
    final minutes = a['daily_duration_minutes'];
    return LearnerProfile(
      appLanguage: a['proficiency_language'] is String
          ? a['proficiency_language']! as String
          : null,
      language: a['learning_language'] is String
          ? a['learning_language']! as String
          : null,
      ageBand: band,
      experience: level == 'fluent'
          ? Experience.advanced
          : Experience.values.where((e) => e.legacy == level).firstOrNull,
      goals: [
        for (final g in Goal.offeredTo(band))
          if (reasons.contains(g.legacy) || reasons.contains(g.name)) g,
      ],
      minutes: dailyMinuteOptions.contains(minutes) ? minutes! as int : null,
      dayPart: DayPart.values
          .where((d) => d.legacy == a['preferred_time_of_day'])
          .firstOrNull,
      migrated: true,
    );
  }

  /// The v1 answer shape the rest of the app reads.
  Map<String, Object?> toLegacy() => {
    if (appLanguage != null) 'proficiency_language': appLanguage,
    if (language != null) 'learning_language': language,
    if (ageBand != null) 'age_category': ageBand!.name,
    if (goals.isNotEmpty) 'primary_goal': goals.first.name,
    if (goals.isNotEmpty) 'learning_reasons': [for (final g in goals) g.legacy],
    if (minutes != null) 'daily_duration_minutes': minutes,
    if (dayPart != null) 'preferred_time_of_day': dayPart!.legacy,
  };
}

import 'dart:math' as math;

import 'package:lingafriq/services/placement/cat_engine.dart';

enum PlacementSkill { listening, reading, speaking }

/// One reviewed, calibrated placement item.
class IrtItem {
  const IrtItem({
    required this.item,
    required this.skill,
    required this.prompt,
    this.options = const [],
    this.answer = 0,
    this.audio,
  });

  final CatItem item;
  final PlacementSkill skill;
  final String prompt;
  final List<String> options;
  final int answer;
  final String? audio;

  String get id => item.id;

  /// Reads the normalised shape from the placement source. Null when the
  /// item cannot be shown honestly.
  static IrtItem? fromMap(Map<String, Object?> m) {
    final id = m['id'], prompt = m['prompt'], a = m['a'], b = m['b'];
    final skill = PlacementSkill.values
        .where((s) => s.name == m['skill'])
        .firstOrNull;
    if (id is! String || prompt is! String || prompt.trim().isEmpty) {
      return null;
    }
    if (skill == null || a is! num || b is! num) return null;
    final raw = m['options'];
    final options = raw is List ? [for (final o in raw) '$o'] : <String>[];
    final answer = m['answer'] is int ? m['answer']! as int : -1;
    final audio = m['audio'] is String && (m['audio']! as String).isNotEmpty
        ? m['audio']! as String
        : null;
    if (skill != PlacementSkill.speaking &&
        (options.length < 2 || answer < 0 || answer >= options.length)) {
      return null;
    }
    if (skill == PlacementSkill.listening && audio == null) return null;
    final item = CatItem(
      id: id,
      a: a.toDouble(),
      b: b.toDouble(),
      calibrated: true,
    );
    if (!item.usable) return null;
    return IrtItem(
      item: item,
      skill: skill,
      prompt: prompt,
      options: options,
      answer: answer,
      audio: audio,
    );
  }
}

/// Short adaptive placement for onboarding (P3-078).
///
/// Gives 3 or 4 items, rotating skills, and keeps a separate ability
/// estimate per skill. The result only picks a starting unit and stays
/// provisional (C16).
class IrtSelector {
  IrtSelector(Iterable<IrtItem> bank, {double prior = 0})
    : _bank = [
        for (final i in bank)
          if (i.item.usable) i,
      ]..sort((x, y) => x.id.compareTo(y.id)),
      _prior = prior;

  static const minItems = 3;
  static const maxItems = 4;
  static const minBank = 6;

  /// Expected seconds per item, used to keep the run near three minutes.
  static const secondsPerItem = 40;
  static const budget = Duration(minutes: 3);
  static const _stopError = 0.8;

  /// Weak, so that three answers can outweigh self-report.
  static const _priorWeight = 0.4;

  final List<IrtItem> _bank;
  final double _prior;
  final _given = <(IrtItem, bool?)>[];

  static bool canRun(Iterable<IrtItem> bank) {
    final usable = bank.where((i) => i.item.usable).toList();
    return usable.length >= minBank &&
        usable.where((i) => i.skill != PlacementSkill.speaking).length >=
            minItems;
  }

  int get administered => _given.length;
  List<String> get itemIds => [for (final g in _given) g.$1.id];

  bool isDone([Duration elapsed = Duration.zero]) {
    if (_given.length >= maxItems || _given.length >= _bank.length) {
      return true;
    }
    if (_given.length < minItems) return false;
    return elapsed >= budget || _error(_scored()) <= _stopError;
  }

  List<(IrtItem, bool)> _scored([PlacementSkill? skill]) => [
    for (final (i, r) in _given)
      if (r != null && (skill == null || i.skill == skill)) (i, r),
  ];

  /// Ability for one skill, or null when that skill has no scored answer.
  double? abilityFor(PlacementSkill skill) {
    final s = _scored(skill);
    return s.isEmpty ? null : _estimate(s);
  }

  Map<PlacementSkill, double> get abilities => {
    for (final s in PlacementSkill.values)
      if (abilityFor(s) case final a?) s: a,
  };

  /// The most informative item for the next skill in rotation.
  IrtItem? next() {
    final used = itemIds.toSet();
    final left = _bank.where((i) => !used.contains(i.id)).toList();
    if (left.isEmpty) return null;
    const order = PlacementSkill.values;
    for (var k = 0; k < order.length; k++) {
      final skill = order[(_given.length + k) % order.length];
      // Speaking is asked once so the run stays short.
      if (skill == PlacementSkill.speaking &&
          _given.any((g) => g.$1.skill == skill)) {
        continue;
      }
      final pool = left.where((i) => i.skill == skill).toList();
      if (pool.isEmpty) continue;
      final theta = _blended(skill);
      return pool.reduce(
        (x, y) => _info(theta, y.item) > _info(theta, x.item) ? y : x,
      );
    }
    return null;
  }

  /// [correct] is null when the answer could not be scored.
  void record(IrtItem item, bool? correct) => _given.add((item, correct));

  /// One answer per skill is thin, so selection and placement lean halfway
  /// on the pooled estimate. Reported abilities stay separate.
  double _blended(PlacementSkill skill) {
    final pooled = _estimate(_scored());
    final own = abilityFor(skill);
    return own == null ? pooled : (own + pooled) / 2;
  }

  /// 1-based starting unit. Uses the weaker comprehension skill so the
  /// learner is not dropped in too deep.
  int get startUnit {
    const skills = [PlacementSkill.listening, PlacementSkill.reading];
    final answers = [for (final s in skills) ..._scored(s)];
    if (!answers.any((a) => a.$2)) return 1;
    final theta = [
      for (final s in skills)
        if (_scored(s).isNotEmpty) _blended(s),
    ].reduce(math.min);
    if (theta < -1.0) return 1;
    if (theta < 0.0) return 2;
    return 3;
  }

  static double _p(double t, CatItem i) =>
      (1 / (1 + math.exp(-i.a * (t - i.b)))).clamp(1e-9, 1 - 1e-9);

  static double _info(double t, CatItem i) {
    final p = _p(t, i);
    return i.a * i.a * p * (1 - p);
  }

  double _estimate(List<(IrtItem, bool)> data) {
    var t = _prior;
    for (var step = 0; step < 25; step++) {
      var slope = (_prior - t) * _priorWeight;
      var info = _priorWeight;
      for (final (i, r) in data) {
        final p = _p(t, i.item);
        slope += ((r ? 1.0 : 0.0) - p) * i.item.a;
        info += i.item.a * i.item.a * p * (1 - p);
      }
      final d = (slope / info).clamp(-1.0, 1.0);
      t = (t + d).clamp(-4.0, 4.0);
      if (d.abs() < 1e-4) break;
    }
    return t;
  }

  double _error(List<(IrtItem, bool)> data) {
    final t = _estimate(data);
    var info = _priorWeight;
    for (final (i, _) in data) {
      info += _info(t, i.item);
    }
    return 1 / math.sqrt(info);
  }
}

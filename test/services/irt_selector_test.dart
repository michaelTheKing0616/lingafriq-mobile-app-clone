import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/placement/irt_selector.dart';

List<IrtItem> _bank() => [
  for (final skill in PlacementSkill.values)
    for (var i = 0; i < 5; i++)
      IrtItem.fromMap({
        'id': '${skill.name}$i',
        'skill': skill.name,
        'prompt': 'p',
        'options': ['a', 'b'],
        'answer': 0,
        'a': 1.4,
        'b': -2.0 + i,
        'audio': 'clip',
      })!,
];

IrtSelector _run(bool Function(IrtItem) right, [double prior = 0]) {
  final s = IrtSelector(_bank(), prior: prior);
  while (!s.isDone()) {
    final i = s.next()!;
    s.record(i, right(i));
  }
  return s;
}

void main() {
  test('gives three or four items inside three minutes', () {
    expect(_run((_) => true).administered, inInclusiveRange(3, 4));
    expect(
      IrtSelector.secondsPerItem * IrtSelector.maxItems,
      lessThanOrEqualTo(IrtSelector.budget.inSeconds),
    );
  });

  test('mixes listening, reading and speaking', () {
    expect(_run((_) => true).abilities.keys, PlacementSkill.values);
  });

  test('estimates each skill separately', () {
    final s = _run((i) => i.skill == PlacementSkill.listening);
    expect(s.abilityFor(PlacementSkill.listening), greaterThan(0));
    expect(s.abilityFor(PlacementSkill.speaking), lessThan(0));
  });

  test('adapts the next item to the last answer', () {
    double after(bool ok) {
      final s = IrtSelector(_bank());
      s.record(s.next()!, ok);
      return s.next()!.item.b;
    }

    expect(after(true), greaterThan(after(false)));
  });

  test('stronger answers start later', () {
    for (final prior in [-0.8, 0.0, 0.8]) {
      expect(_run((_) => false, prior).startUnit, 1);
      expect(_run((_) => true, prior).startUnit, greaterThan(1));
    }
  });

  test('refuses a small bank and unusable items', () {
    expect(IrtSelector.canRun(_bank().take(3)), isFalse);
    expect(IrtSelector.canRun(_bank()), isTrue);
    expect(
      IrtItem.fromMap({
        'id': 'x',
        'skill': 'listening',
        'prompt': 'p',
        'options': ['a', 'b'],
        'answer': 0,
        'a': 1,
        'b': 0,
      }),
      isNull,
    );
  });
}

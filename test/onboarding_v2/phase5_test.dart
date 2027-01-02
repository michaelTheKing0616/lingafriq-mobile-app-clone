import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

final _lang = pack.find('yo')!;
final _items = buildLesson(LearningPlan.build(adult, _lang).units.first, _lang);

Future<Rig> _lesson([int i = 0]) =>
    Rig.create(at: JourneyStep.lesson, unit: 'greeting', index: i);
Future<Rig> _done() => Rig.create(
  at: JourneyStep.complete,
  unit: 'greeting',
  progress: const JourneyRecord(lessons: ['yo:greeting']),
);

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/phase5_test.dart'));

  testWidgets('a full lesson completes and is recorded', (t) async {
    final rig = await _lesson();
    await rig.pump(t);
    for (final e in _items) {
      if (e.isChoice) {
        await tapKey(t, 'option-${e.word.id}');
        await tapKey(t, 'lesson-check');
      }
      if (e.kind == ExerciseKind.speak) await tapKey(t, 'journey-skip');
      if (e.kind != ExerciseKind.speak) await next(t);
    }
    expect(rig.step, JourneyStep.complete);
    expect(rig.state.progress.lessons, ['yo:greeting']);
    await next(t);
    expect(rig.step, JourneyStep.save);
  });

  testWidgets('a wrong answer shows the right one', (t) async {
    final rig = await _lesson(1);
    await rig.pump(t);
    final e = _items[1];
    final wrong = e.options.firstWhere((o) => o.id != e.word.id);
    await tapKey(t, 'option-${wrong.id}');
    await tapKey(t, 'lesson-check');
    expect(
      find.text('The answer is ${e.word.gloss.of('en')}.'),
      findsOneWidget,
    );
  });

  testWidgets('answer feedback appears within 160 ms', (t) async {
    final rig = await _lesson(1);
    await rig.pump(t);
    await tapKey(t, 'option-${_items[1].word.id}');
    await t.tap(key('lesson-check'));
    await t.pump(const Duration(milliseconds: 160));
    expect(key('lesson-verdict'), findsOneWidget);
    expect(find.byType(ContentLabel), findsOneWidget);
  });

  testWidgets('leaving goes home with no account prompt', (t) async {
    final rig = await _lesson();
    await rig.pump(t);
    await tapKey(t, 'journey-back');
    expect(rig.step, JourneyStep.home);
    expect(key('home-save'), findsNothing);
  });

  testWidgets('a mistake can be reported', (t) async {
    final rig = await _lesson();
    await rig.pump(t);
    await tapOn(t, find.text('Report a mistake'));
    expect(rig.state.progress.reports, [_items.first.word.id]);
  });

  testWidgets('recorded audio turns meaning into listening', (t) async {
    final rig = await _lesson(1)
      ..content = voicedPack('yo');
    await rig.pump(t);
    expect(find.text('What did you hear?'), findsOneWidget);
  });

  screenGoldens('lesson', _lesson);
  screenGoldens(
    'lesson_check',
    () => _lesson(1),
    act: (t) async {
      await tapKey(t, 'option-${_items[1].word.id}');
      await tapKey(t, 'lesson-check');
    },
  );
  screenGoldens('complete', _done);
}

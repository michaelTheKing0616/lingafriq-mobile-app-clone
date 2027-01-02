import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/lessons/models/lesson_response.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/providers/learning_path_provider.dart';
import 'package:lingafriq/screens/learning/learning_path_screen.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/widgets/learning_path/path_journey_node_row.dart';

import '../../onboarding_v2/harness.dart';

final _language = Language(
  id: 7,
  total_score: 0,
  total_count: 0,
  completed: 0,
  name: 'Yoruba',
  background: '',
  Inrtoduction: '',
  is_published: true,
  is_featured: false,
  level_language: 'A1',
);

/// Five activities each, so 15 minutes per lesson on the path.
Lesson _lesson(int id, int completed) => Lesson(
  id: id,
  score: 0,
  count: 5,
  completed: completed,
  name: 'Stop $id',
  congrats: '',
  lessons_language: 7,
);

PathUnitBannerData _unit(int n, String canDo) => PathUnitBannerData(
  unitKey: 'yoruba-A1-u$n',
  unitName: 'Unit $n',
  cefrLevel: 'A1',
  canDoStatement: canDo,
  firstLessonIndex: 0,
);

final _units = [
  _unit(1, 'I can greet people.'),
  _unit(2, 'I can name close family.'),
  _unit(3, 'I can buy food at the market.'),
];

// Unit 1 done, unit 2 half done, unit 3 untouched: 45 minutes left.
final _lessons = [
  _lesson(1, 5),
  _lesson(2, 5),
  _lesson(3, 5),
  _lesson(4, 0),
  _lesson(5, 0),
  _lesson(6, 0),
];

Future<void> _frames(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester t, String k) async {
  await t.ensureVisible(key(k));
  await t.pump();
  await t.tap(key(k));
  await _frames(t);
}

Future<void> _open(
  WidgetTester t,
  Rig rig, {
  List<Lesson>? lessons,
  List<PathUnitBannerData>? units,
  double scale = 1,
  bool dark = false,
  String locale = 'en',
  Size size = phone,
}) async {
  rig.container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      ...rig.overrides,
      pathLessonsProvider.overrideWith(
        (ref, _) async => PathLessonsSnapshot(
          lessons: lessons ?? _lessons,
          source: PathLessonSource.network,
        ),
      ),
      pathUnitsProvider.overrideWith((ref, _) async => units ?? _units),
    ],
  );
  addTearDown(rig.container.dispose);
  await rig.container.read(starterPackProvider.future);
  await pumpJourney(
    t,
    ScreenUtilInit(
      designSize: phone,
      builder: (_, _) => LearningPathScreen(language: _language),
    ),
    container: rig.container,
    scale: scale,
    dark: dark,
    locale: locale,
    size: size,
    reduced: true,
    settle: false,
  );
  await _frames(t);
  expect(key('my-plan-open'), findsOneWidget);
  await _tap(t, 'my-plan-open');
  expect(key('my-plan'), findsOneWidget);
}

Future<Rig> _v2() async {
  final rig = await Rig.create(
    at: JourneyStep.home,
    profile: adult.copyWith(goals: [Goal.travel], minutes: 5, daysPerWeek: 3),
    progress: const JourneyRecord(joined: true, lessons: ['yo:greeting']),
  );
  rig.link.isSignedIn = true;
  return rig;
}

String _text(WidgetTester t, String k) => t
    .widgetList<Text>(
      find.descendant(of: key(k), matching: find.byType(Text), matchRoot: true),
    )
    .map((w) => w.data ?? '')
    .join(' ');

void main() {
  setUpAll(() => loadJourneyFonts('test/screens/learning/my_plan_test.dart'));

  testWidgets('saving a new pace updates weekly targets and ETA', (t) async {
    final rig = await _v2();
    await _open(t, rig);
    expect(_text(t, 'my-plan-goal'), contains('For travel'));
    expect(_text(t, 'my-plan-week'), contains('15 minutes a week'));
    expect(_text(t, 'my-plan-week'), contains('Lessons a week: 1'));
    expect(_text(t, 'my-plan-eta'), contains('About 1 week'));
    expect(_text(t, 'milestone-2'), contains('About 3 weeks'));

    await _tap(t, 'my-plan-edit');
    await _tap(t, 'goal-travel');
    await _tap(t, 'goal-family');
    await _tap(t, 'minutes-10');
    await _tap(t, 'days-5');
    await _tap(t, 'my-plan-save');
    await rig.controller.settled;

    expect(_text(t, 'my-plan-goal'), contains('For my family'));
    expect(_text(t, 'my-plan-week'), contains('50 minutes a week'));
    expect(_text(t, 'my-plan-week'), contains('Lessons a week: 3'));
    expect(_text(t, 'milestone-2'), contains('About 1 week'));
    expect(_text(t, 'milestone-1'), contains('Fits your goal'));
    expect(_text(t, 'milestone-2'), isNot(contains('Fits your goal')));
    // One store: the v2 plan settings see the same answers.
    expect(rig.profile.goals, [Goal.family]);
    expect(rig.profile.minutes, 10);
    expect(rig.link.merged.last['daily_duration_minutes'], 10);
  });

  testWidgets('choosing a later target moves the ETA', (t) async {
    await _open(t, await _v2());
    await _tap(t, 'my-plan-edit');
    await _tap(t, 'target-yoruba-A1-u3');
    await _tap(t, 'my-plan-save');
    expect(_text(t, 'my-plan-eta'), contains('About 3 weeks'));
    expect(_text(t, 'my-plan-eta'), contains('I can buy food at the market.'));
  });

  testWidgets('leaving the editor without saving changes nothing', (t) async {
    final rig = await _v2();
    await _open(t, rig);
    await _tap(t, 'my-plan-edit');
    await _tap(t, 'minutes-20');
    await t.binding.handlePopRoute();
    await _frames(t);
    expect(_text(t, 'my-plan-week'), contains('15 minutes a week'));
    expect(rig.profile.minutes, 5);
  });

  testWidgets('milestones follow real unit completion', (t) async {
    await _open(t, await _v2());
    expect(_text(t, 'milestone-0'), contains('Done'));
    expect(_text(t, 'milestone-0'), isNot(contains('week')));
    expect(_text(t, 'milestone-1'), contains('Lessons done: 1 of 2'));
    expect(_text(t, 'milestone-1'), contains('You are here'));
    expect(_text(t, 'milestone-2'), contains('Lessons done: 0 of 2'));
    expect(_text(t, 'milestone-2'), contains('Fits your goal'));
  });

  testWidgets('a path without units gets one honest milestone', (t) async {
    await _open(t, await _v2(), units: const []);
    expect(_text(t, 'milestone-0'), contains('Lessons done: 3 of 6'));
    expect(key('milestone-1'), findsNothing);
  });

  testWidgets('the plan points at the current node only', (t) async {
    await _open(t, await _v2());
    expect(_text(t, 'my-plan-current'), contains('Stop 4'));
    expect(
      find.descendant(
        of: key('my-plan'),
        matching: find.byType(PathJourneyNodeRow),
      ),
      findsNothing,
    );
    expect(find.text('Stop 6'), findsNothing);
    await _tap(t, 'my-plan-current');
    expect(key('my-plan'), findsNothing);
    expect(find.byType(LearningPathScreen), findsOneWidget);
  });

  testWidgets('v2 learners can open the full plan settings', (t) async {
    await _open(t, await _v2());
    await _tap(t, 'my-plan-settings');
    expect(find.byType(PlanSettingsScreen), findsOneWidget);
  });

  testWidgets('a learner from before v2 keeps old answers and can save', (
    t,
  ) async {
    final rig = await Rig.create(
      prefs: {
        'onboarding_data': jsonEncode({
          'learning_language': 'yoruba',
          'primary_goal': 'heritage',
          'learning_reasons': ['heritage'],
          'daily_duration_minutes': 15,
          'app_tone': 'playful',
        }),
      },
    );
    rig.link.isSignedIn = true;
    await _open(t, rig);
    expect(key('my-plan-settings'), findsNothing);
    expect(_text(t, 'my-plan-goal'), contains('For my heritage'));
    expect(key('my-plan-eta'), findsNothing);

    await _tap(t, 'my-plan-edit');
    await _tap(t, 'days-3');
    await _tap(t, 'my-plan-save');
    expect(_text(t, 'my-plan-week'), contains('45 minutes a week'));
    expect(_text(t, 'my-plan-eta'), contains('About 1 week'));

    final stored = jsonDecode(rig.prefs.getString('onboarding_data')!) as Map;
    expect(stored['app_tone'], 'playful');
    expect(stored['learning_language'], 'yoruba');
    expect(rig.prefs.getInt('daily_duration'), 15);
    expect(JourneyProgressStore(rig.prefs).read().joined, isFalse);
    expect(rig.outbox.single['daily_duration_minutes'], 15);

    // Survives a restart.
    await _open(t, rig);
    expect(_text(t, 'my-plan-week'), contains('45 minutes a week'));
  });

  testWidgets('older provider answers map onto plan goals', (t) async {
    final rig = await Rig.create(
      prefs: {
        'onboarding_data': jsonEncode({
          'selectedLanguage': 'yoruba',
          'learningReasons': ['curiosity'],
          'primaryGoal': 'academic',
          'dailyDurationMinutes': 25,
          'selectedPath': 'academic',
        }),
      },
    );
    await _open(t, rig);
    expect(_text(t, 'my-plan-goal'), contains('For school'));
    expect(_text(t, 'my-plan-goal'), contains('I am curious'));
    await _tap(t, 'my-plan-edit');
    await _tap(t, 'days-5');
    await _tap(t, 'my-plan-save');
    expect(_text(t, 'my-plan-week'), contains('100 minutes a week'));
    final stored = jsonDecode(rig.prefs.getString('onboarding_data')!) as Map;
    expect(stored['selectedPath'], 'academic');
    expect(stored['dailyDurationMinutes'], 20);
  });

  testWidgets('with no answers the plan asks for a goal first', (t) async {
    await _open(t, await Rig.create());
    expect(key('my-plan-empty'), findsOneWidget);
    expect(key('my-plan-eta'), findsNothing);
    expect(key('milestone-0'), findsOneWidget);
    await _tap(t, 'my-plan-edit');
    await _tap(t, 'my-plan-save');
    expect(key('my-plan-editor'), findsOneWidget);
  });

  testWidgets('the plan holds at 200% text in Arabic', (t) async {
    await _open(t, await _v2(), scale: 2, locale: 'ar');
    expect(t.takeException(), isNull);
    await _tap(t, 'my-plan-edit');
    expect(t.takeException(), isNull);
  });

  for (final (name, dark, scale) in [
    ('light', false, 1.0),
    ('dark', true, 1.0),
    ('large', false, 2.0),
  ]) {
    testWidgets('my plan golden $name', (t) async {
      await _open(t, await _v2(), dark: dark, scale: scale);
      await golden(t, 'my_plan_$name');
    });
  }
}

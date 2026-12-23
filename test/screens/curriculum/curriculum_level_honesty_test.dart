import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/curriculum_model.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/curriculum_provider.dart';
import 'package:lingafriq/screens/curriculum/curriculum_screen_material3.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _a1UnitTitle = 'A1 Greetings Unit';
const String _b1UnitTitle = 'B1 Market Unit';

class _LoadedBundleCurriculumProvider extends CurriculumProvider {
  final List<String> requestedCompletionLevels = <String>[];

  final Curriculum _bundle = Curriculum(
    meta: CurriculumMeta(
      title: 'test',
      generatedAt: DateTime(2026),
      languages: const ['yoruba', 'hausa'],
      levels: const ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'],
    ),
    languages: {
      'yoruba': {
        'A1': [
          CurriculumUnit(
            unit: 1,
            title: _a1UnitTitle,
            lessons: [
              CurriculumLesson(
                id: 'a1-lesson-1',
                title: 'A1 lesson',
                vocab: const [],
                exercises: const [],
              ),
            ],
            unitQuiz: const [],
          ),
        ],
        'B1': [
          CurriculumUnit(
            unit: 1,
            title: _b1UnitTitle,
            lessons: [
              CurriculumLesson(
                id: 'b1-lesson-1',
                title: 'B1 lesson',
                vocab: const [],
                exercises: const [],
              ),
            ],
            unitQuiz: const [],
          ),
        ],
      },
      'hausa': {
        'A1': [
          CurriculumUnit(
            unit: 1,
            title: 'Hausa A1 Unit',
            lessons: const [],
            unitQuiz: const [],
          ),
        ],
      },
    },
  );

  @override
  Curriculum? get curriculum => _bundle;

  @override
  BaseProviderState build() => BaseProviderState();

  @override
  Future<void> loadCurriculumFromBundle({bool useExpanded = false}) async {}

  @override
  bool isLessonCompleted(String language, String level, String lessonId) {
    requestedCompletionLevels.add(level);
    return super.isLessonCompleted(language, level, lessonId);
  }
}

late _LoadedBundleCurriculumProvider _provider;

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [
      curriculumProvider.overrideWith(() {
        _provider = _LoadedBundleCurriculumProvider();
        return _provider;
      }),
    ],
    child: ScreenUtilInit(
      designSize: const Size(1600, 2400),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

String? _selectedCurriculumLevel(WidgetTester tester) {
  final Finder dropdowns = find.byType(DropdownButtonFormField<String>);
  if (dropdowns.evaluate().length < 2) return null;
  return tester
      .widget<DropdownButtonFormField<String>>(dropdowns.at(1))
      .initialValue;
}

String? _selectedCurriculumLanguage(WidgetTester tester) {
  final Finder dropdowns = find.byType(DropdownButtonFormField<String>);
  if (dropdowns.evaluate().isEmpty) return null;
  return tester
      .widget<DropdownButtonFormField<String>>(dropdowns.first)
      .initialValue;
}

Future<void> _pumpCurriculum(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1600, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(screen));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void _expectUnlabeledLevel(WidgetTester tester) {
  expect(_selectedCurriculumLevel(tester), isNull);
  expect(_selectedCurriculumLevel(tester), isNot('A1'));
  expect(find.text(_a1UnitTitle), findsNothing);
  expect(find.text(_b1UnitTitle), findsNothing);
  expect(_provider.requestedCompletionLevels, isNot(contains('A1')));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('missing, null, or blank curriculum level stays unlabeled', () {
    expect(honestCurriculumLevel(null), isNull);
    expect(honestCurriculumLevel(''), isNull);
    expect(honestCurriculumLevel('   '), isNull);
    expect(honestCurriculumLevel('A1'), 'A1');
    expect(honestCurriculumLevel('A2'), 'A2');
    expect(honestCurriculumLevel('B1'), 'B1');
    expect(honestCurriculumLevel('B2'), 'B2');
    expect(honestCurriculumLevel('C1'), 'C1');
    expect(honestCurriculumLevel('C2'), 'C2');
    expect(honestCurriculumLevel('  B1  '), 'B1');
  });

  test('curriculum screen does not invent an A1 level default', () {
    final String source = File(
      'lib/screens/curriculum/curriculum_screen_material3.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("?? 'A1'")));
    expect(source, isNot(contains('?? "A1"')));
    expect(source, isNot(contains("initialLevel ?? 'A1'")));
    expect(source, isNot(contains('levels.first')));
    expect(source, isNot(contains("?? 'yoruba'")));
  });

  testWidgets(
    'CurriculumScreenMaterial3 missing initialLevel does not show A1 or load A1 units',
    (WidgetTester tester) async {
      await _pumpCurriculum(
        tester,
        const CurriculumScreenMaterial3(initialLanguage: 'yoruba'),
      );
      expect(_selectedCurriculumLanguage(tester), 'yoruba');
      _expectUnlabeledLevel(tester);
      expect(find.text('Yoruba'), findsWidgets);
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 blank initialLevel stays unlabeled',
    (WidgetTester tester) async {
      await _pumpCurriculum(
        tester,
        const CurriculumScreenMaterial3(
          initialLanguage: 'yoruba',
          initialLevel: '  ',
        ),
      );
      _expectUnlabeledLevel(tester);
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 stored A1 still opens A1',
    (WidgetTester tester) async {
      await _pumpCurriculum(
        tester,
        const CurriculumScreenMaterial3(
          initialLanguage: 'yoruba',
          initialLevel: 'A1',
        ),
      );
      expect(_selectedCurriculumLevel(tester), 'A1');
      expect(find.text('A1'), findsWidgets);
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 stored B1 still opens B1',
    (WidgetTester tester) async {
      await _pumpCurriculum(
        tester,
        const CurriculumScreenMaterial3(
          initialLanguage: 'yoruba',
          initialLevel: 'B1',
        ),
      );
      expect(_selectedCurriculumLevel(tester), 'B1');
      expect(_selectedCurriculumLevel(tester), isNot('A1'));
      expect(find.text(_a1UnitTitle), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 explicit initialLevel still wins',
    (WidgetTester tester) async {
      await _pumpCurriculum(
        tester,
        const CurriculumScreenMaterial3(
          initialLanguage: 'hausa',
          initialLevel: 'B1',
        ),
      );
      expect(_selectedCurriculumLanguage(tester), 'hausa');
      expect(_selectedCurriculumLevel(tester), 'B1');
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 missing language still stays unlabeled',
    (WidgetTester tester) async {
      await _pumpCurriculum(tester, const CurriculumScreenMaterial3());
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('yoruba'), findsNothing);
      expect(_selectedCurriculumLanguage(tester), isNull);
      expect(_selectedCurriculumLevel(tester), isNull);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      await _unmount(tester);
    },
  );
}

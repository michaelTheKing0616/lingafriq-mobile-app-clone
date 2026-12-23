import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/curriculum_model.dart';
import 'package:lingafriq/screens/curriculum/lesson_detail_screen.dart';

const String _screenPath = 'lib/screens/curriculum/lesson_detail_screen.dart';

const List<String> _inventedLanguageLabels = <String>[
  'Unknown',
  'Yoruba',
  'yoruba',
  'yo',
  'English',
  'english',
  'swahili',
  'Swahili',
  'General',
  'Learner',
  'User',
  'pending',
  'Yoruba (yo)',
];

const List<String> _inventedLevelLabels = <String>['Beginner', 'beginner'];

CurriculumLesson _minimalLesson() {
  return CurriculumLesson(
    id: 'lesson-hero-1',
    title: 'Stored greetings',
    vocab: const <dynamic>[],
    exercises: const <CurriculumExercise>[],
    grammar: const <String>['Stored grammar point'],
  );
}

Widget _host(Widget child) {
  return ProviderScope(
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

Future<void> _pumpLesson(
  WidgetTester tester, {
  required String language,
  required String level,
}) async {
  tester.view.physicalSize = const Size(1600, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _host(
      LessonDetailScreen(
        lesson: _minimalLesson(),
        language: language,
        level: level,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void _expectNoInventedLanguage() {
  for (final String label in _inventedLanguageLabels) {
    expect(find.text(label), findsNothing);
    expect(find.textContaining(label), findsNothing);
  }
}

void _expectNoInventedLevel() {
  for (final String label in _inventedLevelLabels) {
    expect(find.text(label), findsNothing);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('blank language and blank level hide the hero line', () {
    expect(storedLessonDetailHeroLabel('', ''), isNull);
    expect(storedLessonDetailHeroLabel('  ', '   '), isNull);
  });

  test('stored yoruba with blank level shows only the language', () {
    expect(storedLessonDetailHeroLabel('yoruba', ''), 'YORUBA');
    expect(storedLessonDetailHeroLabel('yoruba', '  '), 'YORUBA');
  });

  test('blank language with stored A1 shows only A1', () {
    expect(storedLessonDetailHeroLabel('', 'A1'), 'A1');
    expect(storedLessonDetailHeroLabel('   ', 'A1'), 'A1');
  });

  test('stored yoruba and A1 still show both', () {
    expect(storedLessonDetailHeroLabel('yoruba', 'A1'), 'YORUBA • A1');
  });

  test('lesson detail source uses the stored hero label and Retry', () {
    final String source = File(_screenPath).readAsStringSync();
    expect(source, contains('storedLessonDetailHeroLabel'));
    expect(source, isNot(contains('widget.language.toUpperCase()')));
    expect(source, isNot(contains(r"'${widget.language.toUpperCase()} • ${widget.level}'")));
    expect(source, contains("'Retry'"));
    expect(source, isNot(contains("'Try Again'")));
    expect(source, isNot(contains("'Try again'")));
    expect(source, isNot(contains("?? 'yoruba'")));
    expect(source, isNot(contains("?? 'english'")));
    expect(source, isNot(contains("?? 'Unknown'")));
    expect(source, isNot(contains("?? 'A1'")));
    expect(source, isNot(contains("?? 'Beginner'")));
  });

  testWidgets(
    'blank language and blank level hide the hero line',
    (WidgetTester tester) async {
      await _pumpLesson(tester, language: '', level: '');
      expect(find.text('Stored greetings'), findsWidgets);
      expect(find.text(' • '), findsNothing);
      expect(find.textContaining(' • '), findsNothing);
      _expectNoInventedLanguage();
      _expectNoInventedLevel();
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored yoruba with blank level shows only the language',
    (WidgetTester tester) async {
      await _pumpLesson(tester, language: 'yoruba', level: '');
      expect(find.text('YORUBA'), findsOneWidget);
      expect(find.text('YORUBA • '), findsNothing);
      expect(find.textContaining(' • '), findsNothing);
      expect(find.text('A1'), findsNothing);
      _expectNoInventedLevel();
      await _unmount(tester);
    },
  );

  testWidgets(
    'blank language with stored A1 shows only A1',
    (WidgetTester tester) async {
      await _pumpLesson(tester, language: '', level: 'A1');
      expect(find.text('A1'), findsOneWidget);
      expect(find.text(' • A1'), findsNothing);
      expect(find.textContaining(' • '), findsNothing);
      _expectNoInventedLanguage();
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored yoruba and A1 still show both',
    (WidgetTester tester) async {
      await _pumpLesson(tester, language: 'yoruba', level: 'A1');
      expect(find.text('YORUBA • A1'), findsOneWidget);
      await _unmount(tester);
    },
  );
}

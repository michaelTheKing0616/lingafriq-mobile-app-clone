import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/curriculum/lesson_detail_screen.dart';
import 'package:lingafriq/screens/tutor/curriculum_viewer_screen.dart';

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
];

const List<String> _inventedLevelLabels = <String>['Beginner', 'beginner'];

Map<String, dynamic> _lessonMap() {
  return <String, dynamic>{
    'id': 'lesson-1',
    'title': 'Stored greetings',
    'grammar': <String>['Stored grammar point'],
    'vocab': <dynamic>[],
    'exercises': <dynamic>[],
  };
}

Map<String, dynamic> _curriculum({
  Object? language,
  Object? level,
  bool includeLanguage = true,
  bool includeLevel = true,
  bool emptyWeeks = false,
}) {
  return <String, dynamic>{
    if (includeLanguage) 'language': language,
    if (includeLevel) 'level': level,
    'weeks': emptyWeeks
        ? <dynamic>[]
        : <Map<String, dynamic>>[
            <String, dynamic>{
              'week': 1,
              'lessons': <Map<String, dynamic>>[_lessonMap()],
            },
          ],
  };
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

Future<void> _pumpViewer(
  WidgetTester tester,
  Map<String, dynamic> curriculum,
) async {
  tester.view.physicalSize = const Size(1600, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _host(CurriculumViewerScreen(curriculum: curriculum)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _openStoredLesson(WidgetTester tester) async {
  await tester.tap(find.text('Week 1'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.text('Stored greetings'));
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

LessonDetailScreen _openedLesson(WidgetTester tester) {
  return tester.widget<LessonDetailScreen>(find.byType(LessonDetailScreen));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('curriculum viewer does not invent Unknown or Beginner defaults', () {
    final String source = File(
      'lib/screens/tutor/curriculum_viewer_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("?? 'Unknown'")));
    expect(source, isNot(contains('?? "Unknown"')));
    expect(source, isNot(contains("?? 'Beginner'")));
    expect(source, isNot(contains('?? "Beginner"')));
    expect(source, isNot(contains("?? 'yoruba'")));
    expect(source, isNot(contains("?? 'english'")));
    expect(source, isNot(contains("?? 'swahili'")));
    expect(source, isNot(contains("?? 'yo'")));
  });

  test('missing stored curriculum fields stay unlabeled', () {
    expect(storedCurriculumViewerField(null), isNull);
    expect(storedCurriculumViewerField(''), isNull);
    expect(storedCurriculumViewerField('   '), isNull);
    expect(storedCurriculumViewerField(1), isNull);
    expect(storedCurriculumViewerField('yoruba'), 'yoruba');
    expect(storedCurriculumViewerField('yo'), 'yo');
    expect(storedCurriculumViewerField('hausa'), 'hausa');
    expect(storedCurriculumViewerField('english'), 'english');
    expect(storedCurriculumViewerField('A1'), 'A1');
    expect(storedCurriculumViewerField('Beginner'), 'Beginner');
    expect(curriculumViewerTitle(<String, dynamic>{}), isEmpty);
    expect(
      curriculumViewerTitle(<String, dynamic>{'language': '  ', 'level': null}),
      isEmpty,
    );
    expect(
      curriculumViewerTitle(<String, dynamic>{
        'language': 'hausa',
        'level': 'A1',
      }),
      'hausa - A1',
    );
  });

  testWidgets(
    'missing language and level stay unlabeled in the viewer app bar',
    (WidgetTester tester) async {
      await _pumpViewer(
        tester,
        _curriculum(includeLanguage: false, includeLevel: false),
      );
      expect(find.text('Unknown - Beginner'), findsNothing);
      expect(find.text('null - null'), findsNothing);
      _expectNoInventedLanguage();
      _expectNoInventedLevel();
      await _unmount(tester);
    },
  );

  testWidgets('blank language and level stay unlabeled in the viewer app bar', (
    WidgetTester tester,
  ) async {
    await _pumpViewer(tester, _curriculum(language: '  ', level: ''));
    expect(find.text('Unknown - Beginner'), findsNothing);
    _expectNoInventedLanguage();
    _expectNoInventedLevel();
    await _unmount(tester);
  });

  testWidgets('empty-weeks title does not invent Unknown or Beginner', (
    WidgetTester tester,
  ) async {
    await _pumpViewer(
      tester,
      _curriculum(
        includeLanguage: false,
        includeLevel: false,
        emptyWeeks: true,
      ),
    );
    expect(find.text('This outline has no stored weeks.'), findsOneWidget);
    expect(find.text('Unknown - Beginner'), findsNothing);
    expect(find.text('null - null'), findsNothing);
    _expectNoInventedLanguage();
    _expectNoInventedLevel();
    await _unmount(tester);
  });

  testWidgets(
    'opening a lesson with missing language and level stays unlabeled',
    (WidgetTester tester) async {
      await _pumpViewer(
        tester,
        _curriculum(includeLanguage: false, includeLevel: false),
      );
      await _openStoredLesson(tester);

      final LessonDetailScreen opened = _openedLesson(tester);
      expect(opened.language, isEmpty);
      expect(opened.level, isEmpty);
      expect(opened.language, isNot('Unknown'));
      expect(opened.level, isNot('Beginner'));
      _expectNoInventedLanguage();
      _expectNoInventedLevel();
      expect(find.text('Stored greetings'), findsWidgets);
      await _unmount(tester);
    },
  );

  testWidgets(
    'opening a lesson with blank language and level stays unlabeled',
    (WidgetTester tester) async {
      await _pumpViewer(tester, _curriculum(language: ' ', level: '  '));
      await _openStoredLesson(tester);

      final LessonDetailScreen opened = _openedLesson(tester);
      expect(opened.language, isEmpty);
      expect(opened.level, isEmpty);
      _expectNoInventedLanguage();
      _expectNoInventedLevel();
      await _unmount(tester);
    },
  );

  testWidgets('stored yoruba and A1 still open the lesson', (
    WidgetTester tester,
  ) async {
    await _pumpViewer(tester, _curriculum(language: 'yoruba', level: 'A1'));
    expect(find.text('yoruba - A1'), findsOneWidget);
    await _openStoredLesson(tester);

    final LessonDetailScreen opened = _openedLesson(tester);
    expect(opened.language, 'yoruba');
    expect(opened.level, 'A1');
    expect(find.text('YORUBA • A1'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('stored yo still opens the lesson as yo', (
    WidgetTester tester,
  ) async {
    await _pumpViewer(tester, _curriculum(language: 'yo', level: 'A1'));
    expect(find.text('yo - A1'), findsOneWidget);
    await _openStoredLesson(tester);

    final LessonDetailScreen opened = _openedLesson(tester);
    expect(opened.language, 'yo');
    expect(opened.level, 'A1');
    await _unmount(tester);
  });

  testWidgets('stored hausa still opens the lesson', (
    WidgetTester tester,
  ) async {
    await _pumpViewer(tester, _curriculum(language: 'hausa', level: 'A1'));
    expect(find.text('hausa - A1'), findsOneWidget);
    await _openStoredLesson(tester);

    final LessonDetailScreen opened = _openedLesson(tester);
    expect(opened.language, 'hausa');
    expect(opened.level, 'A1');
    await _unmount(tester);
  });

  testWidgets('stored english still opens the lesson', (
    WidgetTester tester,
  ) async {
    await _pumpViewer(tester, _curriculum(language: 'english', level: 'A1'));
    expect(find.text('english - A1'), findsOneWidget);
    await _openStoredLesson(tester);

    final LessonDetailScreen opened = _openedLesson(tester);
    expect(opened.language, 'english');
    expect(opened.level, 'A1');
    await _unmount(tester);
  });

  testWidgets('stored Beginner still opens the lesson as Beginner', (
    WidgetTester tester,
  ) async {
    await _pumpViewer(
      tester,
      _curriculum(language: 'hausa', level: 'Beginner'),
    );
    expect(find.text('hausa - Beginner'), findsOneWidget);
    await _openStoredLesson(tester);

    final LessonDetailScreen opened = _openedLesson(tester);
    expect(opened.language, 'hausa');
    expect(opened.level, 'Beginner');
    expect(find.text('HAUSA • Beginner'), findsOneWidget);
    await _unmount(tester);
  });
}

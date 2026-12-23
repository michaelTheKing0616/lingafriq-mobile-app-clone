import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/tutor_progress_model.dart';
import 'package:lingafriq/screens/ai_chat/tutor_progress_dashboard_screen.dart';
import 'package:lingafriq/services/tutor_progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Size _kSurface = Size(1200, 2400);

void _expectUnlabeled(String? level) {
  expect(level, anyOf(isNull, isEmpty));
  expect(level, isNot('A1'));
  expect(level, isNot('A2'));
  expect(level, isNot('B1'));
  expect(level, isNot('pending'));
  expect(level, isNot('0'));
  expect(level, isNot('Classroom'));
  expect(level, isNot('Community classroom'));
  expect(level, isNot('General'));
  expect(level, isNot('Learner'));
  expect(level, isNot('User'));
  expect(level, isNot('Yoruba'));
  expect(level, isNot('yo'));
  expect(level, isNot('English'));
  expect(level, isNot('swahili'));
  expect(level, isNot('Participant'));
  expect(level, isNot('Unknown'));
}

Map<String, dynamic> _sessionJson({
  Object? cefrLevel,
  bool includeCefr = true,
}) {
  return <String, dynamic>{
    'session_id': 's1',
    'language': 'Hausa',
    if (includeCefr) 'cefr_level': cefrLevel,
    'overall_score': 42.0,
    'time_spent': 60,
    'completed_at': '2026-01-01T00:00:00.000Z',
  };
}

Map<String, dynamic> _progressJson({
  Object? currentCefrLevel,
  bool includeCefr = true,
  double cefrScore = 42,
}) {
  return <String, dynamic>{
    'language': 'Hausa',
    if (includeCefr) 'current_cefr_level': currentCefrLevel,
    'cefr_score': cefrScore,
    'average_score': 17,
    'total_sessions': 3,
    'total_time_spent': 3600,
  };
}

TutorProgress _dashboardProgress({
  required String currentCefrLevel,
  double cefrScore = 42,
}) {
  return TutorProgress(
    language: 'Hausa',
    currentCefrLevel: currentCefrLevel,
    cefrScore: cefrScore,
    averageScore: 17,
    totalSessions: 3,
    totalTimeSpent: 3600,
  );
}

bool _levelLooksCurrent(WidgetTester tester, String level) {
  return tester.widgetList<Text>(find.text(level)).any(
        (Text text) => text.style?.fontWeight == FontWeight.bold,
      );
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: _kSurface,
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(home: child);
      },
    ),
  );
}

Future<void> _pumpDashboard(WidgetTester tester) async {
  tester.view.physicalSize = _kSurface;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    _host(
      const TutorProgressDashboardScreen(
        language: 'Hausa',
        languageName: 'Hausa',
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank CEFR stays unlabeled', () {
    _expectUnlabeled(storedTutorCefrLevel(null));
    _expectUnlabeled(storedTutorCefrLevel(''));
    _expectUnlabeled(storedTutorCefrLevel('   '));

    _expectUnlabeled(TutorProgress(language: 'Hausa').currentCefrLevel);
    _expectUnlabeled(
      TutorProgress(language: 'Hausa', currentCefrLevel: '').currentCefrLevel,
    );
    _expectUnlabeled(
      TutorProgress(language: 'Hausa', currentCefrLevel: '   ').currentCefrLevel,
    );

    _expectUnlabeled(
      TutorProgress.fromJson(_progressJson(includeCefr: false)).currentCefrLevel,
    );
    _expectUnlabeled(
      TutorProgress.fromJson(_progressJson(currentCefrLevel: null))
          .currentCefrLevel,
    );
    _expectUnlabeled(
      TutorProgress.fromJson(_progressJson(currentCefrLevel: '')).currentCefrLevel,
    );
    _expectUnlabeled(
      TutorProgress.fromJson(_progressJson(currentCefrLevel: '   '))
          .currentCefrLevel,
    );

    _expectUnlabeled(
      TutorSessionResult.fromJson(_sessionJson(includeCefr: false)).cefrLevel,
    );
    _expectUnlabeled(
      TutorSessionResult.fromJson(_sessionJson(cefrLevel: null)).cefrLevel,
    );
    _expectUnlabeled(
      TutorSessionResult.fromJson(_sessionJson(cefrLevel: '')).cefrLevel,
    );
    _expectUnlabeled(
      TutorSessionResult.fromJson(_sessionJson(cefrLevel: '   ')).cefrLevel,
    );
  });

  test('stored A1 still loads and displays as A1', () {
    expect(storedTutorCefrLevel('A1'), 'A1');
    expect(
      TutorProgress.fromJson(_progressJson(currentCefrLevel: 'A1'))
          .currentCefrLevel,
      'A1',
    );
    expect(
      TutorProgress(language: 'Hausa', currentCefrLevel: 'A1').currentCefrLevel,
      'A1',
    );
    expect(
      TutorSessionResult.fromJson(_sessionJson(cefrLevel: 'A1')).cefrLevel,
      'A1',
    );
  });

  test('stored B1 still loads and displays as B1', () {
    expect(storedTutorCefrLevel('B1'), 'B1');
    expect(
      TutorProgress.fromJson(_progressJson(currentCefrLevel: 'B1'))
          .currentCefrLevel,
      'B1',
    );
    expect(
      TutorProgress(language: 'Hausa', currentCefrLevel: 'B1').currentCefrLevel,
      'B1',
    );
    expect(
      TutorSessionResult.fromJson(_sessionJson(cefrLevel: 'B1')).cefrLevel,
      'B1',
    );
  });

  test('unlabeled progress is not stored as A1', () {
    final TutorProgress unlabeled = TutorProgress.fromJson(
      _progressJson(includeCefr: false),
    );
    _expectUnlabeled(unlabeled.currentCefrLevel);
    expect(unlabeled.toJson()['current_cefr_level'], isNot('A1'));
    _expectUnlabeled(unlabeled.toJson()['current_cefr_level'] as String?);

    final TutorSessionResult session = TutorSessionResult.fromJson(
      _sessionJson(includeCefr: false),
    );
    _expectUnlabeled(session.cefrLevel);
    expect(session.toJson()['cefr_level'], isNot('A1'));
  });

  test('getRecommendedNextLevel does not invent a next level from a missing current level',
      () {
    final TutorProgress missing = TutorProgress(
      language: 'Hausa',
      cefrScore: 91,
      skillLevels: const <String, double>{
        'grammar': 91,
        'pronunciation': 91,
        'vocabulary': 91,
        'comprehension': 91,
      },
    );
    _expectUnlabeled(missing.currentCefrLevel);
    _expectUnlabeled(missing.getRecommendedNextLevel());
    expect(missing.getRecommendedNextLevel(), isNot('A2'));

    final TutorProgress blank = TutorProgress.fromJson(
      _progressJson(currentCefrLevel: '   ', cefrScore: 91),
    );
    _expectUnlabeled(blank.getRecommendedNextLevel());
    expect(blank.getRecommendedNextLevel(), isNot('A2'));
  });

  test('getRecommendedNextLevel still advances a stored A1 when ready', () {
    final TutorProgress storedA1 = TutorProgress(
      language: 'Hausa',
      currentCefrLevel: 'A1',
      cefrScore: 91,
      skillLevels: const <String, double>{
        'grammar': 91,
        'pronunciation': 91,
        'vocabulary': 91,
        'comprehension': 91,
      },
    );
    expect(storedA1.getRecommendedNextLevel(), 'A2');
  });

  test('loadProgress with no stored CEFR stays unlabeled', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final TutorProgressService service = container.read(
      tutorProgressServiceProvider,
    );

    final TutorProgress loaded = await service.loadProgress('Hausa');
    expect(loaded.language, 'Hausa');
    _expectUnlabeled(loaded.currentCefrLevel);
    expect(loaded.language, isNot('Yoruba'));
  });

  test('loadProgress still returns stored A1 and stored B1', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'tutor_progress_Hausa': TutorProgress(
        language: 'Hausa',
        currentCefrLevel: 'A1',
      ).toJsonString(),
      'tutor_progress_Igbo': TutorProgress(
        language: 'Igbo',
        currentCefrLevel: 'B1',
      ).toJsonString(),
    });
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final TutorProgressService service = container.read(
      tutorProgressServiceProvider,
    );

    expect((await service.loadProgress('Hausa')).currentCefrLevel, 'A1');
    service.clearCache();
    expect((await service.loadProgress('Igbo')).currentCefrLevel, 'B1');
  });

  test('source files do not invent A1 for a missing CEFR', () {
    const List<String> paths = <String>[
      'lib/models/tutor_progress_model.dart',
      'lib/services/tutor_progress_service.dart',
      'lib/screens/ai_chat/tutor_progress_dashboard_screen.dart',
    ];
    for (final String path in paths) {
      final String source = File(path).readAsStringSync();
      expect(source, isNot(contains("?? 'A1'")), reason: path);
      expect(source, isNot(contains('?? "A1"')), reason: path);
      expect(source, isNot(contains("currentCefrLevel = 'A1'")), reason: path);
    }
  });

  testWidgets(
    'dashboard does not highlight A1 when currentCefrLevel is unlabeled',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'tutor_progress_Hausa': _dashboardProgress(currentCefrLevel: '')
            .toJsonString(),
      });
      await _pumpDashboard(tester);

      expect(find.text('Retry'), findsNothing);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('CEFR Progress'), findsOneWidget);
      expect(_levelLooksCurrent(tester, 'A1'), isFalse);
      expect(_levelLooksCurrent(tester, 'A2'), isFalse);
      expect(_levelLooksCurrent(tester, 'B1'), isFalse);
      expect(find.text('42%'), findsNothing);
      expect(find.text('Ready for A2!'), findsNothing);
    },
  );

  testWidgets('dashboard still highlights stored A1', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'tutor_progress_Hausa':
          _dashboardProgress(currentCefrLevel: 'A1').toJsonString(),
    });
    await _pumpDashboard(tester);

    expect(find.text('CEFR Progress'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(_levelLooksCurrent(tester, 'A1'), isTrue);
    expect(_levelLooksCurrent(tester, 'B1'), isFalse);
    expect(find.text('42%'), findsWidgets);
  });

  testWidgets('dashboard still highlights stored B1', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'tutor_progress_Hausa':
          _dashboardProgress(currentCefrLevel: 'B1').toJsonString(),
    });
    await _pumpDashboard(tester);

    expect(find.text('CEFR Progress'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(_levelLooksCurrent(tester, 'B1'), isTrue);
    expect(_levelLooksCurrent(tester, 'A1'), isFalse);
    expect(find.text('42%'), findsWidgets);
    expect(find.text('Yoruba'), findsNothing);
  });
}

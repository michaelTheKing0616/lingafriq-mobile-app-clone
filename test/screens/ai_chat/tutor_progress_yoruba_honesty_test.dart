import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/tutor_progress_model.dart';
import 'package:lingafriq/screens/ai_chat/tutor_progress_dashboard_screen.dart';
import 'package:lingafriq/services/tutor_progress_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

const Size _kSurface = Size(1200, 2400);

TutorProgress _storedProgress({
  required String language,
  required double cefrScore,
  required int sessions,
}) {
  return TutorProgress(
    language: language,
    currentCefrLevel: 'B1',
    cefrScore: cefrScore,
    skillLevels: <String, double>{
      'grammar': cefrScore,
      'pronunciation': cefrScore,
      'vocabulary': cefrScore,
      'comprehension': cefrScore,
    },
    totalSessions: sessions,
    averageScore: cefrScore,
    totalTimeSpent: 3600,
  );
}

class _RecordingTutorProgressService extends TutorProgressService {
  _RecordingTutorProgressService(super.ref);

  final List<String> loadedLanguages = <String>[];
  int loadAttempts = 0;
  bool failNextLoad = false;

  @override
  Future<TutorProgress?> readStoredProgress(String language) async {
    loadAttempts += 1;
    loadedLanguages.add(language);
    if (failNextLoad) {
      failNextLoad = false;
      throw Exception('tutor progress store unavailable');
    }
    return super.readStoredProgress(language);
  }

  @override
  Future<TutorProgress> loadProgress(String language) async {
    loadAttempts += 1;
    loadedLanguages.add(language);
    if (failNextLoad) {
      failNextLoad = false;
      throw Exception('tutor progress store unavailable');
    }
    return super.loadProgress(language);
  }
}

Widget _host(Widget child, {List<Override> overrides = const <Override>[]}) {
  return ProviderScope(
    overrides: overrides,
    child: ScreenUtilInit(
      designSize: _kSurface,
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(home: child);
      },
    ),
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const <Override>[],
}) async {
  tester.view.physicalSize = _kSurface;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(screen, overrides: overrides));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'tutor_progress_Hausa': _storedProgress(
        language: 'Hausa',
        cefrScore: 42,
        sessions: 3,
      ).toJsonString(),
      'tutor_progress_Yoruba': _storedProgress(
        language: 'Yoruba',
        cefrScore: 91,
        sessions: 8,
      ).toJsonString(),
    });
  });

  test('blank language key stays unlabeled', () {
    expect(tutorProgressLanguageKey('', ''), isNull);
    expect(tutorProgressLanguageKey('   ', '  '), isNull);
    expect(tutorProgressLanguageKey('Hausa'), 'Hausa');
    expect(tutorProgressLanguageKey('Yoruba'), 'Yoruba');
    expect(tutorProgressLanguageKey('yo'), 'Yoruba');
  });

  testWidgets('opening Tutor Progress with language Hausa loads Hausa, not Yoruba',
      (tester) async {
    late _RecordingTutorProgressService service;
    await _pumpScreen(
      tester,
      const TutorProgressDashboardScreen(
        language: 'Hausa',
        languageName: 'Hausa',
      ),
      overrides: <Override>[
        tutorProgressServiceProvider.overrideWith((Ref ref) {
          service = _RecordingTutorProgressService(ref);
          return service;
        }),
      ],
    );

    expect(service.loadedLanguages, contains('Hausa'));
    expect(service.loadedLanguages, isNot(contains('Yoruba')));
    expect(find.text('42%'), findsWidgets);
    expect(find.text('91%'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('a blank language does not load as Yoruba', (tester) async {
    late _RecordingTutorProgressService service;
    await _pumpScreen(
      tester,
      const TutorProgressDashboardScreen(
        language: '',
        languageName: '',
      ),
      overrides: <Override>[
        tutorProgressServiceProvider.overrideWith((Ref ref) {
          service = _RecordingTutorProgressService(ref);
          return service;
        }),
      ],
    );

    expect(service.loadedLanguages, isEmpty);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('91%'), findsNothing);
    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('stored Yoruba still loads Yoruba', (tester) async {
    late _RecordingTutorProgressService service;
    await _pumpScreen(
      tester,
      const TutorProgressDashboardScreen(
        language: 'Yoruba',
        languageName: 'Yoruba',
      ),
      overrides: <Override>[
        tutorProgressServiceProvider.overrideWith((Ref ref) {
          service = _RecordingTutorProgressService(ref);
          return service;
        }),
      ],
    );

    expect(service.loadedLanguages, contains('Yoruba'));
    expect(find.text('91%'), findsWidgets);
    expect(find.text('42%'), findsNothing);
  });

  testWidgets('stored yo still loads Yoruba progress', (tester) async {
    await _pumpScreen(
      tester,
      const TutorProgressDashboardScreen(
        language: 'yo',
        languageName: 'yo',
      ),
    );

    expect(find.text('91%'), findsWidgets);
    expect(find.text('42%'), findsNothing);
    expect(find.text('Unavailable'), findsNothing);
  });

  testWidgets('stored zero scores still show when they were saved',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'tutor_progress_Hausa': TutorProgress(
        language: 'Hausa',
        currentCefrLevel: 'B1',
        cefrScore: 0,
        skillLevels: const <String, double>{'grammar': 0},
        totalSessions: 0,
        averageScore: 0,
        totalTimeSpent: 0,
      ).toJsonString(),
    });
    await _pumpScreen(
      tester,
      const TutorProgressDashboardScreen(
        language: 'Hausa',
        languageName: 'Hausa',
      ),
    );

    expect(find.text('Unavailable'), findsNothing);
    expect(find.text('0%'), findsWidgets);
    expect(find.text('B1'), findsWidgets);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('a missing stored load stays unlabeled', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await _pumpScreen(
      tester,
      const TutorProgressDashboardScreen(
        language: 'Hausa',
        languageName: 'Hausa',
      ),
    );

    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.text('A1'), findsNothing);
    expect(find.text('0%'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
      'a real service load failure shows Retry and Retry reruns the same language',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'tutor_progress_Hausa': '{not-json',
      'tutor_progress_Yoruba': _storedProgress(
        language: 'Yoruba',
        cefrScore: 91,
        sessions: 8,
      ).toJsonString(),
    });
    await _pumpScreen(
      tester,
      const TutorProgressDashboardScreen(
        language: 'Hausa',
        languageName: 'Hausa',
      ),
    );

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Unavailable'), findsNothing);
    expect(find.text('42%'), findsNothing);
    expect(find.text('91%'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'tutor_progress_Hausa',
      _storedProgress(
        language: 'Hausa',
        cefrScore: 42,
        sessions: 3,
      ).toJsonString(),
    );

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsNothing);
    expect(find.text('42%'), findsWidgets);
    expect(find.text('91%'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
  });

  testWidgets('a failed load shows Retry and Retry reruns the load',
      (tester) async {
    late _RecordingTutorProgressService service;
    await _pumpScreen(
      tester,
      const TutorProgressDashboardScreen(
        language: 'Hausa',
        languageName: 'Hausa',
      ),
      overrides: <Override>[
        tutorProgressServiceProvider.overrideWith((Ref ref) {
          service = _RecordingTutorProgressService(ref)..failNextLoad = true;
          return service;
        }),
      ],
    );

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('42%'), findsNothing);
    final int attemptsAfterFailure = service.loadAttempts;
    expect(attemptsAfterFailure, greaterThanOrEqualTo(1));

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(service.loadAttempts, greaterThan(attemptsAfterFailure));
    expect(find.text('Retry'), findsNothing);
    expect(find.text('42%'), findsWidgets);
    expect(find.text('91%'), findsNothing);
  });
}

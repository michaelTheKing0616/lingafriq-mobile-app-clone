import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/onboarding/placement_quiz_screen.dart';
import 'package:lingafriq/screens/onboarding/placement_test_screen.dart';
import 'package:lingafriq/services/placement/cat_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<ReviewedPlacementItem> _calibratedBank() {
  return [
    for (var i = 0; i < CatEngine.minimumBank; i++)
      ReviewedPlacementItem(
        id: 'item-$i',
        skill: i.isEven ? 'reading' : 'listening',
        prompt: 'Reviewed prompt $i',
        options: const ['Yes', 'No'],
        correctIndex: 0,
        a: 1.2,
        b: -1.5 + i * 0.3,
        audioUrl: i.isEven ? null : 'https://cdn.example.test/item-$i.mp3',
      ),
  ];
}

Widget _app(Widget home) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('parser drops unreviewed, uncalibrated, and silent listening rows', () {
    final parsed = parseReviewedPlacementItems({
      'questions': [
        {
          'id': 'static',
          'prompt': 'Uncalibrated',
          'options': ['A', 'B'],
          'correctIndex': 0,
        },
        {
          'id': 'listen',
          'skill': 'listening',
          'calibrated': true,
          'reviewed': true,
          'a': 1.1,
          'b': 0.0,
          'prompt': 'Listen',
          'options': ['A', 'B'],
          'correctIndex': 0,
        },
        {
          'id': 'ok',
          'skill': 'reading',
          'calibrated': true,
          'reviewed': true,
          'a': 1.1,
          'b': -0.2,
          'prompt': 'Read this',
          'options': ['A', 'B'],
          'correctIndex': 1,
        },
        {
          'id': 'calibrated-unreviewed',
          'skill': 'reading',
          'calibrated': true,
          'reviewed': false,
          'a': 1.1,
          'b': 0.1,
          'prompt': 'Calibrated but not reviewed',
          'options': ['A', 'B'],
          'correctIndex': 0,
        },
      ],
    }, language: 'yoruba');
    expect(parsed.map((item) => item.id), ['ok']);
  });

  testWidgets('missing reviewed items show empty state, skip, and no score',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        PlacementTestScreen(
          language: 'yoruba',
          hasInternet: () async => true,
          loadItems: (_) async => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(PlacementTestKeys.empty), findsOneWidget);
    expect(find.byKey(PlacementTestKeys.skipBeginner), findsOneWidget);
    expect(find.byKey(PlacementTestKeys.retry), findsOneWidget);
    expect(find.textContaining('score'), findsNothing);
    expect(find.text('A2'), findsNothing);
    expect(find.text('B1'), findsNothing);
  });

  testWidgets('load failure shows retry and does not invent a level',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var loads = 0;

    await tester.pumpWidget(
      _app(
        PlacementTestScreen(
          language: 'yoruba',
          hasInternet: () async => true,
          loadItems: (_) async {
            loads += 1;
            throw StateError('backend down');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(PlacementTestKeys.loadFailed), findsOneWidget);
    expect(find.byKey(PlacementTestKeys.retry), findsOneWidget);
    await tester.tap(find.byKey(PlacementTestKeys.retry));
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(find.text('B2'), findsNothing);
  });

  testWidgets('offline shows retry and beginner skip', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        PlacementTestScreen(
          language: 'yoruba',
          hasInternet: () async => false,
          loadItems: (_) async => _calibratedBank(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(PlacementTestKeys.offline), findsOneWidget);
    expect(find.byKey(PlacementTestKeys.retry), findsOneWidget);
    expect(find.byKey(PlacementTestKeys.skipBeginner), findsOneWidget);
  });

  testWidgets('beginner skip lands on A1 without a score', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    PlacementScreenOutcome? finished;

    await tester.pumpWidget(
      _app(
        PlacementTestScreen(
          language: 'yoruba',
          hasInternet: () async => true,
          loadItems: (_) async => const [],
          onFinished: (outcome) => finished = outcome,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(PlacementTestKeys.skipBeginner));
    await tester.pumpAndSettle();

    expect(find.byKey(PlacementTestKeys.beginnerStart), findsOneWidget);
    expect(find.textContaining('No score was recorded'), findsOneWidget);
    expect(finished?.beginnerSkip, isTrue);
    expect(finished?.startLevel, 'A1');
    expect(finished?.level, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('placement_start_level'), 'A1');
    expect(prefs.getDouble('placement_score'), isNull);
  });

  testWidgets('retake without a server result does not claim Path updated',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        PlacementTestScreen(
          language: 'swahili',
          isRetake: true,
          hasInternet: () async => true,
          loadItems: (_) async => _calibratedBank(),
          submitResults: (_) async => null,
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (var i = 0; i < CatEngine.maximumLength; i++) {
      if (find.text('Yes').evaluate().isEmpty) break;
      await tester.tap(find.text('Yes').first);
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(PlacementTestKeys.pathNotUpdated), findsOneWidget);
    expect(find.text('Path was updated from the server result.'), findsNothing);
    expect(find.byKey(PlacementTestKeys.pathUpdated), findsNothing);
  });

  testWidgets(
      'Learn retake keeps Path-not-updated visible until Continue pops',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('learning_language', 'yoruba');
    var completed = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            SharedPreferencesProvider(prefs),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (routeContext) => PlacementQuizScreen(
                            onComplete: () {
                              completed += 1;
                              Navigator.of(routeContext).maybePop();
                            },
                            hasInternet: () async => true,
                            loadItems: (_) async => _calibratedBank(),
                            submitResults: (_) async => null,
                          ),
                        ),
                      );
                    },
                    child: const Text('Open retake'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open retake'));
    await tester.pumpAndSettle();

    for (var i = 0; i < CatEngine.maximumLength; i++) {
      if (find.text('Yes').evaluate().isEmpty) break;
      await tester.tap(find.text('Yes').first);
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(PlacementTestKeys.pathNotUpdated), findsOneWidget);
    expect(find.text('Path was not updated. A server result did not come back.'),
        findsOneWidget);
    expect(completed, 0);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(completed, 1);
    expect(find.byKey(PlacementTestKeys.pathNotUpdated), findsNothing);
  });
}

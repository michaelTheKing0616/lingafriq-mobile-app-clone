import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/onboarding_data_model.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/onboarding/placement_quiz_screen.dart';
import 'package:lingafriq/screens/onboarding/placement_test_screen.dart';
import 'package:lingafriq/services/placement/cat_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SeededOnboarding extends OnboardingNotifier {
  _SeededOnboarding(this.language);

  final String? language;

  @override
  OnboardingData build() {
    return OnboardingData(selectedLanguage: language);
  }
}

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

Future<void> _pumpQuiz(
  WidgetTester tester, {
  String? onboardingLanguage,
  Map<String, Object> prefsValues = const <String, Object>{},
  Future<String?> Function()? loadStoredLanguage,
  List<String>? loadedLanguages,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          SharedPreferencesProvider(prefs),
        ),
        onboardingProvider.overrideWith(
          () => _SeededOnboarding(onboardingLanguage),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlacementQuizScreen(
            onComplete: () {},
            hasInternet: () async => true,
            loadItems: (language) async {
              loadedLanguages?.add(language);
              return _calibratedBank();
            },
            loadStoredLanguage: loadStoredLanguage,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void _expectNotInventedSwahili() {
  expect(find.text('Swahili'), findsNothing);
  expect(find.text('swahili'), findsNothing);
  expect(find.byType(PlacementTestScreen), findsNothing);
}

String? _openedPlacementLanguage(WidgetTester tester) {
  final Finder finder = find.byType(PlacementTestScreen);
  if (finder.evaluate().isEmpty) return null;
  return tester.widget<PlacementTestScreen>(finder).language;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('missing or blank onboarding language stays unlabeled', () {
    expect(placementQuizOnboardingLanguage(null), isNull);
    expect(placementQuizOnboardingLanguage(''), isNull);
    expect(placementQuizOnboardingLanguage('   '), isNull);
    final source = File(
      'lib/screens/onboarding/placement_quiz_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("?? 'swahili'")));
    expect(source, isNot(contains('?? "swahili"')));
    expect(source, isNot(contains("?? 'Swahili'")));
  });

  test('stored hausa, yoruba, yo, or swahili stays that language', () {
    expect(placementQuizOnboardingLanguage('hausa'), 'hausa');
    expect(placementQuizOnboardingLanguage('yoruba'), 'yoruba');
    expect(placementQuizOnboardingLanguage('yo'), 'yo');
    expect(placementQuizOnboardingLanguage('swahili'), 'swahili');
    expect(placementQuizOnboardingLanguage(' Hausa '), 'hausa');
  });

  testWidgets(
    'missing onboarding language does not open placement as swahili',
    (tester) async {
      final loadedLanguages = <String>[];
      await _pumpQuiz(tester, loadedLanguages: loadedLanguages);

      _expectNotInventedSwahili();
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(loadedLanguages, isEmpty);
      await _unmount(tester);
    },
  );

  testWidgets(
    'blank onboarding language does not open placement as swahili',
    (tester) async {
      final loadedLanguages = <String>[];
      await _pumpQuiz(
        tester,
        onboardingLanguage: '   ',
        loadedLanguages: loadedLanguages,
      );

      _expectNotInventedSwahili();
      expect(find.text('Unavailable'), findsOneWidget);
      expect(loadedLanguages, isEmpty);
      await _unmount(tester);
    },
  );

  testWidgets('stored onboarding hausa still opens hausa', (tester) async {
    final loadedLanguages = <String>[];
    await _pumpQuiz(
      tester,
      onboardingLanguage: 'hausa',
      loadedLanguages: loadedLanguages,
    );

    expect(_openedPlacementLanguage(tester), 'hausa');
    expect(loadedLanguages, ['hausa']);
    expect(find.text('Unavailable'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('stored onboarding yoruba still opens yoruba', (tester) async {
    final loadedLanguages = <String>[];
    await _pumpQuiz(
      tester,
      onboardingLanguage: 'yoruba',
      loadedLanguages: loadedLanguages,
    );

    expect(_openedPlacementLanguage(tester), 'yoruba');
    expect(loadedLanguages, ['yoruba']);
    await _unmount(tester);
  });

  testWidgets('stored onboarding yo still opens yo', (tester) async {
    final loadedLanguages = <String>[];
    await _pumpQuiz(
      tester,
      onboardingLanguage: 'yo',
      loadedLanguages: loadedLanguages,
    );

    expect(_openedPlacementLanguage(tester), 'yo');
    expect(loadedLanguages, ['yo']);
    await _unmount(tester);
  });

  testWidgets('stored onboarding swahili still opens swahili', (tester) async {
    final loadedLanguages = <String>[];
    await _pumpQuiz(
      tester,
      onboardingLanguage: 'swahili',
      loadedLanguages: loadedLanguages,
    );

    expect(_openedPlacementLanguage(tester), 'swahili');
    expect(loadedLanguages, ['swahili']);
    await _unmount(tester);
  });

  testWidgets(
    'stored prefs learning_language opens that language when onboarding is missing',
    (tester) async {
      final loadedLanguages = <String>[];
      await _pumpQuiz(
        tester,
        prefsValues: const <String, Object>{'learning_language': 'hausa'},
        loadedLanguages: loadedLanguages,
      );

      expect(_openedPlacementLanguage(tester), 'hausa');
      expect(loadedLanguages, ['hausa']);
      expect(find.text('swahili'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'failed language load shows Retry when onboarding language is missing',
    (tester) async {
      var loads = 0;
      await _pumpQuiz(
        tester,
        loadStoredLanguage: () async {
          loads += 1;
          if (loads == 1) {
            throw StateError('language load failed');
          }
          return 'hausa';
        },
      );

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.byType(PlacementTestScreen), findsNothing);
      _expectNotInventedSwahili();

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(loads, 2);
      expect(_openedPlacementLanguage(tester), 'hausa');
      await _unmount(tester);
    },
  );
}

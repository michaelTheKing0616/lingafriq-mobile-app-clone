import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/avatars/cast/cast_file_cache.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/onboarding/unified_onboarding_screen.dart';
import 'package:lingafriq/services/onboarding_state_service.dart';
import 'package:rive/rive.dart' hide File;
import 'package:shared_preferences/shared_preferences.dart';

Finder _label(String text) => find.byWidgetPredicate(
  (w) => w is Text && (w.data == text || w.data == '\u2066$text\u2069'),
  description: 'text "$text"',
);

Future<void> _pumpOnboarding(
  WidgetTester tester,
  Map<String, Object> values,
) async {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    if (message.contains('CastStage') &&
        message.contains(
          'setState() or markNeedsBuild() called during build',
        )) {
      return;
    }
    previous?.call(details);
  };
  addTearDown(() => FlutterError.onError = previous);
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(
              SharedPreferencesProvider(prefs),
            ),
            onboardingOnlineProvider.overrideWith((ref) async => true),
          ],
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: Locale('en'),
            supportedLocales: [Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: UnifiedOnboardingScreen(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 900));
}

Future<void> _drain(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  CastFileCache.instance.renderer = Factory.flutter;
  setUpAll(() async {
    await RiveNative.init();
  });

  test('missing or blank learning language stays unlabeled', () {
    expect(storedOnboardingLearningLanguage(null), isNull);
    expect(storedOnboardingLearningLanguage(''), isNull);
    expect(storedOnboardingLearningLanguage('   '), isNull);
    expect(storedOnboardingLearningLanguage(1), isNull);
  });

  test('stored yo is kept and is not invented for a missing field', () {
    expect(storedOnboardingLearningLanguage('yo'), 'yo');
    expect(storedOnboardingLearningLanguage(' ha '), 'ha');
    final source = File(
      'lib/screens/onboarding/unified_onboarding_screen.dart',
    ).readAsStringSync();
    expect(source.contains("?? 'yo'"), isFalse);
    expect(source.contains('?? "yo"'), isFalse);
  });

  test('full flow keeps the language pick as page 1', () {
    expect(unifiedOnboardingLanguagePageIndex(const []), 1);
    expect(
      unifiedOnboardingLanguagePageIndex(const ['self_reported_level']),
      isNull,
    );
  });

  testWidgets(
    'resume without a stored language asks for a language instead of Yoruba',
    (tester) async {
      await _pumpOnboarding(tester, {
        OnboardingStateService.storageKey:
            '{"resume_step":4,"steps":{"1":{},"2":{"proficiency_language":"en"},'
            '"3":{"primary_goal":"heritage","learning_reasons":["heritage"]},'
            '"4":{}}}',
      });

      expect(_label('What do you want to learn?'), findsOneWidget);
      expect(find.textContaining('Báwo'), findsNothing);
      expect(find.textContaining('Why are you learning Yoruba'), findsNothing);
      expect(_label('Your first win'), findsNothing);
      await _drain(tester);
    },
  );

  testWidgets('resume with stored yo still uses Yoruba first-win copy', (
    tester,
  ) async {
    await _pumpOnboarding(tester, {
      OnboardingStateService.storageKey:
          '{"resume_step":4,"steps":{"1":{},'
          '"2":{"proficiency_language":"en","learning_language":"yo"},'
          '"3":{"primary_goal":"heritage","learning_reasons":["heritage"]},'
          '"4":{}}}',
    });

    expect(_label('Your first win'), findsOneWidget);
    expect(find.textContaining('Yoruba'), findsWidgets);
    expect(find.textContaining('Báwo'), findsWidgets);
    expect(_label('What do you want to learn?'), findsNothing);
    await _drain(tester);
  });

  testWidgets(
    'reask without a stored language asks for a language instead of Yoruba',
    (tester) async {
      await _pumpOnboarding(tester, {
        'onboarding_reask': <String>['self_reported_level'],
      });

      expect(_label('What do you want to learn?'), findsOneWidget);
      expect(find.textContaining('How much Yoruba'), findsNothing);
      expect(find.textContaining('Yoruba'), findsWidgets);
      await tester.tap(_label('Hausa'));
      await tester.pump();
      await tester.tap(_label('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.textContaining('How much Hausa'), findsOneWidget);
      expect(find.textContaining('How much Yoruba'), findsNothing);
      await _drain(tester);
    },
  );

  testWidgets('reask with stored yo still asks how much Yoruba', (tester) async {
    await _pumpOnboarding(tester, {
      'onboarding_reask': <String>['self_reported_level'],
      OnboardingStateService.storageKey:
          '{"resume_step":1,"steps":{"1":{"learning_language":"yo"}}}',
    });

    expect(find.textContaining('How much Yoruba'), findsOneWidget);
    expect(_label('What do you want to learn?'), findsNothing);
    await _drain(tester);
  });
}

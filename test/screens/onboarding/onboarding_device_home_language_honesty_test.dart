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

Finder _homeChip(String script) => find.byWidgetPredicate(
  (w) =>
      w is FilterChip &&
      w.label is Text &&
      ((w.label as Text).data == script ||
          (w.label as Text).data == '\u2066$script\u2069'),
  description: 'home chip "$script"',
);

Future<void> _pumpOnboarding(
  WidgetTester tester,
  Map<String, Object> values, {
  Locale locale = const Locale('de'),
}) async {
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
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: locale,
            // Keep an unsupported home locale resolved as itself so the
            // language step does not silently become English.
            supportedLocales: [
              locale,
              const Locale('en'),
              const Locale('fr'),
              const Locale('de'),
            ],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const UnifiedOnboardingScreen(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 900));
}

Future<void> _openLanguagePick(WidgetTester tester) async {
  await tester.tap(_label('Get started'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 900));
  expect(_label('What do you want to learn?'), findsOneWidget);
}

Future<void> _drain(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void _expectNoHomeChipSelected(WidgetTester tester) {
  for (final script in ['English', 'Français', 'Português', 'Kiswahili']) {
    expect(tester.widget<FilterChip>(_homeChip(script)).selected, isFalse);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  CastFileCache.instance.renderer = Factory.flutter;
  setUpAll(() async {
    await RiveNative.init();
  });

  test('missing or blank home language stays unlabeled', () {
    expect(storedOnboardingHomeLanguage(null), isNull);
    expect(storedOnboardingHomeLanguage(''), isNull);
    expect(storedOnboardingHomeLanguage('   '), isNull);
    expect(storedOnboardingHomeLanguage(1), isNull);
  });

  test('stored home language is kept and is not invented as en', () {
    expect(storedOnboardingHomeLanguage('fr'), 'fr');
    expect(storedOnboardingHomeLanguage(' en '), 'en');
    expect(storedOnboardingHomeLanguage('pt'), 'pt');
  });

  test('unsupported device locale does not invent en', () {
    const supported = ['en', 'fr', 'pt', 'ar', 'sw'];
    expect(
      detectedOnboardingHomeLanguage(
        deviceLanguageCode: 'yo',
        supportedHomeCodes: supported,
      ),
      isNull,
    );
    expect(
      detectedOnboardingHomeLanguage(
        deviceLanguageCode: 'de',
        supportedHomeCodes: supported,
      ),
      isNull,
    );
    expect(
      detectedOnboardingHomeLanguage(
        deviceLanguageCode: null,
        supportedHomeCodes: supported,
      ),
      isNull,
    );
    expect(
      detectedOnboardingHomeLanguage(
        deviceLanguageCode: 'fr',
        supportedHomeCodes: supported,
      ),
      'fr',
    );
    expect(
      detectedOnboardingHomeLanguage(
        deviceLanguageCode: 'en',
        supportedHomeCodes: supported,
      ),
      'en',
    );
  });

  test('language pick source does not invent en for an unsupported locale', () {
    final source = File(
      'lib/screens/onboarding/unified/language_pick_step.dart',
    ).readAsStringSync();
    expect(source.contains("?? 'en'"), isFalse);
    expect(source.contains('?? "en"'), isFalse);
    expect(source.contains('detectedOnboardingHomeLanguage'), isTrue);
    expect(
      RegExp(r"\? deviceLang[\s\S]{0,80}: 'en'").hasMatch(source),
      isFalse,
    );
  });

  testWidgets(
    'unsupported device locale leaves home language unlabeled and does not persist en',
    (tester) async {
      await _pumpOnboarding(tester, {});
      await _openLanguagePick(tester);

      _expectNoHomeChipSelected(tester);

      final continueButton = tester.widget<FilledButton>(
        find.ancestor(
          of: _label('Continue'),
          matching: find.byType(FilledButton),
        ),
      );
      expect(continueButton.onPressed, isNull);

      await tester.tap(_label('Yoruba'));
      await tester.pump();
      await tester.tap(_label('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('proficiency_language'), isNull);
      expect(prefs.getString('learning_language'), 'yo');
      expect(
        prefs.getString(OnboardingStateService.storageKey),
        isNot(contains('"proficiency_language":"en"')),
      );
      await _drain(tester);
    },
  );

  testWidgets(
    'supported device locale may select that detected home language',
    (tester) async {
      await _pumpOnboarding(tester, {}, locale: const Locale('fr'));
      await _openLanguagePick(tester);

      expect(tester.widget<FilterChip>(_homeChip('Français')).selected, isTrue);
      expect(tester.widget<FilterChip>(_homeChip('English')).selected, isFalse);
      await _drain(tester);
    },
  );

  testWidgets('explicit English pick persists en', (tester) async {
    await _pumpOnboarding(tester, {});
    await _openLanguagePick(tester);

    _expectNoHomeChipSelected(tester);
    await tester.tap(_homeChip('English'));
    await tester.pump();
    expect(tester.widget<FilterChip>(_homeChip('English')).selected, isTrue);

    await tester.tap(_label('Hausa'));
    await tester.pump();
    await tester.tap(_label('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('proficiency_language'), 'en');
    expect(prefs.getString('learning_language'), 'ha');
    await _drain(tester);
  });

  testWidgets('stored proficiency_language loads as that stored language', (
    tester,
  ) async {
    await _pumpOnboarding(tester, {'proficiency_language': 'pt'});
    await _openLanguagePick(tester);

    expect(tester.widget<FilterChip>(_homeChip('Português')).selected, isTrue);
    expect(tester.widget<FilterChip>(_homeChip('English')).selected, isFalse);
    await _drain(tester);
  });

  testWidgets(
    'stored onboarding proficiency_language loads even when device locale is unsupported',
    (tester) async {
      await _pumpOnboarding(tester, {
        OnboardingStateService.storageKey:
            '{"resume_step":2,"steps":{"1":{},'
            '"2":{"proficiency_language":"fr"}}}',
      });

      expect(_label('What do you want to learn?'), findsOneWidget);
      expect(tester.widget<FilterChip>(_homeChip('Français')).selected, isTrue);
      expect(tester.widget<FilterChip>(_homeChip('English')).selected, isFalse);
      await _drain(tester);
    },
  );
}

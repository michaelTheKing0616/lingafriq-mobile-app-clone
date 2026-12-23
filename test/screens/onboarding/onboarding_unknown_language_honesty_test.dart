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

void _expectNoYorubaLessonCopy() {
  expect(find.textContaining('Yoruba'), findsNothing);
  expect(find.textContaining('Báwo'), findsNothing);
  expect(find.textContaining('Oúnjẹ'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  CastFileCache.instance.renderer = Factory.flutter;
  setUpAll(() async {
    await RiveNative.init();
  });

  test(
    '_lessonCopyFor(tw) and _quickCheckWords(tw) do not return Yoruba copy',
    () {
      final twCopy = lessonCopyFor('tw');
      expect(twCopy.name, 'Twi');
      expect(twCopy.hear, isNot('Báwo'));
      expect(twCopy.name, isNot('Yoruba'));
      expect(twCopy.tap, isNot(contains('Báwo')));
      expect(twCopy.say, isNot(contains('Báwo')));
      expect(twCopy.reminder, isNot(contains('Yoruba')));
      expect(twCopy.hear, isEmpty);
      expect(quickCheckWords('tw'), isEmpty);
      expect(quickCheckWords('tw'), isNot(contains('Báwo')));
      expect(quickCheckWords('tw'), isNot(contains('Oúnjẹ')));

      final yoCopy = lessonCopyFor('yo');
      expect(yoCopy.name, 'Yoruba');
      expect(yoCopy.hear, 'Báwo');
      expect(quickCheckWords('yo'), containsAll(['Báwo', 'Oúnjẹ']));

      final haCopy = lessonCopyFor('ha');
      expect(haCopy.name, 'Hausa');
      expect(haCopy.hear, 'Sannu');
    },
  );

  testWidgets('chosen tw does not show Yoruba, Báwo, or Oúnjẹ', (tester) async {
    await _pumpOnboarding(tester, {
      OnboardingStateService.storageKey:
          '{"resume_step":3,"steps":{"1":{},'
          '"2":{"proficiency_language":"en","learning_language":"tw"},'
          '"3":{}}}',
    });

    expect(find.textContaining('Why are you learning Twi'), findsOneWidget);
    _expectNoYorubaLessonCopy();
    await tester.tap(_label('Talk to family'));
    await tester.pump();
    await tester.tap(_label('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(_label('Your first win'), findsOneWidget);
    expect(find.textContaining('Twi'), findsWidgets);
    expect(find.textContaining('The greeting is unavailable.'), findsOneWidget);
    _expectNoYorubaLessonCopy();

    await tester.tap(_label('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.textContaining('How much Twi'), findsOneWidget);
    _expectNoYorubaLessonCopy();
    await tester.tap(find.textContaining('Not sure? Take a 1'));
    await tester.pump();
    expect(
      find.textContaining('Quick-check words are unavailable.'),
      findsOneWidget,
    );
    _expectNoYorubaLessonCopy();
    await _drain(tester);
  });

  testWidgets('chosen yo still shows Yoruba / Báwo', (tester) async {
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
    await _drain(tester);
  });

  testWidgets('chosen ha still shows Hausa / Sannu', (tester) async {
    await _pumpOnboarding(tester, {
      OnboardingStateService.storageKey:
          '{"resume_step":4,"steps":{"1":{},'
          '"2":{"proficiency_language":"en","learning_language":"ha"},'
          '"3":{"primary_goal":"heritage","learning_reasons":["heritage"]},'
          '"4":{}}}',
    });

    expect(_label('Your first win'), findsOneWidget);
    expect(find.textContaining('Hausa'), findsWidgets);
    expect(find.textContaining('Sannu'), findsWidgets);
    expect(find.textContaining('Yoruba'), findsNothing);
    expect(find.textContaining('Báwo'), findsNothing);
    await _drain(tester);
  });
}

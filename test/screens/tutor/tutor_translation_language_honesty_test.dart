import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/tutor/tutor_translation_mode_screen.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<String> _inventedLanguageLabels = <String>[
  'English',
  'english',
  'Yoruba',
  'Yorùbá',
  'yoruba',
  'yo',
  'swahili',
  'Swahili',
  'Kiswahili',
  'General',
  'Learner',
  'User',
  'pending',
  'Unknown',
];

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(1600, 2400),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
    ),
  );
}

void _expectUnlabeled(AppLanguage? language) {
  expect(language, isNull);
}

void _expectNoInventedLanguage() {
  for (final String label in _inventedLanguageLabels) {
    expect(find.text(label), findsNothing);
  }
}

IconButton _voiceInputButton(WidgetTester tester) {
  return tester.widget<IconButton>(
    find.ancestor(
      of: find.byIcon(Icons.mic_none_rounded),
      matching: find.byType(IconButton),
    ),
  );
}

Future<void> _pumpScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1600, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(1600, 2400));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(_host(screen));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

PoliePrimaryButton _translateButton(WidgetTester tester) {
  return tester.widget<PoliePrimaryButton>(
    find.widgetWithText(PoliePrimaryButton, 'Translate'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'tutor translation source does not invent english or yoruba defaults',
    () {
      final String source = File(
        'lib/screens/tutor/tutor_translation_mode_screen.dart',
      ).readAsStringSync();

      expect(source, isNot(contains('AppLanguage.english')));
      expect(source, isNot(contains('AppLanguage.yoruba')));
      expect(source, isNot(contains("?? 'english'")));
      expect(source, isNot(contains("?? 'yoruba'")));
      expect(source, isNot(contains("?? 'English'")));
      expect(source, isNot(contains("?? 'Yoruba'")));
      expect(source, contains('storedTutorTranslationLanguage'));
      expect(source, contains('resolveNamedRouteStoredLearnerLanguage'));
      expect(source, contains("'Retry'"));
      expect(source, isNot(contains("'Try again'")));
    },
  );

  test('missing, blank, or unknown stored language stays unlabeled', () {
    _expectUnlabeled(storedTutorTranslationLanguage(null));
    _expectUnlabeled(storedTutorTranslationLanguage(''));
    _expectUnlabeled(storedTutorTranslationLanguage('   '));
    _expectUnlabeled(storedTutorTranslationLanguage('klingon'));
    expect(tutorTranslationLanguagePillLabel(null), isEmpty);
  });

  test('stored yoruba, yo, hausa, or english language is kept', () {
    expect(storedTutorTranslationLanguage('yoruba'), AppLanguage.yoruba);
    expect(storedTutorTranslationLanguage('yo'), AppLanguage.yoruba);
    expect(storedTutorTranslationLanguage('hausa'), AppLanguage.hausa);
    expect(storedTutorTranslationLanguage('english'), AppLanguage.english);
    expect(
      tutorTranslationLanguagePillLabel(AppLanguage.hausa),
      AppLanguage.hausa.name,
    );
  });

  testWidgets('missing languages stay unlabeled and do not translate', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(tester, const TutorTranslationModeScreen());

    _expectNoInventedLanguage();
    expect(find.text('Try again'), findsNothing);
    expect(_translateButton(tester).enabled, isFalse);
    expect(_voiceInputButton(tester).onPressed, isNull);

    await tester.tap(find.byTooltip('Swap languages'));
    await tester.pump();
    _expectNoInventedLanguage();
    expect(_translateButton(tester).enabled, isFalse);
    await _unmount(tester);
  });

  testWidgets('blank constructor languages stay unlabeled', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(
      tester,
      const TutorTranslationModeScreen(
        sourceLanguage: '  ',
        targetLanguage: '',
      ),
    );

    _expectNoInventedLanguage();
    expect(_translateButton(tester).enabled, isFalse);
    await _unmount(tester);
  });

  testWidgets('stored hausa learner language is used as the target only', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'hausa',
    });
    await _pumpScreen(tester, const TutorTranslationModeScreen());

    expect(find.text('Hausa'), findsOneWidget);
    expect(find.text('English'), findsNothing);
    expect(find.text('Yorùbá'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(_translateButton(tester).enabled, isFalse);
    await _unmount(tester);
  });

  testWidgets('stored yoruba learner language is used as the target', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yoruba',
    });
    await _pumpScreen(tester, const TutorTranslationModeScreen());

    expect(find.text('Yorùbá'), findsOneWidget);
    expect(find.text('English'), findsNothing);
    expect(_translateButton(tester).enabled, isFalse);
    await _unmount(tester);
  });

  testWidgets('stored yo learner language is used as the target', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yo',
    });
    await _pumpScreen(tester, const TutorTranslationModeScreen());

    expect(find.text('Yorùbá'), findsOneWidget);
    expect(find.text('English'), findsNothing);
    expect(find.text('yo'), findsNothing);
    await _unmount(tester);
  });

  testWidgets(
    'explicit stored source and target languages still translate as those languages',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _pumpScreen(
        tester,
        const TutorTranslationModeScreen(
          sourceLanguage: 'english',
          targetLanguage: 'yoruba',
        ),
      );

      expect(find.text('English'), findsOneWidget);
      expect(find.text('Yorùbá'), findsOneWidget);
      expect(find.text('Hausa'), findsNothing);
      expect(_translateButton(tester).enabled, isTrue);
      expect(_voiceInputButton(tester).onPressed, isNotNull);
      await _unmount(tester);
    },
  );

  testWidgets('failed stored language load shows Retry', (
    WidgetTester tester,
  ) async {
    var loads = 0;
    await _pumpScreen(
      tester,
      TutorTranslationModeScreen(
        loadStoredLanguage: () async {
          loads += 1;
          if (loads == 1) {
            throw StateError('language load failed');
          }
          return 'hausa';
        },
      ),
    );

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Hausa'), findsNothing);
    _expectNoInventedLanguage();

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(loads, 2);
    expect(find.text('Hausa'), findsOneWidget);
    expect(find.text('English'), findsNothing);
    expect(find.text('Yorùbá'), findsNothing);
    await _unmount(tester);
  });
}

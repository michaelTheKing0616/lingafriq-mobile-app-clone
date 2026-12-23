import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/live_translate/live_translate_screen.dart';
import 'package:lingafriq/screens/translate/live_translate_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void _expectNotInventedLanguage() {
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('English'), findsNothing);
  expect(find.text('yoruba'), findsNothing);
  expect(find.text('yo'), findsNothing);
  expect(find.text('english'), findsNothing);
}

void _expectStartRequiresChoice(WidgetTester tester) {
  final FilledButton start = tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Start session'),
  );
  expect(start.onPressed, isNull);
}

Future<void> _pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(800, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(_host(screen));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void _mockLiveTranslatePlugins() {
  const speech = MethodChannel('plugin.csdcorp.com/speech_to_text');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(speech, (MethodCall call) async {
        if (call.method == 'initialize' || call.method == 'has_permission') {
          return true;
        }
        return null;
      });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _mockLiveTranslatePlugins();
  });

  test('live translate screens do not invent english or yoruba defaults', () {
    final live = File(
      'lib/screens/live_translate/live_translate_screen.dart',
    ).readAsStringSync();
    final confidence = File(
      'lib/screens/translate/live_translate_screen.dart',
    ).readAsStringSync();
    expect(live, isNot(contains("?? 'english'")));
    expect(live, isNot(contains("?? 'yoruba'")));
    expect(live, isNot(contains("_sourceLang = 'english'")));
    expect(live, isNot(contains("_targetLang = 'yoruba'")));
    expect(confidence, isNot(contains("_sourceLang = 'english'")));
    expect(confidence, isNot(contains("_targetLang = 'yoruba'")));
  });

  testWidgets('LiveTranslateScreen missing languages stay unlabeled', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(tester, const LiveTranslateScreen());
    _expectNotInventedLanguage();
    _expectStartRequiresChoice(tester);
    expect(find.text('Try again'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('LiveTranslateScreen blank languages stay unlabeled', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(
      tester,
      const LiveTranslateScreen(sourceLanguage: '  ', targetLanguage: ''),
    );
    _expectNotInventedLanguage();
    _expectStartRequiresChoice(tester);
    await _unmount(tester);
  });

  testWidgets('LiveTranslateScreen stored hausa still uses hausa', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'hausa',
    });
    await _pumpScreen(tester, const LiveTranslateScreen());
    expect(find.text('Hausa'), findsWidgets);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('English'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('LiveTranslateScreen stored yoruba still uses yoruba', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yoruba',
    });
    await _pumpScreen(tester, const LiveTranslateScreen());
    expect(find.text('Yoruba'), findsWidgets);
    expect(find.text('English'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('LiveTranslateScreen stored yo still uses yoruba', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yo',
    });
    await _pumpScreen(tester, const LiveTranslateScreen());
    expect(find.text('Yoruba'), findsWidgets);
    expect(find.text('English'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('LiveTranslateScreen stored english still uses english', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'english',
    });
    await _pumpScreen(tester, const LiveTranslateScreen());
    expect(find.text('English'), findsWidgets);
    expect(find.text('Yoruba'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('LiveTranslateScreen explicit constructor languages still win', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'hausa',
    });
    await _pumpScreen(
      tester,
      const LiveTranslateScreen(
        sourceLanguage: 'english',
        targetLanguage: 'yoruba',
      ),
    );
    expect(find.text('English'), findsWidgets);
    expect(find.text('Yoruba'), findsWidgets);
    expect(find.text('Hausa'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('LiveTranslateScreen failed language load shows Retry', (
    WidgetTester tester,
  ) async {
    var loads = 0;
    await _pumpScreen(
      tester,
      LiveTranslateScreen(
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
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Hausa'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(loads, 2);
    expect(find.text('Hausa'), findsWidgets);
    expect(find.text('Yoruba'), findsNothing);
    await _unmount(tester);
  });

  testWidgets(
    'LiveTranslateWithConfidenceScreen missing languages stay unlabeled',
    (WidgetTester tester) async {
      await _pumpScreen(tester, const LiveTranslateWithConfidenceScreen());
      _expectNotInventedLanguage();
      _expectStartRequiresChoice(tester);
      expect(find.text('Try again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'LiveTranslateWithConfidenceScreen stored hausa still uses hausa',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _pumpScreen(tester, const LiveTranslateWithConfidenceScreen());
      expect(find.text('Hausa'), findsWidgets);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('English'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'LiveTranslateWithConfidenceScreen stored yoruba still uses yoruba',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });
      await _pumpScreen(tester, const LiveTranslateWithConfidenceScreen());
      expect(find.text('Yoruba'), findsWidgets);
      expect(find.text('English'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets('LiveTranslateWithConfidenceScreen stored yo still uses yoruba', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yo',
    });
    await _pumpScreen(tester, const LiveTranslateWithConfidenceScreen());
    expect(find.text('Yoruba'), findsWidgets);
    expect(find.text('English'), findsNothing);
    await _unmount(tester);
  });

  testWidgets(
    'LiveTranslateWithConfidenceScreen stored english still uses english',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'english',
      });
      await _pumpScreen(tester, const LiveTranslateWithConfidenceScreen());
      expect(find.text('English'), findsWidgets);
      expect(find.text('Yoruba'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'LiveTranslateWithConfidenceScreen explicit constructor languages still win',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _pumpScreen(
        tester,
        const LiveTranslateWithConfidenceScreen(
          sourceLanguage: 'english',
          targetLanguage: 'yoruba',
        ),
      );
      expect(find.text('English'), findsWidgets);
      expect(find.text('Yoruba'), findsWidgets);
      expect(find.text('Hausa'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'LiveTranslateWithConfidenceScreen failed language load shows Retry',
    (WidgetTester tester) async {
      var loads = 0;
      await _pumpScreen(
        tester,
        LiveTranslateWithConfidenceScreen(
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
      expect(find.text('Yoruba'), findsNothing);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(loads, 2);
      expect(find.text('Hausa'), findsWidgets);
      expect(find.text('Yoruba'), findsNothing);
      await _unmount(tester);
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/settings/settings_screen_material3.dart';
import 'package:lingafriq/screens/settings/synthetic_voice_styles_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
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

void _expectNotYoruba(String? language) {
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('Yoruba'));
}

String? _openedVoiceLanguage(WidgetTester tester) {
  final Finder finder = find.byType(SyntheticVoiceStylesScreen);
  if (finder.evaluate().isEmpty) return null;
  return tester.widget<SyntheticVoiceStylesScreen>(finder).language;
}

Future<void> _openVoiceStyles(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(_host(const SettingsScreenMaterial3()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  final Finder tile = find.text('Tutor voice styles');
  await tester.scrollUntilVisible(
    tile,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
  await tester.tap(tile);
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'Settings voice styles with no stored language does not open as yoruba',
    (WidgetTester tester) async {
      await _openVoiceStyles(tester);
      _expectNotYoruba(_openedVoiceLanguage(tester));
      expect(find.byType(SyntheticVoiceStylesScreen), findsNothing);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'Settings voice styles stored hausa still opens hausa',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _openVoiceStyles(tester);
      expect(_openedVoiceLanguage(tester), 'hausa');
      _expectNotYoruba(_openedVoiceLanguage(tester));
      expect(find.text('Yoruba'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'Settings voice styles stored yoruba still opens yoruba',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });
      await _openVoiceStyles(tester);
      expect(_openedVoiceLanguage(tester), 'yoruba');
      await _unmount(tester);
    },
  );

  testWidgets(
    'Settings voice styles stored yo still opens yo',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yo',
      });
      await _openVoiceStyles(tester);
      expect(_openedVoiceLanguage(tester), 'yo');
      await _unmount(tester);
    },
  );

  testWidgets(
    'Settings voice styles failed language load shows Retry',
    (WidgetTester tester) async {
      var loads = 0;
      await tester.pumpWidget(
        _host(
          NamedRouteStoredLanguageGate(
            loadLanguage: () async {
              loads += 1;
              if (loads == 1) {
                throw StateError('language load failed');
              }
              return 'hausa';
            },
            builder: (String language) =>
                SyntheticVoiceStylesScreen(language: language),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.byType(SyntheticVoiceStylesScreen), findsNothing);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(loads, 2);
      expect(_openedVoiceLanguage(tester), 'hausa');
      await _unmount(tester);
    },
  );
}

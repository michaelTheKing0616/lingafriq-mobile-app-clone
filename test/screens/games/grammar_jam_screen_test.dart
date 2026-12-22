import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lingafriq/games/word_forge/word_forge_screen.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/games/grammar_jam_screen.dart';

Widget _host(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

void _expectNoLegacyJamUi() {
  expect(find.text('Mo ___ lo si ile-iwe.'), findsNothing);
  expect(find.text('I ___ learning every day.'), findsNothing);
  expect(find.text("Elder's Advice"), findsNothing);
  expect(find.textContaining('Accuracy'), findsNothing);
  expect(find.text('Score'), findsNothing);
  expect(find.textContaining('XP'), findsNothing);
  expect(find.textContaining('Streak'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'opening Grammar Jam does not show invented templates, score, or XP',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const GrammarJamGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byType(WordForgeScreen));

      expect(find.byType(WordForgeScreen), findsOneWidget);
      expect(find.byKey(GrammarJamGame.rhythmUnavailableKey), findsOneWidget);
      expect(
        find.text(
          'Rhythm audio is unavailable. Licensed beat files are not in this build.',
        ),
        findsOneWidget,
      );
      _expectNoLegacyJamUi();
    },
  );

  testWidgets(
    'missing Word Forge language shows unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const GrammarJamGame(language: 'french')),
      );
      await _pumpUntil(tester, find.byKey(GrammarJamGame.emptyKey));

      expect(find.byKey(GrammarJamGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byType(WordForgeScreen), findsNothing);
      expect(find.byKey(GrammarJamGame.rhythmUnavailableKey), findsOneWidget);
      _expectNoLegacyJamUi();

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(find.byKey(GrammarJamGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoLegacyJamUi();
    },
  );
}

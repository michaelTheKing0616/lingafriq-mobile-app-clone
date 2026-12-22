import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/greeting_gauntlet/greeting_gauntlet_screen.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/games/greeting_diplomacy_screen.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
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

void _expectNoFallbackGreetings() {
  expect(find.text('E ku irole, baba'), findsNothing);
  expect(find.text('Bawo ni, ore mi?'), findsNothing);
  expect(find.text('Formal greeting'), findsNothing);
  expect(find.text('Prostrate in respect'), findsNothing);
  expect(find.text('How do you respond?'), findsNothing);
  expect(find.text('PERFECT MATCH'), findsNothing);
  expect(find.text('Wave from a distance'), findsNothing);
  expect(find.text('Nod silently'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('Play slugs map to existing register file codes', () {
    expect(greetingDiplomacyRegisterFileCode('yoruba'), 'yo');
    expect(greetingDiplomacyRegisterFileCode('hausa'), 'ha');
    expect(greetingDiplomacyRegisterFileCode('igbo'), 'ig');
    expect(greetingDiplomacyRegisterFileCode('pidgin'), 'pcm');
    expect(greetingDiplomacyRegisterFileCode('amharic'), isNull);
    expect(greetingDiplomacyRegisterFileCode('french'), isNull);
  });

  testWidgets(
    'opening Greeting Diplomacy does not show fallback greetings',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const GreetingDiplomacyGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byType(GreetingGauntletScreen), maxPumps: 80);

      expect(find.byType(GreetingGauntletScreen), findsOneWidget);
      expect(find.byKey(GreetingDiplomacyGame.emptyKey), findsNothing);
      expect(
        find.byKey(GreetingDiplomacyGame.audioMissingKey),
        findsOneWidget,
      );
      expect(
        find.text(
          'Audio is missing. This build has no recordings for these greeting lines.',
        ),
        findsOneWidget,
      );
      _expectNoFallbackGreetings();
    },
  );

  testWidgets(
    'language with no reviewed rounds shows unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const GreetingDiplomacyGame(language: 'amharic')),
      );
      await _pumpUntil(tester, find.byKey(GreetingDiplomacyGame.emptyKey));

      expect(find.byKey(GreetingDiplomacyGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byType(GreetingGauntletScreen), findsNothing);
      expect(
        find.byKey(GreetingDiplomacyGame.audioMissingKey),
        findsOneWidget,
      );
      _expectNoFallbackGreetings();

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await _pumpUntil(tester, find.byKey(GreetingDiplomacyGame.emptyKey));
      expect(find.byKey(GreetingDiplomacyGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoFallbackGreetings();
    },
  );
}

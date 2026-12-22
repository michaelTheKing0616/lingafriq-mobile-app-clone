import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/market_haggle/market_haggle_game.dart';
import 'package:lingafriq/games/market_haggle/market_haggle_screen.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/games/market_bargaining_screen.dart';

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

void _expectNoFallbackMarketScenarios() {
  expect(find.text('Fabric Stall'), findsNothing);
  expect(find.text('Spice Vendor'), findsNothing);
  expect(find.text('Bead Trader'), findsNothing);
  expect(find.text('Fruit Seller'), findsNothing);
  expect(find.text('Pottery Maker'), findsNothing);
  expect(find.text('Kí ní iye àṣọ yìí?'), findsNothing);
  expect(find.text('Polite Greeting'), findsNothing);
  expect(find.text('Firm Counter'), findsNothing);
  expect(find.text('Complement Quality'), findsNothing);
  expect(find.text('Bargaining Insight'), findsNothing);
  expect(find.text('Artifact Quest'), findsNothing);
}

void _expectNoYorubaFallbackPhrases() {
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Báwo ni'), findsNothing);
  expect(find.text('Ẹ jọ̀wọ́'), findsNothing);
  expect(find.text('Jọ̀wọ́ fún mi'), findsNothing);
}

void _expectNoInventedNairaPrices() {
  expect(find.textContaining('₦'), findsNothing);
  expect(find.textContaining('Ask:'), findsNothing);
}

void _expectNoNumericScorePercents() {
  expect(find.textContaining('%'), findsNothing);
  expect(find.text('Goal'), findsNothing);
  expect(find.text('Politeness'), findsNothing);
  expect(find.text('Correctness'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('Play slugs map to existing register file codes', () {
    expect(marketHaggleRegisterFileCode('yoruba'), 'yo');
    expect(marketHaggleRegisterFileCode('hausa'), 'ha');
    expect(marketHaggleRegisterFileCode('igbo'), 'ig');
    expect(marketHaggleRegisterFileCode('pidgin'), 'pcm');
    expect(marketHaggleRegisterFileCode('amharic'), isNull);
    expect(marketHaggleRegisterFileCode('french'), isNull);
  });

  test('hausa register file has Hausa phrases and not Yoruba fallbacks', () {
    expect(marketHaggleRegisterFileCode('hausa'), 'ha');
    final raw = File('assets/data/units/register/ha.json').readAsStringSync();
    final phrases = parseRegisterPhrasesFromJson(raw);
    expect(phrases, isNotEmpty);
    expect(
      phrases.any((p) => p.phraseText.contains('Sannu')),
      isTrue,
    );
    expect(
      phrases.any((p) => p.phraseText.contains('Ẹ kú') || p.phraseText == 'Báwo ni'),
      isFalse,
    );
  });

  test('language without a register pack has no mapped phrases', () {
    expect(marketHaggleRegisterFileCode('amharic'), isNull);
  });

  test('parseRegisterPhrasesFromJson skips units that are not expert_reviewed', () {
    const raw = '''
{
  "units": [
    {
      "id": "yo.register.unreviewed",
      "label": "draft",
      "practice_items": [
        {
          "id": "g1",
          "kind": "choose_register",
          "correct_index": 0,
          "options": [
            {"text": "Unreviewed formal", "register": "formal", "translation_en": "formal"},
            {"text": "Unreviewed informal", "register": "informal", "translation_en": "informal"}
          ]
        }
      ]
    },
    {
      "id": "yo.register.greetings_elder",
      "label": "expert_reviewed",
      "practice_items": [
        {
          "id": "g1",
          "kind": "choose_register",
          "correct_index": 0,
          "options": [
            {"text": "Reviewed formal", "register": "formal", "translation_en": "formal"},
            {"text": "Reviewed informal", "register": "informal", "translation_en": "informal"}
          ]
        }
      ]
    }
  ]
}
''';
    final phrases = parseRegisterPhrasesFromJson(raw);
    expect(phrases.map((p) => p.phraseText), ['Reviewed formal', 'Reviewed informal']);
  });

  testWidgets(
    'opening Market Bargaining does not show fallback scenarios',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const MarketBargainingGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byType(MarketHaggleScreen), maxPumps: 80);
      await _pumpUntil(
        tester,
        find.text('How do you greet the trader first?'),
        maxPumps: 80,
      );

      expect(find.byType(MarketHaggleScreen), findsOneWidget);
      expect(find.byKey(MarketBargainingGame.emptyKey), findsNothing);
      expect(find.text('How do you greet the trader first?'), findsOneWidget);
      _expectNoFallbackMarketScenarios();
      _expectNoInventedNairaPrices();

      final greetingChoices = [
        'Ẹ kú àárọ̀',
        'Báwo ni',
        'Ẹ jọ̀wọ́',
        'Jọ̀wọ́ fún mi',
      ];
      final visibleGreeting = greetingChoices
          .map(find.text)
          .firstWhere((finder) => finder.evaluate().isNotEmpty);
      await tester.tap(visibleGreeting);
      await tester.pump();
      await _pumpUntil(tester, find.text('Continue practice'), maxPumps: 40);

      expect(find.text('Continue practice'), findsOneWidget);
      _expectNoInventedNairaPrices();
      expect(find.textContaining('Offer a price'), findsNothing);

      await tester.tap(find.text('Continue practice'));
      await tester.pump();
      await _pumpUntil(tester, find.text('Next stall'), maxPumps: 40);

      expect(find.text('Next stall'), findsOneWidget);
      _expectNoNumericScorePercents();
      _expectNoInventedNairaPrices();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'hausa does not show Yoruba fallback phrases',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const MarketBargainingGame(language: 'hausa')),
      );
      await _pumpUntil(tester, find.byType(MarketHaggleScreen), maxPumps: 80);
      await _pumpUntil(
        tester,
        find.textContaining('Sannu'),
        maxPumps: 80,
      );

      expect(find.byType(MarketHaggleScreen), findsOneWidget);
      expect(find.textContaining('Sannu'), findsWidgets);
      _expectNoYorubaFallbackPhrases();
      _expectNoFallbackMarketScenarios();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'language with no reviewed phrases shows unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const MarketBargainingGame(language: 'amharic')),
      );
      await _pumpUntil(tester, find.byKey(MarketBargainingGame.emptyKey));

      expect(find.byKey(MarketBargainingGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byType(MarketHaggleScreen), findsNothing);
      _expectNoFallbackMarketScenarios();
      _expectNoYorubaFallbackPhrases();

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await _pumpUntil(tester, find.byKey(MarketBargainingGame.emptyKey));
      expect(find.byKey(MarketBargainingGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoFallbackMarketScenarios();
    },
  );
}

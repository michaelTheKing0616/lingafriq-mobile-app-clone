import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/danfo_rush/danfo_rush_game.dart';
import 'package:lingafriq/games/danfo_rush/danfo_rush_screen.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/taxi_survival_screen.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _hardcodedStopCalls = <String>[
  'Sokoni',
  'Sokoni! Sokoni!',
  'Kariakoo',
  'Kariakoo!',
  'Ubungo',
  'Ubungo!',
  'Kinondoni',
  'Kinondoni!',
  'Yaba',
  'Yaba! Enter with your change.',
  'Oshodi',
  'Oshodi! Oshodi!',
  'Ikeja',
  'Ikeja under bridge!',
];

Future<void> _pumpTaxiSurvival(
  WidgetTester tester, {
  required String language,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        lazyGameLoaderProvider.overrideWith(
          (ref) => LazyGameLoader(
            ref,
            prefetchCards: (GameType _, {required String language}) async {},
          ),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TaxiSurvivalGame(language: language),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  tester.takeException();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectNoHardcodedStopCalls() {
  for (final call in _hardcodedStopCalls) {
    expect(find.text(call), findsNothing);
    expect(find.textContaining(call), findsNothing);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Play slugs map to this game language codes without swapping', () {
    expect(danfoRushLanguageCode('swahili'), 'sw');
    expect(danfoRushLanguageCode('sw'), 'sw');
    expect(danfoRushLanguageCode('pidgin'), 'pcm');
    expect(danfoRushLanguageCode('pcm'), 'pcm');
    expect(danfoRushLanguageCode('yoruba'), isNull);
    expect(danfoRushLanguageCode('swahili'), isNot(danfoRushLanguageCode('pidgin')));

    final swahiliRows = kDanfoRushStopLexicon[danfoRushLanguageCode('swahili')!]!;
    final pidginRows = kDanfoRushStopLexicon[danfoRushLanguageCode('pidgin')!]!;
    expect(swahiliRows.every((c) => c.callId.startsWith('sw.')), isTrue);
    expect(pidginRows.every((c) => c.callId.startsWith('pcm.')), isTrue);
    expect(swahiliRows.any((c) => c.callId.startsWith('pcm.')), isFalse);
    expect(pidginRows.any((c) => c.callId.startsWith('sw.')), isFalse);
  });

  test('unreviewed hardcoded stops are not learner playable content', () {
    expect(lexiconForLanguage('swahili'), isEmpty);
    expect(lexiconForLanguage('pidgin'), isEmpty);
    expect(lexiconForLanguage('sw'), isEmpty);
    expect(lexiconForLanguage('pcm'), isEmpty);
    expect(lexiconForLanguage('yoruba'), isEmpty);
    for (final rows in kDanfoRushStopLexicon.values) {
      expect(rows.every((c) => c.expertReviewed), isFalse);
      expect(filterPlayableReviewedCalls(rows), isEmpty);
    }
  });

  testWidgets(
    'opening Taxi Survival with a Play slug hides hardcoded stops and offers Retry',
    (tester) async {
      await _pumpTaxiSurvival(tester, language: 'swahili');
      _expectNoHardcodedStopCalls();
      expect(find.text('Yaba'), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byKey(DanfoRushScreen.retryKey), findsOneWidget);
      expect(
        find.textContaining('no expert-reviewed conductor calls'),
        findsOneWidget,
      );

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      tester.takeException();
      _expectNoHardcodedStopCalls();
      expect(find.text('Retry'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'pidgin Play slug does not show Swahili stops and missing recordings stay unavailable',
    (tester) async {
      await _pumpTaxiSurvival(tester, language: 'pidgin');
      expect(find.text('Sokoni'), findsNothing);
      expect(find.text('Kariakoo'), findsNothing);
      expect(find.text('Yaba'), findsNothing);
      expect(find.text('Oshodi'), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
      expect(
        find.textContaining('real human recording'),
        findsWidgets,
      );
      await _unmount(tester);
    },
  );
}

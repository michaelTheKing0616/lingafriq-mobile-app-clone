import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/cultural_games.dart';
import 'package:lingafriq/screens/games/lazy_game_list.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [
      lazyGameLoaderProvider.overrideWith(
        (ref) => LazyGameLoader(
          ref,
          prefetchCards: (GameType _, {required String language}) async {},
        ),
      ),
    ],
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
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

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectNoInventedScoresOrClaims() {
  expect(find.textContaining(RegExp(r'\d+\s*%')), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('Accuracy '), findsNothing);
  expect(find.text('READY'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('Mastery:'), findsNothing);
  expect(find.text('Has reviewed pack'), findsNothing);
  expect(find.text('Has recording'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'hardcoded Cultural Games and Load More Cultural Games are not the only copy path',
    () {
      final collection =
          File('lib/screens/games/cultural_games.dart').readAsStringSync();
      final lazyList =
          File('lib/screens/games/lazy_game_list.dart').readAsStringSync();
      final arb = File('lib/l10n/app_en.arb').readAsStringSync();

      expect(arb.contains('"culturalGames082Title": "Cultural Games"'), isTrue);
      expect(
        arb.contains('"culturalGames082LoadMore": "Load More Cultural Games"'),
        isTrue,
      );
      expect(collection.contains('culturalGames082Title'), isTrue);
      expect(collection.contains('culturalGames082LoadMore'), isTrue);
      expect(collection.contains("title: 'Cultural Games'"), isFalse);
      expect(collection.contains("Text('Load More Cultural Games')"), isFalse);
      expect(lazyList.contains("title: 'Cultural Games'"), isFalse);
      expect(lazyList.contains("Text('Load More Cultural Games')"), isFalse);
      expect(lazyList.contains('CulturalGamesCollection'), isTrue);
    },
  );

  testWidgets(
    'the Cultural Games shelf uses l10n and does not show invented accuracy percents or scores',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          CulturalGamesCollection(
            selectedLanguage: 'yoruba',
            onGameSelected: (_) {},
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(CulturalGamesCollection.shelfKey));

      expect(find.byKey(CulturalGamesCollection.shelfKey), findsOneWidget);
      expect(find.text('Cultural Games'), findsOneWidget);
      expect(find.text('Food Quest'), findsWidgets);
      _expectNoInventedScoresOrClaims();

      if (find.text('Load More Cultural Games').evaluate().isNotEmpty) {
        expect(find.text('Load More Cultural Games'), findsOneWidget);
      }

      await _unmount(tester);
    },
  );

  testWidgets(
    'missing launchable games show empty, unavailable, or content under review with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          CulturalGamesCollection(
            selectedLanguage: 'yoruba',
            onGameSelected: (_) {},
            launchableGamesResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(CulturalGamesCollection.emptyKey));

      expect(find.byKey(CulturalGamesCollection.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Food Quest'), findsNothing);
      _expectNoInventedScoresOrClaims();

      tester
          .widget<LingEmptyState>(find.byKey(CulturalGamesCollection.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(CulturalGamesCollection.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(CulturalGamesCollection.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      await _unmount(tester);

      await tester.pumpWidget(
        _host(
          CulturalGamesCollection(
            selectedLanguage: 'yoruba',
            onGameSelected: (_) {},
            launchableGamesResolver: (_) async {
              throw StateError('collection unavailable');
            },
          ),
        ),
      );
      await _pumpUntil(
        tester,
        find.byKey(CulturalGamesCollection.unavailableKey),
      );
      expect(find.byKey(CulturalGamesCollection.unavailableKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Food Quest'), findsNothing);
      _expectNoInventedScoresOrClaims();
      await _unmount(tester);
    },
  );

  testWidgets(
    'LazyGameList cultural shelf uses the collection launcher',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          LazyGameList(
            selectedLanguage: 'yoruba',
            onLanguageChanged: (_) {},
            onGameSelected: (_) {},
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(CulturalGamesCollection.shelfKey));

      expect(find.byKey(CulturalGamesCollection.shelfKey), findsOneWidget);
      expect(find.text('Cultural Games'), findsOneWidget);
      expect(find.textContaining(RegExp(r'\d+\s*%')), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      await _unmount(tester);
    },
  );
}

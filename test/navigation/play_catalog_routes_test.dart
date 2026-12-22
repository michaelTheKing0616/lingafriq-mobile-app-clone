import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/gamekit/play_shelves.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/navigation/hub_play.dart';
import 'package:lingafriq/navigation/play_game_launch.dart';
import 'package:lingafriq/screens/games/games_screen.dart';
import 'package:lingafriq/screens/games/games_screen_enhanced_with_all_games.dart';
import 'package:lingafriq/screens/village/flashcard_focus_screen.dart';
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
          onGenerateRoute: generateAppRoute,
          home: child,
        );
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(<String, Object>{
    'learning_language': 'yoruba',
    'first_use_tip_dismissed_tip.games': true,
  });

  test('catalogue aliases are not shelf games', () {
    for (final String alias in kPlayCatalogueAliasKeys) {
      expect(playGameByKey(alias), isNull, reason: alias);
    }
    expect(playGameByKey('flashcard-focus'), isNotNull);
  });

  testWidgets('legacy catalogue routes open the Play Arcade', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const List<String> aliases = <String>[
      'games',
      'games_api_languages',
      'games_enhanced_catalog',
    ];
    for (final String alias in aliases) {
      late Widget built;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              final Route<dynamic>? route = generateAppRoute(
                RouteSettings(name: alias),
              );
              expect(route, isA<MaterialPageRoute<dynamic>>());
              built = (route! as MaterialPageRoute<dynamic>).builder(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(built, isA<PlayHub>(), reason: alias);
      expect(built, isNot(isA<GamesScreen>()), reason: alias);
      expect(built, isNot(isA<GamesScreenEnhanced>()), reason: alias);
    }

    await tester.pumpWidget(_host(const PlayHub()));
    await tester.pumpAndSettle();
    expect(find.byType(PlayHubPage), findsOneWidget);
    expect(find.byType(GamesScreen), findsNothing);
    expect(find.byType(GamesScreenEnhanced), findsNothing);

    await tester.pumpWidget(
      ProviderScope(
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (BuildContext context, Widget? _) {
            return MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              onGenerateRoute: generateAppRoute,
              home: Builder(
                builder: (BuildContext context) {
                  return TextButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('games_api_languages');
                    },
                    child: const Text('Open legacy catalogue'),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open legacy catalogue'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayHub), findsOneWidget);
    expect(find.byType(PlayHubPage), findsOneWidget);
    expect(find.byType(GamesScreen), findsNothing);
    expect(find.text('Play'), findsOneWidget);
  });

  testWidgets('a real shelf game still opens from Play', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(const PlayHub()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(PlayHub.shelfKey(PlayShelfId.words)));
    await tester.pumpAndSettle();
    expect(find.byKey(PlayHub.gameKey('games')), findsNothing);
    expect(find.byKey(PlayHub.gameKey('games_api_languages')), findsNothing);
    expect(find.byKey(PlayHub.gameKey('games_enhanced_catalog')), findsNothing);
    expect(find.byKey(PlayHub.gameKey('flashcard-focus')), findsOneWidget);

    await tester.tap(find.byKey(PlayHub.gameKey('flashcard-focus')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(PlayGameLaunchPage), findsOneWidget);
    expect(find.byType(FlashcardFocusScreen), findsOneWidget);
    expect(find.byType(GamesScreen), findsNothing);
    expect(find.byType(GamesScreenEnhanced), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });
}

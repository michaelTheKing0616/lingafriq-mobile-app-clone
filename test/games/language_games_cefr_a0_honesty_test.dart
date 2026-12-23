import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/games/language_games_screen.dart';
import 'package:lingafriq/screens/games/word_match_audio_game.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _expectUnlabeled(String? level) {
  expect(level, anyOf(isNull, isEmpty));
  expect(level, isNot('A0'));
  expect(level, isNot('A1'));
  expect(level, isNot('A2'));
  expect(level, isNot('B1'));
  expect(level, isNot('beginner'));
  expect(level, isNot('Beginner'));
  expect(level, isNot('Yoruba'));
  expect(level, isNot('English'));
  expect(level, isNot('Unknown'));
}

ProfileModel _profile({String? level}) {
  return ProfileModel(
    id: 1,
    email: 'learner@example.test',
    username: 'learner',
    first_name: 'Amina',
    last_name: 'Bello',
    is_current_user: true,
    rank: null,
    nationality: '',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: null,
    level: level,
  );
}

Future<void> _pumpLanguageGames(
  WidgetTester tester, {
  String? profileLevel,
  bool hasProfile = false,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  final container = ProviderContainer(
    overrides: [
      lazyGameLoaderProvider.overrideWith((ref) {
        return LazyGameLoader(
          ref,
          prefetchCards: (_, {required language}) async {},
        );
      }),
    ],
  );
  addTearDown(container.dispose);
  if (hasProfile) {
    container.read(userProvider.notifier).overrideUser(
      _profile(level: profileLevel),
    );
  }

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(
          home: LanguageGamesScreen(),
        ),
      ),
    ),
  );
  await tester.pump();
  // Finish the Material route transition so the game cards can receive taps.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _openWordMatch(WidgetTester tester) async {
  final gameCard = find.text('Word Match + Audio');
  expect(gameCard, findsOneWidget);
  // The hub header overlaps the list, so invoke the card tap handler directly.
  final inkWell = tester.widget<InkWell>(
    find.ancestor(of: gameCard, matching: find.byType(InkWell)),
  );
  expect(inkWell.onTap, isNotNull);
  inkWell.onTap!();
  await tester.pump();
  // Word Match may throw while mounting Rive chrome; the routed widget still
  // carries the level LanguageGamesScreen passed into buildGameScreen.
  while (tester.takeException() != null) {}
}

String? _openedWordMatchLevel(WidgetTester tester) {
  final finder = find.byType(WordMatchAudioGame, skipOffstage: false);
  expect(finder, findsOneWidget);
  return tester.widget<WordMatchAudioGame>(finder).level;
}

Future<void> _disposeOpenedGame(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
  while (tester.takeException() != null) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'missing profile level does not pass A0 into the opened game',
    (tester) async {
      await _pumpLanguageGames(tester);
      await _openWordMatch(tester);
      _expectUnlabeled(_openedWordMatchLevel(tester));
      await _disposeOpenedGame(tester);
    },
  );

  testWidgets(
    'blank profile level stays unlabeled when opening a game',
    (tester) async {
      await _pumpLanguageGames(
        tester,
        profileLevel: '   ',
        hasProfile: true,
      );
      await _openWordMatch(tester);
      _expectUnlabeled(_openedWordMatchLevel(tester));
      await _disposeOpenedGame(tester);
    },
  );

  testWidgets('stored profile A1 still reaches the opened game as A1', (
    tester,
  ) async {
    await _pumpLanguageGames(
      tester,
      profileLevel: 'A1',
      hasProfile: true,
    );
    await _openWordMatch(tester);
    expect(_openedWordMatchLevel(tester), 'A1');
    await _disposeOpenedGame(tester);
  });

  testWidgets('stored profile A0 still reaches the opened game as A0', (
    tester,
  ) async {
    await _pumpLanguageGames(
      tester,
      profileLevel: 'A0',
      hasProfile: true,
    );
    await _openWordMatch(tester);
    expect(_openedWordMatchLevel(tester), 'A0');
    await _disposeOpenedGame(tester);
  });

  test('language games screen and card cache no longer invent A0', () {
    final screen = File(
      'lib/screens/games/language_games_screen.dart',
    ).readAsStringSync();
    final loader = File(
      'lib/features/games/providers/game_provider_card_loader.dart',
    ).readAsStringSync();

    expect(screen.contains("?? 'A0'"), isFalse);
    expect(screen.contains('?? "A0"'), isFalse);
    expect(loader.contains("level ?? 'A0'"), isFalse);
    expect(loader.contains('level ?? "A0"'), isFalse);
  });
}

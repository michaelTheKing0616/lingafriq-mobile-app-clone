import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/games/flashcard_safari.dart';
import 'package:lingafriq/screens/games/game_router.dart';
import 'package:lingafriq/screens/games/game_templates.dart';
import 'package:lingafriq/screens/games/grammar_jam_screen.dart';
import 'package:lingafriq/screens/games/word_match_audio_game.dart';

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

Future<Widget> _routeGame(
  WidgetTester tester, {
  required GameType gameType,
  String? routeLevel,
  String? profileLevel,
  bool hasProfile = false,
}) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  if (hasProfile) {
    container.read(userProvider.notifier).overrideUser(
      _profile(level: profileLevel),
    );
  }

  late Widget routed;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) {
          routed = buildGameScreen(
            gameType: gameType,
            language: 'hausa',
            level: routeLevel,
            ref: ref,
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return routed;
}

String? _routedLevel(Widget widget) {
  if (widget is WordMatchAudioGame) return widget.level;
  if (widget is ListenSketchGame) return widget.level;
  if (widget is GrammarJamGame) return widget.level;
  if (widget is FlashcardSafari) return widget.level;
  fail('Unexpected routed widget ${widget.runtimeType}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'missing route and profile level does not pass A0 into the game',
    (tester) async {
      for (final GameType type in <GameType>[
        GameType.wordMatchAudio,
        GameType.listenAndSketch,
        GameType.grammarJam,
        GameType.flashcardSafari,
      ]) {
        final routed = await _routeGame(tester, gameType: type);
        _expectUnlabeled(_routedLevel(routed));
      }
    },
  );

  testWidgets(
    'blank route and blank profile level stay unlabeled',
    (tester) async {
      final routed = await _routeGame(
        tester,
        gameType: GameType.wordMatchAudio,
        routeLevel: '   ',
        profileLevel: '',
        hasProfile: true,
      );
      _expectUnlabeled(_routedLevel(routed));
    },
  );

  testWidgets('stored profile A1 still reaches the game as A1', (tester) async {
    final routed = await _routeGame(
      tester,
      gameType: GameType.wordMatchAudio,
      profileLevel: 'A1',
      hasProfile: true,
    );
    expect(_routedLevel(routed), 'A1');
  });

  testWidgets('stored profile A0 still reaches the game as A0', (tester) async {
    final routed = await _routeGame(
      tester,
      gameType: GameType.listenAndSketch,
      profileLevel: 'A0',
      hasProfile: true,
    );
    expect(_routedLevel(routed), 'A0');
  });

  testWidgets('passed B1 still reaches the game as B1', (tester) async {
    final routed = await _routeGame(
      tester,
      gameType: GameType.grammarJam,
      routeLevel: 'B1',
      profileLevel: 'A1',
      hasProfile: true,
    );
    expect(_routedLevel(routed), 'B1');
  });

  test('game router and templates no longer invent A0', () {
    final router = File('lib/screens/games/game_router.dart').readAsStringSync();
    final templates =
        File('lib/screens/games/game_templates.dart').readAsStringSync();

    expect(router.contains("?? 'A0'"), isFalse);
    expect(router.contains('?? "A0"'), isFalse);
    expect(templates.contains("widget.level ?? 'A0'"), isFalse);
    expect(templates.contains("?? 'A0'"), isFalse);
  });
}

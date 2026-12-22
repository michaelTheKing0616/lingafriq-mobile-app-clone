import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/screens/games/emoji_translator_screen.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

PhraseCard _fallbackCard() {
  return PhraseCard(
    cardId: 'hausa_card_0',
    language: 'Hausa',
    text: 'Sannu',
    ascii: 'Sannu',
    gloss: 'Hello',
    level: 'A0',
    tags: const ['universal-fallback'],
    audioNativeUrl: 'https://cdn.example/sannu.mp3',
  );
}

PhraseCard _unmappedCard() {
  return PhraseCard(
    cardId: 'hausa_verified_1',
    language: 'Hausa',
    text: 'Ina kwana',
    ascii: 'Ina kwana',
    gloss: 'Good morning',
    level: 'A1',
    tags: const ['greeting'],
  );
}

class _FakeGameProvider extends GameProvider {
  GameSession? _session;

  @override
  List<PhraseCard> get availableCards => const [];

  @override
  Future<GameSession> startGame({
    required String userId,
    required GameType gameType,
    required String language,
    String? level,
    int? cardCount,
  }) async {
    _session = GameSession(
      sessionId: 'sess_emoji_translator_test',
      userId: userId,
      gameType: gameType.name,
      language: language,
      level: level,
      startTime: DateTime.utc(2026, 1, 1),
    );
    return _session!;
  }

  @override
  Future<void> completeTurn({
    required String cardId,
    required GameResult result,
    required int durationMs,
    double? confidence,
    Map<String, dynamic>? feedback,
    String? userAction,
  }) async {}

  @override
  Future<GameSession> endGame() async {
    final current = _session;
    if (current == null) {
      throw StateError('No active session');
    }
    final ended = current.copyWith(endTime: DateTime.utc(2026, 1, 1, 0, 1));
    _session = null;
    return ended;
  }
}

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [
      gameProvider.overrideWith(_FakeGameProvider.new),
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

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectNoFallbackRiddles() {
  expect(find.text('hello'), findsNothing);
  expect(find.text('water'), findsNothing);
  expect(find.text('food'), findsNothing);
  expect(find.text('house'), findsNothing);
  expect(find.text('👋 😊 🌍'), findsNothing);
  expect(find.text('💧 🥤 🫗'), findsNothing);
  expect(find.text('Decode this:'), findsNothing);
}

void _expectNoAccuracyPercent() {
  expect(find.textContaining('%'), findsNothing);
  expect(find.text('Accuracy'), findsNothing);
  expect(find.textContaining('Accuracy'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_emojiTranslator': true,
    });
  });

  test('fallback cards and unmapped cards are not reviewed emoji items', () {
    final selected = selectEmojiTranslatorItems(
      reviewedItems: const [],
      loadedCards: [_fallbackCard(), _unmappedCard()],
    );

    expect(selected, isEmpty);
    expect(emojiTranslatorIsFallbackCard(_fallbackCard()), isTrue);
    expect(emojiTranslatorMappingFromCard(_unmappedCard()), isNull);
    expect(emojiTranslatorReviewedMapping('hello'), isNull);
    expect(emojiTranslatorReviewedMapping('👋 😊 🌍'), '👋 😊 🌍');
  });

  testWidgets('fallback riddles are not shown', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        EmojiTranslatorGame(
          language: 'Hausa',
          reviewedItemsResolver: () => const [],
          loadedCardsResolver: () => [_fallbackCard(), _unmappedCard()],
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(EmojiTranslatorGame.emptyKey));

    _expectNoFallbackRiddles();
    _expectNoAccuracyPercent();
    expect(find.text('Sannu'), findsNothing);
    expect(find.text('Ina kwana'), findsNothing);
    await _unmount(tester);
  });

  testWidgets(
    'missing reviewed content shows empty or unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          EmojiTranslatorGame(
            language: 'Hausa',
            reviewedItemsResolver: () {
              loads += 1;
              return const [];
            },
            loadedCardsResolver: () => [_fallbackCard(), _unmappedCard()],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(EmojiTranslatorGame.emptyKey));

      expect(find.byKey(EmojiTranslatorGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoFallbackRiddles();
      _expectNoAccuracyPercent();

      if (find.byType(AlertDialog).evaluate().isNotEmpty) {
        final dismiss = find.text('Got it');
        if (dismiss.evaluate().isNotEmpty) {
          await tester.tap(dismiss);
        } else {
          await tester.tapAt(const Offset(8, 8));
        }
        await tester.pump();
        tester.takeException();
      }

      expect(find.text('Retry'), findsOneWidget);
      tester
          .widget<LingEmptyState>(find.byKey(EmojiTranslatorGame.emptyKey))
          .onAction();
      await _pumpUntil(tester, find.byKey(EmojiTranslatorGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(EmojiTranslatorGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets('no accuracy percent is shown', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        EmojiTranslatorGame(
          language: 'Hausa',
          reviewedItemsResolver: () => const [],
          loadedCardsResolver: () => const [],
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(EmojiTranslatorGame.emptyKey));

    _expectNoAccuracyPercent();
    expect(find.text('Streak'), findsNothing);
    await _unmount(tester);
  });
}

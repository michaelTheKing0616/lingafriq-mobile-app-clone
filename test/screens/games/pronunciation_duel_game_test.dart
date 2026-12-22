import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/pronunciation_duel_game.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

PhraseCard _fallbackCard({
  List<String> tags = const ['universal-fallback'],
  String text = 'Sannu',
}) {
  return PhraseCard(
    cardId: 'hausa_card_0',
    language: 'Hausa',
    text: text,
    ascii: text,
    gloss: 'Hello',
    level: 'A0',
    tags: tags,
    audioNativeUrl: 'https://cdn.example/sannu.mp3',
  );
}

PhraseCard _verifiedCard({String? audioNativeUrl}) {
  return PhraseCard(
    cardId: 'hausa_verified_1',
    language: 'Hausa',
    text: 'Ina kwana',
    ascii: 'Ina kwana',
    gloss: 'Good morning',
    level: 'A1',
    tags: const ['greeting'],
    audioNativeUrl: audioNativeUrl,
  );
}

class _FakeGameProvider extends GameProvider {
  _FakeGameProvider(this._cards);

  final List<PhraseCard> _cards;
  GameSession? _session;

  @override
  List<PhraseCard> get availableCards => _cards;

  @override
  Future<GameSession> startGame({
    required String userId,
    required GameType gameType,
    required String language,
    String? level,
    int? cardCount,
  }) async {
    _session = GameSession(
      sessionId: 'sess_pronunciation_duel_test',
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

Widget _host(Widget child, List<PhraseCard> cards) {
  return ProviderScope(
    overrides: [
      gameProvider.overrideWith(() => _FakeGameProvider(cards)),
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
  int maxPumps = 80,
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_pronunciationDuel': true,
    });
  });

  test('fallback-tagged cards are excluded from Pronunciation Duel', () {
    final selected = selectPronunciationDuelCards([
      _fallbackCard(),
      _fallbackCard(tags: const ['language-words'], text: 'Gida'),
      _verifiedCard(),
    ]);

    expect(selected, hasLength(1));
    expect(selected.single.text, 'Ina kwana');
    expect(pronunciationDuelIsFallbackCard(_fallbackCard()), isTrue);
    expect(
      pronunciationDuelHasRealRecording(null),
      isFalse,
    );
  });

  testWidgets(
    'opening Pronunciation Duel does not show fallback cards',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          const PronunciationDuelGame(language: 'Hausa'),
          [
            _fallbackCard(),
            _fallbackCard(tags: const ['language-words'], text: 'Gida'),
            _verifiedCard(),
          ],
        ),
      );
      await _pumpUntil(tester, find.text('Ina kwana'));

      expect(find.text('Ina kwana'), findsOneWidget);
      expect(find.text('Sannu'), findsNothing);
      expect(find.text('Gida'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing cards show empty or unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          const PronunciationDuelGame(language: 'Hausa'),
          [
            _fallbackCard(),
            _fallbackCard(tags: const ['language-words'], text: 'Gida'),
          ],
        ),
      );
      await _pumpUntil(tester, find.byKey(PronunciationDuelGame.emptyKey));

      expect(find.byKey(PronunciationDuelGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Sannu'), findsNothing);
      expect(find.text('Gida'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing audio is named without TTS',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          const PronunciationDuelGame(language: 'Hausa'),
          [_verifiedCard()],
        ),
      );
      await _pumpUntil(
        tester,
        find.byKey(PronunciationDuelGame.audioMissingKey),
      );

      expect(find.text('Ina kwana'), findsOneWidget);
      expect(
        find.text('This word has no real recording. Synthetic voice is not used.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.volume_up_outlined), findsNothing);
      expect(find.byIcon(Icons.slow_motion_video_outlined), findsNothing);
      await _unmount(tester);
    },
  );
}

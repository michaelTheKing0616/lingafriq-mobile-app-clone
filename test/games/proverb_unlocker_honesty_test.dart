import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/proverb_unlocker/proverb_unlocker_catalog.dart';
import 'package:lingafriq/games/proverb_unlocker/proverb_unlocker_screen.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _harvestedOriginals = [
  'Agbara eniyan ju ti eranko lo',
  'Haraka haraka haina baraka',
  'Umuntu ngumuntu ngabantu',
  'Onye aghana nwanne ya',
  'Umntu ngumntu ngabantu',
  'Sew besew yinoralal',
];

const _harvestedTranslations = [
  'Human strength surpasses that of animals',
  'Hurry hurry has no blessing',
  'A person is a person through people',
  "Be your brother's keeper",
  'I am because we are',
  'People live through people',
];

const _harvestedMeanings = [
  'Unity and intelligence overcome brute force',
  'Patience leads to better outcomes',
  'Humanity is defined by community',
  'Look after each other always',
  'Individual identity is rooted in collective belonging',
  'Community support sustains life',
];

PhraseCard _fallbackCard() {
  return PhraseCard(
    cardId: 'yoruba_card_0',
    language: 'Yoruba',
    text: 'Ẹ kú àárọ̀',
    ascii: 'E ku aaro',
    gloss: 'Good morning',
    level: 'A0',
    tags: const ['universal-fallback', 'language-words'],
  );
}

class _FakeGameProvider extends GameProvider {
  GameSession? _session;

  @override
  List<PhraseCard> get availableCards => [_fallbackCard()];

  @override
  Future<GameSession> startGame({
    required String userId,
    required GameType gameType,
    required String language,
    String? level,
    int? cardCount,
  }) async {
    _session = GameSession(
      sessionId: 'sess_proverb_unlocker_test',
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
  }) async {
    final current = _session;
    if (current == null) return;
    _session = current.copyWith(
      turns: [
        ...current.turns,
        GameTurn(
          cardId: cardId,
          userAction: userAction,
          result: result,
          durationMs: durationMs,
          confidence: confidence,
          feedback: feedback,
        ),
      ],
    );
  }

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

void _expectNoHarvestedProverbs() {
  for (final original in _harvestedOriginals) {
    expect(find.text(original), findsNothing);
  }
  for (final translation in _harvestedTranslations) {
    expect(find.text(translation), findsNothing);
  }
  for (final meaning in _harvestedMeanings) {
    expect(find.text(meaning), findsNothing);
  }
}

void _expectUnderReviewOrRetry() {
  final underReview = find.text('Content under review');
  final retry = find.text('Retry');
  expect(
    underReview.evaluate().isNotEmpty || retry.evaluate().isNotEmpty,
    isTrue,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_proverbUnlocker': true,
    });
  });

  test(
    'parser skips unreviewed Proverb Unlocker rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "proverb_unlocker",
      "label": "draft",
      "proverb": "Agbara eniyan ju ti eranko lo",
      "translation": "Human strength surpasses that of animals",
      "meaning": "Unity and intelligence overcome brute force",
      "choices": [
        "Unity and intelligence overcome brute force",
        "Patience leads to better outcomes"
      ]
    },
    {
      "id": "yo.unlocker.reviewed",
      "kind": "proverb_unlocker",
      "label": "expert_reviewed",
      "proverb": "Stored proverb",
      "translation": "Stored translation",
      "meaning": "Stored meaning",
      "choices": ["Stored meaning", "Stored distractor"]
    }
  ]
}
''';
      final items = parseProverbUnlockerReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.proverb, 'Stored proverb');
      expect(items.single.translation, 'Stored translation');
      expect(items.single.meaning, 'Stored meaning');
      expect(items.single.choices, ['Stored meaning', 'Stored distractor']);
    },
  );

  test(
    'parser skips reviewed rows that omit stored proverb, translation, meaning, or choices',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.proverb",
      "kind": "proverb_unlocker",
      "label": "expert_reviewed",
      "translation": "Stored translation",
      "meaning": "Stored meaning",
      "choices": ["Stored meaning", "Stored distractor"]
    },
    {
      "id": "missing.translation",
      "kind": "proverb_unlocker",
      "label": "expert_reviewed",
      "proverb": "Stored proverb",
      "meaning": "Stored meaning",
      "choices": ["Stored meaning", "Stored distractor"]
    },
    {
      "id": "missing.meaning",
      "kind": "proverb_unlocker",
      "label": "expert_reviewed",
      "proverb": "Stored proverb",
      "translation": "Stored translation",
      "choices": ["Stored meaning", "Stored distractor"]
    },
    {
      "id": "missing.choices",
      "kind": "proverb_unlocker",
      "label": "expert_reviewed",
      "proverb": "Stored proverb",
      "translation": "Stored translation",
      "meaning": "Stored meaning"
    }
  ]
}
''';
      final items = parseProverbUnlockerReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  test('dealProverbUnlocker still accepts an explicit harvested fixture', () {
    final deal = dealProverbUnlocker(
      seed: 3,
      catalog: kHarvestedProverbUnlockerCatalog,
      language: 'Yoruba',
    );
    expect(deal.proverb.original, 'Agbara eniyan ju ti eranko lo');
  });

  test('dealProverbUnlocker requires an explicit catalog', () {
    final source = File(
      'lib/games/proverb_unlocker/proverb_unlocker_catalog.dart',
    ).readAsStringSync();
    expect(
      source.contains('catalog ?? kHarvestedProverbUnlockerCatalog'),
      isFalse,
    );
    expect(source.contains('required List<HarvestedProverb> catalog'), isTrue);
  });

  test('dealProverbUnlocker empty catalog fails loud', () {
    expect(
      () => dealProverbUnlocker(seed: 3, catalog: const []),
      throwsA(isA<ArgumentError>()),
    );
  });

  testWidgets(
    'live screen does not show harvested proverbs and shows under review or Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const ProverbUnlockerScreen(language: 'Yoruba')),
      );
      await _pumpUntil(tester, find.byKey(ProverbUnlockerScreen.emptyKey));

      expect(find.byKey(ProverbUnlockerScreen.emptyKey), findsOneWidget);
      _expectUnderReviewOrRetry();
      _expectNoHarvestedProverbs();
      expect(find.textContaining('%'), findsNothing);

      tester
          .widget<FilledButton>(find.byKey(ProverbUnlockerScreen.retryKey))
          .onPressed!();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ProverbUnlockerScreen.emptyKey));
      expect(find.byKey(ProverbUnlockerScreen.emptyKey), findsOneWidget);
      _expectUnderReviewOrRetry();
      _expectNoHarvestedProverbs();
      await _unmount(tester);
    },
  );

  testWidgets(
    'empty reviewed resolver shows under review with Retry and no harvested catalog',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          ProverbUnlockerScreen(
            language: 'swahili',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ProverbUnlockerScreen.emptyKey));

      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoHarvestedProverbs();

      tester
          .widget<FilledButton>(find.byKey(ProverbUnlockerScreen.retryKey))
          .onPressed!();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ProverbUnlockerScreen.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.text('Retry'), findsOneWidget);
      _expectNoHarvestedProverbs();
      await _unmount(tester);
    },
  );
}

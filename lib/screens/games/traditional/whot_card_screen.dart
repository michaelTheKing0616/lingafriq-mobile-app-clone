// Whot — Nigerian card game with language-learning gates.
//
// Authentic Whot card play stays on this screen. Live language content
// comes only from expert-reviewed Whot packs already in the repo, each
// with stored word text and a stored gloss or translation. Unreviewed
// bundled game_content.json greetings, market, travel, numbers, or
// vocabulary words, LanguageWords, invented distractors, invented scores,
// and invented accuracy percents are not used.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import 'package:lingafriq/games/traditional/whot_engine.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/base_game_screen.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kWhotReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Whot may play. Other reviewed packs are ignored.
const Set<String> kWhotItemKinds = {
  'whot',
  'whot_card',
  'whot-card',
  'whotcard',
  'whot_card_game',
  'whot-card-game',
  'whotcardgame',
  'whot_item',
  'whot-item',
  'card',
  'circle',
  'cross',
  'square',
  'star',
  'greetings',
  'market',
  'travel',
  'numbers',
};

/// Asset folders that may hold reviewed Whot packs.
const List<String> kWhotReviewedAssetFolders = [
  'assets/data/whot',
  'assets/data/whot_card',
  'assets/data/whot-card',
  'assets/data/whot_card_game',
  'assets/data/whot-card-game',
];

/// One reviewed Whot word. Text and gloss come from stored data.
/// Card-gate options are used only when the pack stored them.
class WhotReviewedItem {
  const WhotReviewedItem({
    required this.id,
    required this.text,
    required this.gloss,
    this.options = const [],
    this.audioPath,
    this.kind = '',
    this.suit = '',
  });

  final String id;
  final String text;
  final String gloss;
  final List<String> options;
  final String? audioPath;
  final String kind;
  final String suit;

  bool get hasStoredCheckOptions =>
      options.length >= 2 && options.contains(gloss);

  bool get hasStoredAudio {
    final path = audioPath?.trim() ?? '';
    return path.isNotEmpty;
  }
}

/// Maps a Play language slug or name to pack file codes.
List<String> whotAssetCodes(String language) {
  final normalized = language.trim().toLowerCase();
  const aliases = <String, List<String>>{
    'yoruba': ['yo', 'yoruba'],
    'yo': ['yo', 'yoruba'],
    'hausa': ['ha', 'hausa'],
    'ha': ['ha', 'hausa'],
    'igbo': ['ig', 'igbo'],
    'ig': ['ig', 'igbo'],
    'swahili': ['sw', 'swahili'],
    'sw': ['sw', 'swahili'],
    'zulu': ['zu', 'zulu', 'isizulu'],
    'isizulu': ['zu', 'zulu', 'isizulu'],
    'zu': ['zu', 'zulu', 'isizulu'],
    'xhosa': ['xh', 'xhosa', 'isixhosa'],
    'isixhosa': ['xh', 'xhosa', 'isixhosa'],
    'xh': ['xh', 'xhosa', 'isixhosa'],
    'pidgin': ['pcm', 'pidgin'],
    'pcm': ['pcm', 'pidgin'],
    'amharic': ['am', 'amharic'],
    'am': ['am', 'amharic'],
    'twi': ['tw', 'twi', 'akan'],
    'akan': ['tw', 'twi', 'akan'],
    'tw': ['tw', 'twi', 'akan'],
    'wolof': ['wo', 'wolof'],
    'wo': ['wo', 'wolof'],
    'afrikaans': ['af', 'afrikaans'],
    'af': ['af', 'afrikaans'],
  };
  return aliases[normalized] ?? [normalized];
}

/// Parses reviewed Whot items. Unreviewed rows are skipped.
///
/// Does not invent words, glosses, distractors, scores, or accuracy percents.
List<WhotReviewedItem> parseWhotReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = whotAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <WhotReviewedItem>[];
  for (final row in _collectRows(decoded)) {
    final item = _itemFromReviewedRow(
      row,
      wanted: wanted,
      codes: codes,
    );
    if (item != null) items.add(item);
  }
  return items;
}

bool _packLanguageMatches(
  Map<String, dynamic> decoded, {
  required String wanted,
  required Set<String> codes,
}) {
  final packLanguage = (decoded['language'] as String?)?.trim().toLowerCase();
  if (packLanguage == null || packLanguage.isEmpty) return true;
  return packLanguage == wanted || codes.contains(packLanguage);
}

List<Map<String, dynamic>> _collectRows(Map<String, dynamic> decoded) {
  final rows = <Map<String, dynamic>>[];
  void collect(Object? value) {
    if (value is List) {
      for (final entry in value) {
        if (entry is Map<String, dynamic>) rows.add(entry);
      }
    }
  }

  collect(decoded['items']);
  collect(decoded['words']);
  collect(decoded['cards']);
  collect(decoded['rounds']);
  collect(decoded['whot']);
  collect(decoded['whotCard']);
  collect(decoded['whot_card']);
  collect(decoded['whotCardGame']);
  collect(decoded['whot_card_game']);
  return rows;
}

WhotReviewedItem? _itemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ??
          row['type'] as String? ??
          row['game'] as String? ??
          '')
      .trim()
      .toLowerCase()
      .replaceAll(' ', '_');
  if (kind == 'vocabulary' || kind == 'vocab') {
    return null;
  }
  if (kind.isNotEmpty && !kWhotItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(
    row,
    fallbackId: '${row['id'] ?? 'whot'}',
    kind: kind,
  );
}

WhotReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
  required String kind,
}) {
  final text = _firstNonEmpty([
    row['word'],
    row['term'],
    row['lemma'],
    row['text'],
    row['original'],
  ]);
  if (text == null) return null;

  final gloss = _firstNonEmpty([
    row['gloss'],
    row['translation'],
    row['english_meaning'],
    row['englishMeaning'],
    row['meaning'],
  ]);
  if (gloss == null) return null;

  final options = _stringList(
    row['gloss_options'] ??
        row['glossOptions'] ??
        row['translation_options'] ??
        row['translationOptions'] ??
        row['options'] ??
        row['choices'],
  );
  if (options.isNotEmpty && !options.contains(gloss)) {
    return null;
  }

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  final suit = _firstNonEmpty([
        row['suit'],
        row['category'],
        row['topic'],
      ]) ??
      kind;

  return WhotReviewedItem(
    id: id,
    text: text,
    gloss: gloss,
    options: List<String>.unmodifiable(options),
    audioPath: _firstNonEmpty([
      row['audio'],
      row['audio_path'],
      row['audioPath'],
      row['audio_url'],
      row['audioUrl'],
      row['recording'],
    ]),
    kind: kind,
    suit: suit.trim().toLowerCase().replaceAll(' ', '_'),
  );
}

bool _hasReviewedMarker(Map<String, dynamic> row) {
  final candidates = [
    row['label'],
    row['review'],
    row['review_status'],
    row['verification_status'],
    row['status'],
  ];
  for (final candidate in candidates) {
    if (candidate is String &&
        kWhotReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kWhotReviewedMarkers.contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  final out = <String>[];
  for (final entry in value) {
    if (entry is String && entry.trim().isNotEmpty) {
      out.add(entry.trim());
    } else if (entry is Map<String, dynamic>) {
      final text = _firstNonEmpty([
        entry['text'],
        entry['label'],
        entry['gloss'],
        entry['translation'],
        entry['option'],
      ]);
      if (text != null) out.add(text);
    }
  }
  return out;
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

WhotSuit? _suitFromStoredLabel(String raw) {
  switch (raw.trim().toLowerCase().replaceAll(' ', '_')) {
    case 'circle':
    case 'greetings':
    case 'greeting':
      return WhotSuit.circle;
    case 'cross':
    case 'market':
      return WhotSuit.cross;
    case 'square':
    case 'travel':
      return WhotSuit.square;
    case 'star':
    case 'numbers':
    case 'number':
      return WhotSuit.star;
    case 'whot':
    case 'wild':
      return WhotSuit.whot;
    default:
      return null;
  }
}

/// Loads reviewed Whot packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json suit
/// words, vocabulary fallbacks, LanguageWords, and invented glosses are not
/// read.
Future<List<WhotReviewedItem>> loadWhotReviewedItems(String language) async {
  final items = <WhotReviewedItem>[];
  final codes = whotAssetCodes(language);
  for (final folder in kWhotReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseWhotReviewedItemsFromJson(
            raw,
            language: language,
          ),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// Whot card game (F-100 / P-170).
///
/// Live play uses expert-reviewed Whot packs only, each with stored word
/// text and a stored gloss or translation. Unreviewed bundled greetings,
/// market, travel, numbers, or vocabulary words, LanguageWords, invented
/// distractors, invented scores, and invented accuracy percents are not
/// shown.
class WhotCardGame extends BaseGameScreen {
  const WhotCardGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<WhotReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('whot-card-empty');
  static const Key unavailableKey = ValueKey<String>('whot-card-unavailable');
  static const Key tableKey = ValueKey<String>('whot-card-table');
  static const Key cardGateKey = ValueKey<String>('whot-card-gate');
  static const Key audioMissingKey = ValueKey<String>('whot-card-audio-missing');
  static const Key marketKey = ValueKey<String>('whot-card-market');

  static Key handCardKey(int index) =>
      ValueKey<String>('whot-card-hand-$index');

  static Key optionKey(String option) =>
      ValueKey<String>('whot-card-option-$option');

  static Key demandSuitKey(WhotSuit suit) =>
      ValueKey<String>('whot-card-demand-${suit.name}');

  @override
  GameType getGameType() => GameType.whotCardGame;

  @override
  ConsumerState<WhotCardGame> createState() => _WhotCardGameState();
}

enum _WhotStatus { loading, empty, unavailable, ready }

class _WhotCardGameState extends BaseGameScreenState<WhotCardGame> {
  static const _humanPlayer = 0;
  static const _numPlayers = 4;

  final WhotEngine _engine = WhotEngine();
  late WhotAi _ai;
  late WhotState _state;
  List<WhotReviewedItem> _items = const [];
  final Map<WhotSuit, List<WhotReviewedItem>> _itemsBySuit = {};
  final Map<WhotSuit, int> _nextIndexBySuit = {};
  bool _busy = false;
  String? _statusMessage;
  int _correctMcq = 0;
  int _missedMcq = 0;
  _WhotStatus _status = _WhotStatus.loading;

  @override
  bool get requiresPhraseCards => false;

  @override
  String? get appBarTitle => l10nOf(context).whot100Title;

  @override
  String? get shellScoreLabel => l10nOf(context).whot100Score(
        _state.hands[_humanPlayer].length,
        _state.deck.length,
      );

  @override
  void initState() {
    super.initState();
    _ai = WhotAi();
    _state = _engine.deal(players: _numPlayers);
  }

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _ai = WhotAi();
    _state = _engine.deal(players: _numPlayers);
    _busy = false;
    _statusMessage = null;
    _correctMcq = 0;
    _missedMcq = 0;
    _status = _WhotStatus.loading;
    _items = const [];
    _itemsBySuit.clear();
    _nextIndexBySuit.clear();

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadWhotReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.text.trim().isNotEmpty && item.gloss.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _WhotStatus.empty;
          _items = const [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _assignItemsToSuits();
        _status = _WhotStatus.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _WhotStatus.unavailable;
        _items = const [];
      });
    }
  }

  /// Places stored reviewed words on suits from stored suit labels, or in
  /// pack order when a suit is not stored. Does not load bundled pools.
  void _assignItemsToSuits() {
    _itemsBySuit.clear();
    _nextIndexBySuit.clear();
    if (_items.isEmpty) return;

    const playSuits = [
      WhotSuit.circle,
      WhotSuit.cross,
      WhotSuit.square,
      WhotSuit.star,
      WhotSuit.whot,
    ];
    for (final suit in playSuits) {
      _itemsBySuit[suit] = <WhotReviewedItem>[];
      _nextIndexBySuit[suit] = 0;
    }

    var assignedAnySuit = false;
    for (final item in _items) {
      final mapped = _suitFromStoredLabel(item.suit);
      if (mapped != null) {
        _itemsBySuit[mapped]!.add(item);
        assignedAnySuit = true;
      }
    }

    for (final suit in playSuits) {
      if (_itemsBySuit[suit]!.isEmpty) {
        _itemsBySuit[suit] = List<WhotReviewedItem>.from(_items);
      }
    }
    if (!assignedAnySuit) {
      for (final suit in playSuits) {
        _itemsBySuit[suit] = List<WhotReviewedItem>.from(_items);
      }
    }
  }

  WhotReviewedItem? _nextItemForSuit(WhotSuit suit) {
    final pool = _itemsBySuit[suit] ?? _items;
    if (pool.isEmpty) return null;
    final index = _nextIndexBySuit[suit] ?? 0;
    final item = pool[index % pool.length];
    _nextIndexBySuit[suit] = index + 1;
    return item;
  }

  WhotReviewedItem? _previewItemForSuit(WhotSuit suit) {
    final pool = _itemsBySuit[suit] ?? _items;
    if (pool.isEmpty) return null;
    final index = _nextIndexBySuit[suit] ?? 0;
    return pool[index % pool.length];
  }

  Future<void> _onCardTap(int cardIndex) async {
    if (_busy) return;
    if (_state.turn != _humanPlayer) return;
    final l10n = l10nOf(context);
    final legal = _engine.legalIndexes(_state, _humanPlayer);
    if (!legal.contains(cardIndex)) {
      _flash(l10n.whot100IllegalCard);
      return;
    }
    final card = _state.hands[_humanPlayer][cardIndex];
    var suitForVocab = card.isWhot ? WhotSuit.circle : card.suit;
    if (card.isWhot) {
      final demand = await _askDemandSuit();
      if (demand == null) return;
      suitForVocab = demand;
    }
    final item = _nextItemForSuit(suitForVocab);
    if (item == null) {
      setState(() => _state = _engine.play(
            _state,
            _humanPlayer,
            cardIndex,
            demandSuit: card.isWhot ? suitForVocab : null,
          ));
      await _afterUserTurn();
      return;
    }
    final check = await _runMcq(item);
    if (!mounted) return;
    final cardId = 'whot_${item.id}_${card.suit.name}_${card.rank}';
    final durationMs = DateTime.now()
        .difference(startTime ?? DateTime.now())
        .inMilliseconds;
    if (check == false) {
      _missedMcq++;
      await completeTurn(
        cardId: cardId,
        result: GameResult.incorrect,
        durationMs: durationMs,
        feedback: turnFeedbackWithWord({'game': 'whot', 'event': 'mcq_failed'}, word: item.text, audioPath: item.audioPath),
      );
      _flash(l10n.whot100WrongGloss);
      setState(() => _state = _engine.marketDraw(_state, _humanPlayer));
      await _afterUserTurn();
      return;
    }
    if (check == true) {
      _correctMcq++;
      await completeTurn(
        cardId: cardId,
        result: GameResult.correct,
        durationMs: durationMs,
        feedback: turnFeedbackWithWord({'game': 'whot', 'event': 'mcq_passed'}, word: item.text, audioPath: item.audioPath),
      );
    }
    // Missing stored options: authentic Whot card play, no language credit.
    setState(() => _state = _engine.play(
          _state,
          _humanPlayer,
          cardIndex,
          demandSuit: card.isWhot ? suitForVocab : null,
        ));
    await _afterUserTurn();
  }

  Future<void> _onMarketTap() async {
    if (_busy) return;
    if (_state.turn != _humanPlayer) return;
    setState(() {
      _state = _engine.resolvePicks(_state, _humanPlayer);
      _state = _engine.marketDraw(_state, _humanPlayer);
    });
    await _afterUserTurn();
  }

  Future<void> _afterUserTurn() async {
    final winner = _engine.checkWinner(_state);
    if (winner != null) {
      await _finish(win: winner == _humanPlayer);
      return;
    }
    await _runBots();
  }

  Future<void> _runBots() async {
    while (mounted && _state.turn != _humanPlayer) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      final l10n = l10nOf(context);
      _state = _engine.resolvePicks(_state, _state.turn);
      final (cardIndex, demanded) = _ai.chooseMove(_engine, _state, _state.turn);
      setState(() {});
      if (cardIndex == -1) {
        _state = _engine.marketDraw(_state, _state.turn);
        setState(
          () => _statusMessage = l10n.whot100PlayerDrew(_state.turn),
        );
      } else {
        _state = _engine.play(
          _state,
          _state.turn,
          cardIndex,
          demandSuit: demanded,
        );
        setState(
          () => _statusMessage = l10n.whot100PlayerPlayed(_state.turn),
        );
      }
      final winner = _engine.checkWinner(_state);
      if (winner != null) {
        await _finish(win: winner == _humanPlayer);
        return;
      }
    }
  }

  String _suitLabel(WhotSuit suit) {
    final l10n = l10nOf(context);
    switch (suit) {
      case WhotSuit.circle:
        return l10n.whot100SuitCircle;
      case WhotSuit.cross:
        return l10n.whot100SuitCross;
      case WhotSuit.square:
        return l10n.whot100SuitSquare;
      case WhotSuit.star:
        return l10n.whot100SuitStar;
      case WhotSuit.whot:
        return l10n.whot100SuitWhot;
    }
  }

  Future<WhotSuit?> _askDemandSuit() async {
    final l10n = l10nOf(context);
    return showModalBottomSheet<WhotSuit>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28).copyWith(
          bottom: 28 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.whot100DemandSuit,
              style: PanAfricanTypography.labelLarge(ctx),
            ),
            const SizedBox(height: 12),
            for (final s in [
              WhotSuit.circle,
              WhotSuit.cross,
              WhotSuit.square,
              WhotSuit.star,
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: OutlinedButton(
                  key: WhotCardGame.demandSuitKey(s),
                  onPressed: () => Navigator.of(ctx).pop(s),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    alignment: Alignment.centerLeft,
                  ),
                  child: Text(_suitLabel(s)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Card-gate MCQ uses stored options only. Missing stored options return
  /// null so authentic Whot card play can proceed without counting as
  /// correct language knowledge. Distractors are never invented. TTS is not
  /// used as a recording.
  Future<bool?> _runMcq(WhotReviewedItem item) async {
    if (!item.hasStoredCheckOptions) return null;
    setState(() => _busy = true);
    final l10n = l10nOf(context);
    final result = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (ctx) => Padding(
        key: WhotCardGame.cardGateKey,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28).copyWith(
          bottom: 28 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.whot100CardGate,
              style: PanAfricanTypography.labelLarge(ctx),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.whot100CardPrompt(item.text),
              style: PanAfricanTypography.bodyMedium(ctx),
            ),
            if (!item.hasStoredAudio) ...[
              const SizedBox(height: 8),
              Text(
                l10n.whot100AudioMissing,
                style: PanAfricanTypography.bodyMedium(ctx),
              ),
            ],
            const SizedBox(height: 14),
            for (final option in item.options)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: OutlinedButton(
                  key: WhotCardGame.optionKey(option),
                  onPressed: () => Navigator.of(ctx).pop(option),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    alignment: Alignment.centerLeft,
                  ),
                  child: Text(option),
                ),
              ),
          ],
        ),
      ),
    );
    if (mounted) setState(() => _busy = false);
    if (result == null) return false;
    return result == item.gloss;
  }

  Future<void> _finish({required bool win}) async {
    await completeTurn(
      cardId: 'whot_match_outcome',
      result: win ? GameResult.correct : GameResult.incorrect,
      durationMs: DateTime.now()
          .difference(startTime ?? DateTime.now())
          .inMilliseconds,
      feedback: {
        'game': 'whot',
        'event': 'match_complete',
        'correct_mcq': _correctMcq,
        'missed_mcq': _missedMcq,
      },
    );
    await finishGame();
  }

  void _flash(String msg) {
    if (!mounted) return;
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      duration: const Duration(milliseconds: 1400),
    ));
  }

  Widget _statusScaffold({required Widget child}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  bool get _packHasStoredAudio => _items.any((item) => item.hasStoredAudio);

  WhotSuit get _previewSuit {
    final demanded = _state.demandedSuit;
    if (demanded != null) return demanded;
    if (_state.topCard.isWhot) return WhotSuit.circle;
    return _state.topCard.suit;
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _WhotStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _WhotStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: WhotCardGame.emptyKey,
            title: l10n.whot100UnderReview,
            whatHappened: l10n.whot100EmptyWhat,
            why: l10n.whot100EmptyWhy,
            whatToDo: l10n.whot100EmptyNext,
            actionLabel: l10n.whot100Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _WhotStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: WhotCardGame.unavailableKey,
            whatHappened: l10n.whot100UnavailableWhat,
            why: l10n.whot100UnavailableWhy,
            whatToDo: l10n.whot100UnavailableNext,
            actionLabel: l10n.whot100Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _WhotStatus.ready:
        break;
    }

    final myHand = _state.hands[_humanPlayer];
    final preview = _previewItemForSuit(_previewSuit);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          key: WhotCardGame.tableKey,
          children: [
            _OpponentsRow(state: _state, humanPlayer: _humanPlayer),
            if (preview != null) ...[
              const SizedBox(height: 8),
              Text(
                preview.text,
                style: PanAfricanTypography.labelMedium(context),
                textAlign: TextAlign.center,
              ),
            ],
            if (!_packHasStoredAudio) ...[
              const SizedBox(height: 8),
              Text(
                l10n.whot100AudioMissing,
                key: WhotCardGame.audioMissingKey,
                style: PanAfricanTypography.bodyMedium(context),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: _TableArea(
                state: _state,
                onMarketTap: _onMarketTap,
                suitLabel: _suitLabel,
              ),
            ),
            if (_statusMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  _statusMessage!,
                  style: PanAfricanTypography.labelMedium(context),
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: myHand.length,
                itemBuilder: (ctx, i) {
                  final legal = _state.turn == _humanPlayer &&
                      _engine.legalIndexes(_state, _humanPlayer).contains(i);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _CardWidget(
                      key: WhotCardGame.handCardKey(i),
                      card: myHand[i],
                      legal: legal,
                      onTap: () => _onCardTap(i),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpponentsRow extends StatelessWidget {
  final WhotState state;
  final int humanPlayer;
  const _OpponentsRow({required this.state, required this.humanPlayer});
  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (var p = 0; p < state.numPlayers; p++)
          if (p != humanPlayer)
            Column(
              children: [
                Icon(
                  state.turn == p ? Icons.person_search : Icons.person_outline,
                  color: state.turn == p ? PanAfricanColors.kenteRed : null,
                ),
                Text(
                  l10n.whot100Player(p),
                  style: PanAfricanTypography.labelSmall(context),
                ),
                Text(
                  '${state.hands[p].length}',
                  style: PanAfricanTypography.titleSmall(context),
                ),
              ],
            ),
      ],
    );
  }
}

class _TableArea extends StatelessWidget {
  final WhotState state;
  final VoidCallback onMarketTap;
  final String Function(WhotSuit suit) suitLabel;
  const _TableArea({
    required this.state,
    required this.onMarketTap,
    required this.suitLabel,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.whot100Pile, style: PanAfricanTypography.labelMedium(context)),
            const SizedBox(height: 6),
            _CardWidget(card: state.topCard, legal: false),
            if (state.demandedSuit != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.whot100DemandLabel(suitLabel(state.demandedSuit!)),
                  style: PanAfricanTypography.labelSmall(context),
                ),
              ),
            if (state.pickStack > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.whot100PickStack(state.pickStack),
                  style: PanAfricanTypography.labelSmall(
                    context,
                    color: PanAfricanColors.kenteRed,
                  ),
                ),
              ),
          ],
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.whot100Market,
              style: PanAfricanTypography.labelMedium(context),
            ),
            const SizedBox(height: 6),
            GestureDetector(
              key: WhotCardGame.marketKey,
              onTap: onMarketTap,
              child: Container(
                width: 76,
                height: 110,
                decoration: BoxDecoration(
                  color: ModernGriotColors.primary.withValues(alpha: 0.18),
                  border: Border.all(
                    color: ModernGriotColors.primary,
                    width: 1.4,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${state.deck.length}',
                  style: PanAfricanTypography.titleLarge(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CardWidget extends StatelessWidget {
  final WhotCard card;
  final bool legal;
  final VoidCallback? onTap;
  const _CardWidget({
    super.key,
    required this.card,
    required this.legal,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final color = _suitColor(card.suit);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 76,
        height: 110,
        decoration: BoxDecoration(
          color: legal
              ? color.withValues(alpha: 0.30)
              : color.withValues(alpha: 0.12),
          border: Border.all(
            color: legal ? PanAfricanColors.kenteRed : color,
            width: legal ? 2.0 : 1.0,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_suitIcon(card.suit), color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              card.isWhot ? l10n.whot100Wild : '${card.rank}',
              style: PanAfricanTypography.titleMedium(context),
            ),
          ],
        ),
      ),
    );
  }

  IconData _suitIcon(WhotSuit suit) {
    switch (suit) {
      case WhotSuit.circle:
        return Icons.circle_outlined;
      case WhotSuit.cross:
        return Icons.add;
      case WhotSuit.square:
        return Icons.square_outlined;
      case WhotSuit.star:
        return Icons.star_outline;
      case WhotSuit.whot:
        return Icons.style;
    }
  }

  Color _suitColor(WhotSuit suit) {
    switch (suit) {
      case WhotSuit.circle:
        return const Color(0xFF5A2418);
      case WhotSuit.cross:
        return PanAfricanColors.kenteRed;
      case WhotSuit.square:
        return const Color(0xFF8A4B2A);
      case WhotSuit.star:
        return PanAfricanColors.kenteGold;
      case WhotSuit.whot:
        return PanAfricanColors.accent;
    }
  }
}

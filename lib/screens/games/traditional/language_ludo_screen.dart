// Language Ludo: 4-player Ludo (you + 3 AI opponents) with an optional MCQ
// gate before a track move.
//
// Authentic Ludo movement and dice stay on this screen. Live language
// content comes only from expert-reviewed Language Ludo packs already in
// the repo, each with stored word text and a stored gloss or translation.
// Unreviewed bundled game_content.json ludo words, vocabulary fallbacks,
// LanguageWords, invented distractors, invented scores, and invented
// accuracy percents are not used.

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import 'package:lingafriq/games/traditional/ludo_engine.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/base_game_screen.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kLanguageLudoReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Language Ludo may play. Other reviewed packs are ignored.
const Set<String> kLanguageLudoItemKinds = {
  'ludo',
  'language_ludo',
  'language-ludo',
  'languageludo',
  'ludo_language',
  'ludo-language',
  'ludolanguage',
  'ludo_item',
  'ludo-item',
  'language_ludo_item',
  'language-ludo-item',
};

/// Asset folders that may hold reviewed Language Ludo packs.
const List<String> kLanguageLudoReviewedAssetFolders = [
  'assets/data/ludo',
  'assets/data/language_ludo',
  'assets/data/language-ludo',
  'assets/data/ludo_language',
  'assets/data/ludo-language',
];

/// One reviewed Language Ludo word. Text and gloss come from stored data.
/// Move-gate options are used only when the pack stored them.
class LanguageLudoReviewedItem {
  const LanguageLudoReviewedItem({
    required this.id,
    required this.text,
    required this.gloss,
    this.options = const [],
    this.audioPath,
    this.kind = '',
  });

  final String id;
  final String text;
  final String gloss;
  final List<String> options;
  final String? audioPath;
  final String kind;

  bool get hasStoredCheckOptions =>
      options.length >= 2 && options.contains(gloss);

  bool get hasStoredAudio {
    final path = audioPath?.trim() ?? '';
    return path.isNotEmpty;
  }
}

/// Maps a Play language slug or name to pack file codes.
List<String> languageLudoAssetCodes(String language) {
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

/// Parses reviewed Language Ludo items. Unreviewed rows are skipped.
///
/// Does not invent words, glosses, distractors, scores, or accuracy percents.
List<LanguageLudoReviewedItem> parseLanguageLudoReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = languageLudoAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <LanguageLudoReviewedItem>[];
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
  collect(decoded['squares']);
  collect(decoded['rounds']);
  collect(decoded['ludo']);
  collect(decoded['languageLudo']);
  collect(decoded['language_ludo']);
  return rows;
}

LanguageLudoReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kLanguageLudoItemKinds.contains(kind)) {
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
    fallbackId: '${row['id'] ?? 'language_ludo'}',
    kind: kind,
  );
}

LanguageLudoReviewedItem? _itemFromFields(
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

  return LanguageLudoReviewedItem(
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
        kLanguageLudoReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kLanguageLudoReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed Language Ludo packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json ludo
/// words, vocabulary fallbacks, LanguageWords, and invented glosses are not
/// read.
Future<List<LanguageLudoReviewedItem>> loadLanguageLudoReviewedItems(
  String language,
) async {
  final items = <LanguageLudoReviewedItem>[];
  final codes = languageLudoAssetCodes(language);
  for (final folder in kLanguageLudoReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseLanguageLudoReviewedItemsFromJson(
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

/// Language Ludo (F-098 / P-168).
///
/// Live play uses expert-reviewed Language Ludo packs only, each with stored
/// word text and a stored gloss or translation. Unreviewed bundled ludo or
/// vocabulary words, LanguageWords, invented distractors, invented scores,
/// and invented accuracy percents are not shown.
class LanguageLudoGame extends BaseGameScreen {
  const LanguageLudoGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<LanguageLudoReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('language-ludo-empty');
  static const Key unavailableKey =
      ValueKey<String>('language-ludo-unavailable');
  static const Key boardKey = ValueKey<String>('language-ludo-board');
  static const Key rollKey = ValueKey<String>('language-ludo-roll');
  static const Key moveGateKey = ValueKey<String>('language-ludo-move-gate');
  static const Key audioMissingKey =
      ValueKey<String>('language-ludo-audio-missing');

  static Key optionKey(String option) =>
      ValueKey<String>('language-ludo-option-$option');

  static Key tokenKey(int index) =>
      ValueKey<String>('language-ludo-token-$index');

  @override
  GameType getGameType() => GameType.ludoLanguage;

  @override
  ConsumerState<LanguageLudoGame> createState() => _LanguageLudoGameState();
}

enum _LanguageLudoStatus { loading, empty, unavailable, ready }

class _LanguageLudoGameState extends BaseGameScreenState<LanguageLudoGame> {
  static const LudoColor _player = LudoColor.red;

  LudoBoard _board = LudoBoard.initial();
  late Map<LudoColor, LudoAi> _bots;
  List<LanguageLudoReviewedItem> _items = const [];
  final Map<int, LanguageLudoReviewedItem> _wordPerSquare = {};
  int? _pendingRoll;
  bool _busy = false;
  String? _statusMessage;
  int _correctMcq = 0;
  int _missedMcq = 0;
  _LanguageLudoStatus _status = _LanguageLudoStatus.loading;
  final Random _rng = Random();

  @override
  bool get requiresPhraseCards => false;

  @override
  String? get appBarTitle => l10nOf(context).languageLudo098Title;

  @override
  String? get shellScoreLabel {
    final finished = _board.tokens[_player]!.where((t) => t.finished).length;
    return l10nOf(context).languageLudo098Score(finished);
  }

  @override
  void initState() {
    super.initState();
    _bots = {
      for (final c in LudoColor.values)
        if (c != _player) c: LudoAi(color: c, seed: c.index),
    };
  }

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _board = LudoBoard.initial();
    _pendingRoll = null;
    _busy = false;
    _statusMessage = null;
    _correctMcq = 0;
    _missedMcq = 0;
    _status = _LanguageLudoStatus.loading;
    _items = const [];
    _wordPerSquare.clear();

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadLanguageLudoReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.text.trim().isNotEmpty && item.gloss.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _LanguageLudoStatus.empty;
          _items = const [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _assignTrack();
        _status = _LanguageLudoStatus.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _LanguageLudoStatus.unavailable;
        _items = const [];
      });
    }
  }

  /// Places stored reviewed words on the 52-square track in pack order.
  /// Does not shuffle a bundled pool or invent words.
  void _assignTrack() {
    _wordPerSquare.clear();
    if (_items.isEmpty) return;
    for (var i = 0; i < 52; i++) {
      _wordPerSquare[i] = _items[i % _items.length];
    }
  }

  int _rollDie() => _rng.nextInt(6) + 1;

  String _colorLabel(LudoColor color) {
    final l10n = l10nOf(context);
    switch (color) {
      case LudoColor.red:
        return l10n.languageLudo098ColorRed;
      case LudoColor.green:
        return l10n.languageLudo098ColorGreen;
      case LudoColor.yellow:
        return l10n.languageLudo098ColorYellow;
      case LudoColor.blue:
        return l10n.languageLudo098ColorBlue;
    }
  }

  Future<void> _userRoll() async {
    if (_busy) return;
    if (_board.turn != _player) return;
    final l10n = l10nOf(context);
    final roll = _rollDie();
    setState(() {
      _pendingRoll = roll;
      _statusMessage = l10n.languageLudo098YouRolled(roll);
    });
    HapticFeedback.lightImpact();
    final legal = _board.legalMoves(_player, roll);
    if (legal.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() {
        _statusMessage = l10n.languageLudo098NoLegalMoves;
        _pendingRoll = null;
        _board.turn = _board.nextTurn;
        _board.consecutiveSixes = 0;
      });
      await _runBotsIfNeeded();
    }
  }

  Future<void> _userPickToken(int tokenIndex) async {
    if (_busy) return;
    if (_pendingRoll == null) return;
    if (_board.turn != _player) return;
    final l10n = l10nOf(context);
    final roll = _pendingRoll!;
    final legal = _board.legalMoves(_player, roll);
    if (!legal.contains(tokenIndex)) {
      _flash(l10n.languageLudo098IllegalToken);
      return;
    }
    final token = _board.tokens[_player]![tokenIndex];
    int? destinationSquare;
    if (token.inBase && roll == 6) {
      destinationSquare = ludoStartSquare[_player]!;
    } else if (token.onTrack) {
      destinationSquare = (token.position + roll) % 52;
    }
    final item =
        destinationSquare != null ? _wordPerSquare[destinationSquare] : null;
    if (item != null) {
      final check = await _runMcq(item);
      if (!mounted) return;
      if (check == false) {
        _missedMcq++;
        await completeTurn(
          cardId: 'ludo_${item.id}',
          result: GameResult.incorrect,
          durationMs: _elapsed(),
          feedback: turnFeedbackWithWord({'game': 'ludo', 'event': 'mcq_failed'}, word: item.text, audioPath: item.audioPath),
        );
        _flash(l10n.languageLudo098WrongGloss);
        setState(() {
          _pendingRoll = null;
          _board.turn = _board.nextTurn;
          _board.consecutiveSixes = 0;
        });
        await _runBotsIfNeeded();
        return;
      }
      if (check == true) {
        _correctMcq++;
        await completeTurn(
          cardId: 'ludo_${item.id}',
          result: GameResult.correct,
          durationMs: _elapsed(),
          feedback: turnFeedbackWithWord({'game': 'ludo', 'event': 'mcq_passed'}, word: item.text, audioPath: item.audioPath),
        );
      }
      // Missing stored options: authentic Ludo movement, no language credit.
    }
    final outcome = _board.move(tokenIndex, roll);
    setState(() => _pendingRoll = null);
    if (outcome.capturedColor != null) {
      _flash(l10n.languageLudo098Captured(_colorLabel(outcome.capturedColor!)));
    }
    if (_board.winner() == _player) {
      await _finishMatch(win: true);
      return;
    }
    if (!outcome.rollAgain) {
      await _runBotsIfNeeded();
    }
  }

  Future<void> _runBotsIfNeeded() async {
    while (mounted && _board.turn != _player && _board.winner() == null) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      final l10n = l10nOf(context);
      final bot = _bots[_board.turn]!;
      final roll = _rollDie();
      setState(
        () => _statusMessage = l10n.languageLudo098OpponentRolled(
          _colorLabel(_board.turn),
          roll,
        ),
      );
      final legal = _board.legalMoves(_board.turn, roll);
      if (legal.isEmpty) {
        _board.turn = _board.nextTurn;
        _board.consecutiveSixes = 0;
        setState(() {});
        continue;
      }
      final pick = bot.chooseToken(_board, roll);
      final outcome = _board.move(pick, roll);
      setState(() {});
      if (outcome.capturedColor == _player) {
        _flash(l10n.languageLudo098TokenSentHome(_colorLabel(bot.color)));
      }
      if (_board.winner() != null) {
        await _finishMatch(win: false);
        return;
      }
    }
  }

  /// Move-gate MCQ uses stored options only. Missing stored options return
  /// null so the authentic board move can proceed without counting as correct
  /// language knowledge. Distractors are never invented. TTS is not used as a
  /// recording.
  Future<bool?> _runMcq(LanguageLudoReviewedItem item) async {
    if (!item.hasStoredCheckOptions) return null;
    setState(() => _busy = true);
    final l10n = l10nOf(context);
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isDismissible: false,
      enableDrag: false,
      builder: (ctx) => Padding(
        key: LanguageLudoGame.moveGateKey,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28).copyWith(
          bottom: 28 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.languageLudo098MoveGate,
              style: PanAfricanTypography.labelLarge(ctx),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.languageLudo098MovePrompt(item.text),
              style: PanAfricanTypography.bodyMedium(ctx),
            ),
            if (!item.hasStoredAudio) ...[
              const SizedBox(height: 8),
              Text(
                l10n.languageLudo098AudioMissing,
                style: PanAfricanTypography.bodyMedium(ctx),
              ),
            ],
            const SizedBox(height: 14),
            for (final option in item.options)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: OutlinedButton(
                  key: LanguageLudoGame.optionKey(option),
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

  int _elapsed() =>
      DateTime.now().difference(startTime ?? DateTime.now()).inMilliseconds;

  Future<void> _finishMatch({required bool win}) async {
    await completeTurn(
      cardId: 'ludo_match_outcome',
      result: win ? GameResult.correct : GameResult.incorrect,
      durationMs: _elapsed(),
      feedback: {
        'game': 'ludo',
        'event': 'match_complete',
        'correct_mcq': _correctMcq,
        'missed_mcq': _missedMcq,
      },
    );
    await finishGame();
  }

  void _flash(String msg) {
    if (!mounted) return;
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

  bool get _packHasStoredAudio =>
      _items.any((item) => item.hasStoredAudio);

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _LanguageLudoStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _LanguageLudoStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: LanguageLudoGame.emptyKey,
            title: l10n.languageLudo098UnderReview,
            whatHappened: l10n.languageLudo098EmptyWhat,
            why: l10n.languageLudo098EmptyWhy,
            whatToDo: l10n.languageLudo098EmptyNext,
            actionLabel: l10n.languageLudo098Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _LanguageLudoStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: LanguageLudoGame.unavailableKey,
            whatHappened: l10n.languageLudo098UnavailableWhat,
            why: l10n.languageLudo098UnavailableWhy,
            whatToDo: l10n.languageLudo098UnavailableNext,
            actionLabel: l10n.languageLudo098Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _LanguageLudoStatus.ready:
        break;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _DiceBar(
              roll: _pendingRoll,
              myTurn: _board.turn == _player,
              busy: _busy,
              turnLabel: _colorLabel(_board.turn),
              onRoll: _userRoll,
            ),
            const SizedBox(height: 10),
            if (!_packHasStoredAudio)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.languageLudo098AudioMissing,
                  key: LanguageLudoGame.audioMissingKey,
                  style: PanAfricanTypography.bodyMedium(context),
                  textAlign: TextAlign.center,
                ),
              ),
            if (_statusMessage != null)
              Text(
                _statusMessage!,
                style: PanAfricanTypography.bodyMedium(context),
              ),
            const SizedBox(height: 10),
            Expanded(child: _buildBoardView(context)),
            const SizedBox(height: 10),
            _MyTokensRow(
              tokens: _board.tokens[_player]!,
              activeRoll: _pendingRoll,
              legalIndexes: _pendingRoll == null
                  ? const []
                  : _board.legalMoves(_player, _pendingRoll!),
              onPick: _userPickToken,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoardView(BuildContext context) {
    // Compact ring view: render 52 cells as a horizontally scrollable strip.
    // Tokens are dotted in their current cell. This is the production view we
    // ship. A full cross-shaped Ludo board is rendered in the future
    // [LudoBoardSurface] widget when tablet form factors land.
    return Container(
      key: LanguageLudoGame.boardKey,
      decoration: BoxDecoration(
        color: PanAfricanColors.kenteGold.withValues(alpha: 0.10),
        border: Border.all(color: PanAfricanColors.kenteGold, width: 1.0),
        borderRadius: BorderRadius.circular(18),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            for (var i = 0; i < 52; i++) _trackCell(i),
          ],
        ),
      ),
    );
  }

  Widget _trackCell(int idx) {
    final item = _wordPerSquare[idx];
    final occupants = <LudoColor>[];
    for (final c in LudoColor.values) {
      for (final t in _board.tokens[c]!) {
        if (t.onTrack && t.position == idx) occupants.add(c);
      }
    }
    final isSafe = ludoSafeSquares.contains(idx);
    return Container(
      width: 64,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: isSafe
            ? ModernGriotColors.primary.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSafe ? ModernGriotColors.primary : PanAfricanColors.kenteGold,
          width: isSafe ? 1.4 : 0.8,
        ),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$idx', style: PanAfricanTypography.labelSmall(context)),
          const SizedBox(height: 2),
          if (item != null)
            SizedBox(
              height: 30,
              child: Center(
                child: Text(
                  item.text,
                  style: PanAfricanTypography.labelSmall(context),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in occupants)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _colorOf(c),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _colorOf(LudoColor c) {
    switch (c) {
      case LudoColor.red:
        return PanAfricanColors.kenteRed;
      case LudoColor.green:
        return const Color(0xFF8A4B2A);
      case LudoColor.yellow:
        return PanAfricanColors.kenteGold;
      case LudoColor.blue:
        return const Color(0xFF5A2418);
    }
  }
}

class _DiceBar extends StatelessWidget {
  final int? roll;
  final bool myTurn;
  final bool busy;
  final String turnLabel;
  final VoidCallback onRoll;
  const _DiceBar({
    required this.roll,
    required this.myTurn,
    required this.busy,
    required this.turnLabel,
    required this.onRoll,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            myTurn
                ? l10n.languageLudo098YourTurn
                : l10n.languageLudo098WaitingOn(turnLabel),
            style: PanAfricanTypography.bodyMedium(context),
          ),
        ),
        FilledButton.icon(
          key: LanguageLudoGame.rollKey,
          onPressed: myTurn && roll == null && !busy ? onRoll : null,
          icon: const Icon(Icons.casino_outlined),
          label: Text(
            roll == null
                ? l10n.languageLudo098Roll
                : l10n.languageLudo098Rolled(roll!),
          ),
        ),
      ],
    );
  }
}

class _MyTokensRow extends StatelessWidget {
  final List<LudoToken> tokens;
  final int? activeRoll;
  final List<int> legalIndexes;
  final ValueChanged<int> onPick;
  const _MyTokensRow({
    required this.tokens,
    required this.activeRoll,
    required this.legalIndexes,
    required this.onPick,
  });
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Row(
        children: [
          for (var i = 0; i < tokens.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _TokenChip(
                  index: i,
                  token: tokens[i],
                  legal: legalIndexes.contains(i),
                  onTap: () => onPick(i),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TokenChip extends StatelessWidget {
  final int index;
  final LudoToken token;
  final bool legal;
  final VoidCallback onTap;
  const _TokenChip({
    required this.index,
    required this.token,
    required this.legal,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    String label;
    if (token.finished) {
      label = l10n.languageLudo098Home;
    } else if (token.inBase) {
      label = l10n.languageLudo098Base;
    } else if (token.inHomeColumn) {
      label = l10n.languageLudo098HomeColumn(token.position - 100 + 1);
    } else {
      label = l10n.languageLudo098TrackPosition(token.position);
    }
    return GestureDetector(
      key: LanguageLudoGame.tokenKey(index),
      onTap: legal ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: legal
              ? PanAfricanColors.kenteRed.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.8),
          border: Border.all(
            color: legal ? PanAfricanColors.kenteRed : PanAfricanColors.kenteGold,
            width: legal ? 1.6 : 1.0,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.languageLudo098TokenLabel(index + 1),
                style: PanAfricanTypography.labelMedium(context),
              ),
              const SizedBox(height: 2),
              Text(label, style: PanAfricanTypography.labelSmall(context)),
            ],
          ),
        ),
      ),
    );
  }
}

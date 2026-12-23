// Ayo Mancala — language-learning variant.
//
// Authentic Ayo seed rules stay on [AyoBoard]. Live language content comes
// only from expert-reviewed Ayo packs already in the repo, each with a stored
// word and stored gloss. Unreviewed bundled game_content.json words,
// LanguageWords, vocabulary fallbacks, invented glosses, invented
// distractors, and invented accuracy percents are not used.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import 'package:lingafriq/games/traditional/ayo_engine.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/base_game_screen.dart';
import 'package:lingafriq/services/audio/african_tts_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kAyoMancalaReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Ayo may play. Other reviewed packs are ignored.
const Set<String> kAyoMancalaItemKinds = {
  'ayo',
  'ayo_mancala',
  'ayo-mancala',
  'ayomancala',
  'mancala',
  'ayoayo',
  'ayo_item',
  'ayo-item',
  'mancala_item',
  'mancala-item',
};

/// Asset folders that may hold reviewed Ayo packs.
const List<String> kAyoMancalaReviewedAssetFolders = [
  'assets/data/ayo',
  'assets/data/ayo_mancala',
  'assets/data/ayo-mancala',
  'assets/data/mancala',
];

/// One reviewed Ayo pit word. Word and gloss come from stored data.
/// Capture options are used only when the pack stored them.
class AyoMancalaReviewedItem {
  const AyoMancalaReviewedItem({
    required this.id,
    required this.word,
    required this.gloss,
    this.glossOptions = const [],
  });

  final String id;
  final String word;
  final String gloss;
  final List<String> glossOptions;

  bool get hasStoredCaptureOptions =>
      glossOptions.length >= 2 && glossOptions.contains(gloss);
}

/// Maps a Play language slug or name to pack file codes.
List<String> ayoMancalaAssetCodes(String language) {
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

/// Parses reviewed Ayo items. Unreviewed rows are skipped.
///
/// Does not invent words, glosses, distractors, scores, or accuracy percents.
List<AyoMancalaReviewedItem> parseAyoMancalaReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = ayoMancalaAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <AyoMancalaReviewedItem>[];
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
  collect(decoded['pits']);
  collect(decoded['rounds']);
  collect(decoded['ayo']);
  collect(decoded['mancala']);
  return rows;
}

AyoMancalaReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kAyoMancalaItemKinds.contains(kind)) {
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
    fallbackId: '${row['id'] ?? 'ayo_mancala'}',
  );
}

AyoMancalaReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final word = _firstNonEmpty([
    row['word'],
    row['term'],
    row['lemma'],
    row['text'],
  ]);
  if (word == null) return null;

  final gloss = _firstNonEmpty([
    row['gloss'],
    row['english_meaning'],
    row['englishMeaning'],
    row['translation'],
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

  return AyoMancalaReviewedItem(
    id: id,
    word: word,
    gloss: gloss,
    glossOptions: List<String>.unmodifiable(options),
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
        kAyoMancalaReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kAyoMancalaReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed Ayo packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json mancala
/// or vocabulary rows, LanguageWords, and fallback glosses are not read.
Future<List<AyoMancalaReviewedItem>> loadAyoMancalaReviewedItems(
  String language,
) async {
  final items = <AyoMancalaReviewedItem>[];
  final codes = ayoMancalaAssetCodes(language);
  for (final folder in kAyoMancalaReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseAyoMancalaReviewedItemsFromJson(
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

/// Maps a stored CEFR level to Ayo AI difficulty.
///
/// Missing, null, or blank levels are not treated as A1. Ayo still needs an
/// AI difficulty when the level is missing, so those cases use medium without
/// labeling the missing level as A1. Stored A1 and A2 stay easy; stored B1
/// stays medium.
AyoAiDifficulty ayoAiDifficultyFromLevel(String? level) {
  final normalized = level?.trim().toUpperCase();
  if (normalized == null || normalized.isEmpty) {
    return AyoAiDifficulty.medium;
  }
  switch (normalized) {
    case 'A1':
    case 'A2':
      return AyoAiDifficulty.easy;
    case 'B1':
      return AyoAiDifficulty.medium;
    case 'B2':
      return AyoAiDifficulty.hard;
    case 'C1':
    case 'C2':
      return AyoAiDifficulty.expert;
    default:
      return AyoAiDifficulty.medium;
  }
}

/// Ayo Mancala (F-096 / P-166).
///
/// Live play uses expert-reviewed Ayo packs only, each with a stored word
/// and stored gloss. Unreviewed bundled mancala or vocabulary words,
/// LanguageWords, invented capture glosses, invented distractors, invented
/// scores, and invented accuracy percents are not shown.
class AyoMancalaGame extends BaseGameScreen {
  const AyoMancalaGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<AyoMancalaReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('ayo-mancala-empty');
  static const Key unavailableKey =
      ValueKey<String>('ayo-mancala-unavailable');
  static const Key captureChallengeKey =
      ValueKey<String>('ayo-mancala-capture-challenge');

  static Key pitKey(int pit) => ValueKey<String>('ayo-mancala-pit-$pit');

  static Key glossOptionKey(String gloss) =>
      ValueKey<String>('ayo-mancala-gloss-$gloss');

  @override
  GameType getGameType() => GameType.ayoMancala;

  @override
  ConsumerState<AyoMancalaGame> createState() => _AyoMancalaGameState();
}

enum _AyoMancalaStatus { loading, empty, unavailable, ready }

class _AyoMancalaGameState extends BaseGameScreenState<AyoMancalaGame> {
  AyoBoard _board = AyoBoard.initial();
  late AyoAi _ai;
  bool _animating = false;
  String? _statusMessage;
  List<AyoMancalaReviewedItem> _items = const [];
  final List<AyoMancalaReviewedItem?> _pitItems =
      List<AyoMancalaReviewedItem?>.filled(14, null);
  int _userCaptures = 0;
  int _aiCaptures = 0;
  int _correctCaptureConfirmations = 0;
  int _missedCaptureConfirmations = 0;
  _AyoMancalaStatus _status = _AyoMancalaStatus.loading;

  @override
  bool get requiresPhraseCards => false;

  @override
  String? get appBarTitle => l10nOf(context).ayoMancala096Title;

  @override
  String? get shellScoreLabel => '${_board.storeFor(AyoPlayer.south)}-'
      '${_board.storeFor(AyoPlayer.north)}';

  @override
  void initState() {
    super.initState();
    _ai = AyoAi(difficulty: ayoAiDifficultyFromLevel(widget.level));
  }

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _board = AyoBoard.initial();
    _animating = false;
    _statusMessage = null;
    _userCaptures = 0;
    _aiCaptures = 0;
    _correctCaptureConfirmations = 0;
    _missedCaptureConfirmations = 0;
    _lastCaptureSize = 0;
    _status = _AyoMancalaStatus.loading;
    _items = const [];
    for (var i = 0; i < _pitItems.length; i++) {
      _pitItems[i] = null;
    }

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadAyoMancalaReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.word.trim().isNotEmpty && item.gloss.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _AyoMancalaStatus.empty;
          _items = const [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _assignReviewedItemsToPits();
        _status = _AyoMancalaStatus.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _AyoMancalaStatus.unavailable;
        _items = const [];
      });
    }
  }

  void _assignReviewedItemsToPits() {
    if (_items.isEmpty) return;
    var k = 0;
    for (var pit = 0; pit < 14; pit++) {
      if (pit == 6 || pit == 13) continue;
      _pitItems[pit] = _items[k % _items.length];
      k++;
    }
  }

  Future<void> _handleUserTap(int pit) async {
    if (_animating) return;
    if (_board.turn != AyoPlayer.south) return;
    if (!_board.legalMoves().contains(pit)) {
      HapticFeedback.lightImpact();
      setState(
        () => _statusMessage = l10nOf(context).ayoMancala096EmptyPit,
      );
      return;
    }
    setState(() {
      _animating = true;
      _statusMessage = null;
    });
    await _applyMove(pit, isUser: true);
    if (mounted && !_board.isGameOver() && _board.turn == AyoPlayer.north) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      while (mounted && !_board.isGameOver() && _board.turn == AyoPlayer.north) {
        final aiMove = _ai.chooseMove(_board);
        if (aiMove < 0) break;
        await _applyMove(aiMove, isUser: false);
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    }
    if (mounted) {
      setState(() => _animating = false);
      if (_board.isGameOver()) {
        await _finishMatch();
      }
    }
  }

  Future<void> _applyMove(int pit, {required bool isUser}) async {
    final (next, move) = _board.play(pit);

    final workingPits = List<int>.from(_board.pits);
    workingPits[pit] = 0;
    setState(
      () => _board = AyoBoard.fromState(pits: workingPits, turn: _board.turn),
    );
    for (final landed in move.sowingPath) {
      workingPits[landed] += 1;
      if (isUser) {
        final item = _pitItems[landed];
        if (item != null) {
          unawaited(
            AfricanTtsService().speak(
              language: widget.language,
              text: item.word,
              speed: 1.0,
            ),
          );
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 110));
      if (!mounted) return;
      setState(
        () => _board = AyoBoard.fromState(
          pits: List<int>.from(workingPits),
          turn: _board.turn,
        ),
      );
    }

    _board = next;
    if (move.capturedSeeds > 0) {
      _lastCaptureSize = move.capturedSeeds;
      if (isUser) {
        _userCaptures += move.capturedSeeds;
      } else {
        _aiCaptures += move.capturedSeeds;
      }
      if (isUser && move.capturedFromPit != null) {
        final captured = _pitItems[move.capturedFromPit!];
        if (captured != null && captured.hasStoredCaptureOptions) {
          await _runCaptureChallenge(captured);
        }
      }
    }
    setState(() {});
  }

  /// Capture MCQ uses only stored gloss options from the reviewed item.
  /// Missing stored options skip the language check. Distractors are never
  /// invented, and a short pool is never auto-counted correct.
  Future<void> _runCaptureChallenge(AyoMancalaReviewedItem captured) async {
    if (!captured.hasStoredCaptureOptions) return;
    final options = List<String>.from(captured.glossOptions);
    final l10n = l10nOf(context);
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isDismissible: false,
      enableDrag: false,
      builder: (ctx) => Padding(
        key: AyoMancalaGame.captureChallengeKey,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28).copyWith(
          bottom: 28 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.ayoMancala096CaptureChallenge,
              style: PanAfricanTypography.labelLarge(ctx),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.ayoMancala096CapturePrompt(captured.word),
              style: PanAfricanTypography.bodyMedium(ctx),
            ),
            const SizedBox(height: 14),
            ...options.map(
              (opt) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: OutlinedButton(
                  key: AyoMancalaGame.glossOptionKey(opt),
                  onPressed: () =>
                      Navigator.of(ctx).pop(opt == captured.gloss),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    alignment: Alignment.centerLeft,
                  ),
                  child: Text(opt),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final cardId = 'ayo_capture_${captured.id}';
    final durationMs =
        DateTime.now().difference(startTime ?? DateTime.now()).inMilliseconds;
    if (result == true) {
      _correctCaptureConfirmations++;
      await completeTurn(
        cardId: cardId,
        result: GameResult.correct,
        durationMs: durationMs,
        feedback: turnFeedbackWithWord({'game': 'ayo', 'event': 'capture_confirmed'}, word: captured.word),
      );
    } else {
      _missedCaptureConfirmations++;
      _forfeitLastCaptureToOpponent();
      setState(() => _statusMessage = l10n.ayoMancala096MissedGloss);
      await completeTurn(
        cardId: cardId,
        result: GameResult.incorrect,
        durationMs: durationMs,
        feedback: turnFeedbackWithWord({'game': 'ayo', 'event': 'capture_forfeited'}, word: captured.word),
      );
    }
  }

  /// We track the size of the most recent capture in [_lastCaptureSize] so
  /// the forfeit math stays exact (rather than guessing from totals).
  int _lastCaptureSize = 0;
  void _forfeitLastCaptureToOpponent() {
    if (_lastCaptureSize <= 0) return;
    final pits = List<int>.from(_board.pits);
    final amount = _lastCaptureSize.clamp(0, pits[6]);
    pits[6] -= amount;
    pits[13] += amount;
    _board = AyoBoard.fromState(pits: pits, turn: _board.turn);
    _userCaptures = (_userCaptures - amount).clamp(0, 48);
    _aiCaptures += amount;
    _lastCaptureSize = 0;
  }

  Future<void> _finishMatch() async {
    final winner = _board.winner();
    final youWin = winner == AyoPlayer.south;
    await completeTurn(
      cardId: 'ayo_match_outcome',
      result: youWin ? GameResult.correct : GameResult.incorrect,
      durationMs: DateTime.now()
          .difference(startTime ?? DateTime.now())
          .inMilliseconds,
      feedback: {
        'game': 'ayo',
        'event': 'match_complete',
        'south_store': _board.storeFor(AyoPlayer.south),
        'north_store': _board.storeFor(AyoPlayer.north),
        'captures_correct': _correctCaptureConfirmations,
        'captures_missed': _missedCaptureConfirmations,
        'ai_captures': _aiCaptures,
      },
    );
    await finishGame();
  }

  Widget _statusScaffold({required Widget child}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _AyoMancalaStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _AyoMancalaStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: AyoMancalaGame.emptyKey,
            title: l10n.ayoMancala096UnderReview,
            whatHappened: l10n.ayoMancala096EmptyWhat,
            why: l10n.ayoMancala096EmptyWhy,
            whatToDo: l10n.ayoMancala096EmptyNext,
            actionLabel: l10n.ayoMancala096Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _AyoMancalaStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: AyoMancalaGame.unavailableKey,
            whatHappened: l10n.ayoMancala096UnavailableWhat,
            why: l10n.ayoMancala096UnavailableWhy,
            whatToDo: l10n.ayoMancala096UnavailableNext,
            actionLabel: l10n.ayoMancala096Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _AyoMancalaStatus.ready:
        break;
    }

    return SafeArea(
      child: Column(
        children: [
          if (_statusMessage != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                _statusMessage!,
                style: PanAfricanTypography.bodyMedium(
                  context,
                  color: PanAfricanColors.kenteRed,
                ),
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: AyoBoardView(
                board: _board,
                items: _pitItems,
                interactivePlayer: _animating || _board.isGameOver()
                    ? null
                    : AyoPlayer.south,
                onPitTap: _handleUserTap,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ScorePanel(
                  label: l10n.ayoMancala096You,
                  value: _board.storeFor(AyoPlayer.south),
                ),
                _ScorePanel(
                  label: l10n.ayoMancala096Ai,
                  value: _board.storeFor(AyoPlayer.north),
                ),
                _ScorePanel(
                  label: l10n.ayoMancala096Captures,
                  value: _userCaptures,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScorePanel extends StatelessWidget {
  final String label;
  final int value;
  const _ScorePanel({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: PanAfricanTypography.labelMedium(context)),
        const SizedBox(height: 2),
        Text(
          '$value',
          style: PanAfricanTypography.titleLarge(context),
        ),
      ],
    );
  }
}

class AyoBoardView extends StatelessWidget {
  final AyoBoard board;
  final List<AyoMancalaReviewedItem?> items;
  final AyoPlayer? interactivePlayer;
  final ValueChanged<int> onPitTap;

  const AyoBoardView({
    super.key,
    required this.board,
    required this.items,
    required this.interactivePlayer,
    required this.onPitTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return LayoutBuilder(
      builder: (ctx, c) {
        final pitSize = (c.maxWidth - 32) / 6;
        return Container(
          decoration: BoxDecoration(
            color: PanAfricanColors.kenteGold.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: PanAfricanColors.kenteGold,
              width: 2.0,
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  for (var i = 12; i >= 7; i--)
                    Expanded(
                      child: _PitTile(
                        pit: i,
                        seeds: board.pits[i],
                        item: items[i],
                        interactive: false,
                        pitSize: pitSize,
                        onTap: () => onPitTap(i),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _StoreTile(
                    label: l10n.ayoMancala096AiStore,
                    seeds: board.pits[13],
                  ),
                  const Spacer(),
                  _StoreTile(
                    label: l10n.ayoMancala096YourStore,
                    seeds: board.pits[6],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var i = 0; i <= 5; i++)
                    Expanded(
                      child: _PitTile(
                        pit: i,
                        seeds: board.pits[i],
                        item: items[i],
                        interactive: interactivePlayer == AyoPlayer.south &&
                            board.pits[i] > 0,
                        pitSize: pitSize,
                        onTap: () => onPitTap(i),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PitTile extends StatelessWidget {
  final int pit;
  final int seeds;
  final AyoMancalaReviewedItem? item;
  final bool interactive;
  final double pitSize;
  final VoidCallback onTap;
  const _PitTile({
    required this.pit,
    required this.seeds,
    required this.item,
    required this.interactive,
    required this.pitSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: GestureDetector(
        key: AyoMancalaGame.pitKey(pit),
        onTap: interactive ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: pitSize.clamp(56, 92).toDouble(),
          decoration: BoxDecoration(
            color: interactive
                ? PanAfricanColors.kenteRed.withValues(alpha: 0.18)
                : Colors.white.withValues(alpha: 0.78),
            border: Border.all(
              color: interactive
                  ? PanAfricanColors.kenteRed
                  : PanAfricanColors.kenteGold,
              width: interactive ? 1.6 : 1.0,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$seeds',
                style: PanAfricanTypography.titleMedium(context),
              ),
              if (item != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    item!.word,
                    style: PanAfricanTypography.labelSmall(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreTile extends StatelessWidget {
  final String label;
  final int seeds;
  const _StoreTile({required this.label, required this.seeds});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 70,
      decoration: BoxDecoration(
        color: ModernGriotColors.primary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ModernGriotColors.primary,
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$seeds', style: PanAfricanTypography.titleLarge(context)),
          Text(label, style: PanAfricanTypography.labelSmall(context)),
        ],
      ),
    );
  }
}

// Cultural Snakes & Ladders — language-learning variant.
//
// Authentic 10x10 board movement and dice stay on this screen. Live language
// content comes only from expert-reviewed Snakes & Ladders packs already in
// the repo, each with stored proverb or word text and a stored gloss or
// translation. Unreviewed bundled game_content.json proverbs and
// snakes_ladders words, LanguageWords, vocabulary fallbacks, invented
// distractors, invented scores, and invented accuracy percents are not used.

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/base_game_screen.dart';
import 'package:lingafriq/services/audio/african_tts_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kSnakesLaddersReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Snakes & Ladders may play. Other reviewed packs are ignored.
const Set<String> kSnakesLaddersItemKinds = {
  'snakes_ladders',
  'snakes-ladders',
  'snakesandladders',
  'snakes_and_ladders',
  'snakes-and-ladders',
  'cultural_snakes_ladders',
  'cultural-snakes-ladders',
  'snakes_ladders_item',
  'snakes-ladders-item',
  'proverb',
  'word',
  'ladder',
  'snake',
};

/// Asset folders that may hold reviewed Snakes & Ladders packs.
const List<String> kSnakesLaddersReviewedAssetFolders = [
  'assets/data/snakes_ladders',
  'assets/data/snakes-ladders',
  'assets/data/snakes_and_ladders',
  'assets/data/snakes-and-ladders',
  'assets/data/cultural_snakes_ladders',
];

/// One reviewed Snakes & Ladders proverb or word. Text and gloss come from
/// stored data. Language-check options are used only when the pack stored them.
class SnakesLaddersReviewedItem {
  const SnakesLaddersReviewedItem({
    required this.id,
    required this.text,
    required this.gloss,
    this.options = const [],
    this.kind = '',
  });

  final String id;
  final String text;
  final String gloss;
  final List<String> options;
  final String kind;

  bool get hasStoredCheckOptions =>
      options.length >= 2 && options.contains(gloss);

  bool get isProverbKind {
    final normalized = kind.trim().toLowerCase().replaceAll('-', '_');
    return normalized == 'proverb' || normalized == 'ladder';
  }

  bool get isWordKind {
    final normalized = kind.trim().toLowerCase().replaceAll('-', '_');
    return normalized == 'word' || normalized == 'snake';
  }
}

/// Maps a Play language slug or name to pack file codes.
List<String> snakesLaddersAssetCodes(String language) {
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

/// Parses reviewed Snakes & Ladders items. Unreviewed rows are skipped.
///
/// Does not invent proverbs, words, glosses, distractors, scores, or accuracy
/// percents.
List<SnakesLaddersReviewedItem> parseSnakesLaddersReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = snakesLaddersAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <SnakesLaddersReviewedItem>[];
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
  collect(decoded['proverbs']);
  collect(decoded['words']);
  collect(decoded['rounds']);
  collect(decoded['snakes_ladders']);
  collect(decoded['snakesAndLadders']);
  return rows;
}

SnakesLaddersReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kSnakesLaddersItemKinds.contains(kind)) {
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
    fallbackId: '${row['id'] ?? 'snakes_ladders'}',
    kind: kind,
  );
}

SnakesLaddersReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
  required String kind,
}) {
  final text = _firstNonEmpty([
    row['proverb'],
    row['original'],
    row['word'],
    row['term'],
    row['lemma'],
    row['text'],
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

  return SnakesLaddersReviewedItem(
    id: id,
    text: text,
    gloss: gloss,
    options: List<String>.unmodifiable(options),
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
        kSnakesLaddersReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kSnakesLaddersReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed Snakes & Ladders packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json proverbs
/// or snakes_ladders words, LanguageWords, and vocabulary fallbacks are not
/// read.
Future<List<SnakesLaddersReviewedItem>> loadSnakesLaddersReviewedItems(
  String language,
) async {
  final items = <SnakesLaddersReviewedItem>[];
  final codes = snakesLaddersAssetCodes(language);
  for (final folder in kSnakesLaddersReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseSnakesLaddersReviewedItemsFromJson(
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

/// Cultural Snakes & Ladders (F-097 / P-167).
///
/// Live play uses expert-reviewed Snakes & Ladders packs only, each with
/// stored proverb or word text and a stored gloss or translation. Unreviewed
/// bundled proverbs or snakes_ladders words, LanguageWords, invented
/// distractors, invented scores, and invented accuracy percents are not shown.
class CulturalSnakesLaddersGame extends BaseGameScreen {
  const CulturalSnakesLaddersGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<SnakesLaddersReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('snakes-ladders-empty');
  static const Key unavailableKey =
      ValueKey<String>('snakes-ladders-unavailable');
  static const Key boardKey = ValueKey<String>('snakes-ladders-board');
  static const Key rollKey = ValueKey<String>('snakes-ladders-roll');
  static const Key ladderChallengeKey =
      ValueKey<String>('snakes-ladders-ladder-challenge');
  static const Key snakeChallengeKey =
      ValueKey<String>('snakes-ladders-snake-challenge');

  static Key optionKey(String option) =>
      ValueKey<String>('snakes-ladders-option-$option');

  @override
  GameType getGameType() => GameType.snakesAndLaddersCultural;

  @override
  ConsumerState<CulturalSnakesLaddersGame> createState() =>
      _CulturalSnakesLaddersGameState();
}

enum _SnakesLaddersStatus { loading, empty, unavailable, ready }

class _CulturalSnakesLaddersGameState
    extends BaseGameScreenState<CulturalSnakesLaddersGame> {
  // Fixed ladder/snake topology. Authentic board movement stays.
  static const Map<int, int> _ladders = {
    1: 38,
    4: 14,
    9: 31,
    21: 42,
    28: 84,
    51: 67,
    71: 91,
    80: 100,
  };
  static const Map<int, int> _snakes = {
    98: 78,
    95: 75,
    93: 73,
    87: 24,
    62: 19,
    56: 53,
    49: 11,
    36: 6,
  };

  int _player = 1;
  int _ai = 1;
  int _turn = 0; // 0 = user, 1 = ai
  int? _lastRoll;
  bool _busy = false;
  String? _statusMessage;
  List<SnakesLaddersReviewedItem> _items = const [];
  int _itemCursor = 0;
  int _correctChecks = 0;
  int _missedChecks = 0;
  _SnakesLaddersStatus _status = _SnakesLaddersStatus.loading;
  final Random _rng = Random();

  @override
  bool get requiresPhraseCards => false;

  @override
  String? get appBarTitle => l10nOf(context).snakesLadders097Title;

  @override
  String? get shellScoreLabel =>
      l10nOf(context).snakesLadders097Score(_player, _ai);

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _player = 1;
    _ai = 1;
    _turn = 0;
    _lastRoll = null;
    _busy = false;
    _statusMessage = null;
    _itemCursor = 0;
    _correctChecks = 0;
    _missedChecks = 0;
    _status = _SnakesLaddersStatus.loading;
    _items = const [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadSnakesLaddersReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.text.trim().isNotEmpty && item.gloss.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _SnakesLaddersStatus.empty;
          _items = const [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _SnakesLaddersStatus.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _SnakesLaddersStatus.unavailable;
        _items = const [];
      });
    }
  }

  SnakesLaddersReviewedItem? _nextReviewedItem({required bool preferProverb}) {
    if (_items.isEmpty) return null;
    if (preferProverb) {
      final proverbs = _items.where((item) => item.isProverbKind).toList();
      if (proverbs.isNotEmpty) {
        final item = proverbs[_itemCursor % proverbs.length];
        _itemCursor++;
        return item;
      }
    } else {
      final words = _items.where((item) => item.isWordKind).toList();
      if (words.isNotEmpty) {
        final item = words[_itemCursor % words.length];
        _itemCursor++;
        return item;
      }
    }
    final item = _items[_itemCursor % _items.length];
    _itemCursor++;
    return item;
  }

  Future<void> _userRoll() async {
    if (_busy || _turn != 0) return;
    final l10n = l10nOf(context);
    final roll = _rng.nextInt(6) + 1;
    setState(() {
      _lastRoll = roll;
      _statusMessage = l10n.snakesLadders097YouRolled(roll);
    });
    HapticFeedback.lightImpact();
    final target = (_player + roll).clamp(1, 100);
    if (target > 100) {
      setState(() => _statusMessage = l10n.snakesLadders097RollTooHigh);
      _turn = 1;
      await _aiTurn();
      return;
    }
    if (_ladders.containsKey(target)) {
      final check = await _askLanguageCheck(
        preferProverb: true,
        challengeKey: CulturalSnakesLaddersGame.ladderChallengeKey,
        title: l10n.snakesLadders097WisdomLadder,
        promptFor: l10n.snakesLadders097LadderPrompt,
      );
      if (check == true) {
        setState(() {
          _player = _ladders[target]!;
          _statusMessage = l10n.snakesLadders097LadderClimbed(_player);
          _correctChecks++;
        });
        await completeTurn(
          cardId: 'snakes_ladder_$target',
          result: GameResult.correct,
          durationMs: _elapsed(),
          feedback: turnFeedbackWithWord({'game': 'snakes_ladders', 'event': 'ladder_climbed'}, word: _lastCheckItem?.text),
        );
      } else if (check == false) {
        setState(() {
          _player = target;
          _statusMessage = l10n.snakesLadders097LadderSlipped(_player);
          _missedChecks++;
        });
        await completeTurn(
          cardId: 'snakes_ladder_$target',
          result: GameResult.incorrect,
          durationMs: _elapsed(),
          feedback: turnFeedbackWithWord({'game': 'snakes_ladders', 'event': 'ladder_missed'}, word: _lastCheckItem?.text),
        );
      } else {
        // Missing stored options: authentic ladder climb, no language credit.
        setState(() {
          _player = _ladders[target]!;
          _statusMessage = l10n.snakesLadders097LadderClimbed(_player);
        });
      }
    } else if (_snakes.containsKey(target)) {
      final check = await _askLanguageCheck(
        preferProverb: false,
        challengeKey: CulturalSnakesLaddersGame.snakeChallengeKey,
        title: l10n.snakesLadders097MistakeCorrection,
        promptFor: l10n.snakesLadders097SnakePrompt,
      );
      if (check == true) {
        setState(() {
          _player = target;
          _statusMessage = l10n.snakesLadders097SnakeDodged(_player);
          _correctChecks++;
        });
        await completeTurn(
          cardId: 'snakes_snake_$target',
          result: GameResult.correct,
          durationMs: _elapsed(),
          feedback: turnFeedbackWithWord({'game': 'snakes_ladders', 'event': 'snake_dodged'}, word: _lastCheckItem?.text),
        );
      } else if (check == false) {
        setState(() {
          _player = _snakes[target]!;
          _statusMessage = l10n.snakesLadders097SnakeBite(_player);
          _missedChecks++;
        });
        await completeTurn(
          cardId: 'snakes_snake_$target',
          result: GameResult.incorrect,
          durationMs: _elapsed(),
          feedback: turnFeedbackWithWord({'game': 'snakes_ladders', 'event': 'snake_bit'}, word: _lastCheckItem?.text),
        );
      } else {
        // Missing stored options: authentic snake slide, not a language pass.
        setState(() {
          _player = _snakes[target]!;
          _statusMessage = l10n.snakesLadders097SnakeBite(_player);
        });
      }
    } else {
      setState(() {
        _player = target;
        _statusMessage = l10n.snakesLadders097MovedTo(_player);
      });
    }
    if (_player >= 100) {
      _player = 100;
      await _finish(win: true);
      return;
    }
    _turn = 1;
    await _aiTurn();
  }

  Future<void> _aiTurn() async {
    if (!mounted) return;
    final l10n = l10nOf(context);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final roll = _rng.nextInt(6) + 1;
    setState(() => _statusMessage = l10n.snakesLadders097AiRolled(roll));
    var target = _ai + roll;
    if (target > 100) {
      setState(() => _statusMessage = l10n.snakesLadders097AiRolledTooHigh(_ai));
    } else {
      if (_ladders.containsKey(target)) {
        target = _ladders[target]!;
        setState(() => _statusMessage = l10n.snakesLadders097AiClimbed(target));
      } else if (_snakes.containsKey(target)) {
        target = _snakes[target]!;
        setState(() => _statusMessage = l10n.snakesLadders097AiSnake(target));
      }
      _ai = target;
    }
    if (_ai >= 100) {
      _ai = 100;
      await _finish(win: false);
      return;
    }
    _turn = 0;
    setState(() => _lastRoll = null);
  }

  /// Language checks use stored options only. Missing stored options return
  /// null so the authentic board move can proceed without counting as correct
  /// language knowledge. Distractors are never invented.
  /// Reviewed item shown by the latest language check, if any.
  SnakesLaddersReviewedItem? _lastCheckItem;

  Future<bool?> _askLanguageCheck({
    required bool preferProverb,
    required Key challengeKey,
    required String title,
    required String Function(String text) promptFor,
  }) async {
    final item = _nextReviewedItem(preferProverb: preferProverb);
    _lastCheckItem = item;
    if (item == null || !item.hasStoredCheckOptions) return null;
    unawaited(
      AfricanTtsService().speak(
        language: widget.language,
        text: item.text,
      ),
    );
    return _confirm(
      challengeKey: challengeKey,
      title: title,
      prompt: promptFor(item.text),
      options: item.options,
      correctOption: item.gloss,
    );
  }

  Future<bool> _confirm({
    required Key challengeKey,
    required String title,
    required String prompt,
    required List<String> options,
    required String correctOption,
  }) async {
    setState(() => _busy = true);
    final res = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (ctx) => Padding(
        key: challengeKey,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28).copyWith(
          bottom: 28 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: PanAfricanTypography.labelLarge(ctx)),
            const SizedBox(height: 4),
            Text(prompt, style: PanAfricanTypography.bodyMedium(ctx)),
            const SizedBox(height: 14),
            for (final option in options)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: OutlinedButton(
                  key: CulturalSnakesLaddersGame.optionKey(option),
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
    setState(() => _busy = false);
    return res == correctOption;
  }

  int _elapsed() =>
      DateTime.now().difference(startTime ?? DateTime.now()).inMilliseconds;

  Future<void> _finish({required bool win}) async {
    await completeTurn(
      cardId: 'snakes_ladders_outcome',
      result: win ? GameResult.correct : GameResult.incorrect,
      durationMs: _elapsed(),
      feedback: {
        'game': 'snakes_ladders',
        'event': 'match_complete',
        'correct': _correctChecks,
        'missed': _missedChecks,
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
      case _SnakesLaddersStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _SnakesLaddersStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: CulturalSnakesLaddersGame.emptyKey,
            title: l10n.snakesLadders097UnderReview,
            whatHappened: l10n.snakesLadders097EmptyWhat,
            why: l10n.snakesLadders097EmptyWhy,
            whatToDo: l10n.snakesLadders097EmptyNext,
            actionLabel: l10n.snakesLadders097Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _SnakesLaddersStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: CulturalSnakesLaddersGame.unavailableKey,
            whatHappened: l10n.snakesLadders097UnavailableWhat,
            why: l10n.snakesLadders097UnavailableWhy,
            whatToDo: l10n.snakesLadders097UnavailableNext,
            actionLabel: l10n.snakesLadders097Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _SnakesLaddersStatus.ready:
        break;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _turn == 0
                        ? l10n.snakesLadders097YourTurn
                        : l10n.snakesLadders097AiThinking,
                    style: PanAfricanTypography.bodyMedium(context),
                  ),
                ),
                FilledButton.icon(
                  key: CulturalSnakesLaddersGame.rollKey,
                  onPressed: _turn == 0 && !_busy ? _userRoll : null,
                  icon: const Icon(Icons.casino_outlined),
                  label: Text(
                    _lastRoll == null
                        ? l10n.snakesLadders097Roll
                        : l10n.snakesLadders097Rolled(_lastRoll!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (_statusMessage != null)
              Text(
                _statusMessage!,
                style: PanAfricanTypography.labelMedium(context),
              ),
            const SizedBox(height: 10),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _BoardGrid(
                  key: CulturalSnakesLaddersGame.boardKey,
                  playerSquare: _player,
                  aiSquare: _ai,
                  ladders: _ladders,
                  snakes: _snakes,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardGrid extends StatelessWidget {
  final int playerSquare;
  final int aiSquare;
  final Map<int, int> ladders;
  final Map<int, int> snakes;
  const _BoardGrid({
    super.key,
    required this.playerSquare,
    required this.aiSquare,
    required this.ladders,
    required this.snakes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PanAfricanColors.kenteGold.withValues(alpha: 0.08),
        border: Border.all(color: PanAfricanColors.kenteGold, width: 1.0),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(6),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 10,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemCount: 100,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (ctx, index) {
          // Snake-and-ladder boards traditionally count from the bottom-left
          // boustrophedon. We replicate that with index math.
          final row = index ~/ 10;
          final col = index % 10;
          final boardRow = 9 - row;
          final boardSquare = boardRow.isEven
              ? boardRow * 10 + col + 1
              : boardRow * 10 + (9 - col) + 1;
          final isPlayer = playerSquare == boardSquare;
          final isAi = aiSquare == boardSquare;
          final isLadder = ladders.containsKey(boardSquare);
          final isSnake = snakes.containsKey(boardSquare);
          Color bg = Colors.white.withValues(alpha: 0.85);
          if (isLadder) bg = Colors.green.withValues(alpha: 0.18);
          if (isSnake) bg = PanAfricanColors.kenteRed.withValues(alpha: 0.18);
          return Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isLadder
                    ? Colors.green
                    : isSnake
                        ? PanAfricanColors.kenteRed
                        : PanAfricanColors.kenteGold.withValues(alpha: 0.6),
                width: isLadder || isSnake ? 1.4 : 0.6,
              ),
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$boardSquare',
                  style: PanAfricanTypography.labelSmall(ctx),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isPlayer)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: ModernGriotColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    if (isAi)
                      Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: PanAfricanColors.kenteRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Suwe — West-African hopscotch language game.
//
// Authentic Suwe stone toss, hop, and pickup stay on this screen. Live
// language content comes only from expert-reviewed Suwe packs already in
// the repo, each with stored word text and a stored gloss or translation.
// Unreviewed bundled game_content.json hopscotch words, vocabulary
// fallbacks, LanguageWords, invented distractors, invented scores, and
// invented accuracy percents are not used.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/base_game_screen.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kSuweReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Suwe may play. Other reviewed packs are ignored.
const Set<String> kSuweItemKinds = {
  'suwe',
  'suwe_hopscotch',
  'suwe-hopscotch',
  'suwehopscotch',
  'hopscotch',
  'hop_scotch',
  'hop-scotch',
  'suwe_item',
  'suwe-item',
  'hopscotch_item',
  'hopscotch-item',
};

/// Asset folders that may hold reviewed Suwe packs.
const List<String> kSuweReviewedAssetFolders = [
  'assets/data/suwe',
  'assets/data/suwe_hopscotch',
  'assets/data/suwe-hopscotch',
  'assets/data/hopscotch',
];

/// One reviewed Suwe square word. Text and gloss come from stored data.
/// Hop-check options are used only when the pack stored them.
class SuweReviewedItem {
  const SuweReviewedItem({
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
List<String> suweAssetCodes(String language) {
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

/// Parses reviewed Suwe items. Unreviewed rows are skipped.
///
/// Does not invent words, glosses, distractors, scores, or accuracy percents.
List<SuweReviewedItem> parseSuweReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = suweAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <SuweReviewedItem>[];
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
  collect(decoded['suwe']);
  collect(decoded['hopscotch']);
  collect(decoded['suweHopscotch']);
  collect(decoded['suwe_hopscotch']);
  return rows;
}

SuweReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kSuweItemKinds.contains(kind)) {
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
    fallbackId: '${row['id'] ?? 'suwe'}',
    kind: kind,
  );
}

SuweReviewedItem? _itemFromFields(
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

  return SuweReviewedItem(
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
        kSuweReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kSuweReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed Suwe packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json hopscotch
/// words, vocabulary fallbacks, LanguageWords, and invented glosses are not
/// read.
Future<List<SuweReviewedItem>> loadSuweReviewedItems(String language) async {
  final items = <SuweReviewedItem>[];
  final codes = suweAssetCodes(language);
  for (final folder in kSuweReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseSuweReviewedItemsFromJson(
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

/// Suwe hopscotch (F-099 / P-169).
///
/// Live play uses expert-reviewed Suwe packs only, each with stored word
/// text and a stored gloss or translation. Unreviewed bundled hopscotch or
/// vocabulary words, LanguageWords, invented distractors, invented scores,
/// and invented accuracy percents are not shown.
class SuweHopscotchGame extends BaseGameScreen {
  const SuweHopscotchGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<SuweReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('suwe-hopscotch-empty');
  static const Key unavailableKey =
      ValueKey<String>('suwe-hopscotch-unavailable');
  static const Key gridKey = ValueKey<String>('suwe-hopscotch-grid');
  static const Key hopChallengeKey =
      ValueKey<String>('suwe-hopscotch-hop-challenge');
  static const Key audioMissingKey =
      ValueKey<String>('suwe-hopscotch-audio-missing');

  static Key squareKey(int square) =>
      ValueKey<String>('suwe-hopscotch-square-$square');

  static Key optionKey(String option) =>
      ValueKey<String>('suwe-hopscotch-option-$option');

  @override
  GameType getGameType() => GameType.suweHopscotch;

  @override
  ConsumerState<SuweHopscotchGame> createState() => _SuweHopscotchGameState();
}

enum _SuweStatus { loading, empty, unavailable, ready }

class _SuweHopscotchGameState extends BaseGameScreenState<SuweHopscotchGame> {
  static const int _squareCount = 9;

  List<SuweReviewedItem> _items = const [];
  // square index (1..9) -> assigned reviewed word
  final Map<int, SuweReviewedItem> _wordPerSquare = {};
  int _round = 1; // current round (1..9)
  int? _stoneSquare; // null = stone not yet tossed
  Set<int> _hopped = {}; // squares already hopped this round
  int _correctAnswers = 0;
  int _incorrectAnswers = 0;
  bool _busy = false;
  _SuweStatus _status = _SuweStatus.loading;

  @override
  bool get requiresPhraseCards => false;

  @override
  String? get appBarTitle => l10nOf(context).suwe099Title;

  @override
  String? get shellProgressLabel =>
      l10nOf(context).suwe099Progress(_round, _squareCount);

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _round = 1;
    _stoneSquare = null;
    _hopped = {};
    _correctAnswers = 0;
    _incorrectAnswers = 0;
    _busy = false;
    _status = _SuweStatus.loading;
    _items = const [];
    _wordPerSquare.clear();

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadSuweReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.text.trim().isNotEmpty && item.gloss.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _SuweStatus.empty;
          _items = const [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _assignWordsToSquares();
        _status = _SuweStatus.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _SuweStatus.unavailable;
        _items = const [];
      });
    }
  }

  /// Places stored reviewed words on the nine squares in pack order.
  /// Does not shuffle a bundled pool or invent words.
  void _assignWordsToSquares() {
    _wordPerSquare.clear();
    if (_items.isEmpty) return;
    for (var i = 1; i <= _squareCount; i++) {
      _wordPerSquare[i] = _items[(i - 1) % _items.length];
    }
  }

  void _resetRound({bool advance = false}) {
    setState(() {
      if (advance) _round = (_round < _squareCount) ? _round + 1 : _round;
      _stoneSquare = null;
      _hopped = {};
    });
  }

  Future<void> _onTossStone(int square) async {
    if (_busy) return;
    if (_stoneSquare != null) return;
    final l10n = l10nOf(context);
    if (square != _round) {
      HapticFeedback.selectionClick();
      _flashSnack(l10n.suwe099AimSquare(_round));
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _stoneSquare = square);
  }

  Future<void> _onHopOrPickup(int square) async {
    if (_busy) return;
    final l10n = l10nOf(context);
    if (_stoneSquare == null) {
      _flashSnack(l10n.suwe099TossFirst(_round));
      return;
    }
    if (square == _stoneSquare && _hopped.length == _squareCount - 1) {
      HapticFeedback.mediumImpact();
      _flashSnack(l10n.suwe099RoundCleared(_round));
      if (_round == _squareCount) {
        await _finishMatch(win: true);
      } else {
        _resetRound(advance: true);
      }
      return;
    }
    if (square == _stoneSquare) {
      _flashSnack(l10n.suwe099CannotHopStone);
      return;
    }
    if (_hopped.contains(square)) {
      _flashSnack(l10n.suwe099AlreadyHopped);
      return;
    }
    final item = _wordPerSquare[square];
    if (item == null) return;
    setState(() => _busy = true);
    final check = await _challenge(item);
    if (!mounted) return;
    setState(() => _busy = false);
    final cardId = 'suwe_${item.id}_round$_round';
    final durationMs = DateTime.now()
        .difference(startTime ?? DateTime.now())
        .inMilliseconds;
    if (check == true) {
      _correctAnswers++;
      setState(() => _hopped = {..._hopped, square});
      await completeTurn(
        cardId: cardId,
        result: GameResult.correct,
        durationMs: durationMs,
        feedback: turnFeedbackWithWord({'game': 'suwe', 'round': _round, 'square': square}, word: item.text, audioPath: item.audioPath),
      );
      return;
    }
    if (check == false) {
      _incorrectAnswers++;
      await completeTurn(
        cardId: cardId,
        result: GameResult.incorrect,
        durationMs: durationMs,
        feedback: turnFeedbackWithWord({'game': 'suwe', 'round': _round, 'square': square}, word: item.text, audioPath: item.audioPath),
      );
      _flashSnack(l10n.suwe099LostBalance(_round));
      _resetRound(advance: false);
      return;
    }
    // Missing stored options: authentic hop movement, no language credit.
    setState(() => _hopped = {..._hopped, square});
  }

  /// Hop MCQ uses stored options only. Missing stored options return null so
  /// the authentic hop can proceed without counting as correct language
  /// knowledge. Distractors are never invented. TTS is not used as a
  /// recording.
  Future<bool?> _challenge(SuweReviewedItem item) async {
    if (!item.hasStoredCheckOptions) return null;
    final l10n = l10nOf(context);
    final result = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (ctx) => Padding(
        key: SuweHopscotchGame.hopChallengeKey,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28).copyWith(
          bottom: 28 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.suwe099HopChallenge,
              style: PanAfricanTypography.labelLarge(ctx),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.suwe099HopMeaningPrompt(item.text),
              style: PanAfricanTypography.bodyMedium(ctx),
            ),
            if (!item.hasStoredAudio) ...[
              const SizedBox(height: 8),
              Text(
                l10n.suwe099AudioMissing,
                style: PanAfricanTypography.bodyMedium(ctx),
              ),
            ],
            const SizedBox(height: 14),
            for (final option in item.options)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: OutlinedButton(
                  key: SuweHopscotchGame.optionKey(option),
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
    if (result == null) return false;
    return result == item.gloss;
  }

  Future<void> _finishMatch({required bool win}) async {
    await completeTurn(
      cardId: 'suwe_match_outcome',
      result: win ? GameResult.correct : GameResult.incorrect,
      durationMs: DateTime.now()
          .difference(startTime ?? DateTime.now())
          .inMilliseconds,
      feedback: {
        'game': 'suwe',
        'event': 'match_complete',
        'correct': _correctAnswers,
        'incorrect': _incorrectAnswers,
      },
    );
    await finishGame();
  }

  void _flashSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(milliseconds: 1400),
      ),
    );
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

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _SuweStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _SuweStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: SuweHopscotchGame.emptyKey,
            title: l10n.suwe099UnderReview,
            whatHappened: l10n.suwe099EmptyWhat,
            why: l10n.suwe099EmptyWhy,
            whatToDo: l10n.suwe099EmptyNext,
            actionLabel: l10n.suwe099Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _SuweStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: SuweHopscotchGame.unavailableKey,
            whatHappened: l10n.suwe099UnavailableWhat,
            why: l10n.suwe099UnavailableWhy,
            whatToDo: l10n.suwe099UnavailableNext,
            actionLabel: l10n.suwe099Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _SuweStatus.ready:
        break;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _IntroBanner(round: _round, stonePlaced: _stoneSquare != null),
            if (!_packHasStoredAudio) ...[
              const SizedBox(height: 8),
              Text(
                l10n.suwe099AudioMissing,
                key: SuweHopscotchGame.audioMissingKey,
                style: PanAfricanTypography.bodyMedium(context),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            Expanded(child: _buildGrid(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    // Standard 9-square hopscotch layout:
    //
    //   row1:   [9]
    //   row2: [7][8]
    //   row3:   [6]
    //   row4: [4][5]
    //   row5:   [3]
    //   row6: [1][2]
    //
    // The grid is read bottom-up so players "climb" while playing. We render
    // top-down which is the visual convention on phones.

    Widget single(int n) => _SuweTile(
          key: SuweHopscotchGame.squareKey(n),
          number: n,
          item: _wordPerSquare[n],
          isStone: _stoneSquare == n,
          hopped: _hopped.contains(n),
          interactive: !_busy,
          onTap: () {
            if (_stoneSquare == null) {
              _onTossStone(n);
            } else {
              _onHopOrPickup(n);
            }
          },
        );

    return Column(
      key: SuweHopscotchGame.gridKey,
      mainAxisSize: MainAxisSize.max,
      children: [
        Center(child: SizedBox(width: 130, child: single(9))),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox(width: 130, child: single(7)),
          const SizedBox(width: 8),
          SizedBox(width: 130, child: single(8)),
        ]),
        const SizedBox(height: 8),
        Center(child: SizedBox(width: 130, child: single(6))),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox(width: 130, child: single(4)),
          const SizedBox(width: 8),
          SizedBox(width: 130, child: single(5)),
        ]),
        const SizedBox(height: 8),
        Center(child: SizedBox(width: 130, child: single(3))),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox(width: 130, child: single(1)),
          const SizedBox(width: 8),
          SizedBox(width: 130, child: single(2)),
        ]),
      ],
    );
  }
}

class _IntroBanner extends StatelessWidget {
  final int round;
  final bool stonePlaced;
  const _IntroBanner({required this.round, required this.stonePlaced});
  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Container(
      decoration: BoxDecoration(
        color: PanAfricanColors.kenteGold.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PanAfricanColors.kenteGold, width: 1.0),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Icon(Icons.gesture_outlined,
              color: PanAfricanColors.kenteGold, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              stonePlaced
                  ? l10n.suwe099HopPrompt(round)
                  : l10n.suwe099TossPrompt(round),
              style: PanAfricanTypography.bodyMedium(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuweTile extends StatelessWidget {
  final int number;
  final SuweReviewedItem? item;
  final bool isStone;
  final bool hopped;
  final bool interactive;
  final VoidCallback onTap;
  const _SuweTile({
    super.key,
    required this.number,
    required this.item,
    required this.isStone,
    required this.hopped,
    required this.interactive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    if (isStone) {
      bg = PanAfricanColors.kenteRed.withValues(alpha: 0.22);
      border = PanAfricanColors.kenteRed;
    } else if (hopped) {
      bg = PanAfricanColors.kenteGold.withValues(alpha: 0.30);
      border = PanAfricanColors.kenteGold;
    } else {
      bg = Colors.white.withValues(alpha: 0.86);
      border = PanAfricanColors.kenteGold;
    }
    return GestureDetector(
      onTap: interactive ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 78,
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border, width: 1.4),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$number', style: PanAfricanTypography.labelLarge(context)),
                if (isStone) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.circle, size: 12),
                ],
                if (hopped) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.check, size: 14),
                ],
              ],
            ),
            const SizedBox(height: 4),
            if (item != null)
              Text(
                item!.text,
                style: PanAfricanTypography.labelSmall(context),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
          ],
        ),
      ),
    );
  }
}

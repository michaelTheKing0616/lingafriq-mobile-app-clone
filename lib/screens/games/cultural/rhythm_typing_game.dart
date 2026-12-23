import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import '../../../models/game/game_session_model.dart';
import '../../../utils/modern_griot_design_system.dart';
import '../base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kRhythmTypingReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Rhythm Typing may play. Other reviewed packs are ignored.
const Set<String> kRhythmTypingItemKinds = {
  'rhythm_typing',
  'rhythm-typing',
  'rhythmtyping',
  'rhythm_typing_item',
  'rhythm-typing-item',
  'rhythm_typing_round',
  'rhythm-typing-round',
};

/// Asset folders that may hold reviewed Rhythm Typing packs.
const List<String> kRhythmTypingReviewedAssetFolders = [
  'assets/data/rhythm_typing',
  'assets/data/rhythm-typing',
  'assets/data/rhythmtyping',
];

/// One reviewed Rhythm Typing round. Target text and rhythm pattern come
/// from stored data.
class RhythmTypingReviewedItem {
  const RhythmTypingReviewedItem({
    required this.id,
    required this.targetText,
    required this.rhythmPattern,
  });

  final String id;
  final String targetText;
  final String rhythmPattern;
}

/// Maps a Play language slug or name to pack file codes.
List<String> rhythmTypingAssetCodes(String language) {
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

/// Parses reviewed Rhythm Typing items. Unreviewed rows are skipped.
///
/// Does not invent target text, rhythm patterns, scores, or accuracy
/// percents.
List<RhythmTypingReviewedItem> parseRhythmTypingReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = rhythmTypingAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <RhythmTypingReviewedItem>[];
  for (final row in _collectRows(decoded)) {
    final item = _itemFromReviewedRow(row, wanted: wanted, codes: codes);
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
  collect(decoded['rounds']);
  collect(decoded['phrases']);
  collect(decoded['rhythm_typing_rounds']);
  return rows;
}

RhythmTypingReviewedItem? _itemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind =
      (row['kind'] as String? ??
              row['type'] as String? ??
              row['game'] as String? ??
              '')
          .trim()
          .toLowerCase()
          .replaceAll(' ', '_');
  if (kind.isNotEmpty && !kRhythmTypingItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(row, fallbackId: '${row['id'] ?? 'rhythm_typing'}');
}

RhythmTypingReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final targetText = _firstNonEmpty([
    row['target_text'],
    row['targetText'],
    row['text'],
    row['word'],
    row['phrase'],
  ]);
  if (targetText == null) return null;

  final rhythmPattern = _firstNonEmpty([
    row['rhythm_pattern'],
    row['rhythmPattern'],
    row['rhythm'],
    row['pattern'],
  ]);
  if (rhythmPattern == null) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return RhythmTypingReviewedItem(
    id: id,
    targetText: targetText,
    rhythmPattern: rhythmPattern,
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
        kRhythmTypingReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kRhythmTypingReviewedMarkers.contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Loads reviewed Rhythm Typing packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed bundled SpeedRound
/// words, Polie-generated content, fallback phrases, and default rhythms
/// are not read.
Future<List<RhythmTypingReviewedItem>> loadRhythmTypingReviewedItems(
  String language,
) async {
  final items = <RhythmTypingReviewedItem>[];
  final codes = rhythmTypingAssetCodes(language);
  for (final folder in kRhythmTypingReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseRhythmTypingReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// Rhythm Typing (F-093 / P-163).
///
/// Live play uses expert-reviewed Rhythm Typing packs only, each with a
/// stored target text and stored rhythm pattern. Unreviewed bundled
/// SpeedRound words, Polie-generated content, fallback phrases, default
/// rhythms, invented scores, and invented accuracy percents are not shown.
class RhythmTypingGame extends BaseGameScreen {
  const RhythmTypingGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<RhythmTypingReviewedItem>> Function(String language)?
  reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('rhythm-typing-empty');
  static const Key unavailableKey = ValueKey<String>(
    'rhythm-typing-unavailable',
  );
  static const Key finishKey = ValueKey<String>('rhythm-typing-finish');
  static const Key checkKey = ValueKey<String>('rhythm-typing-check');
  static const Key inputKey = ValueKey<String>('rhythm-typing-input');

  @override
  GameType getGameType() => GameType.rhythmTyping;

  @override
  ConsumerState<RhythmTypingGame> createState() => _RhythmTypingGameState();
}

enum _RhythmTypingStatus { loading, empty, unavailable, ready }

class _RhythmTypingGameState extends BaseGameScreenState<RhythmTypingGame> {
  final TextEditingController _inputController = TextEditingController();
  List<RhythmTypingReviewedItem> _items = [];
  int _currentIndex = 0;
  bool _showResult = false;
  bool _matchesStored = false;
  _RhythmTypingStatus _status = _RhythmTypingStatus.loading;
  DateTime? _roundStartedAt;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _currentIndex = 0;
    _showResult = false;
    _matchesStored = false;
    _inputController.clear();
    _status = _RhythmTypingStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadRhythmTypingReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.targetText.trim().isNotEmpty &&
                item.rhythmPattern.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _RhythmTypingStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _RhythmTypingStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _RhythmTypingStatus.unavailable;
        _items = [];
      });
    }
  }

  void _prepareCurrentItem() {
    if (_items.isEmpty) return;
    _roundStartedAt = DateTime.now();
    _inputController.clear();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _checkInput() async {
    if (_showResult || _items.isEmpty) return;
    final input = _inputController.text.trim();
    if (input.isEmpty) return;

    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final matchesStored = input == item.targetText;
    setState(() {
      _matchesStored = matchesStored;
      _showResult = true;
    });

    final started = _roundStartedAt ?? startTime;
    final durationMs = started == null
        ? 0
        : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: item.id,
      result: matchesStored ? GameResult.correct : GameResult.incorrect,
      durationMs: durationMs,
      confidence: matchesStored ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'targetText': item.targetText,
        'rhythmPattern': item.rhythmPattern,
        'input': input,
      }, word: item.targetText),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _showResult = false;
        _matchesStored = false;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).rhythmTyping093Title;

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
      case _RhythmTypingStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _RhythmTypingStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: RhythmTypingGame.emptyKey,
            title: l10n.rhythmTyping093UnderReview,
            whatHappened: l10n.rhythmTyping093EmptyWhat,
            why: l10n.rhythmTyping093EmptyWhy,
            whatToDo: l10n.rhythmTyping093EmptyNext,
            actionLabel: l10n.rhythmTyping093Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _RhythmTypingStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: RhythmTypingGame.unavailableKey,
            whatHappened: l10n.rhythmTyping093UnavailableWhat,
            why: l10n.rhythmTyping093UnavailableWhy,
            whatToDo: l10n.rhythmTyping093UnavailableNext,
            actionLabel: l10n.rhythmTyping093Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _RhythmTypingStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.rhythmTyping093Progress(_currentIndex + 1, _items.length),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildChallengeCard(item),
                SizedBox(height: 16.h),
                Text(
                  l10n.rhythmTyping093Prompt,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                TextField(
                  key: RhythmTypingGame.inputKey,
                  controller: _inputController,
                  enabled: !_showResult,
                  decoration: InputDecoration(
                    labelText: l10n.rhythmTyping093InputLabel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onSubmitted: (_) => _checkInput(),
                ),
                SizedBox(height: 12.h),
                FilledButton(
                  key: RhythmTypingGame.checkKey,
                  onPressed: _showResult ? null : _checkInput,
                  child: Text(l10n.rhythmTyping093Check),
                ),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _matchesStored
                        ? l10n.rhythmTyping093MatchesStored
                        : l10n.rhythmTyping093DoesNotMatchStored,
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    key: _currentIndex < _items.length - 1
                        ? null
                        : RhythmTypingGame.finishKey,
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _items.length - 1
                          ? l10n.rhythmTyping093Next
                          : l10n.rhythmTyping093Finish,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChallengeCard(RhythmTypingReviewedItem item) {
    final l10n = l10nOf(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: ModernGriotColors.surface,
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.md,
      ),
      child: Column(
        children: [
          Text(
            l10n.rhythmTyping093RhythmLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.rhythmPattern,
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.rhythmTyping093TargetLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.targetText,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

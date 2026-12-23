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
const Set<String> kLiarLiarReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Liar Liar may play. Other reviewed packs are ignored.
const Set<String> kLiarLiarItemKinds = {
  'liar_liar',
  'liar-liar',
  'liarliar',
  'liar_liar_round',
  'liar-liar-round',
  'liar_liar_item',
  'liar-liar-item',
};

/// Asset folders that may hold reviewed Liar Liar packs.
const List<String> kLiarLiarReviewedAssetFolders = [
  'assets/data/liar_liar',
  'assets/data/liar-liar',
  'assets/data/liarliar',
];

/// One reviewed Liar Liar round. Sentence, hasError, and explanation come
/// from stored data.
class LiarLiarReviewedItem {
  const LiarLiarReviewedItem({
    required this.id,
    required this.sentence,
    required this.hasError,
    required this.explanation,
  });

  final String id;
  final String sentence;
  final bool hasError;
  final String explanation;
}

/// Maps a Play language slug or name to pack file codes.
List<String> liarLiarAssetCodes(String language) {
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

/// Parses reviewed Liar Liar items. Unreviewed rows are skipped.
///
/// Does not invent sentences, error flags, explanations, scores, or
/// accuracy percents.
List<LiarLiarReviewedItem> parseLiarLiarReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = liarLiarAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <LiarLiarReviewedItem>[];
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
  collect(decoded['rounds']);
  collect(decoded['liar_liar_rounds']);
  collect(decoded['sentences']);
  return rows;
}

LiarLiarReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kLiarLiarItemKinds.contains(kind)) {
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
    fallbackId: '${row['id'] ?? 'liar_liar'}',
  );
}

LiarLiarReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final sentence = _firstNonEmpty([
    row['sentence'],
    row['statement'],
    row['text'],
    row['prompt'],
  ]);
  if (sentence == null) return null;

  final hasError = _storedHasError(row);
  if (hasError == null) return null;

  final explanation = _firstNonEmpty([
    row['explanation'],
    row['reason'],
    row['feedback'],
  ]);
  if (explanation == null) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return LiarLiarReviewedItem(
    id: id,
    sentence: sentence,
    hasError: hasError,
    explanation: explanation,
  );
}

/// Returns a stored error flag. Missing or non-boolean values are rejected.
bool? _storedHasError(Map<String, dynamic> row) {
  final candidates = [
    row['has_error'],
    row['hasError'],
  ];
  for (final candidate in candidates) {
    if (candidate is bool) return candidate;
  }
  return null;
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
        kLiarLiarReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kLiarLiarReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed Liar Liar packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json Liar
/// Liar rounds, Polie-generated content, fallback sentences, and random
/// error flags are not read.
Future<List<LiarLiarReviewedItem>> loadLiarLiarReviewedItems(
  String language,
) async {
  final items = <LiarLiarReviewedItem>[];
  final codes = liarLiarAssetCodes(language);
  for (final folder in kLiarLiarReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseLiarLiarReviewedItemsFromJson(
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

/// Liar Liar (F-089 / P-159).
///
/// Live play uses expert-reviewed Liar Liar packs only, each with a stored
/// sentence, stored hasError flag, and stored explanation. Unreviewed
/// bundled rounds, Polie-generated content, fallback sentences, random
/// error flags, invented scores, and invented accuracy percents are not
/// shown.
class LiarLiarGame extends BaseGameScreen {
  const LiarLiarGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<LiarLiarReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('liar-liar-empty');
  static const Key unavailableKey = ValueKey<String>('liar-liar-unavailable');
  static const Key finishKey = ValueKey<String>('liar-liar-finish');
  static const Key hasErrorKey = ValueKey<String>('liar-liar-has-error');
  static const Key noErrorKey = ValueKey<String>('liar-liar-no-error');

  @override
  GameType getGameType() => GameType.liarLiar;

  @override
  ConsumerState<LiarLiarGame> createState() => _LiarLiarGameState();
}

enum _LiarLiarStatus { loading, empty, unavailable, ready }

class _LiarLiarGameState extends BaseGameScreenState<LiarLiarGame> {
  List<LiarLiarReviewedItem> _items = [];
  int _currentIndex = 0;
  bool _showResult = false;
  bool _matchesStored = false;
  _LiarLiarStatus _status = _LiarLiarStatus.loading;
  DateTime? _roundStartedAt;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _currentIndex = 0;
    _showResult = false;
    _matchesStored = false;
    _status = _LiarLiarStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadLiarLiarReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.sentence.trim().isNotEmpty &&
                item.explanation.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _LiarLiarStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _LiarLiarStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _LiarLiarStatus.unavailable;
        _items = [];
      });
    }
  }

  void _prepareCurrentItem() {
    if (_items.isEmpty) return;
    _roundStartedAt = DateTime.now();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _selectAnswer(bool selectedHasError) async {
    if (_showResult || _items.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final matchesStored = selectedHasError == item.hasError;
    setState(() {
      _matchesStored = matchesStored;
      _showResult = true;
    });

    final started = _roundStartedAt ?? startTime;
    final durationMs =
        started == null ? 0 : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: item.id,
      result: matchesStored ? GameResult.correct : GameResult.incorrect,
      durationMs: durationMs,
      confidence: matchesStored ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'sentence': item.sentence,
        'hasError': item.hasError,
        'selected': selectedHasError,
        'explanation': item.explanation,
      }, word: item.sentence),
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
  String? get appBarTitle => l10nOf(context).liarLiar089Title;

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
      case _LiarLiarStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _LiarLiarStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: LiarLiarGame.emptyKey,
            title: l10n.liarLiar089UnderReview,
            whatHappened: l10n.liarLiar089EmptyWhat,
            why: l10n.liarLiar089EmptyWhy,
            whatToDo: l10n.liarLiar089EmptyNext,
            actionLabel: l10n.liarLiar089Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _LiarLiarStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: LiarLiarGame.unavailableKey,
            whatHappened: l10n.liarLiar089UnavailableWhat,
            why: l10n.liarLiar089UnavailableWhy,
            whatToDo: l10n.liarLiar089UnavailableNext,
            actionLabel: l10n.liarLiar089Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _LiarLiarStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.liarLiar089Progress(
              _currentIndex + 1,
              _items.length,
            ),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              children: [
                _buildSentenceCard(item),
                SizedBox(height: 16.h),
                Text(
                  l10n.liarLiar089Prompt,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                _buildAnswerButtons(),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _matchesStored
                        ? l10n.liarLiar089MatchesStored
                        : l10n.liarLiar089DoesNotMatchStored,
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    item.explanation,
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    key: _currentIndex < _items.length - 1
                        ? null
                        : LiarLiarGame.finishKey,
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _items.length - 1
                          ? l10n.liarLiar089Next
                          : l10n.liarLiar089Finish,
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

  Widget _buildSentenceCard(LiarLiarReviewedItem item) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: ModernGriotColors.surface,
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.md,
      ),
      child: Text(
        item.sentence,
        style: ModernGriotTypography.titleLarge(context: context),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildAnswerButtons() {
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            key: LiarLiarGame.hasErrorKey,
            onPressed: _showResult ? null : () => _selectAnswer(true),
            child: Text(l10nOf(context).liarLiar089HasError),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: FilledButton(
            key: LiarLiarGame.noErrorKey,
            onPressed: _showResult ? null : () => _selectAnswer(false),
            child: Text(l10nOf(context).liarLiar089NoError),
          ),
        ),
      ],
    );
  }
}

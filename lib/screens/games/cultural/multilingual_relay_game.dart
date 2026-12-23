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
const Set<String> kMultilingualRelayReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Multilingual Relay may play. Other reviewed packs are ignored.
const Set<String> kMultilingualRelayItemKinds = {
  'multilingual_relay',
  'multilingual-relay',
  'multilingualrelay',
  'multilingual_relay_race',
  'multilingual-relay-race',
  'multilingual_relay_round',
  'multilingual-relay-round',
  'multilingual_relay_item',
  'multilingual-relay-item',
};

/// Asset folders that may hold reviewed Multilingual Relay packs.
const List<String> kMultilingualRelayReviewedAssetFolders = [
  'assets/data/multilingual_relay',
  'assets/data/multilingual-relay',
  'assets/data/multilingualrelay',
  'assets/data/multilingual_relay_race',
];

/// One reviewed Multilingual Relay round. Source, intermediate, target
/// options, and the correct target come from stored data.
class MultilingualRelayReviewedItem {
  const MultilingualRelayReviewedItem({
    required this.id,
    required this.sourcePhrase,
    required this.intermediatePhrase,
    required this.targetOptions,
    required this.correctTarget,
  });

  final String id;
  final String sourcePhrase;
  final String intermediatePhrase;
  final List<String> targetOptions;
  final String correctTarget;
}

/// Maps a Play language slug or name to pack file codes.
List<String> multilingualRelayAssetCodes(String language) {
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

/// Parses reviewed Multilingual Relay items. Unreviewed rows are skipped.
///
/// Does not invent source phrases, intermediate phrases, target options,
/// correct targets, scores, or accuracy percents.
List<MultilingualRelayReviewedItem> parseMultilingualRelayReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = multilingualRelayAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <MultilingualRelayReviewedItem>[];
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
  collect(decoded['relays']);
  collect(decoded['multilingual_relay_rounds']);
  return rows;
}

MultilingualRelayReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kMultilingualRelayItemKinds.contains(kind)) {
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
    fallbackId: '${row['id'] ?? 'multilingual_relay'}',
  );
}

MultilingualRelayReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final sourcePhrase = _firstNonEmpty([
    row['source_phrase'],
    row['sourcePhrase'],
    row['source'],
  ]);
  if (sourcePhrase == null) return null;

  final intermediatePhrase = _firstNonEmpty([
    row['intermediate_phrase'],
    row['intermediatePhrase'],
    row['intermediate'],
  ]);
  if (intermediatePhrase == null) return null;

  final targetOptions = _storedTargetOptions(row);
  if (targetOptions == null) return null;

  final correctTarget = _firstNonEmpty([
    row['correct_target'],
    row['correctTarget'],
    row['correct'],
  ]);
  if (correctTarget == null) return null;
  if (!targetOptions.contains(correctTarget)) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return MultilingualRelayReviewedItem(
    id: id,
    sourcePhrase: sourcePhrase,
    intermediatePhrase: intermediatePhrase,
    targetOptions: List<String>.unmodifiable(targetOptions),
    correctTarget: correctTarget,
  );
}

/// Returns stored target options. Missing, empty, or padded lists are rejected.
List<String>? _storedTargetOptions(Map<String, dynamic> row) {
  final candidates = [
    row['target_options'],
    row['targetOptions'],
    row['options'],
  ];
  for (final candidate in candidates) {
    if (candidate is! List) continue;
    final options = <String>[];
    for (final entry in candidate) {
      if (entry is String && entry.trim().isNotEmpty) {
        options.add(entry.trim());
      }
    }
    if (options.isNotEmpty) return options;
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
        kMultilingualRelayReviewedMarkers
            .contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kMultilingualRelayReviewedMarkers
              .contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed Multilingual Relay packs already in the asset bundle.
///
/// Missing packs return an empty list. GreetingDiplomacy scenarios,
/// unreviewed bundled rows, Polie-generated content, fallback phrases,
/// and padded options are not read.
Future<List<MultilingualRelayReviewedItem>> loadMultilingualRelayReviewedItems(
  String language,
) async {
  final items = <MultilingualRelayReviewedItem>[];
  final codes = multilingualRelayAssetCodes(language);
  for (final folder in kMultilingualRelayReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseMultilingualRelayReviewedItemsFromJson(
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

/// Multilingual Relay (F-090 / P-160).
///
/// Live play uses expert-reviewed Multilingual Relay packs only, each with a
/// stored source phrase, stored intermediate phrase, stored target options,
/// and stored correct target. GreetingDiplomacy scenarios, unreviewed
/// bundled rows, Polie-generated content, fallback phrases, padded options,
/// invented scores, and invented accuracy percents are not shown.
class MultilingualRelayGame extends BaseGameScreen {
  const MultilingualRelayGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<MultilingualRelayReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('multilingual-relay-empty');
  static const Key unavailableKey =
      ValueKey<String>('multilingual-relay-unavailable');
  static const Key finishKey = ValueKey<String>('multilingual-relay-finish');

  static Key optionKey(String target) =>
      ValueKey<String>('multilingual-relay-option-$target');

  @override
  GameType getGameType() => GameType.multilingualRelayRace;

  @override
  ConsumerState<MultilingualRelayGame> createState() =>
      _MultilingualRelayGameState();
}

enum _MultilingualRelayStatus { loading, empty, unavailable, ready }

class _MultilingualRelayGameState
    extends BaseGameScreenState<MultilingualRelayGame> {
  List<MultilingualRelayReviewedItem> _items = [];
  int _currentIndex = 0;
  bool _showResult = false;
  bool _matchesStored = false;
  String? _selectedTarget;
  _MultilingualRelayStatus _status = _MultilingualRelayStatus.loading;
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
    _selectedTarget = null;
    _status = _MultilingualRelayStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadMultilingualRelayReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.sourcePhrase.trim().isNotEmpty &&
                item.intermediatePhrase.trim().isNotEmpty &&
                item.correctTarget.trim().isNotEmpty &&
                item.targetOptions.any((option) => option.trim().isNotEmpty) &&
                item.targetOptions.contains(item.correctTarget),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _MultilingualRelayStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _MultilingualRelayStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _MultilingualRelayStatus.unavailable;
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

  Future<void> _selectTarget(String target) async {
    if (_showResult || _items.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final matchesStored = target == item.correctTarget;
    setState(() {
      _selectedTarget = target;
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
        'source': item.sourcePhrase,
        'intermediate': item.intermediatePhrase,
        'target': target,
        'correctTarget': item.correctTarget,
      }, word: item.correctTarget),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _showResult = false;
        _matchesStored = false;
        _selectedTarget = null;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).multilingualRelay090Title;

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
      case _MultilingualRelayStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _MultilingualRelayStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: MultilingualRelayGame.emptyKey,
            title: l10n.multilingualRelay090UnderReview,
            whatHappened: l10n.multilingualRelay090EmptyWhat,
            why: l10n.multilingualRelay090EmptyWhy,
            whatToDo: l10n.multilingualRelay090EmptyNext,
            actionLabel: l10n.multilingualRelay090Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _MultilingualRelayStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: MultilingualRelayGame.unavailableKey,
            whatHappened: l10n.multilingualRelay090UnavailableWhat,
            why: l10n.multilingualRelay090UnavailableWhy,
            whatToDo: l10n.multilingualRelay090UnavailableNext,
            actionLabel: l10n.multilingualRelay090Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _MultilingualRelayStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.multilingualRelay090Progress(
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRelayCard(item),
                SizedBox(height: 16.h),
                Text(
                  l10n.multilingualRelay090Prompt,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                ...item.targetOptions.map(_buildOption),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _matchesStored
                        ? l10n.multilingualRelay090MatchesStored
                        : l10n.multilingualRelay090DoesNotMatchStored,
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    key: _currentIndex < _items.length - 1
                        ? null
                        : MultilingualRelayGame.finishKey,
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _items.length - 1
                          ? l10n.multilingualRelay090Next
                          : l10n.multilingualRelay090Finish,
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

  Widget _buildRelayCard(MultilingualRelayReviewedItem item) {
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
            l10n.multilingualRelay090SourceLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.sourcePhrase,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.multilingualRelay090IntermediateLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.intermediatePhrase,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOption(String target) {
    final isSelected = _selectedTarget == target;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: FilledButton(
        key: MultilingualRelayGame.optionKey(target),
        onPressed: _showResult ? null : () => _selectTarget(target),
        style: isSelected
            ? FilledButton.styleFrom(
                backgroundColor: ModernGriotColors.surface,
              )
            : null,
        child: Text(target),
      ),
    );
  }
}

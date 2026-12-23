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
const Set<String> kVillageQuestReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Village Quest may play. Other reviewed packs are ignored.
const Set<String> kVillageQuestItemKinds = {
  'village_quest',
  'village-quest',
  'villagequest',
  'village_quest_item',
  'village-quest-item',
  'village_quest_scenario',
  'village-quest-scenario',
  'village_quest_round',
  'village-quest-round',
};

/// Asset folders that may hold reviewed Village Quest packs.
const List<String> kVillageQuestReviewedAssetFolders = [
  'assets/data/village_quest',
  'assets/data/village-quest',
  'assets/data/villagequest',
];

/// One reviewed Village Quest round. NPC name, NPC line, response options,
/// and the stored correct response come from stored data.
class VillageQuestReviewedItem {
  const VillageQuestReviewedItem({
    required this.id,
    required this.npcName,
    required this.npcLine,
    required this.responseOptions,
    required this.correctResponse,
  });

  final String id;
  final String npcName;
  final String npcLine;
  final List<String> responseOptions;
  final String correctResponse;
}

/// Maps a Play language slug or name to pack file codes.
List<String> villageQuestAssetCodes(String language) {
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

/// Parses reviewed Village Quest items. Unreviewed rows are skipped.
///
/// Does not invent scenarios, NPC names, NPC lines, responses, scores, or
/// accuracy percents.
List<VillageQuestReviewedItem> parseVillageQuestReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = villageQuestAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <VillageQuestReviewedItem>[];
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
  collect(decoded['scenarios']);
  collect(decoded['rounds']);
  collect(decoded['village_quest']);
  collect(decoded['village_quest_rounds']);
  return rows;
}

VillageQuestReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kVillageQuestItemKinds.contains(kind)) {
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
    fallbackId: '${row['id'] ?? 'village_quest'}',
  );
}

VillageQuestReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final npcName = _firstNonEmpty([
    row['npc_name'],
    row['npcName'],
    row['npc'],
    row['speaker'],
    row['character'],
  ]);
  if (npcName == null) return null;

  final npcLine = _firstNonEmpty([
    row['npc_line'],
    row['npcLine'],
    row['message'],
    row['npc_message'],
    row['npcMessage'],
    row['prompt'],
    row['line'],
  ]);
  if (npcLine == null) return null;

  final options = _stringList(
    row['response_options'] ??
        row['responseOptions'] ??
        row['options'] ??
        row['choices'] ??
        row['responses'],
  );
  if (options.length < 2) return null;

  final correct = _firstNonEmpty([
        row['correct_response'],
        row['correctResponse'],
        row['correct'],
        row['expected_response'],
        row['expectedResponse'],
      ]) ??
      _correctFromIndexedChoices(row, options);
  if (correct == null || !options.contains(correct)) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return VillageQuestReviewedItem(
    id: id,
    npcName: npcName,
    npcLine: npcLine,
    responseOptions: List<String>.unmodifiable(options),
    correctResponse: correct,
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
        kVillageQuestReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kVillageQuestReviewedMarkers
              .contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
}

String? _correctFromIndexedChoices(
  Map<String, dynamic> row,
  List<String> choices,
) {
  final index = row['correct_index'] ?? row['correctIndex'];
  if (index is int && index >= 0 && index < choices.length) {
    return choices[index];
  }
  return null;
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
        entry['response'],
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

/// Loads reviewed Village Quest packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json
/// VillageQuest rows, Polie-generated content, fallback NPC lines, and
/// fallback responses are not read.
Future<List<VillageQuestReviewedItem>> loadVillageQuestReviewedItems(
  String language,
) async {
  final items = <VillageQuestReviewedItem>[];
  final codes = villageQuestAssetCodes(language);
  for (final folder in kVillageQuestReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseVillageQuestReviewedItemsFromJson(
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

/// Village Quest (F-095 / P-165).
///
/// Live play uses expert-reviewed Village Quest packs only, each with a
/// stored NPC name, stored NPC line, stored response options, and stored
/// correct response. Unreviewed bundled VillageQuest scenario rows,
/// Polie-generated content, fallback NPC lines, fallback responses, padded
/// options, invented scores, and invented accuracy percents are not shown.
class VillageQuestGame extends BaseGameScreen {
  const VillageQuestGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<VillageQuestReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('village-quest-empty');
  static const Key unavailableKey =
      ValueKey<String>('village-quest-unavailable');
  static const Key finishKey = ValueKey<String>('village-quest-finish');
  static const Key nextKey = ValueKey<String>('village-quest-next');

  static Key optionKey(String response) =>
      ValueKey<String>('village-quest-option-$response');

  @override
  GameType getGameType() => GameType.villageQuest;

  @override
  ConsumerState<VillageQuestGame> createState() => _VillageQuestGameState();
}

enum _VillageQuestStatus { loading, empty, unavailable, ready }

class _VillageQuestGameState extends BaseGameScreenState<VillageQuestGame> {
  List<VillageQuestReviewedItem> _items = [];
  int _currentIndex = 0;
  String? _selectedResponse;
  bool _showResult = false;
  bool _matchesStored = false;
  _VillageQuestStatus _status = _VillageQuestStatus.loading;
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
    _selectedResponse = null;
    _showResult = false;
    _matchesStored = false;
    _status = _VillageQuestStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadVillageQuestReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.npcName.trim().isNotEmpty &&
                item.npcLine.trim().isNotEmpty &&
                item.responseOptions.length >= 2 &&
                item.responseOptions.contains(item.correctResponse),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _VillageQuestStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _VillageQuestStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _VillageQuestStatus.unavailable;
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

  Future<void> _selectResponse(String response) async {
    if (_showResult || _items.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final matchesStored = response == item.correctResponse;
    setState(() {
      _selectedResponse = response;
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
        'npc_name': item.npcName,
        'npc_line': item.npcLine,
        'selected': response,
        'correct': item.correctResponse,
      }, word: item.npcLine),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedResponse = null;
        _showResult = false;
        _matchesStored = false;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).villageQuest095Title;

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
      case _VillageQuestStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _VillageQuestStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: VillageQuestGame.emptyKey,
            title: l10n.villageQuest095UnderReview,
            whatHappened: l10n.villageQuest095EmptyWhat,
            why: l10n.villageQuest095EmptyWhy,
            whatToDo: l10n.villageQuest095EmptyNext,
            actionLabel: l10n.villageQuest095Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _VillageQuestStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: VillageQuestGame.unavailableKey,
            whatHappened: l10n.villageQuest095UnavailableWhat,
            why: l10n.villageQuest095UnavailableWhy,
            whatToDo: l10n.villageQuest095UnavailableNext,
            actionLabel: l10n.villageQuest095Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _VillageQuestStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];
    final isLast = _currentIndex >= _items.length - 1;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.villageQuest095Progress(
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
                _buildNpcCard(item),
                SizedBox(height: 16.h),
                Text(
                  l10n.villageQuest095SelectResponse,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                _buildOptions(item),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _matchesStored
                        ? l10n.villageQuest095MatchesStored
                        : l10n.villageQuest095DoesNotMatchStored(
                            item.correctResponse,
                          ),
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    key: isLast
                        ? VillageQuestGame.finishKey
                        : VillageQuestGame.nextKey,
                    onPressed: _advanceAfterResult,
                    child: Text(
                      isLast
                          ? l10n.villageQuest095Finish
                          : l10n.villageQuest095Next,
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

  Widget _buildNpcCard(VillageQuestReviewedItem item) {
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
            l10n.villageQuest095NpcLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.npcName,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.villageQuest095LineLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.npcLine,
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOptions(VillageQuestReviewedItem item) {
    return Column(
      children: [
        for (final response in item.responseOptions)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _VillageQuestOptionCard(
              key: VillageQuestGame.optionKey(response),
              label: response,
              selected: _selectedResponse == response,
              showResult: _showResult,
              isCorrectChoice: response == item.correctResponse,
              onTap: () => _selectResponse(response),
            ),
          ),
      ],
    );
  }
}

class _VillageQuestOptionCard extends StatelessWidget {
  const _VillageQuestOptionCard({
    super.key,
    required this.label,
    required this.selected,
    required this.showResult,
    required this.isCorrectChoice,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool showResult;
  final bool isCorrectChoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color border = ModernGriotColors.outlineVariant;
    if (showResult && isCorrectChoice) {
      border = ModernGriotColors.secondary;
    } else if (showResult && selected && !isCorrectChoice) {
      border = ModernGriotColors.error;
    } else if (selected) {
      border = ModernGriotColors.primary;
    }

    return Material(
      color: ModernGriotColors.surface,
      borderRadius: ModernGriotRadius.borderXl,
      child: InkWell(
        onTap: showResult ? null : onTap,
        borderRadius: ModernGriotRadius.borderXl,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: ModernGriotRadius.borderXl,
            border: Border.all(color: border, width: selected ? 2 : 1),
          ),
          child: Text(
            label,
            style: ModernGriotTypography.bodyMedium(context: context),
          ),
        ),
      ),
    );
  }
}

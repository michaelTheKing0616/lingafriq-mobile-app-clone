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
const Set<String> kFoodQuestReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Food Quest may play. Other reviewed packs are ignored.
const Set<String> kFoodQuestItemKinds = {
  'food_quest',
  'food-quest',
  'foodquest',
  'food_quest_item',
  'food-quest-item',
  'food',
  'dish',
};

/// Asset folders that may hold reviewed Food Quest packs.
const List<String> kFoodQuestReviewedAssetFolders = [
  'assets/data/food_quest',
  'assets/data/food-quest',
  'assets/data/foodquest',
];

/// One reviewed Food Quest round. Food name, description, options, and the
/// correct answer come from stored data.
class FoodQuestReviewedItem {
  const FoodQuestReviewedItem({
    required this.id,
    required this.foodName,
    required this.description,
    required this.options,
    required this.correctAnswer,
  });

  final String id;
  final String foodName;
  final String description;
  final List<String> options;
  final String correctAnswer;
}

/// Maps a Play language slug or name to pack file codes.
List<String> foodQuestAssetCodes(String language) {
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

/// Parses reviewed Food Quest items. Unreviewed rows are skipped.
///
/// Does not invent foods, descriptions, options, scores, or recordings.
List<FoodQuestReviewedItem> parseFoodQuestReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = foodQuestAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <FoodQuestReviewedItem>[];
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
  collect(decoded['foods']);
  collect(decoded['dishes']);
  collect(decoded['rounds']);
  collect(decoded['scenarios']);
  return rows;
}

FoodQuestReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kFoodQuestItemKinds.contains(kind)) {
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
    fallbackId: '${row['id'] ?? 'food_quest'}',
  );
}

FoodQuestReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final foodName = _firstNonEmpty([
    row['food_name'],
    row['foodName'],
    row['food'],
    row['dish'],
    row['name'],
  ]);
  if (foodName == null) return null;

  final description = _firstNonEmpty([
    row['description'],
    row['food_description'],
    row['foodDescription'],
    row['prompt'],
    row['body'],
  ]);
  if (description == null) return null;

  final options = _stringList(
    row['options'] ??
        row['food_options'] ??
        row['foodOptions'] ??
        row['choices'],
  );
  if (options.length < 2) return null;
  if (options.any((option) => option == '—')) return null;

  final correct = _firstNonEmpty([
        row['correct_answer'],
        row['correctAnswer'],
        row['correct'],
        row['correct_food'],
        row['correctFood'],
        row['expected_response'],
        row['expectedResponse'],
      ]) ??
      _correctFromIndexedChoices(row, options);
  if (correct == null || !options.contains(correct)) return null;
  if (!options.contains(foodName)) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return FoodQuestReviewedItem(
    id: id,
    foodName: foodName,
    description: description,
    options: List<String>.unmodifiable(options),
    correctAnswer: correct,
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
        kFoodQuestReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kFoodQuestReviewedMarkers.contains(nested.trim().toLowerCase())) {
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
        entry['name'],
        entry['food'],
        entry['food_name'],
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

/// Loads reviewed Food Quest packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json FoodQuest
/// rows, Polie-generated content, fallback foods, padded options, and TTS
/// recordings are not read.
Future<List<FoodQuestReviewedItem>> loadFoodQuestReviewedItems(
  String language,
) async {
  final items = <FoodQuestReviewedItem>[];
  final codes = foodQuestAssetCodes(language);
  for (final folder in kFoodQuestReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseFoodQuestReviewedItemsFromJson(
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

/// Food Quest (F-088 / P-158).
///
/// Live play uses expert-reviewed Food Quest packs only, each with a stored
/// food name, stored description, stored options, and stored correct answer.
/// Unreviewed game_content.json FoodQuest rows, Polie-generated content,
/// fallback foods, padded options, invented scores, invented accuracy
/// percents, and TTS-as-recording are not shown.
class FoodQuestGame extends BaseGameScreen {
  const FoodQuestGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<FoodQuestReviewedItem>> Function(String language)?
      reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('food-quest-empty');
  static const Key unavailableKey = ValueKey<String>('food-quest-unavailable');
  static const Key finishKey = ValueKey<String>('food-quest-finish');

  static Key optionKey(String food) =>
      ValueKey<String>('food-quest-option-$food');

  @override
  GameType getGameType() => GameType.foodQuest;

  @override
  ConsumerState<FoodQuestGame> createState() => _FoodQuestGameState();
}

enum _FoodQuestStatus { loading, empty, unavailable, ready }

class _FoodQuestGameState extends BaseGameScreenState<FoodQuestGame> {
  List<FoodQuestReviewedItem> _items = [];
  int _currentIndex = 0;
  String? _selectedFood;
  bool _showResult = false;
  bool _matchesStored = false;
  _FoodQuestStatus _status = _FoodQuestStatus.loading;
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
    _selectedFood = null;
    _showResult = false;
    _matchesStored = false;
    _status = _FoodQuestStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadFoodQuestReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.foodName.trim().isNotEmpty &&
                item.description.trim().isNotEmpty &&
                item.options.length >= 2 &&
                item.options.contains(item.correctAnswer) &&
                item.options.contains(item.foodName) &&
                !item.options.contains('—'),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _FoodQuestStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _FoodQuestStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _FoodQuestStatus.unavailable;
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

  Future<void> _selectFood(String food) async {
    if (_showResult || _items.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final matchesStored = food == item.correctAnswer;
    setState(() {
      _selectedFood = food;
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
        'food_name': item.foodName,
        'description': item.description,
        'selected': food,
        'correct': item.correctAnswer,
      }, word: item.foodName),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedFood = null;
        _showResult = false;
        _matchesStored = false;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).foodQuest088Title;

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
      case _FoodQuestStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _FoodQuestStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: FoodQuestGame.emptyKey,
            title: l10n.foodQuest088UnderReview,
            whatHappened: l10n.foodQuest088EmptyWhat,
            why: l10n.foodQuest088EmptyWhy,
            whatToDo: l10n.foodQuest088EmptyNext,
            actionLabel: l10n.foodQuest088Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _FoodQuestStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: FoodQuestGame.unavailableKey,
            whatHappened: l10n.foodQuest088UnavailableWhat,
            why: l10n.foodQuest088UnavailableWhy,
            whatToDo: l10n.foodQuest088UnavailableNext,
            actionLabel: l10n.foodQuest088Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _FoodQuestStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.foodQuest088Progress(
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
                _buildDescriptionCard(item),
                SizedBox(height: 16.h),
                Text(
                  l10n.foodQuest088SelectFood,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                _buildOptions(item),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _matchesStored
                        ? l10n.foodQuest088MatchesStored
                        : l10n.foodQuest088DoesNotMatchStored(
                            item.correctAnswer,
                          ),
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    key: _currentIndex < _items.length - 1
                        ? null
                        : FoodQuestGame.finishKey,
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _items.length - 1
                          ? l10n.foodQuest088Next
                          : l10n.foodQuest088Finish,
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

  Widget _buildDescriptionCard(FoodQuestReviewedItem item) {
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
            l10nOf(context).foodQuest088ReadPrompt,
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            item.description,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOptions(FoodQuestReviewedItem item) {
    return Column(
      children: [
        for (final food in item.options)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _FoodOptionCard(
              key: FoodQuestGame.optionKey(food),
              label: food,
              selected: _selectedFood == food,
              showResult: _showResult,
              isCorrectChoice: food == item.correctAnswer,
              onTap: () => _selectFood(food),
            ),
          ),
      ],
    );
  }
}

class _FoodOptionCard extends StatelessWidget {
  const _FoodOptionCard({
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

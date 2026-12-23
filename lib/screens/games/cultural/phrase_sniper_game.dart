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
const Set<String> kPhraseSniperReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Phrase Sniper may play. Other reviewed packs are ignored.
const Set<String> kPhraseSniperItemKinds = {
  'phrase_sniper',
  'phrase-sniper',
  'phrasesniper',
  'phrase_sniper_item',
  'phrase-sniper-item',
  'phrase_sniper_round',
  'phrase-sniper-round',
};

/// Asset folders that may hold reviewed Phrase Sniper packs.
const List<String> kPhraseSniperReviewedAssetFolders = [
  'assets/data/phrase_sniper',
  'assets/data/phrase-sniper',
  'assets/data/phrasesniper',
];

/// One reviewed Phrase Sniper round. Phrase, translation options, and the
/// correct translation come from stored data.
class PhraseSniperReviewedItem {
  const PhraseSniperReviewedItem({
    required this.id,
    required this.phrase,
    required this.translationOptions,
    required this.correctTranslation,
  });

  final String id;
  final String phrase;
  final List<String> translationOptions;
  final String correctTranslation;
}

/// Maps a Play language slug or name to pack file codes.
List<String> phraseSniperAssetCodes(String language) {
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

/// Parses reviewed Phrase Sniper items. Unreviewed rows are skipped.
///
/// Does not invent phrases, translations, options, scores, or accuracy
/// percents.
List<PhraseSniperReviewedItem> parsePhraseSniperReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = phraseSniperAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <PhraseSniperReviewedItem>[];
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
  collect(decoded['phrase_sniper_rounds']);
  return rows;
}

PhraseSniperReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kPhraseSniperItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(row, fallbackId: '${row['id'] ?? 'phrase_sniper'}');
}

PhraseSniperReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final phrase = _firstNonEmpty([
    row['phrase'],
    row['target_phrase'],
    row['targetPhrase'],
    row['prompt'],
    row['source_phrase'],
    row['sourcePhrase'],
  ]);
  if (phrase == null) return null;

  final translationOptions = _storedTranslationOptions(row);
  if (translationOptions == null) return null;

  final correctTranslation = _firstNonEmpty([
    row['correct_translation'],
    row['correctTranslation'],
    row['translation'],
    row['correct'],
  ]);
  if (correctTranslation == null) return null;
  if (!translationOptions.contains(correctTranslation)) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return PhraseSniperReviewedItem(
    id: id,
    phrase: phrase,
    translationOptions: List<String>.unmodifiable(translationOptions),
    correctTranslation: correctTranslation,
  );
}

/// Returns stored translation options. Missing, empty, or padded lists are
/// rejected.
List<String>? _storedTranslationOptions(Map<String, dynamic> row) {
  final candidates = [
    row['translation_options'],
    row['translationOptions'],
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
        kPhraseSniperReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kPhraseSniperReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed Phrase Sniper packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed bundled PhraseSniper
/// rows, Polie-generated content, fallback phrases, and padded options
/// are not read.
Future<List<PhraseSniperReviewedItem>> loadPhraseSniperReviewedItems(
  String language,
) async {
  final items = <PhraseSniperReviewedItem>[];
  final codes = phraseSniperAssetCodes(language);
  for (final folder in kPhraseSniperReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parsePhraseSniperReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// Phrase Sniper (F-091 / P-161).
///
/// Live play uses expert-reviewed Phrase Sniper packs only, each with a
/// stored phrase, stored correct translation, and stored translation
/// options. Unreviewed bundled rows, Polie-generated content, fallback
/// phrases, padded options, invented scores, and invented accuracy
/// percents are not shown.
class PhraseSniperGame extends BaseGameScreen {
  const PhraseSniperGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<PhraseSniperReviewedItem>> Function(String language)?
  reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('phrase-sniper-empty');
  static const Key unavailableKey = ValueKey<String>(
    'phrase-sniper-unavailable',
  );
  static const Key finishKey = ValueKey<String>('phrase-sniper-finish');

  static Key optionKey(String translation) =>
      ValueKey<String>('phrase-sniper-option-$translation');

  @override
  GameType getGameType() => GameType.phraseSniper;

  @override
  ConsumerState<PhraseSniperGame> createState() => _PhraseSniperGameState();
}

enum _PhraseSniperStatus { loading, empty, unavailable, ready }

class _PhraseSniperGameState extends BaseGameScreenState<PhraseSniperGame> {
  List<PhraseSniperReviewedItem> _items = [];
  int _currentIndex = 0;
  bool _showResult = false;
  bool _matchesStored = false;
  String? _selectedTranslation;
  _PhraseSniperStatus _status = _PhraseSniperStatus.loading;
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
    _selectedTranslation = null;
    _status = _PhraseSniperStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadPhraseSniperReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.phrase.trim().isNotEmpty &&
                item.correctTranslation.trim().isNotEmpty &&
                item.translationOptions.any(
                  (option) => option.trim().isNotEmpty,
                ) &&
                item.translationOptions.contains(item.correctTranslation),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _PhraseSniperStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _PhraseSniperStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _PhraseSniperStatus.unavailable;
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

  Future<void> _selectTranslation(String translation) async {
    if (_showResult || _items.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final matchesStored = translation == item.correctTranslation;
    setState(() {
      _selectedTranslation = translation;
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
        'phrase': item.phrase,
        'translation': translation,
        'correctTranslation': item.correctTranslation,
      }, word: item.phrase),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _showResult = false;
        _matchesStored = false;
        _selectedTranslation = null;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).phraseSniper091Title;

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
      case _PhraseSniperStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _PhraseSniperStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: PhraseSniperGame.emptyKey,
            title: l10n.phraseSniper091UnderReview,
            whatHappened: l10n.phraseSniper091EmptyWhat,
            why: l10n.phraseSniper091EmptyWhy,
            whatToDo: l10n.phraseSniper091EmptyNext,
            actionLabel: l10n.phraseSniper091Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _PhraseSniperStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: PhraseSniperGame.unavailableKey,
            whatHappened: l10n.phraseSniper091UnavailableWhat,
            why: l10n.phraseSniper091UnavailableWhy,
            whatToDo: l10n.phraseSniper091UnavailableNext,
            actionLabel: l10n.phraseSniper091Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _PhraseSniperStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.phraseSniper091Progress(_currentIndex + 1, _items.length),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPhraseCard(item),
                SizedBox(height: 16.h),
                Text(
                  l10n.phraseSniper091Prompt,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                ...item.translationOptions.map(_buildOption),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _matchesStored
                        ? l10n.phraseSniper091MatchesStored
                        : l10n.phraseSniper091DoesNotMatchStored,
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    key: _currentIndex < _items.length - 1
                        ? null
                        : PhraseSniperGame.finishKey,
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _items.length - 1
                          ? l10n.phraseSniper091Next
                          : l10n.phraseSniper091Finish,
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

  Widget _buildPhraseCard(PhraseSniperReviewedItem item) {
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
            l10n.phraseSniper091PhraseLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.phrase,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOption(String translation) {
    final isSelected = _selectedTranslation == translation;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: FilledButton(
        key: PhraseSniperGame.optionKey(translation),
        onPressed: _showResult ? null : () => _selectTranslation(translation),
        style: isSelected
            ? FilledButton.styleFrom(backgroundColor: ModernGriotColors.surface)
            : null,
        child: Text(translation),
      ),
    );
  }
}

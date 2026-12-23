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
const Set<String> kTongueTwisterReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Tongue Twister Race may play. Other reviewed packs are ignored.
const Set<String> kTongueTwisterItemKinds = {
  'tongue_twister',
  'tongue-twister',
  'tonguetwister',
  'tongue_twister_item',
  'tongue-twister-item',
  'tongue_twister_round',
  'tongue-twister-round',
  'rapid_tongue_twister_race',
  'rapid-tongue-twister-race',
};

/// Asset folders that may hold reviewed Tongue Twister packs.
const List<String> kTongueTwisterReviewedAssetFolders = [
  'assets/data/tongue_twister',
  'assets/data/tongue-twister',
  'assets/data/tonguetwister',
];

/// One reviewed Tongue Twister round. Twister text and pronunciation guide
/// come from stored data.
class TongueTwisterReviewedItem {
  const TongueTwisterReviewedItem({
    required this.id,
    required this.twister,
    required this.pronunciationGuide,
  });

  final String id;
  final String twister;
  final String pronunciationGuide;
}

/// Maps a Play language slug or name to pack file codes.
List<String> tongueTwisterAssetCodes(String language) {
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

/// Parses reviewed Tongue Twister items. Unreviewed rows are skipped.
///
/// Does not invent twisters, pronunciation guides, scores, or accuracy
/// percents.
List<TongueTwisterReviewedItem> parseTongueTwisterReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = tongueTwisterAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <TongueTwisterReviewedItem>[];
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
  collect(decoded['twisters']);
  collect(decoded['tongue_twisters']);
  collect(decoded['tongue_twister_rounds']);
  return rows;
}

TongueTwisterReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kTongueTwisterItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(row, fallbackId: '${row['id'] ?? 'tongue_twister'}');
}

TongueTwisterReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final twister = _firstNonEmpty([
    row['twister'],
    row['tongue_twister'],
    row['tongueTwister'],
    row['phrase'],
    row['text'],
  ]);
  if (twister == null) return null;

  final pronunciationGuide = _firstNonEmpty([
    row['pronunciation_guide'],
    row['pronunciationGuide'],
    row['pronunciation'],
    row['guide'],
  ]);
  if (pronunciationGuide == null) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return TongueTwisterReviewedItem(
    id: id,
    twister: twister,
    pronunciationGuide: pronunciationGuide,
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
        kTongueTwisterReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kTongueTwisterReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed Tongue Twister packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed bundled proverb rows,
/// Polie-generated content, fallback twisters, and fallback pronunciation
/// guides are not read.
Future<List<TongueTwisterReviewedItem>> loadTongueTwisterReviewedItems(
  String language,
) async {
  final items = <TongueTwisterReviewedItem>[];
  final codes = tongueTwisterAssetCodes(language);
  for (final folder in kTongueTwisterReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseTongueTwisterReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// Tongue Twister Race (F-094 / P-164).
///
/// Live play uses expert-reviewed Tongue Twister packs only, each with a
/// stored twister and stored pronunciation guide. Unreviewed bundled proverb
/// rows, Polie-generated content, fallback twisters, fallback guides,
/// invented scores, and invented accuracy percents are not shown.
class TongueTwisterGame extends BaseGameScreen {
  const TongueTwisterGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
  });

  final Future<List<TongueTwisterReviewedItem>> Function(String language)?
  reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('tongue-twister-empty');
  static const Key unavailableKey = ValueKey<String>(
    'tongue-twister-unavailable',
  );
  static const Key finishKey = ValueKey<String>('tongue-twister-finish');
  static const Key completeKey = ValueKey<String>('tongue-twister-complete');
  static const Key nextKey = ValueKey<String>('tongue-twister-next');

  @override
  GameType getGameType() => GameType.rapidTongueTwisterRace;

  @override
  ConsumerState<TongueTwisterGame> createState() => _TongueTwisterGameState();
}

enum _TongueTwisterStatus { loading, empty, unavailable, ready }

class _TongueTwisterGameState extends BaseGameScreenState<TongueTwisterGame> {
  List<TongueTwisterReviewedItem> _items = [];
  int _currentIndex = 0;
  bool _markedComplete = false;
  _TongueTwisterStatus _status = _TongueTwisterStatus.loading;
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
    _markedComplete = false;
    _status = _TongueTwisterStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadTongueTwisterReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.twister.trim().isNotEmpty &&
                item.pronunciationGuide.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _TongueTwisterStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _TongueTwisterStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _TongueTwisterStatus.unavailable;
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

  Future<void> _markComplete() async {
    if (_markedComplete || _items.isEmpty) return;

    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    setState(() {
      _markedComplete = true;
    });

    final started = _roundStartedAt ?? startTime;
    final durationMs = started == null
        ? 0
        : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: item.id,
      result: GameResult.correct,
      durationMs: durationMs,
      feedback: turnFeedbackWithWord({
        'twister': item.twister,
        'pronunciationGuide': item.pronunciationGuide,
      }, word: item.twister),
      userAction: 'marked_complete',
    );
  }

  Future<void> _advanceAfterComplete() async {
    if (!_markedComplete) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _markedComplete = false;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).tongueTwister094Title;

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
      case _TongueTwisterStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _TongueTwisterStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: TongueTwisterGame.emptyKey,
            title: l10n.tongueTwister094UnderReview,
            whatHappened: l10n.tongueTwister094EmptyWhat,
            why: l10n.tongueTwister094EmptyWhy,
            whatToDo: l10n.tongueTwister094EmptyNext,
            actionLabel: l10n.tongueTwister094Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _TongueTwisterStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: TongueTwisterGame.unavailableKey,
            whatHappened: l10n.tongueTwister094UnavailableWhat,
            why: l10n.tongueTwister094UnavailableWhy,
            whatToDo: l10n.tongueTwister094UnavailableNext,
            actionLabel: l10n.tongueTwister094Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _TongueTwisterStatus.ready:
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
            l10n.tongueTwister094Progress(_currentIndex + 1, _items.length),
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
                  l10n.tongueTwister094Prompt,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                FilledButton(
                  key: TongueTwisterGame.completeKey,
                  onPressed: _markedComplete ? null : _markComplete,
                  child: Text(l10n.tongueTwister094Complete),
                ),
                if (_markedComplete) ...[
                  SizedBox(height: 16.h),
                  Text(
                    l10n.tongueTwister094MarkedComplete,
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    key: isLast
                        ? TongueTwisterGame.finishKey
                        : TongueTwisterGame.nextKey,
                    onPressed: _advanceAfterComplete,
                    child: Text(
                      isLast
                          ? l10n.tongueTwister094Finish
                          : l10n.tongueTwister094Next,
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

  Widget _buildChallengeCard(TongueTwisterReviewedItem item) {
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
            l10n.tongueTwister094TwisterLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.twister,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.tongueTwister094GuideLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.pronunciationGuide,
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

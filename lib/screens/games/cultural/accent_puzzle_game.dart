import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../../models/game/game_session_model.dart';
import '../../../utils/modern_griot_design_system.dart';
import '../base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kAccentPuzzleReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Accent Puzzle may play. Other reviewed packs are ignored.
const Set<String> kAccentPuzzleItemKinds = {
  'accent',
  'accent_puzzle',
  'accent-puzzle',
  'accent_decoding',
  'accent-decoding',
  'accent_decoding_puzzle',
  'regional_accent',
};

/// Asset folders that may hold reviewed accent packs.
const List<String> kAccentPuzzleReviewedAssetFolders = [
  'assets/data/accent',
  'assets/data/accents',
  'assets/data/accent_puzzle',
  'assets/data/accent_decoding',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed accent puzzle. Phrase, regions, and audio come from stored data.
class AccentPuzzleReviewedItem {
  const AccentPuzzleReviewedItem({
    required this.id,
    required this.targetPhrase,
    required this.regionOptions,
    required this.correctRegion,
    required this.audioPath,
  });

  final String id;
  final String targetPhrase;
  final List<String> regionOptions;
  final String correctRegion;
  final String audioPath;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool accentPuzzleHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> accentPuzzleAssetCodes(String language) {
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

/// Parses reviewed accent puzzles. Unreviewed rows are skipped.
///
/// Does not invent words, regions, scores, or audio.
List<AccentPuzzleReviewedItem> parseAccentPuzzleReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = accentPuzzleAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <AccentPuzzleReviewedItem>[];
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
  collect(decoded['puzzles']);
  collect(decoded['accents']);
  collect(decoded['rounds']);
  return rows;
}

AccentPuzzleReviewedItem? _itemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kAccentPuzzleItemKinds.contains(kind)) return null;

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(row, fallbackId: '${row['id'] ?? 'accent'}');
}

AccentPuzzleReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final phrase = _firstNonEmpty([
    row['target_phrase'],
    row['targetPhrase'],
    row['phrase'],
    row['prompt'],
    row['text'],
    row['word'],
  ]);
  if (phrase == null) return null;

  final regions = _stringList(
    row['region_options'] ??
        row['regionOptions'] ??
        row['regions'] ??
        row['options'] ??
        row['choices'],
  );
  if (regions.length < 2) return null;

  final correct = _firstNonEmpty([
        row['correct_region'],
        row['correctRegion'],
        row['correct'],
        row['region'],
      ]) ??
      _correctFromIndexedChoices(row, regions);
  if (correct == null || !regions.contains(correct)) return null;

  final audio = _recordingPathFromRow(row);
  if (audio == null || !accentPuzzleHasRealAudio(audio)) return null;

  return AccentPuzzleReviewedItem(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : fallbackId,
    targetPhrase: phrase,
    regionOptions: List<String>.unmodifiable(regions),
    correctRegion: correct,
    audioPath: audio,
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
        kAccentPuzzleReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kAccentPuzzleReviewedMarkers.contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return false;
}

String? _recordingPathFromRow(Map<String, dynamic> row) {
  final audio = row['audio'];
  if (audio is Map<String, dynamic>) {
    final kind = (audio['kind'] as String? ?? audio['type'] as String? ?? '')
        .trim()
        .toLowerCase();
    if (_kSyntheticAudioKinds.contains(kind) || kind.contains('tts')) {
      return null;
    }
    return _firstNonEmpty([
      audio['uri'],
      audio['path'],
      audio['url'],
      audio['audio_path'],
    ]);
  }
  return _firstNonEmpty([
    row['audio_path'],
    row['audioPath'],
    row['audio'],
    row['recording'],
    row['recording_path'],
  ]);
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
        entry['region'],
        entry['name'],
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

/// Loads reviewed accent packs already in the asset bundle.
///
/// Missing packs return an empty list. WordMatch bundled words, Polie-generated
/// puzzles, fallback words, invented regions, and unreviewed cards are not read.
Future<List<AccentPuzzleReviewedItem>> loadAccentPuzzleReviewedItems(
  String language,
) async {
  final items = <AccentPuzzleReviewedItem>[];
  final codes = accentPuzzleAssetCodes(language);
  for (final folder in kAccentPuzzleReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseAccentPuzzleReviewedItemsFromJson(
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

/// Accent Decoding Puzzle (F-083 / P-153).
///
/// Live play uses expert-reviewed accent puzzles only, each with a stored
/// target phrase, stored regional options, stored correct region, and a real
/// recording. WordMatch bundled words, Polie-generated puzzles, fallback
/// words, invented regions, fallback-tagged cards, universal-fallback,
/// language-words, unreviewed availableCards, invented accuracy percents, and
/// TTS-as-recording are not shown. Multi-accent listening elevation and
/// learner-model writeback stay remaining work.
class AccentPuzzleGame extends BaseGameScreen {
  const AccentPuzzleGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.playItemAudio,
  });

  final Future<List<AccentPuzzleReviewedItem>> Function(String language)?
      reviewedItemsResolver;
  final Future<void> Function(String audioPath)? playItemAudio;

  static const Key emptyKey = ValueKey<String>('accent-puzzle-empty');
  static const Key unavailableKey =
      ValueKey<String>('accent-puzzle-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('accent-puzzle-audio-missing');
  static const Key retryKey = ValueKey<String>('accent-puzzle-retry');
  static const Key playAudioKey = ValueKey<String>('accent-puzzle-play-audio');

  @override
  GameType getGameType() => GameType.accentDecodingPuzzle;

  @override
  ConsumerState<AccentPuzzleGame> createState() => _AccentPuzzleGameState();
}

enum _AccentPuzzleStatus { loading, empty, unavailable, ready }

class _AccentPuzzleGameState extends BaseGameScreenState<AccentPuzzleGame> {
  List<AccentPuzzleReviewedItem> _items = [];
  int _currentIndex = 0;
  String? _selectedRegion;
  bool _showResult = false;
  bool _isCorrect = false;
  _AccentPuzzleStatus _status = _AccentPuzzleStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _loadRound() async {
    _currentIndex = 0;
    _selectedRegion = null;
    _showResult = false;
    _isCorrect = false;
    _audioNotice = null;
    _status = _AccentPuzzleStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadAccentPuzzleReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.targetPhrase.trim().isNotEmpty &&
                item.regionOptions.length >= 2 &&
                item.regionOptions.contains(item.correctRegion) &&
                accentPuzzleHasRealAudio(item.audioPath),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _AccentPuzzleStatus.empty;
          _items = [];
          _audioNotice = l10nOf(context).accentPuzzle083AudioMissing;
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _AccentPuzzleStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _AccentPuzzleStatus.unavailable;
        _items = [];
        _audioNotice = l10nOf(context).accentPuzzle083AudioMissing;
      });
    }
  }

  void _prepareCurrentItem() {
    if (_items.isEmpty) return;
    final item = _items[_currentIndex];
    _roundStartedAt = DateTime.now();
    _audioNotice = accentPuzzleHasRealAudio(item.audioPath)
        ? null
        : l10nOf(context).accentPuzzle083AudioMissing;
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _AccentPuzzleStatus.ready || _items.isEmpty) return;
    final path = _items[_currentIndex].audioPath.trim();
    if (path.isEmpty || !accentPuzzleHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).accentPuzzle083AudioMissing;
      });
      return;
    }

    try {
      final custom = widget.playItemAudio;
      if (custom != null) {
        await custom(path);
      } else {
        await _playResolvedAudio(path);
      }
      if (!mounted) return;
      setState(() => _audioNotice = null);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).accentPuzzle083AudioMissing;
      });
    }
  }

  Future<void> _playResolvedAudio(String path) async {
    final resolved = resolveMediaUrl(path);
    if (resolved == null || resolved.isEmpty) {
      throw StateError('missing audio');
    }
    final player = _audioPlayer ??= AudioPlayer();
    await player.stop();
    if (resolved.startsWith('assets/')) {
      await player.setAsset(resolved);
    } else if (resolved.startsWith('http://') ||
        resolved.startsWith('https://')) {
      await player.setUrl(resolved);
    } else {
      await player.setFilePath(resolved);
    }
    await player.play();
  }

  Future<void> _selectRegion(String region) async {
    if (_showResult || _items.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final correct = region == item.correctRegion;
    setState(() {
      _selectedRegion = region;
      _isCorrect = correct;
      _showResult = true;
    });

    final started = _roundStartedAt ?? startTime;
    final durationMs =
        started == null ? 0 : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: item.id,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: durationMs,
      confidence: correct ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'phrase': item.targetPhrase,
        'selected': region,
        'correct': item.correctRegion,
      }, word: item.targetPhrase, audioPath: item.audioPath),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedRegion = null;
        _showResult = false;
        _isCorrect = false;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).accentPuzzle083Title;

  Widget _statusScaffold({required Widget child}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  Widget _audioMissingBanner(String message) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text(
        message,
        key: AccentPuzzleGame.audioMissingKey,
        style: ModernGriotTypography.bodySmall(context: context),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _AccentPuzzleStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _AccentPuzzleStatus.empty:
        return Column(
          children: [
            _audioMissingBanner(l10n.accentPuzzle083AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingEmptyState(
                  key: AccentPuzzleGame.emptyKey,
                  title: l10n.accentPuzzle083UnderReview,
                  whatHappened: l10n.accentPuzzle083EmptyWhat,
                  why: l10n.accentPuzzle083EmptyWhy,
                  whatToDo: l10n.accentPuzzle083EmptyNext,
                  actionLabel: l10n.accentPuzzle083Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _AccentPuzzleStatus.unavailable:
        return Column(
          children: [
            _audioMissingBanner(l10n.accentPuzzle083AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingErrorState(
                  key: AccentPuzzleGame.unavailableKey,
                  whatHappened: l10n.accentPuzzle083UnavailableWhat,
                  why: l10n.accentPuzzle083UnavailableWhy,
                  whatToDo: l10n.accentPuzzle083UnavailableNext,
                  actionLabel: l10n.accentPuzzle083Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _AccentPuzzleStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.accentPuzzle083Progress(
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
                _buildPhraseCard(item),
                SizedBox(height: 16.h),
                if (_audioNotice != null) ...[
                  Text(
                    _audioNotice!,
                    key: AccentPuzzleGame.audioMissingKey,
                    style: ModernGriotTypography.bodySmall(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: AccentPuzzleGame.playAudioKey,
                    onPressed: () => _playCurrentAudio(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.accentPuzzle083PlayAudio),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  l10n.accentPuzzle083SelectRegion,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                _buildRegions(item),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _isCorrect
                        ? l10n.accentPuzzle083Correct
                        : l10n.accentPuzzle083WrongFeedback(item.correctRegion),
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _items.length - 1
                          ? l10n.accentPuzzle083Next
                          : l10n.accentPuzzle083Finish,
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

  Widget _buildPhraseCard(AccentPuzzleReviewedItem item) {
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
            l10nOf(context).accentPuzzle083ListenPrompt,
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            item.targetPhrase,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRegions(AccentPuzzleReviewedItem item) {
    return Column(
      children: [
        for (final region in item.regionOptions)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _RegionCard(
              label: region,
              selected: _selectedRegion == region,
              showResult: _showResult,
              isCorrectChoice: region == item.correctRegion,
              onTap: () => _selectRegion(region),
            ),
          ),
      ],
    );
  }
}

class _RegionCard extends StatelessWidget {
  const _RegionCard({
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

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
const Set<String> kFlashcardSafariReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Flashcard Safari may play. Other reviewed packs are ignored.
const Set<String> kFlashcardSafariItemKinds = {
  'flashcard_safari',
  'flashcard-safari',
  'flashcardsafari',
  'safari',
  'safari_card',
  'safari-card',
};

/// Asset folders that may hold reviewed Flashcard Safari packs.
const List<String> kFlashcardSafariReviewedAssetFolders = [
  'assets/data/flashcard_safari',
  'assets/data/flashcard-safari',
  'assets/data/safari',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed Flashcard Safari card. Word, translation options, correct
/// translation, and audio come from stored data.
class FlashcardSafariReviewedCard {
  const FlashcardSafariReviewedCard({
    required this.id,
    required this.word,
    required this.translationOptions,
    required this.correctTranslation,
    required this.audioPath,
  });

  final String id;
  final String word;
  final List<String> translationOptions;
  final String correctTranslation;
  final String audioPath;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool flashcardSafariHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> flashcardSafariAssetCodes(String language) {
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

/// Parses reviewed Flashcard Safari cards. Unreviewed rows are skipped.
///
/// Does not invent words, translations, scores, or audio.
List<FlashcardSafariReviewedCard> parseFlashcardSafariReviewedCardsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = flashcardSafariAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final cards = <FlashcardSafariReviewedCard>[];
  for (final row in _collectRows(decoded)) {
    final card = _cardFromReviewedRow(
      row,
      wanted: wanted,
      codes: codes,
    );
    if (card != null) cards.add(card);
  }
  return cards;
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
  collect(decoded['cards']);
  collect(decoded['words']);
  collect(decoded['rounds']);
  return rows;
}

FlashcardSafariReviewedCard? _cardFromReviewedRow(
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
  if (kind.isNotEmpty && !kFlashcardSafariItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _cardFromFields(
    row,
    fallbackId: '${row['id'] ?? 'flashcard_safari'}',
  );
}

FlashcardSafariReviewedCard? _cardFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final word = _firstNonEmpty([
    row['word'],
    row['term'],
    row['lemma'],
    row['prompt'],
    row['text'],
  ]);
  if (word == null) return null;

  final options = _stringList(
    row['translation_options'] ??
        row['translationOptions'] ??
        row['options'] ??
        row['choices'] ??
        row['translations'],
  );
  if (options.length < 2) return null;
  if (options.any((option) => option == '—')) return null;

  final correct = _firstNonEmpty([
        row['correct_translation'],
        row['correctTranslation'],
        row['correct'],
        row['english_meaning'],
        row['englishMeaning'],
        row['translation'],
      ]) ??
      _correctFromIndexedChoices(row, options);
  if (correct == null || !options.contains(correct)) return null;

  final audio = _recordingPathFromRow(row);
  if (audio == null || !flashcardSafariHasRealAudio(audio)) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return FlashcardSafariReviewedCard(
    id: id,
    word: word,
    translationOptions: List<String>.unmodifiable(options),
    correctTranslation: correct,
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
        kFlashcardSafariReviewedMarkers
            .contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kFlashcardSafariReviewedMarkers
              .contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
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
        entry['translation'],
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

/// Loads reviewed Flashcard Safari packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json
/// FlashcardSafari words, Polie-generated content, fallback words, fallback
/// translations, padded '—' options, fallback-tagged cards, universal-fallback,
/// language-words, and unreviewed availableCards are not read.
Future<List<FlashcardSafariReviewedCard>> loadFlashcardSafariReviewedCards(
  String language,
) async {
  final cards = <FlashcardSafariReviewedCard>[];
  final codes = flashcardSafariAssetCodes(language);
  for (final folder in kFlashcardSafariReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        cards.addAll(
          parseFlashcardSafariReviewedCardsFromJson(
            raw,
            language: language,
          ),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return cards;
}

/// Flashcard Safari (F-087 / P-157).
///
/// Live play uses expert-reviewed Flashcard Safari packs only, each with a
/// stored word, stored translation options, stored correct translation, and a
/// real recording. Unreviewed game_content.json FlashcardSafari words,
/// Polie-generated content, fallback words, fallback translations, padded
/// '—' options, fallback-tagged cards, universal-fallback, language-words,
/// unreviewed availableCards, invented accuracy percents, and TTS-as-recording
/// are not shown. Point & Say camera hunt and learner-model writeback stay
/// remaining work.
class FlashcardSafariGame extends BaseGameScreen {
  const FlashcardSafariGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedCardsResolver,
    this.playCardAudio,
  });

  final Future<List<FlashcardSafariReviewedCard>> Function(String language)?
      reviewedCardsResolver;
  final Future<void> Function(String audioPath)? playCardAudio;

  static const Key emptyKey = ValueKey<String>('flashcard-safari-empty');
  static const Key unavailableKey =
      ValueKey<String>('flashcard-safari-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('flashcard-safari-audio-missing');
  static const Key playAudioKey =
      ValueKey<String>('flashcard-safari-play-audio');

  @override
  GameType getGameType() => GameType.flashcardSafari;

  @override
  ConsumerState<FlashcardSafariGame> createState() =>
      _FlashcardSafariGameState();
}

enum _FlashcardSafariStatus { loading, empty, unavailable, ready }

class _FlashcardSafariGameState
    extends BaseGameScreenState<FlashcardSafariGame> {
  List<FlashcardSafariReviewedCard> _cards = [];
  int _currentIndex = 0;
  String? _selectedTranslation;
  bool _showResult = false;
  bool _matchesStored = false;
  _FlashcardSafariStatus _status = _FlashcardSafariStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _cards.isEmpty ? 1 : _cards.length;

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
    _selectedTranslation = null;
    _showResult = false;
    _matchesStored = false;
    _audioNotice = null;
    _status = _FlashcardSafariStatus.loading;
    _cards = [];

    try {
      final resolver = widget.reviewedCardsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadFlashcardSafariReviewedCards(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.word.trim().isNotEmpty &&
                item.translationOptions.length >= 2 &&
                item.translationOptions.contains(item.correctTranslation) &&
                !item.translationOptions.contains('—') &&
                flashcardSafariHasRealAudio(item.audioPath),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _FlashcardSafariStatus.empty;
          _cards = [];
          _audioNotice = l10nOf(context).flashcardSafari087AudioMissing;
        });
        return;
      }
      setState(() {
        _cards = playable;
        _status = _FlashcardSafariStatus.ready;
      });
      _prepareCurrentCard();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _FlashcardSafariStatus.unavailable;
        _cards = [];
        _audioNotice = l10nOf(context).flashcardSafari087AudioMissing;
      });
    }
  }

  void _prepareCurrentCard() {
    if (_cards.isEmpty) return;
    final item = _cards[_currentIndex];
    _roundStartedAt = DateTime.now();
    _audioNotice = flashcardSafariHasRealAudio(item.audioPath)
        ? null
        : l10nOf(context).flashcardSafari087AudioMissing;
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _FlashcardSafariStatus.ready || _cards.isEmpty) {
      return;
    }
    final path = _cards[_currentIndex].audioPath.trim();
    if (path.isEmpty || !flashcardSafariHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).flashcardSafari087AudioMissing;
      });
      return;
    }

    try {
      final custom = widget.playCardAudio;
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
        _audioNotice = l10nOf(context).flashcardSafari087AudioMissing;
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

  Future<void> _selectTranslation(String translation) async {
    if (_showResult || _cards.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _cards[_currentIndex];
    final matchesStored = translation == item.correctTranslation;
    setState(() {
      _selectedTranslation = translation;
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
      feedback: {
        'word': item.word,
        'selected': translation,
        'correct': item.correctTranslation,
        if (flashcardSafariHasRealAudio(item.audioPath))
          'audio_path': item.audioPath,
      },
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _cards.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedTranslation = null;
        _showResult = false;
        _matchesStored = false;
      });
      _prepareCurrentCard();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).flashcardSafari087Title;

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
        key: FlashcardSafariGame.audioMissingKey,
        style: ModernGriotTypography.bodySmall(context: context),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _FlashcardSafariStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _FlashcardSafariStatus.empty:
        return Column(
          children: [
            _audioMissingBanner(l10n.flashcardSafari087AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingEmptyState(
                  key: FlashcardSafariGame.emptyKey,
                  title: l10n.flashcardSafari087UnderReview,
                  whatHappened: l10n.flashcardSafari087EmptyWhat,
                  why: l10n.flashcardSafari087EmptyWhy,
                  whatToDo: l10n.flashcardSafari087EmptyNext,
                  actionLabel: l10n.flashcardSafari087Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _FlashcardSafariStatus.unavailable:
        return Column(
          children: [
            _audioMissingBanner(l10n.flashcardSafari087AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingErrorState(
                  key: FlashcardSafariGame.unavailableKey,
                  whatHappened: l10n.flashcardSafari087UnavailableWhat,
                  why: l10n.flashcardSafari087UnavailableWhy,
                  whatToDo: l10n.flashcardSafari087UnavailableNext,
                  actionLabel: l10n.flashcardSafari087Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _FlashcardSafariStatus.ready:
        break;
    }

    if (_cards.isEmpty) return const SizedBox.shrink();
    final item = _cards[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.flashcardSafari087Progress(
              _currentIndex + 1,
              _cards.length,
            ),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              children: [
                _buildWordCard(item),
                SizedBox(height: 16.h),
                if (_audioNotice != null) ...[
                  Text(
                    _audioNotice!,
                    key: FlashcardSafariGame.audioMissingKey,
                    style: ModernGriotTypography.bodySmall(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: FlashcardSafariGame.playAudioKey,
                    onPressed: () => _playCurrentAudio(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.flashcardSafari087PlayAudio),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  l10n.flashcardSafari087SelectTranslation,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                _buildTranslations(item),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _matchesStored
                        ? l10n.flashcardSafari087MatchesStored
                        : l10n.flashcardSafari087DoesNotMatchStored(
                            item.correctTranslation,
                          ),
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _cards.length - 1
                          ? l10n.flashcardSafari087Next
                          : l10n.flashcardSafari087Finish,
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

  Widget _buildWordCard(FlashcardSafariReviewedCard item) {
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
            l10nOf(context).flashcardSafari087ListenPrompt,
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            item.word,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTranslations(FlashcardSafariReviewedCard item) {
    return Column(
      children: [
        for (final translation in item.translationOptions)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _TranslationCard(
              label: translation,
              selected: _selectedTranslation == translation,
              showResult: _showResult,
              isCorrectChoice: translation == item.correctTranslation,
              onTap: () => _selectTranslation(translation),
            ),
          ),
      ],
    );
  }
}

class _TranslationCard extends StatelessWidget {
  const _TranslationCard({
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

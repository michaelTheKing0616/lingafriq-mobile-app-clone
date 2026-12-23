import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/widgets/griot/griot_widgets.dart';
import 'package:lingafriq/widgets/game/game_widgets.dart';

import '../../models/game/game_session_model.dart';
import 'base_game_screen.dart';

/// Cap a round so the emoji prompt stays usable on a phone.
const int kEmojiTranslatorMaxItems = 10;

const Set<String> _kFallbackCardTags = {
  'universal-fallback',
  'language-words',
  'fallback',
  'sample',
};

/// One reviewed emoji-to-target-language item used in live play.
class EmojiTranslatorItem {
  const EmojiTranslatorItem({
    required this.id,
    required this.emojis,
    required this.target,
    this.gloss,
    this.audioPath,
  });

  final String id;
  final String emojis;
  final String target;
  final String? gloss;
  final String? audioPath;
}

/// True when [card] is tagged as fallback, sample, or language-words content.
bool emojiTranslatorIsFallbackCard(PhraseCard card) {
  if (card.tags.any(_kFallbackCardTags.contains)) {
    return true;
  }
  final id = card.cardId.toLowerCase();
  return id.contains('fallback') || id.contains('sample');
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool emojiTranslatorHasRealRecording(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Returns a reviewed emoji sequence already stored on [value], or null.
///
/// A mapping must contain emoji and must not contain letters. Topic labels
/// and invented combos are not mappings.
String? emojiTranslatorReviewedMapping(String? value) {
  final raw = value?.trim() ?? '';
  if (raw.isEmpty) {
    return null;
  }
  var hasEmoji = false;
  for (final rune in raw.runes) {
    if (_isLetterRune(rune)) {
      return null;
    }
    if (_isEmojiRune(rune)) {
      hasEmoji = true;
    }
  }
  return hasEmoji ? raw : null;
}

/// Reads a reviewed emoji mapping already carried by [card], if any.
String? emojiTranslatorMappingFromCard(PhraseCard card) {
  if (emojiTranslatorIsFallbackCard(card)) {
    return null;
  }
  for (final tag in card.tags) {
    final mapping = emojiTranslatorReviewedMapping(tag);
    if (mapping != null) {
      return mapping;
    }
  }
  for (final example in card.contextExamples) {
    final mapping = emojiTranslatorReviewedMapping(example);
    if (mapping != null) {
      return mapping;
    }
  }
  return null;
}

/// Selects reviewed emoji items, then learner cards that already carry a
/// reviewed emoji mapping.
///
/// Does not invent emoji combos, English fallback riddles, scores, or audio.
/// Unreviewed bundled game words are ignored.
List<EmojiTranslatorItem> selectEmojiTranslatorItems({
  required List<EmojiTranslatorItem> reviewedItems,
  required List<PhraseCard> loadedCards,
}) {
  final fromReviewed = _itemsFromReviewed(reviewedItems);
  if (fromReviewed.isNotEmpty) {
    return fromReviewed.take(kEmojiTranslatorMaxItems).toList();
  }
  return _itemsFromLoadedCards(loadedCards)
      .take(kEmojiTranslatorMaxItems)
      .toList();
}

List<EmojiTranslatorItem> _itemsFromReviewed(List<EmojiTranslatorItem> items) {
  final seen = <String>{};
  final selected = <EmojiTranslatorItem>[];
  for (final item in items) {
    final emojis = emojiTranslatorReviewedMapping(item.emojis);
    final target = item.target.trim();
    if (emojis == null || target.isEmpty) {
      continue;
    }
    final key = '${emojis.toLowerCase()}|${target.toLowerCase()}';
    if (!seen.add(key)) {
      continue;
    }
    selected.add(
      EmojiTranslatorItem(
        id: item.id,
        emojis: emojis,
        target: target,
        gloss: item.gloss?.trim(),
        audioPath: item.audioPath,
      ),
    );
  }
  return selected;
}

List<EmojiTranslatorItem> _itemsFromLoadedCards(List<PhraseCard> cards) {
  final seen = <String>{};
  final selected = <EmojiTranslatorItem>[];
  for (final card in cards) {
    final emojis = emojiTranslatorMappingFromCard(card);
    final target = card.text.trim();
    if (emojis == null || target.isEmpty) {
      continue;
    }
    if (!seen.add(card.cardId)) {
      continue;
    }
    selected.add(
      EmojiTranslatorItem(
        id: card.cardId,
        emojis: emojis,
        target: target,
        gloss: card.gloss.trim().isEmpty ? null : card.gloss.trim(),
        audioPath: card.audioNativeUrl,
      ),
    );
  }
  return selected;
}

bool _isLetterRune(int rune) {
  return (rune >= 0x41 && rune <= 0x5A) ||
      (rune >= 0x61 && rune <= 0x7A) ||
      (rune >= 0x00C0 && rune <= 0x024F) ||
      (rune >= 0x1E00 && rune <= 0x1EFF);
}

bool _isEmojiRune(int rune) {
  return (rune >= 0x1F300 && rune <= 0x1FAFF) ||
      (rune >= 0x2600 && rune <= 0x27BF) ||
      (rune >= 0x1F1E6 && rune <= 0x1F1FF) ||
      rune == 0x200D ||
      rune == 0xFE0F ||
      rune == 0x20E3;
}

enum _EmojiTranslatorStatus { loading, empty, unavailable, ready }

/// Emoji Translator. Live play uses only reviewed emoji-to-target-language
/// items, or learner cards that already carry a reviewed emoji mapping.
class EmojiTranslatorGame extends BaseGameScreen {
  const EmojiTranslatorGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.loadedCardsResolver,
    this.playItemAudio,
  });

  /// Optional reviewed emoji items for tests. Production has no reviewed pack.
  final List<EmojiTranslatorItem> Function()? reviewedItemsResolver;

  /// Optional card source for tests. Production reads already-loaded cards.
  final List<PhraseCard> Function()? loadedCardsResolver;

  final Future<void> Function(String audioPath)? playItemAudio;

  static const Key emptyKey = ValueKey<String>('emoji-translator-empty');
  static const Key unavailableKey =
      ValueKey<String>('emoji-translator-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('emoji-translator-audio-missing');
  static const Key playAudioKey =
      ValueKey<String>('emoji-translator-play-audio');
  static const Key submitKey = ValueKey<String>('emoji-translator-submit');

  @override
  GameType getGameType() => GameType.emojiTranslator;

  @override
  ConsumerState<EmojiTranslatorGame> createState() =>
      _EmojiTranslatorGameState();
}

class _EmojiTranslatorGameState
    extends BaseGameScreenState<EmojiTranslatorGame> {
  List<EmojiTranslatorItem> _items = [];
  int _currentIndex = 0;
  final TextEditingController _answerController = TextEditingController();
  bool _showResult = false;
  bool _isCorrect = false;
  _EmojiTranslatorStatus _status = _EmojiTranslatorStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  bool _isPlaying = false;

  @override
  int getCardCount() => kEmojiTranslatorMaxItems;

  @override
  bool get requiresPhraseCards => false;

  @override
  String? get shellProgressLabel {
    if (_status != _EmojiTranslatorStatus.ready || _items.isEmpty) {
      return null;
    }
    return l10nOf(context).emojiTranslator076Progress(
      _currentIndex + 1,
      _items.length,
    );
  }

  @override
  void dispose() {
    _answerController.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _status = _EmojiTranslatorStatus.loading;
    _items = [];
    _currentIndex = 0;
    _showResult = false;
    _isCorrect = false;
    _audioNotice = null;
    _answerController.clear();
    try {
      final reviewed = widget.reviewedItemsResolver != null
          ? widget.reviewedItemsResolver!()
          : const <EmojiTranslatorItem>[];
      final loadedCards = widget.loadedCardsResolver != null
          ? widget.loadedCardsResolver!()
          : ref.read(gameProvider.notifier).availableCards;
      final selected = selectEmojiTranslatorItems(
        reviewedItems: reviewed,
        loadedCards: loadedCards,
      );
      if (selected.isEmpty) {
        _status = _EmojiTranslatorStatus.empty;
        if (mounted) {
          setState(() {});
        }
        return;
      }
      _items = selected;
      _status = _EmojiTranslatorStatus.ready;
      _announceCurrentAudio();
      if (mounted) {
        setState(() {});
      }
    } catch (_) {
      _status = _EmojiTranslatorStatus.unavailable;
      _items = [];
      if (mounted) {
        setState(() {});
      }
    }
  }

  EmojiTranslatorItem? get _currentItem =>
      _currentIndex < _items.length ? _items[_currentIndex] : null;

  void _announceCurrentAudio() {
    final item = _currentItem;
    if (item == null) {
      _audioNotice = null;
      return;
    }
    _audioNotice = emojiTranslatorHasRealRecording(item.audioPath)
        ? null
        : l10nOf(context).emojiTranslator076AudioMissing;
  }

  Future<void> _playRecording() async {
    if (_isPlaying) {
      return;
    }
    final item = _currentItem;
    final path = item?.audioPath?.trim();
    if (path == null ||
        path.isEmpty ||
        !emojiTranslatorHasRealRecording(path)) {
      if (!mounted) {
        return;
      }
      setState(() {
        _audioNotice = l10nOf(context).emojiTranslator076AudioMissing;
      });
      return;
    }

    setState(() {
      _isPlaying = true;
    });
    try {
      final play = widget.playItemAudio;
      if (play != null) {
        await play(path);
      } else {
        await _playExistingAudio(path);
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _isPlaying = false;
        _audioNotice = null;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isPlaying = false;
        _audioNotice = l10nOf(context).emojiTranslator076AudioMissing;
      });
    }
  }

  Future<void> _playExistingAudio(String audioPath) async {
    final player = _audioPlayer ??= AudioPlayer();
    final resolved = resolveMediaUrl(audioPath);
    if (resolved == null || resolved.isEmpty) {
      throw StateError('missing audio');
    }
    await player.stop();
    final lower = resolved.toLowerCase();
    if (lower.startsWith('file:') || resolved.startsWith('/')) {
      final filePath =
          lower.startsWith('file:') ? Uri.parse(resolved).toFilePath() : resolved;
      await player.setFilePath(filePath);
    } else if (resolved.startsWith('assets/')) {
      await player.setAsset(resolved);
    } else {
      await player.setUrl(resolved);
    }
    await player.play();
  }

  Future<void> _submitAnswer() async {
    if (_showResult || _answerController.text.trim().isEmpty) {
      return;
    }
    final item = _currentItem;
    if (item == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    final userAnswer = _answerController.text.trim().toLowerCase();
    final correct = userAnswer == item.target.toLowerCase();

    setState(() {
      _showResult = true;
      _isCorrect = correct;
    });

    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    await completeTurn(
      cardId: item.id,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: startTime != null
          ? DateTime.now().difference(startTime!).inMilliseconds
          : 0,
      feedback: turnFeedbackWithWord({'emojis': item.emojis, 'userAnswer': userAnswer}, word: item.target, audioPath: item.audioPath),
    );

    if (!reduceMotion) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    if (!mounted) {
      return;
    }
    _currentIndex++;
    if (_currentIndex >= _items.length) {
      await finishGame();
      return;
    }
    setState(() {
      _showResult = false;
      _answerController.clear();
      _announceCurrentAudio();
    });
  }

  Future<void> _retryLoad() async {
    setLoading(true);
    await _loadRound();
    if (mounted) {
      setLoading(false);
    }
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _EmojiTranslatorStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _EmojiTranslatorStatus.empty:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: LingEmptyState(
            key: EmojiTranslatorGame.emptyKey,
            title: l10n.emojiTranslator076EmptyTitle,
            whatHappened: l10n.emojiTranslator076EmptyWhat,
            why: l10n.emojiTranslator076EmptyWhy,
            whatToDo: l10n.emojiTranslator076EmptyNext,
            actionLabel: l10n.emojiTranslator076Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _retryLoad,
          ),
        );
      case _EmojiTranslatorStatus.unavailable:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: LingErrorState(
            key: EmojiTranslatorGame.unavailableKey,
            whatHappened: l10n.emojiTranslator076UnavailableWhat,
            why: l10n.emojiTranslator076UnavailableWhy,
            whatToDo: l10n.emojiTranslator076UnavailableNext,
            actionLabel: l10n.emojiTranslator076Retry,
            onAction: _retryLoad,
          ),
        );
      case _EmojiTranslatorStatus.ready:
        return _buildRound(context);
    }
  }

  Widget _buildRound(BuildContext context) {
    final item = _currentItem;
    if (item == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final cs = Theme.of(context).colorScheme;
    final l10n = l10nOf(context);
    final hasRecording = emojiTranslatorHasRealRecording(item.audioPath);

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(16.w, 72.h, 16.w, 24.h),
          children: [
            _buildEmojiDisplay(cs, item, l10n.emojiTranslator076DecodePrompt),
            SizedBox(height: 16.h),
            if (_audioNotice != null)
              Text(
                _audioNotice!,
                key: EmojiTranslatorGame.audioMissingKey,
                style: ModernGriotTypography.bodyMedium(
                  context: context,
                  color: ModernGriotColors.onSurfaceVariant,
                ),
              ),
            if (hasRecording) ...[
              SizedBox(height: 12.h),
              TextButton(
                key: EmojiTranslatorGame.playAudioKey,
                onPressed: _isPlaying ? null : _playRecording,
                child: Text(l10n.emojiTranslator076PlayRecording),
              ),
            ],
            SizedBox(height: 20.h),
            _buildInputField(cs, l10n.emojiTranslator076AnswerHint),
            if (_showResult) ...[
              SizedBox(height: 16.h),
              _buildResultBanner(item, l10nOf(context)),
            ],
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GameTopBar(
            onClose: () => (widget.onBack ?? () => Navigator.pop(context))(),
            currentStep: _currentIndex + 1,
            totalSteps: _items.length,
          ),
        ),
      ],
    );
  }

  Widget _buildEmojiDisplay(
    ColorScheme cs,
    EmojiTranslatorItem item,
    String prompt,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 24.w),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: ModernGriotRadius.borderXl,
        border: Border.all(
          color: ModernGriotColors.primaryContainer.withValues(alpha: 0.4),
          width: 2,
        ),
        boxShadow: ModernGriotShadows.md,
      ),
      child: Column(
        children: [
          Text(
            prompt,
            style: ModernGriotTypography.labelLarge(
              context: context,
              color: ModernGriotColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            item.emojis,
            style: TextStyle(fontSize: 56.sp),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(ColorScheme cs, String hintText) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: ModernGriotRadius.borderXl,
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.15),
              ),
            ),
            child: TextField(
              controller: _answerController,
              enabled: !_showResult,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submitAnswer(),
              style: ModernGriotTypography.bodyLarge(context: context),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: ModernGriotTypography.bodyLarge(
                  context: context,
                  color: ModernGriotColors.onSurfaceVariant.withValues(
                    alpha: 0.4,
                  ),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 16.h,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        GestureDetector(
          key: EmojiTranslatorGame.submitKey,
          onTap: _submitAnswer,
          child: Container(
            width: 52.r,
            height: 52.r,
            decoration: BoxDecoration(
              gradient: ModernGriotGradients.signatureGradient,
              shape: BoxShape.circle,
              boxShadow: ModernGriotShadows.fab,
            ),
            child: Icon(
              Icons.send_rounded,
              size: 22.sp,
              color: ModernGriotColors.onPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultBanner(EmojiTranslatorItem item, AppLocalizations l10n) {
    return GriotCard(
      surfaceLevel: 1,
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          Icon(
            _isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: _isCorrect
                ? ModernGriotColors.secondary
                : ModernGriotColors.error,
            size: 28.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              _isCorrect
                  ? l10n.emojiTranslator076Correct
                  : l10n.emojiTranslator076Incorrect(item.target),
              style: ModernGriotTypography.bodyMedium(context: context),
            ),
          ),
        ],
      ),
    );
  }
}

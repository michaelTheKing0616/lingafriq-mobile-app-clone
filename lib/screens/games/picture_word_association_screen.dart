import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/widgets/griot/griot_widgets.dart';

import 'base_game_screen.dart';

/// True when [imageUrl] is a reviewed illustration, not a placeholder or sample.
bool pictureWordHasReviewedIllustration(String? imageUrl) {
  final raw = imageUrl?.trim() ?? '';
  if (raw.isEmpty) {
    return false;
  }
  final lower = raw.toLowerCase();
  if (lower.startsWith('data:')) {
    return false;
  }
  const blocked = <String>[
    'placeholder',
    'sample',
    'generated',
    'dummy',
    'picsum',
    'lorempixel',
    'via.placeholder',
  ];
  for (final token in blocked) {
    if (lower.contains(token)) {
      return false;
    }
  }
  return true;
}

/// Illustration slot for one Picture-Word option.
///
/// Missing or failed reviewed art shows content-under-review. Emoji, icons,
/// and generated sample art are never treated as illustrations.
class PictureWordIllustrationSlot extends StatelessWidget {
  const PictureWordIllustrationSlot({
    super.key,
    required this.imageUrl,
    this.onRetry,
  });

  static const Key underReviewKey =
      ValueKey<String>('picture-word-under-review');
  static const Key illustrationKey =
      ValueKey<String>('picture-word-illustration');

  final String? imageUrl;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    if (!pictureWordHasReviewedIllustration(imageUrl)) {
      return _UnderReviewPanel(l10n: l10n, onRetry: onRetry);
    }
    final resolved = resolveMediaUrl(imageUrl) ?? imageUrl!.trim();
    if (resolved.startsWith('assets/')) {
      return Image.asset(
        resolved,
        key: illustrationKey,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            _UnderReviewPanel(l10n: l10n, onRetry: onRetry),
      );
    }
    return Image.network(
      resolved,
      key: illustrationKey,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          _UnderReviewPanel(l10n: l10n, onRetry: onRetry),
    );
  }
}

class _UnderReviewPanel extends StatelessWidget {
  const _UnderReviewPanel({
    required this.l10n,
    this.onRetry,
  });

  final AppLocalizations l10n;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ColoredBox(
      key: PictureWordIllustrationSlot.underReviewKey,
      color: cs.surfaceContainerHighest,
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.hourglass_empty_rounded,
              size: 28.sp,
              color: cs.onSurfaceVariant,
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.pictureWord060UnderReview,
              style: ModernGriotTypography.titleSmall(
                color: cs.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              l10n.pictureWord060UnderReviewDetail,
              style: ModernGriotTypography.bodySmall(context: context),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: 8.h),
              TextButton(
                onPressed: onRetry,
                child: Text(l10n.tryAgain),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _PictureWordLoadStatus { loading, empty, unavailable, ready }

/// Picture-Word Association — match a foreign word to a reviewed illustration.
class PictureWordGame extends BaseGameScreen {
  const PictureWordGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.cardsResolver,
  });

  /// Optional card source for tests. Production reads [gameProvider] cards.
  final List<PhraseCard> Function()? cardsResolver;

  static const Key emptyKey = ValueKey<String>('picture-word-empty');
  static const Key unavailableKey = ValueKey<String>('picture-word-unavailable');
  static const Key checkKey = ValueKey<String>('picture-word-check');
  static const Key practiceModeKey =
      ValueKey<String>('picture-word-practice-mode');

  @override
  GameType getGameType() => GameType.pictureWordAssociation;

  @override
  ConsumerState<PictureWordGame> createState() => _PictureWordGameState();
}

class _PictureWordGameState extends BaseGameScreenState<PictureWordGame> {
  final List<PhraseCard> _cards = [];
  int _currentIndex = 0;
  int? _selectedOption;
  bool _showResult = false;
  bool _isCorrect = false;
  DateTime? _roundStart;
  List<_ImageOption> _options = [];
  double _shakeOffset = 0;
  _PictureWordLoadStatus _status = _PictureWordLoadStatus.loading;
  int _illustrationEpoch = 0;

  @override
  int getCardCount() => 10;

  @override
  Future<void> onGameInitialized() async {
    await _loadIllustratedCards();
  }

  Future<void> _loadIllustratedCards() async {
    _status = _PictureWordLoadStatus.loading;
    _cards.clear();
    _options = [];
    _currentIndex = 0;
    _selectedOption = null;
    _showResult = false;
    try {
      final resolver = widget.cardsResolver;
      final loaded = resolver != null
          ? resolver()
          : ref.read(gameProvider.notifier).availableCards;
      final playable = <PhraseCard>[];
      for (final card in loaded) {
        if (card.text.trim().isEmpty) {
          continue;
        }
        playable.add(card);
      }
      final illustrated = playable
          .where((card) => pictureWordHasReviewedIllustration(card.imageUrl))
          .toList();
      if (illustrated.length < 4) {
        _status = _PictureWordLoadStatus.empty;
        if (mounted) {
          setState(() {});
        }
        return;
      }
      _cards.addAll(illustrated.take(getCardCount()));
      _status = _PictureWordLoadStatus.ready;
      _prepareRound();
    } catch (_) {
      _status = _PictureWordLoadStatus.unavailable;
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _prepareRound() {
    if (_currentIndex >= _cards.length) {
      finishGame();
      return;
    }

    final card = _cards[_currentIndex];
    final rng = Random();
    final distractors = _cards
        .where((c) => c.cardId != card.cardId)
        .toList()
      ..shuffle(rng);
    final picks = distractors.take(3).toList();
    final all = [card, ...picks]..shuffle(rng);

    _options = all
        .map(
          (c) => _ImageOption(
            cardId: c.cardId,
            imageUrl: c.imageUrl,
            isCorrect: c.cardId == card.cardId,
          ),
        )
        .toList();

    setState(() {
      _selectedOption = null;
      _showResult = false;
      _shakeOffset = 0;
      _roundStart = DateTime.now();
    });
  }

  void _selectOption(int index) {
    if (_showResult) {
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _selectedOption = index);
  }

  Future<void> _checkSelection() async {
    if (_selectedOption == null || _showResult) {
      return;
    }

    final correct = _options[_selectedOption!].isCorrect;
    HapticFeedback.mediumImpact();

    setState(() {
      _showResult = true;
      _isCorrect = correct;
    });

    if (!correct) {
      await _runShake();
    }

    final ms = _roundStart != null
        ? DateTime.now().difference(_roundStart!).inMilliseconds
        : 0;

    final canContinue = await completeTurn(
      cardId: _cards[_currentIndex].cardId,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: ms,
      confidence: correct ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'selected': _options[_selectedOption!].cardId,
        'correct': _cards[_currentIndex].cardId,
        'round': _currentIndex + 1,
      }, word: _cards[_currentIndex].text, audioPath: _cards[_currentIndex].audioNativeUrl),
    );
    if (!canContinue) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) {
      return;
    }
    _currentIndex++;
    _prepareRound();
  }

  Future<void> _runShake() async {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      return;
    }
    for (var i = 0; i < 3; i++) {
      if (!mounted) {
        return;
      }
      setState(() => _shakeOffset = 8);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (!mounted) {
        return;
      }
      setState(() => _shakeOffset = -8);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    if (mounted) {
      setState(() => _shakeOffset = 0);
    }
  }

  Future<void> _retryLoad() async {
    setLoading(true);
    await _loadIllustratedCards();
    if (mounted) {
      setLoading(false);
    }
  }

  void _retryIllustration() {
    setState(() => _illustrationEpoch++);
  }

  @override
  String? get appBarTitle {
    if (_status != _PictureWordLoadStatus.ready || _cards.isEmpty) {
      return null;
    }
    return l10nOf(context).pictureWord060Progress(
      _currentIndex + 1,
      _cards.length,
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _PictureWordLoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _PictureWordLoadStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingEmptyState(
              key: PictureWordGame.emptyKey,
              title: l10n.pictureWord060EmptyTitle,
              whatHappened: l10n.pictureWord060EmptyWhat,
              why: l10n.pictureWord060EmptyWhy,
              whatToDo: l10n.pictureWord060EmptyNext,
              actionLabel: l10n.tryAgain,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _retryLoad,
            ),
          ),
        );
      case _PictureWordLoadStatus.unavailable:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingErrorState(
              key: PictureWordGame.unavailableKey,
              whatHappened: l10n.pictureWord060UnavailableWhat,
              why: l10n.pictureWord060UnavailableWhy,
              whatToDo: l10n.pictureWord060UnavailableNext,
              actionLabel: l10n.tryAgain,
              onAction: _retryLoad,
            ),
          ),
        );
      case _PictureWordLoadStatus.ready:
        return _buildRound(context, l10n);
    }
  }

  Widget _buildRound(BuildContext context, AppLocalizations l10n) {
    if (_cards.isEmpty || _currentIndex >= _cards.length) {
      return const Center(child: CircularProgressIndicator());
    }

    final cs = Theme.of(context).colorScheme;
    final card = _cards[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
          child: GriotGlassPanel(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            child: Text(
              l10n.pictureWord060PracticeMode,
              key: PictureWordGame.practiceModeKey,
              style: ModernGriotTypography.labelMedium(
                context: context,
                color: cs.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 24.w),
          child: Column(
            children: [
              Text(
                card.text,
                style: ModernGriotTypography.displaySmall(context: context),
                textAlign: TextAlign.center,
              ),
              if (card.ipa != null) ...[
                SizedBox(height: 4.h),
                Text(
                  '/${card.ipa!}/',
                  style: ModernGriotTypography.bodySmall(context: context),
                ),
              ],
            ],
          ),
        ),
        if (_showResult)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isCorrect
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: _isCorrect
                      ? ModernGriotColors.secondary
                      : ModernGriotColors.error,
                  size: 20.sp,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    _isCorrect
                        ? l10n.pictureWord060Correct
                        : l10n.pictureWord060Incorrect,
                    style: ModernGriotTypography.labelLarge(
                      context: context,
                      color: _isCorrect
                          ? ModernGriotColors.secondary
                          : ModernGriotColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Transform.translate(
              offset: Offset(_shakeOffset, 0),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: 0.92,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(
                  _options.length.clamp(0, 4),
                  _buildImageCard,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 20.h),
          child: GriotGradientButton(
            key: PictureWordGame.checkKey,
            label: l10n.pictureWord060Check,
            icon: Icons.check_rounded,
            onPressed: _showResult
                ? null
                : (_selectedOption != null ? _checkSelection : null),
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(int i) {
    final option = _options[i];
    final selected = _selectedOption == i;
    final correct = _showResult && option.isCorrect;
    final wrong = _showResult && selected && !option.isCorrect;

    Color borderColor = Colors.transparent;
    double bw = 2;
    if (selected && !_showResult) {
      borderColor = ModernGriotColors.primary;
      bw = 3;
    } else if (correct) {
      borderColor = ModernGriotColors.secondary;
      bw = 3;
    } else if (wrong) {
      borderColor = ModernGriotColors.error;
      bw = 3;
    }

    return GestureDetector(
      onTap: _showResult ? null : () => _selectOption(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: ModernGriotRadius.borderXl,
          border: Border.all(color: borderColor, width: bw),
          boxShadow: selected ? ModernGriotShadows.md : ModernGriotShadows.sm,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(ModernGriotRadius.xl - bw),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PictureWordIllustrationSlot(
                key: ValueKey<String>(
                  '${option.cardId}-$_illustrationEpoch',
                ),
                imageUrl: option.imageUrl,
                onRetry: _retryIllustration,
              ),
              if (correct)
                Container(
                  color: ModernGriotColors.secondary.withAlpha(50),
                  child: Center(
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 48.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (wrong)
                Container(
                  color: ModernGriotColors.error.withAlpha(50),
                  child: Center(
                    child: Icon(
                      Icons.cancel_rounded,
                      size: 48.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageOption {
  final String cardId;
  final String? imageUrl;
  final bool isCorrect;

  const _ImageOption({
    required this.cardId,
    required this.imageUrl,
    required this.isCorrect,
  });
}

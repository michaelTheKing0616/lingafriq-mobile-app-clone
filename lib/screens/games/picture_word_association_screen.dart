import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/services/voice/audio_recording_service.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/widgets/griot/griot_widgets.dart';

import 'base_game_screen.dart';
import 'picture_word_say_it.dart';

export 'picture_word_say_it.dart';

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
        child: _FitInSlot(
          child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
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
      ),
    );
  }
}

/// Shrinks [child] only when a small grid cell cannot hold it.
class _FitInSlot extends StatelessWidget {
  const _FitInSlot({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedHeight || !box.hasBoundedWidth) {
          return Center(child: child);
        }
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(width: box.maxWidth, child: child),
          ),
        );
      },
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
    this.sayItScorerGate,
    this.sayItScorer,
    this.sayItRecordStart,
    this.sayItRecordStop,
  });

  /// Optional card source for tests. Production reads [gameProvider] cards.
  final List<PhraseCard> Function()? cardsResolver;

  /// Release gate for the say-it bonus. Defaults to the closed GameKit gate.
  final PictureWordScorerGate? sayItScorerGate;

  /// Test hooks for the say-it bonus. Production records with the mic and
  /// posts to the server utterance scorer while the gate is live.
  final PictureWordSayItScorer? sayItScorer;
  final PictureWordSayItRecorder? sayItRecordStart;
  final PictureWordSayItRecorder? sayItRecordStop;

  static const Key emptyKey = ValueKey<String>('picture-word-empty');
  static const Key unavailableKey = ValueKey<String>('picture-word-unavailable');
  static const Key checkKey = ValueKey<String>('picture-word-check');
  static const Key practiceModeKey =
      ValueKey<String>('picture-word-practice-mode');
  static const Key sayItBannerKey =
      ValueKey<String>('picture-word-say-it-banner');
  static const Key sayItTotalKey =
      ValueKey<String>('picture-word-say-it-total');
  static const Key sayItRecordKey = ValueKey<String>('picture-word-say-it');
  static const Key sayItNextKey = ValueKey<String>('picture-word-say-it-next');
  static const Key sayItBonusKey = ValueKey<String>('picture-word-say-it-bonus');
  static const Key sayItPracticeKey =
      ValueKey<String>('picture-word-say-it-practice');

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
  AudioRecordingService get _sayItRecorder => AudioRecordingService();
  bool _sayItRecording = false;
  bool _sayItScoring = false;
  bool _sayItAttempted = false;
  PictureWordSayItOutcome _sayItOutcome =
      const PictureWordSayItOutcome.unavailable();
  final Map<String, int> _sayItPoints = {};
  late final PictureWordScorerGate _sayItGate =
      widget.sayItScorerGate ?? PictureWordScorerGate();

  int get _sayItTotal => _sayItPoints.values.fold(0, (sum, p) => sum + p);

  @override
  void dispose() {
    // The recorder is shared app-wide, so only this game's take is dropped.
    if (_sayItRecording && widget.sayItRecordStop == null) {
      unawaited(_sayItRecorder.cancelRecording());
    }
    super.dispose();
  }

  @override
  Widget? buildResultsExtraAction() {
    if (!_sayItGate.isLive || _sayItPoints.isEmpty) return null;
    final total = _sayItTotal;
    return Builder(
      builder: (context) => Text(
        l10nOf(context).f060SayItFinal(total),
        key: PictureWordGame.sayItTotalKey,
        textAlign: TextAlign.center,
        style: lingBody(
          LingPalette.of(Theme.of(context).brightness).onSurface,
        ),
      ),
    );
  }

  @override
  int getCardCount() => 10;

  @override
  Future<void> onGameInitialized() async {
    await _loadIllustratedCards();
  }

  Future<void> _loadIllustratedCards() async {
    _status = _PictureWordLoadStatus.loading;
    _cards.clear();
    _sayItPoints.clear();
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
      _sayItRecording = false;
      _sayItScoring = false;
      _sayItAttempted = false;
      _sayItOutcome = const PictureWordSayItOutcome.unavailable();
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

    await completeTurn(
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
  }

  Future<void> _nextAfterSayIt() async {
    if (_sayItRecording) {
      await _stopSayItRecording(score: false);
    }
    if (!mounted) return;
    _currentIndex++;
    _prepareRound();
  }

  Future<void> _toggleSayIt() async {
    if (_sayItScoring || _sayItOutcome.bonusPoints != null) return;
    if (_sayItRecording) {
      await _stopSayItRecording(score: true);
      return;
    }
    try {
      final start = widget.sayItRecordStart;
      final path =
          start != null ? await start() : await _sayItRecorder.startRecording();
      if (!mounted) return;
      setState(() {
        _sayItRecording = path != null;
        if (!_sayItRecording) {
          _sayItAttempted = true;
          _sayItOutcome = const PictureWordSayItOutcome.unavailable();
        }
      });
    } catch (error) {
      debugPrint('Say-it recording did not start: $error');
      if (!mounted) return;
      setState(() {
        _sayItRecording = false;
        _sayItAttempted = true;
        _sayItOutcome = const PictureWordSayItOutcome.unavailable();
      });
    }
  }

  Future<void> _stopSayItRecording({required bool score}) async {
    String? path;
    try {
      final stop = widget.sayItRecordStop;
      path = stop != null ? await stop() : await _sayItRecorder.stopRecording();
    } catch (error) {
      debugPrint('Say-it recording did not stop: $error');
      path = null;
    }
    if (!mounted) return;
    setState(() => _sayItRecording = false);
    if (!score) return;
    final card = _cards[_currentIndex];
    if (!_sayItGate.isLive ||
        path == null ||
        path.isEmpty ||
        card.text.trim().isEmpty) {
      setState(() {
        _sayItAttempted = true;
        _sayItOutcome = const PictureWordSayItOutcome.unavailable();
      });
      return;
    }
    setState(() => _sayItScoring = true);
    // A fallback deck opens its session in another language.
    final sessionLanguage = session?.language.trim() ?? '';
    final language =
        sessionLanguage.isEmpty ? widget.language : sessionLanguage;
    PictureWordSayItOutcome outcome;
    try {
      final scorer = widget.sayItScorer;
      outcome = scorer != null
          ? await scorer(path, card.text.trim(), language)
          : await _scoreSayItOnServer(path, card.text.trim(), language);
    } catch (error) {
      debugPrint('Say-it scoring failed: $error');
      outcome = const PictureWordSayItOutcome.unavailable();
    }
    if (!mounted) return;
    if (!_sayItGate.isLive) {
      outcome = const PictureWordSayItOutcome.unavailable();
    }
    final points = outcome.bonusPoints;
    setState(() {
      _sayItScoring = false;
      _sayItAttempted = true;
      _sayItOutcome = outcome;
      if (points != null) _sayItPoints[card.cardId] = points;
    });
  }

  Future<PictureWordSayItOutcome> _scoreSayItOnServer(
    String audioPath,
    String expected,
    String language,
  ) {
    final dio = ref.read(client);
    return scorePictureWordSayIt(
      gate: _sayItGate,
      post: (path, data) => dio.post<dynamic>(
        path,
        data: data,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      ),
      audioPath: audioPath,
      expectedText: expected,
      language: language,
      sessionId: session?.sessionId ?? '',
      userId: session?.userId ?? '',
    );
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
              !_sayItGate.isLive
                  ? l10n.pictureWord060PracticeMode
                  : _sayItPoints.isEmpty
                      ? l10n.f060SayItHint
                      : l10n.f060SayItTotal(_sayItTotal),
              key: _sayItGate.isLive
                  ? PictureWordGame.sayItBannerKey
                  : PictureWordGame.practiceModeKey,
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
        if (_showResult) _buildSayIt(l10n),
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 20.h),
          child: _showResult
              ? GriotGradientButton(
                  key: PictureWordGame.sayItNextKey,
                  label: l10n.fillBlank059Next,
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _sayItScoring ? null : _nextAfterSayIt,
                )
              : GriotGradientButton(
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

  Widget _buildSayIt(AppLocalizations l10n) {
    final points = _sayItGate.isLive ? _sayItOutcome.bonusPoints : null;
    final palette = LingPalette.of(Theme.of(context).brightness);
    final String message;
    if (points == null) {
      message = _sayItOutcome.isUnsure
          ? l10n.f060SayItUnsure
          : l10n.pictureWord060PracticeMode;
    } else {
      message = points > 0 ? l10n.f060SayItEarned(points) : l10n.f060SayItNone;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: LingAfriqTokens.spacing20,
        vertical: LingAfriqTokens.spacing8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_sayItScoring)
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.f060SayItChecking,
                style: lingBody(palette.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            if (_sayItAttempted)
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  key: points != null
                      ? PictureWordGame.sayItBonusKey
                      : PictureWordGame.sayItPracticeKey,
                  style: lingBody(palette.onSurface),
                  textAlign: TextAlign.center,
                ),
              ),
            // One verified attempt per word, so retries cannot add points.
            if (points == null) ...[
              if (_sayItAttempted)
                const SizedBox(height: LingAfriqTokens.spacing8),
              LingButton(
                key: PictureWordGame.sayItRecordKey,
                role: LingButtonRole.quiet,
                label: _sayItRecording
                    ? l10n.pictureWord060SayItStop
                    : l10n.pictureWord060SayIt,
                unavailableLabel: l10n.commonStateUnavailable,
                onPressed: _toggleSayIt,
              ),
            ],
          ],
        ],
      ),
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

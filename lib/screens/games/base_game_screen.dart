import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../models/game/game_session_model.dart';
import '../../providers/game_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/hearts_provider.dart';
import '../../services/game_tutorial_helper.dart';
import '../../services/lazy_game_loader.dart';
import '../../services/telemetry_service.dart';
import '../../utils/gamification_integration.dart';
import '../../utils/pan_african_design_system.dart';
import '../../widgets/gamification/gamification_widgets.dart';
import '../../widgets/gamification/combo_tracker.dart';
import '../../widgets/gamification/combo_display_widget.dart';
import '../../services/audio/african_tts_service.dart';
import '../../services/audio/african_tts_bootstrap.dart';
import '../../services/sound_effects_service.dart';
import '../../widgets/pan_african_components.dart';
import '../../widgets/rive_global_guide.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/skeleton_loader.dart';
import '../../games/gamekit/game_result.dart';
export '../../games/gamekit/game_result.dart'
    show turnFeedbackWithWord, kTurnWordKey, kTurnAudioPathKey;
import '../../games/gamekit/harvested_frame.dart';
import 'game_mastery_results_screen.dart';
import 'templates/game_template_shell.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Base class for all game screens - handles common functionality
abstract class BaseGameScreen extends ConsumerStatefulWidget {
  final String language;
  final String? level;
  final VoidCallback? onBack;

  const BaseGameScreen({
    super.key,
    required this.language,
    this.level,
    this.onBack,
  });

  GameType getGameType();
}

/// Formats a language code/name for the compact GameTopBar chip.
String? formatGameLanguageLabel(String language) {
  final raw = language.trim();
  if (raw.isEmpty) return null;
  return raw
      .replaceAll('_', ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map(
        (w) =>
            '${w[0].toUpperCase()}${w.length > 1 ? w.substring(1).toLowerCase() : ''}',
      )
      .join(' ');
}

abstract class BaseGameScreenState<T extends BaseGameScreen> extends ConsumerState<T> {
  GameSession? _session;
  DateTime? _startTime;
  bool _isLoading = true;
  String? _error;
  bool _isFinishingGame = false;
  GameSession? _endedSessionForResults;

  /// Plays [text] in the game's [widget.language] using the unified African
  /// TTS stack (CDN → MMS → XTTS). Safe to call from any game screen.
  Future<void> speakGameText(String text, {bool slow = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await AfricanTtsBootstrap.ensureManifestLoaded();
    await AfricanTtsService().speak(
      language: widget.language,
      text: trimmed,
      slow: slow,
    );
  }
  bool _hasShownCompletionDialog = false;
  /// Set when the requested language had no curated content and the game was
  /// transparently started in a fallback language. Surfaces a banner so the
  /// user can one-tap switch to the fully-supported language.
  bool _emptyLanguageFallbackUsed = false;
  late final ComboTracker _comboTracker;
  late final String _loadingFact;

  /// Lowercase set of languages for which `_generateFallbackCards` in
  /// `game_provider.dart` ships a guaranteed curated deck. Keep in sync with
  /// the fallback bank — these are the safe destinations for the empty-content
  /// fallback path. Other languages may still load via backend or the asset
  /// word repo, but if all of those fail we route here.
  static const Set<String> _supportedFallbackLanguages = {
    'yoruba', 'swahili', 'kiswahili', 'hausa', 'igbo', 'amharic',
  };

  /// Picks a deterministic fallback language for users whose requested
  /// language has no curated content. We use the first supported language
  /// that's lexicographically related to the requested label, then default
  /// to Yoruba which has the deepest curated bank.
  String _fallbackLanguageForUnsupported(String requested) {
    final norm = requested.trim().toLowerCase();
    if (_supportedFallbackLanguages.contains(norm)) return requested;
    return 'Yoruba';
  }

  GameSession? get session => _session;
  DateTime? get startTime => _startTime;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ComboTracker get comboTracker => _comboTracker;

  /// Shown in [GameTemplateShell] / [GameTopBar] when not null.
  String? get shellLanguageLabel => formatGameLanguageLabel(widget.language);

  /// e.g. "3/5" — override in games with clear round progress.
  String? get shellProgressLabel => null;

  /// e.g. "12 pts" — override when the game tracks a numeric score.
  String? get shellScoreLabel => null;

  /// Set to `false` for scenario- or word-only games that source their content
  /// from `assets/data/game_content.json` (via `loadBundledGameScenarios`)
  /// rather than the network/asset PhraseCard pipeline.
  ///
  /// When `false`, the base screen will still open a `GameSession`, but it
  /// will not block on an empty PhraseCard list. The subclass takes full
  /// responsibility for surfacing an empty/loading state inside
  /// [buildGameContent].
  bool get requiresPhraseCards => true;

  // Protected setter for error - allows subclasses to set error
  void setError(String? error) {
    setState(() {
      _error = error;
    });
  }
  
  // Protected setter for loading state
  void setLoading(bool loading) {
    setState(() {
      _isLoading = loading;
    });
  }
  
  // Protected setter for start time
  void setStartTime(DateTime? time) {
    setState(() {
      _startTime = time;
    });
  }

  @override
  void initState() {
    super.initState();
    _comboTracker = ComboTracker();
    _loadingFact = gameKitLoadingFact(random: Random(widget.language.hashCode));
    unawaited(
      _initializeGame().whenComplete(() {
        if (!_initializedCompleter.isCompleted) {
          _initializedCompleter.complete();
        }
      }),
    );
  }

  final Completer<void> _initializedCompleter = Completer<void>();
  final Set<int> _recordedRoundTurns = <int>{};
  DateTime? _lastRoundTurnAt;

  Future<GameSession?> waitForGameSession() async {
    await _initializedCompleter.future;
    return _session;
  }

  /// Records each answer of a round once through the shared progress path.
  @protected
  Future<bool> recordRoundTurn({
    required int index,
    required String cardId,
    required GameResult result,
    double? confidence,
    Map<String, dynamic>? feedback,
    String? userAction,
    bool deferred = false,
  }) async {
    await waitForGameSession();
    if (!mounted) return false;
    if (_isFinishingGame || _hasShownCompletionDialog) return false;
    if (!_recordedRoundTurns.add(index)) return false;
    final now = DateTime.now();
    final started = _lastRoundTurnAt ?? _startTime ?? now;
    _lastRoundTurnAt = now;
    final durationMs = now.difference(started).inMilliseconds;
    if (deferred || result == GameResult.skipped) {
      await ref.read(gameProvider.notifier).completeTurn(
        cardId: cardId,
        result: result,
        durationMs: durationMs,
        confidence: confidence,
        feedback: feedback,
        userAction: userAction,
      );
      return true;
    }
    return completeTurn(
      cardId: cardId,
      result: result,
      durationMs: durationMs,
      confidence: confidence,
      feedback: feedback,
      userAction: userAction,
    );
  }
  
  @override
  void dispose() {
    _comboTracker.dispose();
    super.dispose();
  }

  Future<void> _initializeGame() async {
    setState(() => _isLoading = true);
    _isFinishingGame = false;
    _hasShownCompletionDialog = false;
    try {
      // Use logged-in user if available; fall back to guest ID so games
      // always work even if userProvider hasn't been populated yet.
      final user = ref.read(userProvider);
      final userId = user?.id.toString() ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';

      // Optional preload — failure must never block game start
      try {
        final lazyLoader = ref.read(lazyGameLoaderProvider);
        await lazyLoader.loadGameOnDemand(
          widget.getGameType(),
          language: widget.language,
          level: user?.level,
        );
      } catch (_) {
        // Preload is non-critical; continue to game
      }

      final gameProv = ref.read(gameProvider.notifier);
      _session = await gameProv.startGame(
        userId: userId,
        gameType: widget.getGameType(),
        language: widget.language,
        level: widget.level,
        cardCount: getCardCount(),
      );

      if (gameProv.availableCards.isEmpty) {
        if (requiresPhraseCards) {
          // Final safety net: re-run with the universal English-anchored
          // fallback deck so the user can ALWAYS play. We surface a friendly
          // banner via [_emptyLanguageFallbackUsed] so the in-game UI can offer
          // a one-tap switch to a fully-supported language.
          _emptyLanguageFallbackUsed = true;
          _session = await gameProv.startGame(
            userId: userId,
            gameType: widget.getGameType(),
            language: _fallbackLanguageForUnsupported(widget.language),
            level: widget.level,
            cardCount: getCardCount(),
          );
          unawaited(
            _emitGameLoadFailureTelemetry(
              'no_cards_available_used_fallback:${widget.language}',
            ),
          );
        } else {
          // Scenario/word-only games proceed without PhraseCards; their
          // onGameInitialized() hook is expected to load bundled content and
          // surface an in-game empty state if it too is unavailable.
          unawaited(
            _emitGameLoadFailureTelemetry(
              'no_cards_available_soft:${widget.language}',
            ),
          );
        }
      }

      _startTime = DateTime.now();
      _comboTracker.reset(); // Reset combo when starting new game

      // Game-specific init (e.g. AI content generation) is non-fatal.
      // Cards are already loaded — the game can still function with fallback
      // content if onGameInitialized() fails.
      try {
        await onGameInitialized();
      } catch (initError) {
        debugPrint('Game-specific init error (continuing with fallback): $initError');
      }
      
      setState(() => _isLoading = false);
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(GameTutorialHelper.maybeShowForGame(context, widget.getGameType()));
      });
    } catch (e) {
      setState(() {
        _error = 'Could not start game: $e';
        _isLoading = false;
      });
      unawaited(_emitGameLoadFailureTelemetry(e));
    }
  }

  Future<void> _emitGameLoadFailureTelemetry(Object error) async {
    try {
      await ref.read(telemetryServiceProvider).trackGameLoadFailed(
            gameType: widget.getGameType().name,
            language: widget.language,
            reason: error.toString(),
          );
    } catch (_) {
      // Telemetry must never affect gameplay
    }
  }


  /// Override to specify card count
  int getCardCount() => 10;

  /// Override for game-specific initialization
  Future<void> onGameInitialized() async {}

  /// Complete a turn - call this from game implementations
  /// Returns false if user is out of hearts and cannot continue
  Future<bool> completeTurn({
    required String cardId,
    required GameResult result,
    required int durationMs,
    double? confidence,
    Map<String, dynamic>? feedback,
    String? userAction,
  }) async {
    if (_session == null) return true;

    final gameProv = ref.read(gameProvider.notifier);
    await gameProv.completeTurn(
      cardId: cardId,
      result: result,
      durationMs: durationMs,
      confidence: confidence,
      feedback: feedback,
      userAction: userAction,
    );

    // Sound effects and combo tracking
    final soundEffects = ref.read(soundEffectsProvider);
    if (result == GameResult.correct) {
      soundEffects.playCorrect();
      _comboTracker.recordCorrect();
    } else {
      soundEffects.playIncorrect();
      _comboTracker.recordIncorrect();
    }

    // If incorrect, check hearts system
    if (result == GameResult.incorrect) {
      final canContinue = await GamificationIntegrationHelper.of(ref).onMistake();
      if (!canContinue && mounted) {
        _showOutOfHeartsDialog();
        return false;
      }
    }
    
    return true;
  }

  /// Show dialog when user runs out of hearts
  void _showOutOfHeartsDialog() {
    HapticFeedback.mediumImpact();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.lgBR),
        backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(PanAfricanSpacing.xs),
              decoration: BoxDecoration(
                color: PanAfricanColors.kenteRed.withValues(alpha: 0.1),
                borderRadius: PanAfricanRadius.roundBR,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                color: PanAfricanColors.kenteRed,
                size: 24.sp,
              ),
            ),
            SizedBox(width: PanAfricanSpacing.sm),
            Text(
              'Out of Hearts!',
              style: PanAfricanTypography.titleLarge(context),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You\'ve run out of hearts. Would you like to refill to continue?',
              style: PanAfricanTypography.bodyMedium(context),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            const HeartsWidget(showRefill: false),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text(
              'Exit Game',
              style: PanAfricanTypography.labelLarge(context),
            ),
          ),
          FilledButton.icon(
            onPressed: () async {
              HapticFeedback.lightImpact();
              try {
                final success = await GamificationIntegrationHelper.of(ref).refillHearts();
                if (!mounted || !ctx.mounted) return;
                if (success) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Hearts refilled! Continue playing.',
                        style: PanAfricanTypography.bodyMedium(ctx, color: Theme.of(ctx).colorScheme.onPrimary),
                      ),
                      backgroundColor: ModernGriotColors.primary,
                    ),
                  );
                } else {
                  // Refill failed — insufficient currency
                  HapticFeedback.heavyImpact();
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Not enough cowries to refill hearts. Come back later or earn more!',
                        style: PanAfricanTypography.bodyMedium(ctx, color: Theme.of(ctx).colorScheme.onPrimary),
                      ),
                      backgroundColor: PanAfricanColors.kenteRed,
                      duration: const Duration(seconds: 4),
                    ),
                  );
                }
              } catch (e) {
                if (!mounted || !ctx.mounted) return;
                HapticFeedback.heavyImpact();
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Something went wrong. Please try again later.',
                        style: PanAfricanTypography.bodyMedium(ctx, color: Theme.of(ctx).colorScheme.onPrimary),
                    ),
                    backgroundColor: PanAfricanColors.kenteRed,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            },
            icon: Icon(Icons.favorite_rounded, size: 20.sp),
            label: Text('Refill Hearts', style: PanAfricanTypography.labelLarge(context, color: Theme.of(context).colorScheme.onPrimary)),
            style: FilledButton.styleFrom(
              backgroundColor: PanAfricanColors.kenteRed,
              shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
            ),
          ),
        ],
      ),
    );
  }

  /// F-056 AC3: learner-model writeback for the ended session. A failure is
  /// kept on the session so results can say progress was not saved.
  Future<GameSession> _writeVerifiedPlayEvents(GameSession ended) async {
    try {
      return await writeVerifiedPlayEventsForEndedSession(ended);
    } catch (_) {
      return ended.copyWith(
        metadata: {...ended.metadata, kLearnerProgressNotSavedKey: true},
      );
    }
  }

  /// Optional action a game adds to its shared mastery results (e.g. share).
  @protected
  Widget? buildResultsExtraAction() => null;

  /// Finish the game
  Future<void> finishGame() async {
    if (_isFinishingGame || _hasShownCompletionDialog) return;
    _isFinishingGame = true;
    try {
      final gameProv = ref.read(gameProvider.notifier);
      var endedSession = await gameProv.endGame();
      _endedSessionForResults = withSessionWordsFromTurns(endedSession);
      _endedSessionForResults = await _writeVerifiedPlayEvents(_endedSessionForResults!);
      endedSession = _endedSessionForResults!;

      final multiplier = _comboTracker.currentMultiplier;

      // Award gamification with combo multiplier
      await ref.read(gamificationProvider.notifier).awardXP(
        'game_complete',
        multiplier: multiplier,
        sourceId: '${widget.getGameType().name}_${DateTime.now().millisecondsSinceEpoch}',
      );

      final soundEffects = ref.read(soundEffectsProvider);
      if (endedSession.accuracy >= 1.0) {
        soundEffects.playCelebration();
      } else {
        soundEffects.playCorrect();
      }
      _comboTracker.reset();

      if (mounted) {
        _hasShownCompletionDialog = true;
        await _openSharedMasteryResults(
          GameMasteryResultsPayload.fromEndedBackendSession(endedSession),
        );
      }
    } catch (_) {
      if (mounted) {
        _hasShownCompletionDialog = true;
        GameSession? endedSession = _endedSessionForResults;
        if (endedSession != null &&
            endedSession.metadata['learner_events_recorded'] == null) {
          endedSession = await _writeVerifiedPlayEvents(endedSession);
          _endedSessionForResults = endedSession;
        }
        if (endedSession != null) {
          await _openSharedMasteryResults(
            GameMasteryResultsPayload.fromEndedBackendSession(endedSession),
          );
        } else {
          await _openSharedMasteryResultsLoadFailure();
        }
      }
    } finally {
      _isFinishingGame = false;
    }
  }

  Future<void> _openSharedMasteryResults(
    GameMasteryResultsPayload payload,
  ) async {
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameMasteryResultsScreen(
          payload: payload,
          onDone: widget.onBack,
          extraAction: buildResultsExtraAction(),
        ),
      ),
    );
  }

  Future<void> _openSharedMasteryResultsLoadFailure() async {
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameMasteryResultsScreen.play(
          extraAction: buildResultsExtraAction(),
          loadPayload: () {
            return recoverMasteryResultsAfterFinishFailure(
              alreadyEndedSession: _endedSessionForResults,
              endGame: () async {
                final gameProv = ref.read(gameProvider.notifier);
                var endedSession = await gameProv.endGame();
                _endedSessionForResults = withSessionWordsFromTurns(endedSession);
                return endedSession;
              },
            );
          },
          onDone: widget.onBack,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gamification = ref.watch(gamificationProvider.notifier).gamification;
    final heartsState = ref.watch(heartsProvider);
    
    if (_isLoading) {
      return GameTemplateShell(
        title: widget.getGameType().displayName,
        languageLabel: shellLanguageLabel,
        progressLabel: shellProgressLabel,
        scoreLabel: shellScoreLabel,
        onBack: () {
          HapticFeedback.lightImpact();
          (widget.onBack ?? () => Navigator.pop(context))();
        },
        playArea: Container(
          decoration: BoxDecoration(
            gradient: isDark ? PanAfricanGradients.darkSurface : null,
            color: isDark ? null : PanAfricanColors.surfaceLight,
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SkeletonLoader(
                      child: Column(
                        children: [
                          const SkeletonStatCard(),
                          SizedBox(height: PanAfricanSpacing.lg),
                          const SkeletonStatCard(),
                          SizedBox(height: PanAfricanSpacing.lg),
                          const SkeletonListCard(),
                        ],
                      ),
                    ),
                    SizedBox(height: PanAfricanSpacing.md),
                    Text(
                      'Loading game...',
                      style: PanAfricanTypography.bodyMedium(context),
                    ),
                    SizedBox(height: PanAfricanSpacing.sm),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
                      child: Text(
                        _loadingFact,
                        textAlign: TextAlign.center,
                        style: PanAfricanTypography.bodyMedium(context),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: PanAfricanSpacing.md,
                right: PanAfricanSpacing.md,
                child: RiveGlobalGuide(
                  width: 80.w,
                  height: 80.h,
                  showInCorner: false,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return GameTemplateShell(
        title: widget.getGameType().displayName,
        languageLabel: shellLanguageLabel,
        progressLabel: shellProgressLabel,
        scoreLabel: shellScoreLabel,
        onBack: () {
          HapticFeedback.lightImpact();
          (widget.onBack ?? () => Navigator.pop(context))();
        },
        playArea: Container(
          decoration: BoxDecoration(
            gradient: isDark ? PanAfricanGradients.darkSurface : null,
            color: isDark ? null : PanAfricanColors.surfaceLight,
          ),
          child: Stack(
            children: [
              AppErrorState(
                message: _error!,
                onRetry: () {
                  HapticFeedback.lightImpact();
                  _initializeGame();
                },
              ),
              Positioned(
                top: PanAfricanSpacing.md,
                right: PanAfricanSpacing.md,
                child: RiveGlobalGuide(
                  width: 80.w,
                  height: 80.h,
                  showInCorner: false,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget bodyContent;
    try {
      bodyContent = buildGameContent(context);
    } catch (e, st) {
      debugPrint('buildGameContent error: $e $st');
      bodyContent = _buildGameLoadError(context, e);
    }
    if (_emptyLanguageFallbackUsed) {
      bodyContent = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLanguageFallbackBanner(context),
          Expanded(child: bodyContent),
        ],
      );
    }

    return GameTemplateShell(
      title: appBarTitle ?? widget.getGameType().displayName,
      languageLabel: shellLanguageLabel,
      progressLabel: shellProgressLabel,
      scoreLabel: shellScoreLabel,
      onBack: () {
        HapticFeedback.lightImpact();
        (widget.onBack ?? () => Navigator.pop(context))();
      },
      appBarActions: appBarActions ?? const [],
      playArea: Container(
        decoration: BoxDecoration(
          gradient: isDark ? PanAfricanGradients.darkSurface : null,
          color: isDark ? null : PanAfricanColors.surfaceLight,
        ),
        child: Stack(
          children: [
            bodyContent,
            Positioned(
              top: PanAfricanSpacing.md,
              left: PanAfricanSpacing.md,
              child: _GameHud(
                isDark: isDark,
                level: gamification.level,
                xp: gamification.xp,
                streak: gamification.dailyStreak,
                showHearts: heartsState.showHeartsUi,
              ),
            ),
            Positioned(
              top: PanAfricanSpacing.md,
              right: PanAfricanSpacing.md,
              child: RiveGlobalGuide(
                width: 80.w,
                height: 80.h,
                showInCorner: false,
              ),
            ),
            ComboDisplayWidget(comboTracker: _comboTracker),
          ],
        ),
      ),
    );
  }

  /// Optional custom AppBar title (e.g. "Grammar Detective (1/5)").
  /// If null, [getGameType].displayName is used.
  String? get appBarTitle => null;

  /// Optional AppBar actions. Override in subclasses to add custom actions (e.g. timer, score).
  List<Widget>? get appBarActions => null;

  /// Builds fallback UI when [buildGameContent] throws.
  Widget _buildGameLoadError(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 48.sp, color: PanAfricanColors.kenteRed),
            SizedBox(height: PanAfricanSpacing.md),
            Text(
              'Game failed to load',
              style: PanAfricanTypography.titleMedium(context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: PanAfricanSpacing.sm),
            Text(
              'Something went wrong. Please try again.',
              style: PanAfricanTypography.bodySmall(context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            FilledButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                _initializeGame();
              },
              icon: Icon(Icons.refresh_rounded, size: 20.sp),
              label: Text('Retry', style: PanAfricanTypography.labelLarge(context, color: Theme.of(context).colorScheme.onPrimary)),
              style: FilledButton.styleFrom(
                backgroundColor: ModernGriotColors.primary,
                shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Override to build the game body content only.
  ///
  /// Return the body widget (e.g. [Padding], [Column], [ListView]).
  /// Do NOT return a [Scaffold]; [BaseGameScreen] provides the Scaffold, AppBar, and overlays.
  Widget buildGameContent(BuildContext context);

  /// Sticky banner shown when we transparently substituted a supported
  /// language so the game could still launch. Tapping the action chip restarts
  /// the experience in that supported language (avoiding a full navigation
  /// round-trip back to the games hub).
  Widget _buildLanguageFallbackBanner(BuildContext context) {
    final substituted = _fallbackLanguageForUnsupported(widget.language);
    return Material(
      color: PanAfricanColors.accent.withValues(alpha: 0.10),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.md,
          vertical: PanAfricanSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(Icons.translate_rounded,
                size: 18.sp, color: PanAfricanColors.accent),
            SizedBox(width: PanAfricanSpacing.xs),
            Expanded(
              child: Text(
                'No curated content for ${formatGameLanguageLabel(widget.language) ?? widget.language} yet. '
                'Playing in $substituted instead — your progress still counts.',
                style: PanAfricanTypography.bodySmall(context),
              ),
            ),
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pop();
              },
              child: Text(
                'Change',
                style: PanAfricanTypography.labelMedium(
                  context,
                  color: PanAfricanColors.accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameHud extends StatelessWidget {
  final bool isDark;
  final int level;
  final int xp;
  final int streak;
  final bool showHearts;

  const _GameHud({
    required this.isDark,
    required this.level,
    required this.xp,
    required this.streak,
    required this.showHearts,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Game stats: level $level, ${_formatCompactNumber(xp)} experience points, $streak day streak${showHearts ? ", hearts remaining" : ""}',
      child: PanAfricanCard(
        padding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.md,
          vertical: PanAfricanSpacing.xs,
        ),
        backgroundColor: isDark
            ? PanAfricanColors.surfaceContainerDark
            : PanAfricanColors.surfaceContainerLight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(label: 'Level $level', child: PanAfricanBadge(
              label: 'Lv $level',
              color: ModernGriotColors.primary,
              icon: Icons.trending_up_rounded,
            )),
            SizedBox(width: PanAfricanSpacing.sm),
            Semantics(label: '${_formatCompactNumber(xp)} experience points', child: PanAfricanBadge(
              label: '${_formatCompactNumber(xp)} XP',
              color: context.panSecondary,
              icon: Icons.star_rounded,
            )),
            SizedBox(width: PanAfricanSpacing.sm),
            Semantics(label: '$streak day streak', child: PanAfricanBadge(
              label: '$streak',
              color: context.panTertiary,
              icon: Icons.local_fire_department_rounded,
            )),
            if (showHearts) ...[
              SizedBox(width: PanAfricanSpacing.sm),
              Semantics(label: 'Hearts remaining', child: const HeartsWidget(compact: true)),
            ],
          ],
        ),
      ),
    );
  }

  String _formatCompactNumber(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 10000) return '${(value / 1000).toStringAsFixed(1)}K';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(2)}K';
    return value.toString();
  }
}

/// Completes a round for a game that keeps its own results screen.
/// Uses the same turn, session, progress and XP path as [BaseGameScreen].
Future<bool> finishStandaloneGameRound({
  required ProviderContainer container,
  required GameType gameType,
  required String language,
  String? level,
  GameSession? existingSession,
  required String cardId,
  required GameResult result,
  required int durationMs,
  double? confidence,
  Map<String, dynamic>? feedback,
}) async {
  try {
    final gameProv = container.read(gameProvider.notifier);
    if (existingSession == null) {
      final user = container.read(userProvider);
      final userId =
          user?.id.toString() ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
      await gameProv.startGame(
        userId: userId,
        gameType: gameType,
        language: language,
        level: level,
        cardCount: 1,
      );
    } else {
      final current = gameProv.currentSession;
      if (current == null || current.sessionId != existingSession.sessionId) {
        return false;
      }
    }
    await gameProv.completeTurn(
      cardId: cardId,
      result: result,
      durationMs: durationMs,
      confidence: confidence,
      feedback: feedback,
    );
    var ended = withSessionWordsFromTurns(await gameProv.endGame());
    var learnerSaved = true;
    try {
      ended = await writeVerifiedPlayEventsForEndedSession(ended);
    } catch (_) {
      learnerSaved = false;
    }
    await container.read(gamificationProvider.notifier).awardXP(
      'game_complete',
      sourceId: '${gameType.name}_${ended.sessionId}',
    );
    return learnerSaved;
  } catch (_) {
    return false;
  }
}

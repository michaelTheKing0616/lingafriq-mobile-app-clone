import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import '../../games/gamekit/all_games_registry.dart';
import '../../games/gamekit/game_difficulty.dart';
import '../../games/gamekit/game_feedback.dart';
import '../../games/gamekit/game_result.dart';
import '../../games/gamekit/game_scoring.dart';
import '../../screens/pronunciation/tone_overlay_view.dart';
import '../../games/gamekit/game_session.dart' as gamekit_session;
import '../../games/gamekit/game_turn_context.dart';
import '../../learning/pronunciation/tone_models.dart';
import '../../providers/dio_provider.dart' show client;
import '../../models/game/game_session_model.dart' show GameSession, GameType, GameResult;
import '../../screens/games/base_game_screen.dart'
    show finishStandaloneGameRound, turnFeedbackWithWord;
import '../../services/feature_flag_service.dart';
import '../../services/lens/lens_scoring_client.dart';
import '../../services/voice/audio_recording_service.dart';
import '../../utils/pan_african_design_system.dart';
import '../talking_drum/contour_overlay.dart';
import 'echo_karaoke_game.dart';
import 'pitch_line_view.dart';
import 'song_catalog.dart';

enum EchoKaraokePhase {
  loading,
  songsPending,
  underReview,
  ready,
  playing,
  whyWrong,
  results,
  error,
  offline,
  practiceMode,
  scorerUnsure,
}

/// Flagship Echo Karaoke (P8-929).
class EchoKaraokeScreen extends ConsumerStatefulWidget {
  const EchoKaraokeScreen({
    super.key,
    required this.language,
    this.onBack,
    this.initialPhase,
    this.previewPiece,
    this.level,
    this.sessionResolver,
    @visibleForTesting this.recordingForTesting,
  });

  final String? level;
  final Future<GameSession?> Function()? sessionResolver;
  final Future<String?> Function()? recordingForTesting;

  static const title = 'Echo Karaoke';
  static const instructions =
      'Follow the pitch line and sing the phrase with the scrolling words.';
  static const whyWrongCopy =
      'Your pitch drifted from the target contour — listen and try a smoother line.';
  static const practiceLabel =
      'Practice — ranked scores need a verified pronunciation check.';
  static const errorCopy =
      'We could not load songs for this language yet. Check your connection and try again.';
  static const songsPendingCopy =
      'Licensed songs are on the way. You can still practice with cleared study phrases when they appear here.';
  static const underReviewCopy = 'Content under review';
  static const offlineCopy =
      'Pronunciation scoring is offline. Practice only — no ranked score.';
  static const retryLabel = 'Retry';

  final String language;
  final VoidCallback? onBack;
  final EchoKaraokePhase? initialPhase;
  final EchoKaraokePiece? previewPiece;

  @override
  ConsumerState<EchoKaraokeScreen> createState() => _EchoKaraokeScreenState();
}

class _EchoKaraokeScreenState extends ConsumerState<EchoKaraokeScreen> {
  final AudioRecordingService _recorder = AudioRecordingService();
  final GameKitLearnerGraphWriter _graphWriter = GameKitLearnerGraphWriter();

  EchoKaraokePhase _phase = EchoKaraokePhase.loading;
  List<EchoKaraokePiece> _catalog = const [];
  EchoKaraokePiece? _piece;
  ToneLanguageModel? _toneModel;
  List<double> _targetContour = const [];
  double _scrollProgress = 0;
  Timer? _scrollTimer;
  StreamSubscription<double>? _ampSub;
  List<double> _liveSamples = const [];
  List<double>? _learnerContour;
  EchoRoundScores? _scores;
  bool _practiceNotScored = true;
  bool _scorerUnsure = false;
  bool _verifiedScorerResult = false;
  String? _loadError;
  String? _lastTakePath;
  late gamekit_session.GameSession _kitSession;
  int _turnCounter = 0;
  bool _scoringTake = false;
  bool _progressStarted = false;
  bool _progressSaving = false;
  bool _progressFailed = false;
  bool _initialSessionUsed = false;
  DateTime _roundStartedAt = DateTime.now();

  String get _catalogLanguage =>
      echoKaraokeCatalogCodeForPlayLanguage(widget.language);

  @override
  void initState() {
    super.initState();
    _kitSession = gamekit_session.GameSession(
      sessionId: 'echo_karaoke_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'local',
      gameId: AllGamesRegistry.echoKaraokeGameId,
      language: widget.language,
      startTime: DateTime.now(),
    );
    if (widget.initialPhase != null) {
      _phase = widget.initialPhase!;
      _piece = widget.previewPiece;
      if (widget.recordingForTesting != null) {
        unawaited(_loadTestToneModel());
      }
    } else {
      _resolvePracticeMode();
      unawaited(_bootstrap());
    }
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _ampSub?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _loadTestToneModel() async {
    final catalog = await loadToneModelsCatalogFromAsset();
    if (!mounted || _piece == null) return;
    _toneModel = resolveToneModel(catalog, _piece!.languageCode);
    _targetContour = targetContourForPiece(_piece!, _toneModel!);
  }

  void _resolvePracticeMode() {
    final flagOn = FeatureFlagService(
      safeDefault: false,
    ).isOn(gameKitRealSpeakingScorerFlagKey, DateTime.now());
    final live = gameKitRealScorerLiveForGame(
      featureFlagOn: flagOn,
      gameId: AllGamesRegistry.echoKaraokeGameId,
      isSpeakingGame: true,
    );
    _practiceNotScored = gameKitPracticeNotScoredMode(
      isSpeakingGame: true,
      realScorerLive: live,
    );
  }

  Future<void> _bootstrap() async {
    try {
      final lang = _catalogLanguage;
      final toneCatalog = await loadToneModelsCatalogFromAsset();
      if (!mounted) return;
      if (!isToneTrainerAvailable(toneCatalog, lang)) {
        setState(() {
          _phase = EchoKaraokePhase.songsPending;
          _catalog = playablePiecesForLanguage(lang);
        });
        return;
      }
      _toneModel = resolveToneModel(toneCatalog, lang);
      final licensed = licensedPiecesForLanguage(lang);
      _catalog = playablePiecesForLanguage(lang);
      if (_catalog.isEmpty) {
        setState(() {
          _phase = licensed.isEmpty
              ? EchoKaraokePhase.songsPending
              : EchoKaraokePhase.underReview;
        });
        return;
      }
      _piece = _catalog.first;
      _targetContour = targetContourForPiece(_piece!, _toneModel!);
      setState(() {
        _phase = _practiceNotScored
            ? EchoKaraokePhase.practiceMode
            : EchoKaraokePhase.ready;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = EchoKaraokePhase.error;
        _loadError = EchoKaraokeScreen.errorCopy;
      });
    }
  }

  void _startRound() {
    final piece = _piece;
    if (piece == null || _progressSaving || _scoringTake) return;
    _progressStarted = false;
    _progressFailed = false;
    _roundStartedAt = DateTime.now();
    setState(() {
      _phase = EchoKaraokePhase.playing;
      _scrollProgress = 0;
      _liveSamples = const [];
      _learnerContour = null;
      _scores = null;
      _scorerUnsure = false;
      _verifiedScorerResult = false;
    });
    _scrollTimer?.cancel();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!reduceMotion) {
      _scrollTimer = Timer.periodic(const Duration(milliseconds: 80), (t) {
        if (!mounted) return;
        setState(() {
          _scrollProgress = (_scrollProgress + 0.02).clamp(0.0, 1.0);
          if (_scrollProgress >= 1.0) {
            t.cancel();
          }
        });
      });
    } else {
      setState(() => _scrollProgress = 1.0);
    }
  }

  Future<void> _holdMicDown() async {
    if (_scoringTake || _progressStarted) return;
    if (widget.recordingForTesting != null) return;
    HapticFeedback.lightImpact();
    final granted = await _recorder.requestPermission();
    if (!mounted) return;
    if (!granted) {
      setState(() {
        _phase = EchoKaraokePhase.error;
        _loadError = l10nOf(context).echoKaraoke075MicNeeded;
      });
      return;
    }
    await _recorder.startRecording();
    if (!mounted) return;
    _ampSub?.cancel();
    // Amplitude is not a pitch contour. Do not invent live F0 samples.
    _liveSamples = const [];
  }

  Future<void> _releaseMic() async {
    if (!mounted || _scoringTake || _progressStarted) return;
    _ampSub?.cancel();
    final testRecording = widget.recordingForTesting;
    final path = testRecording != null
        ? await testRecording()
        : await _recorder.stopRecording();
    if (!mounted) return;
    _lastTakePath = path;
    await _scoreTake(path);
  }

  bool _takeStillAvailable(String? path) {
    if (path == null || path.isEmpty) return false;
    try {
      return File(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  Future<void> _retryScoring() async {
    final path = _lastTakePath;
    if (_takeStillAvailable(path)) {
      await _scoreTake(path);
      return;
    }
    if (!mounted) return;
    setState(() {
      _lastTakePath = null;
      _scores = null;
      _scorerUnsure = false;
      _verifiedScorerResult = false;
      _learnerContour = null;
      _phase = EchoKaraokePhase.playing;
    });
  }

  Future<void> _scoreTake(String? path) async {
    if (_scoringTake || _progressStarted) return;
    _scoringTake = true;
    try {
      await _scoreTakeOnce(path);
    } finally {
      _scoringTake = false;
    }
  }

  Future<void> _scoreTakeOnce(String? path) async {
    final piece = _piece;
    final model = _toneModel;
    if (!_takeStillAvailable(path) || piece == null || model == null) {
      setState(() {
        _scores = null;
        _scorerUnsure = false;
        _verifiedScorerResult = false;
        _learnerContour = null;
        _phase = EchoKaraokePhase.offline;
      });
      return;
    }

    try {
      final scorer = const LensScoringClient();
      final dio = ref.read(client);
      final outcome = await scorer.scoreUtterance(
        post: (p, data) => dio.post(p, data: data),
        audioPath: path!,
        expectedText: piece.lyrics,
        language: piece.languageCode,
      );

      if (!mounted) return;

      if (outcome.phase == ToneOverlayStatus.error) {
        setState(() {
          _scores = null;
          _verifiedScorerResult = false;
          _learnerContour = null;
          _phase = EchoKaraokePhase.offline;
        });
        return;
      }

      if (outcome.phase == ToneOverlayStatus.unsure) {
        setState(() {
          _scorerUnsure = true;
          _scores = null;
          _verifiedScorerResult = false;
          _learnerContour = null;
          _phase = EchoKaraokePhase.scorerUnsure;
        });
        return;
      }

      final heights = honestLearnerHeightsFromSyllableContours(
        outcome.syllables.map((s) => s.learnerContour),
      );
      if (heights == null) {
        setState(() {
          _scorerUnsure = true;
          _scores = null;
          _verifiedScorerResult = false;
          _learnerContour = null;
          _phase = EchoKaraokePhase.scorerUnsure;
        });
        return;
      }
      final learner = learnerContourFromSyllableHeights(heights);
      final aligned = resampleContour(learner, _targetContour.length);
      if (aligned.isEmpty) {
        setState(() {
          _scorerUnsure = true;
          _scores = null;
          _verifiedScorerResult = false;
          _learnerContour = null;
          _phase = EchoKaraokePhase.scorerUnsure;
        });
        return;
      }
      final alignment = pitchAlignmentScore(
        target: _targetContour,
        learner: aligned,
      );

      final gameScore = gameScoreFromScorerResponse(
        body: const {},
        outcome: outcome,
      );
      final practice =
          _practiceNotScored || gameScore.source != GameScoreSource.realScorer;
      _verifiedScorerResult =
          gameScore.source == GameScoreSource.realScorer && !gameScore.isUnsure;
      _scores = scoresFromScorerAccuracy(
        accuracy: gameScore.accuracy,
        practiceOnly: practice,
      );

      setState(() {
        _learnerContour = aligned;
        _scorerUnsure = gameScore.isUnsure;
      });

      _progressStarted = true;
      _progressSaving = true;
      _scrollTimer?.cancel();
      final container = ProviderScope.containerOf(context, listen: false);
      try {
        await _recordGraphTurn(gameScore, alignment);
      } catch (_) {
        // The shared session below still records the completed round.
      }
      final verified =
          gameScore.source == GameScoreSource.realScorer && !gameScore.isUnsure;
      final GameResult result;
      if (!verified) {
        result = GameResult.skipped;
      } else if (gameScore.isCorrect) {
        result = GameResult.correct;
      } else {
        result = GameResult.partial;
      }

      var saved = false;
      try {
        GameSession? existing;
        var canSave = true;
        if (!_initialSessionUsed && widget.sessionResolver != null) {
          _initialSessionUsed = true;
          existing = await widget.sessionResolver!();
          canSave = existing != null;
        }
        if (canSave) {
          saved = await finishStandaloneGameRound(
            container: container,
            gameType: GameType.pronunciationKaraoke,
            language: widget.language,
            level: widget.level,
            existingSession: existing,
            cardId: piece.id,
            result: result,
            durationMs: DateTime.now().difference(_roundStartedAt).inMilliseconds,
            confidence: verified ? gameScore.accuracy : null,
            feedback: turnFeedbackWithWord(
              {'practice': practice},
              word: piece.lyrics,
              audioPath: piece.audioUri,
            ),
          );
        }
      } catch (_) {
        saved = false;
      } finally {
        _progressSaving = false;
      }
      _progressFailed = !saved;
      if (!mounted) return;

      if (!gameScore.isUnsure && gameScore.accuracy < 0.55) {
        setState(() => _phase = EchoKaraokePhase.whyWrong);
      } else {
        setState(() => _phase = EchoKaraokePhase.results);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _scores = null;
        _verifiedScorerResult = false;
        _learnerContour = null;
        _phase = EchoKaraokePhase.offline;
      });
    }
  }

  Future<void> _recordGraphTurn(GameScore gameScore, double alignment) async {
    final piece = _piece;
    if (piece == null) return;
    final turnId = 'ek_${_turnCounter++}';
    final context = GameTurnContext(
      content: piece.lyrics,
      input: alignment.toStringAsFixed(2),
      session: _kitSession,
      metadata: {
        'itemId': piece.id,
        'skillId': 'speaking:${piece.languageCode}',
        'gameCategory': 'speaking',
        'requiresServerScoring': true,
      },
    );
    final result = GameTurnResult(
      score: _practiceNotScored
          ? GameScore.honestPractice(message: EchoKaraokeScreen.practiceLabel)
          : gameScore,
      feedback: GameFeedback.neutral(
        message: 'Nice effort on the pitch line.',
        animationEvent: AnimationEvent.speaking,
      ),
      difficultyUpdate: GameDifficultyUpdate.maintain(),
      timestamp: DateTime.now(),
    );
    _kitSession = await _graphWriter.recordTurn(
      session: _kitSession,
      context: context,
      result: result,
      turnId: turnId,
      queueOnly: true,
    );
  }

  void _retryBootstrap() {
    setState(() => _phase = EchoKaraokePhase.loading);
    unawaited(_bootstrap());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? Colors.white
          : PanAfricanColors.surface,
      appBar: AppBar(
        title: Text(l10n.echoKaraoke075Title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: switch (_phase) {
          EchoKaraokePhase.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          EchoKaraokePhase.songsPending => _StateMessage(
            message: l10n.echoKaraoke075Empty,
            actionLabel: l10n.echoKaraoke075Retry,
            onAction: _retryBootstrap,
          ),
          EchoKaraokePhase.underReview => _StateMessage(
            message: l10n.echoKaraoke075UnderReview,
            actionLabel: l10n.echoKaraoke075Retry,
            onAction: _retryBootstrap,
          ),
          EchoKaraokePhase.error => _StateMessage(
            message: _loadError ?? l10n.echoKaraoke075Error,
            actionLabel: l10n.echoKaraoke075TryAgain,
            onAction: _retryBootstrap,
          ),
          EchoKaraokePhase.offline => _StateMessage(
            message: l10n.echoKaraoke075Offline,
            actionLabel: l10n.echoKaraoke075Retry,
            onAction: () => unawaited(_retryScoring()),
          ),
          EchoKaraokePhase.results => _buildResults(context),
          EchoKaraokePhase.whyWrong => _buildWhyWrong(context, reduceMotion),
          _ => _buildPlaying(context, reduceMotion),
        },
      ),
    );
  }

  Widget _buildPlaying(BuildContext context, bool reduceMotion) {
    final l10n = l10nOf(context);
    final piece = _piece;
    if (piece == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_phase == EchoKaraokePhase.scorerUnsure)
                    Padding(
                      padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
                      child: Semantics(
                        liveRegion: true,
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber_rounded,
                                color: Color(0xFF8A5A00)),
                            SizedBox(width: 8),
                            Expanded(child: Text(lensSayUnsureCopy)),
                          ],
                        ),
                      ),
                    ),
                  if (_practiceNotScored)
                    Padding(
                      padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
                      child: Text(
                        l10n.echoKaraoke075Practice,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  Text(
                    l10n.echoKaraoke075Instructions,
                    style: PanAfricanTypography.bodyMedium(context),
                  ),
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(
                    piece.translationEn,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  PitchLineView(
                    lyrics: piece.lyrics,
                    targetContour: _targetContour,
                    learnerContour: _learnerContour,
                    liveSamples: _liveSamples,
                    progress: _scrollProgress,
                    unsure: _scorerUnsure,
                    reduceMotion: reduceMotion,
                  ),
                ],
              ),
            ),
          ),
          if (_phase == EchoKaraokePhase.ready ||
              _phase == EchoKaraokePhase.practiceMode)
            FilledButton(
              onPressed: _startRound,
              child: Text(l10n.echoKaraoke075StartPhrase),
            )
          else ...[
            Semantics(
              button: true,
              label: l10n.echoKaraoke075HoldToSingAlong,
              child: Listener(
                onPointerDown: (_) => unawaited(_holdMicDown()),
                onPointerUp: (_) => unawaited(_releaseMic()),
                onPointerCancel: (_) => unawaited(_releaseMic()),
                child: SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.mic),
                    label: Text(l10n.echoKaraoke075HoldToSing),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWhyWrong(BuildContext context, bool reduceMotion) {
    final l10n = l10nOf(context);
    final piece = _piece!;
    return SingleChildScrollView(
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.cancel_outlined,
                  color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.echoKaraoke075WhyWrong,
                  style: PanAfricanTypography.bodyLarge(context),
                ),
              ),
            ],
          ),
          SizedBox(height: PanAfricanSpacing.md),
          PitchLineView(
            lyrics: piece.lyrics,
            targetContour: _targetContour,
            learnerContour: _learnerContour,
            unsure: _scorerUnsure,
            progress: 1,
            reduceMotion: reduceMotion,
          ),
          SizedBox(height: PanAfricanSpacing.xl),
          FilledButton(
            onPressed: () => setState(() => _phase = EchoKaraokePhase.results),
            child: Text(l10n.echoKaraoke075SeeResults),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final l10n = l10nOf(context);
    final scores = _scores;
    final showNumeric = echoKaraokeMayShowNumericScores(
      practiceNotScored: _practiceNotScored,
      practiceOnly: scores?.practiceOnly ?? true,
      unsure: _scorerUnsure,
      verifiedScorerResult: _verifiedScorerResult,
    );
    return SingleChildScrollView(
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.echoKaraoke075PhraseComplete,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (showNumeric && scores != null) ...[
            SizedBox(height: PanAfricanSpacing.md),
            _ScoreRow(label: l10n.echoKaraoke075Tone, value: scores.tone),
            _ScoreRow(label: l10n.echoKaraoke075Rhythm, value: scores.rhythm),
            _ScoreRow(label: l10n.echoKaraoke075Fluency, value: scores.fluency),
          ],
          if (_practiceNotScored || scores?.practiceOnly == true)
            Padding(
              padding: EdgeInsets.only(top: PanAfricanSpacing.sm),
              child: Text(
                l10n.echoKaraoke075Practice,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (_progressFailed)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Icon(Icons.error_outline,
                        color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Your progress could not be fully saved.'),
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: PanAfricanSpacing.xl),
          FilledButton(
            onPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
            child: Text(l10n.echoKaraoke075Done),
          ),
          if (_piece != null && _toneModel != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey<String>('echo-karaoke-next'),
              onPressed: _progressSaving
                  ? null
                  : () {
                      final current = _catalog.indexWhere(
                        (piece) => piece.id == _piece!.id,
                      );
                      if (current >= 0 && current + 1 < _catalog.length) {
                        _piece = _catalog[current + 1];
                        _targetContour =
                            targetContourForPiece(_piece!, _toneModel!);
                      }
                      _lastTakePath = null;
                      _scrollProgress = 0;
                      _startRound();
                    },
              icon: const Icon(Icons.replay),
              label: const Text('Practice again'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final pct = (value * 100).round();
    return Padding(
      padding: EdgeInsets.only(bottom: PanAfricanSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$pct%'),
        ],
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, textAlign: TextAlign.center),
          SizedBox(height: PanAfricanSpacing.lg),
          FilledButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

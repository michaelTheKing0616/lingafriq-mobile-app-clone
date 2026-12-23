import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import '../../games/gamekit/all_games_registry.dart';
import '../../games/gamekit/game_difficulty.dart';
import '../../games/gamekit/game_feedback.dart';
import '../../games/gamekit/game_result.dart';
import '../../games/gamekit/game_scoring.dart';
import '../../screens/games/game_mastery_results_screen.dart';
import '../../screens/pronunciation/tone_overlay_view.dart';
import '../../games/gamekit/game_session.dart' as gamekit_session;
import '../../games/gamekit/game_turn_context.dart';
import '../../learning/pronunciation/tone_models.dart';
import '../../providers/dio_provider.dart' show client;
import '../../services/feature_flag_service.dart';
import '../../services/lens/lens_scoring_client.dart';
import '../../services/voice/audio_recording_service.dart';
import '../../utils/pan_african_design_system.dart';
import '../tone_forge/tone_forge_models.dart';
import 'contour_overlay.dart';
import 'drum_timbre_synth.dart';
import 'talking_drum_game.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

enum _TalkingDrumPhase {
  loading,
  perception,
  whyWrong,
  production,
  empty,
  unavailable,
  error,
  offline,
}

typedef TalkingDrumCatalogLoader = Future<ToneModelsCatalog> Function();

typedef TalkingDrumPoolLoader = Future<ToneGamePoolBuildResult> Function({
  required ToneModelsCatalog catalog,
  required String languageCode,
  required int fetchLimit,
});

/// Flagship Talking Drum — lexicon tones + real scorer overlay (P8-920).
class TalkingDrumScreen extends ConsumerStatefulWidget {
  const TalkingDrumScreen({
    super.key,
    required this.language,
    this.level,
    this.onBack,
    this.catalogLoader,
    this.poolLoader,
  });

  final String language;
  final String? level;
  final VoidCallback? onBack;
  final TalkingDrumCatalogLoader? catalogLoader;
  final TalkingDrumPoolLoader? poolLoader;

  static const Key emptyKey = ValueKey<String>('talking-drum-empty');
  static const Key unavailableKey = ValueKey<String>('talking-drum-unavailable');

  @override
  ConsumerState<TalkingDrumScreen> createState() => _TalkingDrumScreenState();
}

class _TalkingDrumScreenState extends ConsumerState<TalkingDrumScreen> {
  final DrumTimbreSynth _synth = DrumTimbreSynth();
  final AudioRecordingService _recorder = AudioRecordingService();
  final GameKitLearnerGraphWriter _graphWriter = GameKitLearnerGraphWriter();

  _TalkingDrumPhase _phase = _TalkingDrumPhase.loading;
  ToneLanguageModel? _inventory;
  List<ToneGameLexeme> _pool = const [];
  TalkingDrumPerceptionTurn? _turn;
  ToneGameLexeme? _currentLexeme;
  String? _selectedId;
  bool _showVerdict = false;
  bool _lastCorrect = false;
  List<double>? _learnerContour;
  bool _scorerUnsure = false;
  bool _practiceNotScored = true;
  int _round = 0;
  static const int _maxRounds = 5;
  static const int _minVerifiedPhrases = 3;
  late gamekit_session.GameSession _kitSession;
  int _turnCounter = 0;
  bool _openedResults = false;

  @override
  void initState() {
    super.initState();
    _kitSession = gamekit_session.GameSession(
      sessionId: 'talking_drum_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'local',
      gameId: AllGamesRegistry.talkingDrumGameId,
      language: widget.language,
      startTime: DateTime.now(),
    );
    _resolvePracticeMode();
    _bootstrap();
  }

  @override
  void dispose() {
    _synth.cancel();
    super.dispose();
  }

  void _resolvePracticeMode() {
    final flagOn = FeatureFlagService(safeDefault: false).isOn(
      gameKitRealSpeakingScorerFlagKey,
      DateTime.now(),
    );
    final live = gameKitRealScorerLiveForGame(
      featureFlagOn: flagOn,
      gameId: AllGamesRegistry.talkingDrumGameId,
      isSpeakingGame: true,
    );
    _practiceNotScored = gameKitPracticeNotScoredMode(
      isSpeakingGame: true,
      realScorerLive: live,
    );
  }

  Future<ToneGamePoolBuildResult> _defaultPoolLoader({
    required ToneModelsCatalog catalog,
    required String languageCode,
    required int fetchLimit,
  }) {
    return buildToneGamePool(
      catalog: catalog,
      languageCode: languageCode,
      fetchLimit: fetchLimit,
    );
  }

  Future<void> _bootstrap() async {
    setState(() {
      _phase = _TalkingDrumPhase.loading;
      _pool = const [];
      _inventory = null;
      _turn = null;
      _currentLexeme = null;
      _round = 0;
      _openedResults = false;
    });
    try {
      final modelCode = talkingDrumModelCodeForPlayLanguage(widget.language);
      final catalogLoader =
          widget.catalogLoader ?? loadToneModelsCatalogFromAsset;
      final catalog = await catalogLoader();
      if (!mounted) return;
      if (!isToneTrainerAvailable(catalog, modelCode)) {
        setState(() => _phase = _TalkingDrumPhase.unavailable);
        return;
      }
      final poolLoader = widget.poolLoader ?? _defaultPoolLoader;
      final pool = await poolLoader(
        catalog: catalog,
        languageCode: modelCode,
        fetchLimit: 40,
      );
      if (!mounted) return;
      final inventory = pool.inventory;
      if (inventory == null) {
        setState(() => _phase = _TalkingDrumPhase.empty);
        return;
      }
      final verified = talkingDrumVerifiedTonePool(
        lexemes: pool.lexemes,
        inventory: inventory,
      );
      _inventory = inventory;
      _pool = verified;
      if (_pool.length < _minVerifiedPhrases) {
        setState(() => _phase = _TalkingDrumPhase.empty);
        return;
      }
      _kitSession = _kitSession.copyWith(
        language: modelCode,
        metadata: {
          ..._kitSession.metadata,
          if (_practiceNotScored) 'practice_not_scored': true,
        },
      );
      await _loadNextTurn();
    } catch (_) {
      if (!mounted) return;
      setState(() => _phase = _TalkingDrumPhase.error);
    }
  }

  Future<void> _loadNextTurn() async {
    if (_round >= _maxRounds) {
      await _openSharedResults();
      return;
    }
    final inventory = _inventory;
    if (inventory == null || _pool.length < _minVerifiedPhrases) {
      setState(() => _phase = _TalkingDrumPhase.empty);
      return;
    }
    final rng = Random();
    final lexeme = _pool[rng.nextInt(_pool.length)];
    final turn = buildTalkingDrumPerceptionTurn(
      lexeme: lexeme,
      pool: _pool,
      inventory: inventory,
      rng: rng,
    );
    if (turn == null) {
      setState(() => _phase = _TalkingDrumPhase.empty);
      return;
    }
    _round++;
    _currentLexeme = lexeme;
    _turn = turn;
    _selectedId = null;
    _showVerdict = false;
    _learnerContour = null;
    _scorerUnsure = false;
    setState(() => _phase = _TalkingDrumPhase.perception);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    await _synth.playContour(turn.contour, reducedMotion: reduceMotion);
  }

  Future<void> _openSharedResults() async {
    if (!mounted || _openedResults) return;
    _openedResults = true;
    final session = _kitSession.copyWith(
      metadata: {
        ..._kitSession.metadata,
        if (_practiceNotScored) 'practice_not_scored': true,
      },
    );
    final payload = GameMasteryResultsPayload.fromSession(session);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameMasteryResultsScreen(
          payload: GameMasteryResultsPayload(
            session: payload.session,
            skillDeltas: payload.skillDeltas,
            serverXpAwarded: payload.serverXpAwarded,
            practiceNotScored: _practiceNotScored || payload.practiceNotScored,
          ),
          onDone: widget.onBack ?? () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _pickCandidate(String lexemeId) {
    if (_showVerdict || _turn == null) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedId = lexemeId);
    final correct = talkingDrumPerceptionIsCorrect(
      selectedLexemeId: lexemeId,
      correctLexemeId: _turn!.correctLexemeId,
    );
    final started = DateTime.now();
    scheduleMicrotask(() {
      final elapsed = DateTime.now().difference(started).inMilliseconds;
      assert(elapsed <= GameKitFeedbackBudget.tapToFeedbackP95Ms + 50);
      setState(() {
        _lastCorrect = correct;
        _showVerdict = true;
        _phase = correct ? _TalkingDrumPhase.production : _TalkingDrumPhase.whyWrong;
      });
      _recordPerceptionTurn(correct);
    });
  }

  Future<void> _recordPerceptionTurn(bool correct) async {
    final q = _currentLexeme;
    if (q == null) return;
    final l10n = l10nOf(context);
    final score = correct
        ? GameScore.correct(accuracy: 1)
        : GameScore.incorrect(accuracy: 0);
    final turnContext = GameTurnContext(
      content: q,
      input: _selectedId,
      session: _kitSession,
      metadata: {
        'itemId': q.lexemeId,
        'skillId': 'tone:${q.language}',
        'gameCategory': 'listening',
      },
    );
    final result = GameTurnResult(
      score: _practiceNotScored && !correct
          ? GameScore.honestPractice(message: l10n.talkingDrum920HonestPractice)
          : score,
      feedback: GameFeedback.neutral(
        message: correct
            ? l10n.talkingDrum920HeardContour
            : l10n.talkingDrum920ListenAgain,
        animationEvent: AnimationEvent.listening,
      ),
      difficultyUpdate: GameDifficultyUpdate.maintain(),
      timestamp: DateTime.now(),
    );
    _kitSession = await _graphWriter.recordTurn(
      session: _kitSession,
      context: turnContext,
      result: result,
      turnId: 'td_${_turnCounter++}',
      queueOnly: true,
    );
  }

  Future<void> _startProduction() async {
    if (_currentLexeme == null) return;
    final granted = await _recorder.requestPermission();
    if (!granted) {
      setState(() => _phase = _TalkingDrumPhase.error);
      return;
    }
    setState(() => _phase = _TalkingDrumPhase.production);
  }

  Future<void> _finishRecording() async {
    final path = await _recorder.stopRecording();
    final lexeme = _currentLexeme;
    if (path == null || lexeme == null) {
      setState(() {
        _scorerUnsure = true;
        _learnerContour = null;
        _phase = _TalkingDrumPhase.production;
      });
      return;
    }
    final scorer = const LensScoringClient();
    final dio = ref.read(client);
    final outcome = await scorer.scoreUtterance(
      post: (p, data) => dio.post(p, data: data),
      audioPath: path,
      expectedText: lexeme.toneMarkedForm,
      language: lexeme.language,
    );
    if (outcome.phase == ToneOverlayStatus.unsure) {
      setState(() {
        _scorerUnsure = true;
        _learnerContour = null;
      });
      return;
    }
    if (outcome.phase == ToneOverlayStatus.error) {
      setState(() {
        _scorerUnsure = true;
        _learnerContour = null;
        _phase = _TalkingDrumPhase.offline;
      });
      return;
    }
    final heights = <double>[];
    for (final syllable in outcome.syllables) {
      if (syllable.learnerContour.isEmpty) continue;
      final sum = syllable.learnerContour.fold<double>(0, (a, b) => a + b);
      heights.add(sum / syllable.learnerContour.length);
    }
    if (heights.isEmpty) {
      setState(() {
        _scorerUnsure = true;
        _learnerContour = null;
      });
      return;
    }
    setState(() {
      _learnerContour = learnerContourFromSyllableHeights(heights);
      _scorerUnsure = false;
    });
  }

  Future<void> _holdSpeakStart() async {
    await _recorder.startRecording();
  }

  Widget _statusScaffold({required Widget child}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final l10n = l10nOf(context);
    return _statusScaffold(
      child: LingEmptyState(
        key: TalkingDrumScreen.emptyKey,
        title: l10n.talkingDrum920UnderReview,
        whatHappened: l10n.talkingDrum920EmptyWhat,
        why: l10n.talkingDrum920EmptyWhy,
        whatToDo: l10n.talkingDrum920EmptyNext,
        actionLabel: l10n.talkingDrum920Retry,
        unavailableLabel: l10n.commonStateUnavailable,
        onAction: _bootstrap,
      ),
    );
  }

  Widget _unavailableState(BuildContext context) {
    final l10n = l10nOf(context);
    return _statusScaffold(
      child: LingErrorState(
        key: TalkingDrumScreen.unavailableKey,
        whatHappened: l10n.talkingDrum920UnavailableWhat,
        why: l10n.talkingDrum920UnavailableWhy,
        whatToDo: l10n.talkingDrum920UnavailableNext,
        actionLabel: l10n.talkingDrum920Retry,
        unavailableLabel: l10n.commonStateUnavailable,
        onAction: _bootstrap,
      ),
    );
  }

  Widget _errorState(BuildContext context) {
    final l10n = l10nOf(context);
    return _statusScaffold(
      child: LingErrorState(
        key: TalkingDrumScreen.unavailableKey,
        whatHappened: l10n.talkingDrum920LoadErrorWhat,
        why: l10n.talkingDrum920LoadErrorWhy,
        whatToDo: l10n.talkingDrum920LoadErrorNext,
        actionLabel: l10n.talkingDrum920Retry,
        unavailableLabel: l10n.commonStateUnavailable,
        onAction: _bootstrap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.talkingDrum920Progress(_round, _maxRounds)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack ?? () => Navigator.of(context).pop(),
        ),
      ),
      body: switch (_phase) {
        _TalkingDrumPhase.loading =>
          const Center(child: CircularProgressIndicator()),
        _TalkingDrumPhase.empty => _emptyState(context),
        _TalkingDrumPhase.unavailable => _unavailableState(context),
        _TalkingDrumPhase.error => _errorState(context),
        _TalkingDrumPhase.offline => _statusScaffold(
            child: LingErrorState(
              key: TalkingDrumScreen.unavailableKey,
              whatHappened: l10n.talkingDrum920ScorerUnavailableWhat,
              why: l10n.talkingDrum920ScorerUnavailableWhy,
              whatToDo: l10n.talkingDrum920ScorerUnavailableNext,
              actionLabel: l10n.talkingDrum920Continue,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadNextTurn,
            ),
          ),
        _ => Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_practiceNotScored) const _PracticeBanner(),
                if (_turn != null) ...[
                  TalkingDrumContourOverlay(
                    nativeContour: _turn!.contour,
                    learnerContour: _learnerContour,
                    unsure: _scorerUnsure,
                  ),
                  SizedBox(height: PanAfricanSpacing.md),
                ],
                Expanded(child: _bodyForPhase(context)),
              ],
            ),
          ),
      },
    );
  }

  Widget _bodyForPhase(BuildContext context) {
    switch (_phase) {
      case _TalkingDrumPhase.perception:
        return _buildPerception(context);
      case _TalkingDrumPhase.whyWrong:
        return _buildWhyWrong(context);
      case _TalkingDrumPhase.production:
        return _buildProduction(context);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildPerception(BuildContext context) {
    final l10n = l10nOf(context);
    final turn = _turn!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.talkingDrum920MatchPrompt,
          style: PanAfricanTypography.titleMedium(context),
        ),
        SizedBox(height: PanAfricanSpacing.md),
        ...turn.candidates.map((c) {
          final selected = _selectedId == c.lexemeId;
          return Padding(
            padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
            child: Semantics(
              button: true,
              label: c.label,
              child: FilledButton.tonal(
                onPressed: _showVerdict ? null : () => _pickCandidate(c.lexemeId),
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(48.h),
                  backgroundColor: selected
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                ),
                child: Text(c.label, textAlign: TextAlign.center),
              ),
            ),
          );
        }),
        if (_showVerdict && _lastCorrect)
          FilledButton(
            onPressed: _startProduction,
            child: Text(l10n.talkingDrum920SpeakPhrase),
          ),
      ],
    );
  }

  Widget _buildWhyWrong(BuildContext context) {
    final l10n = l10nOf(context);
    final correct = _currentLexeme?.toneMarkedForm ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.hearing_rounded, size: 40.sp, color: ModernGriotColors.primary),
        SizedBox(height: PanAfricanSpacing.sm),
        Text(
          l10n.talkingDrum920DrumAskedFor,
          style: PanAfricanTypography.titleSmall(context),
        ),
        Text(
          correct,
          style: PanAfricanTypography.headlineSmall(context),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: PanAfricanSpacing.md),
        FilledButton(
          onPressed: _loadNextTurn,
          child: Text(l10n.talkingDrum920TryAnother),
        ),
      ],
    );
  }

  Widget _buildProduction(BuildContext context) {
    final l10n = l10nOf(context);
    final lexeme = _currentLexeme!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          lexeme.toneMarkedForm,
          style: PanAfricanTypography.displaySmall(context),
          textAlign: TextAlign.center,
        ),
        if (lexeme.englishGloss != null)
          Text(
            lexeme.englishGloss!,
            textAlign: TextAlign.center,
            style: PanAfricanTypography.bodyMedium(context),
          ),
        SizedBox(height: PanAfricanSpacing.lg),
        Semantics(
          button: true,
          label: l10n.talkingDrum920HoldToSpeakSemantics,
          child: Listener(
            onPointerDown: (_) => _holdSpeakStart(),
            onPointerUp: (_) => _finishRecording(),
            onPointerCancel: (_) => _finishRecording(),
            child: Container(
              height: 56.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
              ),
              child: Text(
                l10n.talkingDrum920HoldToSpeak,
                style: PanAfricanTypography.labelLarge(context).copyWith(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
        if (_scorerUnsure)
          Padding(
            padding: EdgeInsets.only(top: PanAfricanSpacing.md),
            child: Text(
              l10n.talkingDrum920ScorerUnsure,
              style: PanAfricanTypography.bodySmall(context),
            ),
          ),
        SizedBox(height: PanAfricanSpacing.md),
        OutlinedButton(
          onPressed: _loadNextTurn,
          child: Text(l10n.talkingDrum920NextDrum),
        ),
      ],
    );
  }
}

class _PracticeBanner extends StatelessWidget {
  const _PracticeBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
      child: Text(
        l10nOf(context).talkingDrum920PracticeBanner,
        style: PanAfricanTypography.labelMedium(context),
      ),
    );
  }
}

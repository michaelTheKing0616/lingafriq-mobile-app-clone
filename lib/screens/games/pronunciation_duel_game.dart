import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/game/phrase_card_model.dart';
import '../../models/game/game_session_model.dart';
import '../../providers/dio_provider.dart';
import '../../providers/game_provider.dart';
import '../../services/voice/audio_recording_service.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../utils/pan_african_design_system.dart';
import '../../widgets/content/vocab_audio_controls.dart';
import '../../widgets/griot/griot_widgets.dart';
import '../../widgets/game/game_widgets.dart';
import '../pronunciation/tone_overlay_view.dart';
import 'base_game_screen.dart';

class PronunciationDuelGame extends BaseGameScreen {
  const PronunciationDuelGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
  });

  @override
  GameType getGameType() => GameType.pronunciationDuel;

  @override
  ConsumerState<PronunciationDuelGame> createState() =>
      _PronunciationDuelGameState();
}

class _PronunciationDuelGameState
    extends BaseGameScreenState<PronunciationDuelGame>
    with TickerProviderStateMixin {
  final List<PhraseCard> _cards = [];
  final AudioRecordingService _recorder = AudioRecordingService();
  int _currentIndex = 0;
  bool _isRecording = false;
  bool _isPlayingNative = false;
  bool _practiceComplete = false;
  bool _isScoring = false;
  bool _scoringUnavailable = false;
  String? _lastAudioPath;
  String? _scorerFeedback;
  List<SyllableToneOverlayRow> _toneRows = [];
  ToneOverlayStatus? _toneStatus;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  // Simulated waveform amplitudes
  List<double> _nativeAmplitudes = [];
  List<double> _userAmplitudes = [];

  @override
  int getCardCount() => 5;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _generateNativeAmplitudes();
  }

  @override
  Future<void> onGameInitialized() async {
    final gameProv = ref.read(gameProvider.notifier);
    _cards.addAll(gameProv.availableCards);
  }

  void _generateNativeAmplitudes() {
    final rng = Random(42);
    _nativeAmplitudes = List.generate(16, (_) => 0.2 + rng.nextDouble() * 0.8);
  }

  PhraseCard? get _currentCard =>
      _currentIndex < _cards.length ? _cards[_currentIndex] : null;

  void _playNative() {
    if (_isPlayingNative) return;
    HapticFeedback.lightImpact();
    setState(() => _isPlayingNative = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isPlayingNative = false);
    });
  }

  Future<void> _toggleRecording() async {
    HapticFeedback.mediumImpact();
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    final path = await _recorder.startRecording();
    if (!mounted) return;
    if (path == null || path.isEmpty) {
      setState(() {
        _isRecording = false;
        _scoringUnavailable = true;
        _clearScoreResult();
        _lastAudioPath = null;
      });
      return;
    }
    setState(() {
      _isRecording = true;
      _lastAudioPath = path;
      _clearScoreResult();
      _scoringUnavailable = false;
      _userAmplitudes = List.generate(16, (_) => 0.05);
    });
    _pulseController.repeat(reverse: true);

    for (int i = 0; i < 6; i++) {
      Future.delayed(Duration(milliseconds: 500 * i), () {
        if (mounted && _isRecording) {
          final rng = Random();
          setState(() {
            _userAmplitudes = List.generate(
                16, (_) => 0.1 + rng.nextDouble() * 0.7);
          });
        }
      });
    }
  }

  Future<void> _stopRecording() async {
    _pulseController.stop();
    _pulseController.value = 0;
    final path = await _recorder.stopRecording();
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      if (path != null && path.isNotEmpty) {
        _lastAudioPath = path;
      }
    });
    await _scoreAttempt();
  }

  Future<void> _scoreAttempt() async {
    final card = _currentCard;
    final audioPath = _lastAudioPath;
    final target = card?.text.trim() ?? '';
    if (audioPath == null || audioPath.isEmpty || target.isEmpty) {
      if (!mounted) return;
      setState(() {
        _isScoring = false;
        _scoringUnavailable = true;
        _clearScoreResult();
      });
      return;
    }

    setState(() {
      _isScoring = true;
      _scoringUnavailable = false;
      _clearScoreResult();
    });

    try {
      final response = await ref.read(client).post(
            '/api/ai/score/utterance',
            data: FormData.fromMap({
              'audio': await MultipartFile.fromFile(
                audioPath,
                filename: 'pronunciation_audio.wav',
              ),
              'expected_text': target,
              'language': widget.language,
            }),
            options: Options(
              validateStatus: (status) => status != null && status < 600,
            ),
          );
      if (!mounted) return;
      final raw = response.data;
      final body = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      final unavailable =
          response.statusCode == 503 || body['retryable'] == true;
      if (unavailable) {
        setState(() {
          _isScoring = false;
          _scoringUnavailable = true;
          _clearScoreResult();
        });
        return;
      }
      if (response.statusCode != 200) {
        setState(() {
          _isScoring = false;
          _scoringUnavailable = true;
          _clearScoreResult();
        });
        return;
      }
      _applyUtteranceResult(body);
    } on DioException catch (error) {
      if (!mounted) return;
      final status = error.response?.statusCode;
      final raw = error.response?.data;
      final body = raw is Map ? Map<String, dynamic>.from(raw) : null;
      final unavailable = status == 503 || body?['retryable'] == true;
      setState(() {
        _isScoring = false;
        _scoringUnavailable = true;
        _clearScoreResult();
      });
      if (unavailable) return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isScoring = false;
        _scoringUnavailable = true;
        _clearScoreResult();
      });
    }
  }

  void _clearScoreResult() {
    _scorerFeedback = null;
    _toneRows = [];
    _toneStatus = null;
  }

  void _applyUtteranceResult(Map<String, dynamic> body) {
    final rows = <SyllableToneOverlayRow>[];
    final rawList = body['syllables'];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map) {
          rows.add(
            SyllableToneOverlayRow.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }
    final feedback = body['feedback'];
    final feedbackText = feedback is String ? feedback.trim() : '';
    final status = (body['status'] as String?)?.toLowerCase() ?? '';
    final retryRequested =
        body['retry_requested'] == true || status == 'unsure';
    final allUnsure = rows.isNotEmpty && rows.every((row) => row.isUnsure);

    if (retryRequested || allUnsure) {
      setState(() {
        _toneRows = rows;
        _toneStatus = ToneOverlayStatus.unsure;
        _scorerFeedback = feedbackText.isEmpty ? null : feedbackText;
        _isScoring = false;
        _scoringUnavailable = true;
      });
      return;
    }

    if (rows.isEmpty && feedbackText.isEmpty) {
      setState(() {
        _isScoring = false;
        _scoringUnavailable = true;
        _clearScoreResult();
      });
      return;
    }

    setState(() {
      _toneRows = rows;
      _toneStatus =
          rows.isEmpty ? null : ToneOverlayStatus.scored;
      _scorerFeedback = feedbackText.isEmpty ? null : feedbackText;
      _isScoring = false;
      _scoringUnavailable = false;
    });
  }

  Future<void> _retryScoring() async {
    if (_lastAudioPath != null && _lastAudioPath!.isNotEmpty) {
      await _scoreAttempt();
      return;
    }
    await _startRecording();
  }

  void _nextCard() {
    if (_currentIndex < _cards.length - 1) {
      setState(() {
        _currentIndex++;
        _userAmplitudes = [];
        _clearScoreResult();
        _scoringUnavailable = false;
        _isScoring = false;
        _lastAudioPath = null;
        _generateNativeAmplitudes();
      });
    } else {
      setState(() => _practiceComplete = true);
    }
  }

  bool get _hasHonestResult =>
      (_scorerFeedback != null && _scorerFeedback!.isNotEmpty) ||
      _toneRows.isNotEmpty;

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  String? get appBarTitle =>
      'Pronunciation (${_currentIndex + 1}/${_cards.length})';

  @override
  Widget buildGameContent(BuildContext context) {
    if (_practiceComplete) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
          child: const Center(child: _PronPracticeBanner()),
        ),
      );
    }
    if (_cards.isEmpty) {
      return Center(
        child: Text('No cards available',
            style: ModernGriotTypography.bodyLarge(context: context)),
      );
    }

    final card = _currentCard;
    if (card == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final progress = _cards.isEmpty ? 0.0 : (_currentIndex + 1) / _cards.length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
        child: Column(
          children: [
            SizedBox(height: PanAfricanSpacing.sm),
            GriotProgressBar(value: progress, height: 6, showGlowTip: true),
            SizedBox(height: PanAfricanSpacing.sm),
            _PronPracticeBanner(
              scoringUnavailable: _scoringUnavailable,
              hasResult: _hasHonestResult,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            // Word display
            Text(card.text,
                style: ModernGriotTypography.headlineLarge(context: context),
                textAlign: TextAlign.center),
            if (card.ipa != null) ...[
              SizedBox(height: PanAfricanSpacing.xxs),
              Text('/${card.ipa}/',
                  style: ModernGriotTypography.bodyMedium(
                      context: context, color: ModernGriotColors.onSurfaceVariant)),
            ],
            SizedBox(height: PanAfricanSpacing.xs),
            Text(card.gloss,
                style: ModernGriotTypography.bodyLarge(
                    context: context, color: ModernGriotColors.onSurfaceVariant),
                textAlign: TextAlign.center),
            SizedBox(height: PanAfricanSpacing.sm),
            VocabAudioControls(language: widget.language, text: card.text, compact: true),
            SizedBox(height: PanAfricanSpacing.lg),
            // Native speaker waveform
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: ModernGriotRadius.borderXl,
                border: Border.all(
                    color: ModernGriotColors.outlineVariant.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.record_voice_over_rounded,
                          size: 18.sp, color: ModernGriotColors.secondary),
                      SizedBox(width: 6.w),
                      Text('Native Speaker',
                          style: ModernGriotTypography.labelLarge(
                              context: context, color: ModernGriotColors.secondary)),
                      const Spacer(),
                      IconButton(
                        onPressed: _playNative,
                        icon: Icon(
                          _isPlayingNative
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_filled_rounded,
                          color: ModernGriotColors.primary,
                          size: 32.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: PanAfricanSpacing.xs),
                  GriotWaveformVisualizer(
                    amplitudes: _nativeAmplitudes,
                    height: 48,
                    animate: _isPlayingNative,
                    activeColor: ModernGriotColors.primary,
                  ),
                ],
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            // User attempt area
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: ModernGriotRadius.borderXl,
                border: Border.all(
                  color: _isRecording
                      ? ModernGriotColors.primary
                      : ModernGriotColors.outlineVariant.withValues(alpha: 0.3),
                  width: _isRecording ? 2 : 1,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.mic_rounded,
                          size: 18.sp, color: ModernGriotColors.tertiary),
                      SizedBox(width: 6.w),
                      Text('Your Attempt',
                          style: ModernGriotTypography.labelLarge(
                              context: context, color: ModernGriotColors.tertiary)),
                    ],
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  if (_userAmplitudes.isNotEmpty)
                    GriotWaveformVisualizer(
                      amplitudes: _userAmplitudes,
                      height: 48,
                      animate: _isRecording,
                      activeColor: ModernGriotColors.tertiary,
                    )
                  else
                    SizedBox(
                      height: 48.h,
                      child: Center(
                        child: Text('Tap the record button to begin',
                            style: ModernGriotTypography.bodySmall(
                                context: context,
                                color: ModernGriotColors.onSurfaceVariant)),
                      ),
                    ),
                ],
              ),
            ),
            if (_isScoring) ...[
              SizedBox(height: PanAfricanSpacing.md),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_hasHonestResult) ...[
              SizedBox(height: PanAfricanSpacing.md),
              _DuelScoreResult(
                feedback: _scorerFeedback,
                toneRows: _toneRows,
                toneStatus: _toneStatus,
              ),
            ],
            if (_scoringUnavailable) ...[
              SizedBox(height: PanAfricanSpacing.md),
              _DuelScoringUnavailable(onRetry: _retryScoring),
            ],
            SizedBox(height: PanAfricanSpacing.lg),
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (context, child) => Transform.scale(
                scale: _isRecording ? _pulseAnim.value : 1.0,
                child: child,
              ),
              child: GestureDetector(
                onTap: _isScoring ? null : _toggleRecording,
                child: Container(
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _isRecording
                        ? null
                        : ModernGriotGradients.signatureGradient,
                    color: _isRecording ? ModernGriotColors.error : null,
                    boxShadow: ModernGriotShadows.fab,
                  ),
                  child: Icon(
                    _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                    color: ModernGriotColors.onPrimary,
                    size: 32.sp,
                  ),
                ),
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            GriotGradientButton(
              label: _currentIndex < _cards.length - 1
                  ? 'Next Word'
                  : 'Finish Game',
              icon: Icons.arrow_forward_rounded,
              onPressed: (_isRecording || _isScoring) ? null : _nextCard,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            // Cultural note
            if (card.contextExamples.isNotEmpty)
              GameCulturalNoteCard(
                title: 'Pronunciation Tip',
                body: card.contextExamples.first,
                icon: Icons.tips_and_updates_rounded,
              ),
            SizedBox(height: PanAfricanSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _PronPracticeBanner extends StatelessWidget {
  const _PronPracticeBanner({
    this.scoringUnavailable = false,
    this.hasResult = false,
  });

  final bool scoringUnavailable;
  final bool hasResult;

  static const _copy = <String, String>{
    'pron.practice_mode': 'Practice mode',
    'pron.scoring_soon': 'No score is shown until scoring returns a result.',
    'pron.unavailable':
        'We could not score your speech. The scorer is temporarily unavailable. Try again in a moment; no score is shown.',
  };

  @override
  Widget build(BuildContext context) {
    final practiceMode = _copy['pron.practice_mode']!;
    final scoringSoon = _copy['pron.scoring_soon']!;
    final unavailable = _copy['pron.unavailable']!;
    final subtitle = scoringUnavailable
        ? unavailable
        : hasResult
            ? 'Scoring returned a result for this attempt.'
            : scoringSoon;
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      excludeSemantics: true,
      label: '$practiceMode. $subtitle',
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        decoration: BoxDecoration(
          color: cs.secondaryContainer,
          borderRadius: ModernGriotRadius.borderXl,
        ),
        child: Column(
          children: [
            Text(
              practiceMode,
              style: ModernGriotTypography.labelLarge(
                context: context,
                color: cs.onSecondaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: PanAfricanSpacing.xxs),
            Text(
              subtitle,
              style: ModernGriotTypography.bodySmall(
                context: context,
                color: cs.onSecondaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DuelScoreResult extends StatelessWidget {
  const _DuelScoreResult({
    required this.feedback,
    required this.toneRows,
    required this.toneStatus,
  });

  final String? feedback;
  final List<SyllableToneOverlayRow> toneRows;
  final ToneOverlayStatus? toneStatus;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spoken = feedback ??
        (toneRows.isEmpty
            ? 'Scoring returned a result for this attempt.'
            : buildToneOverlayAccessibilitySummary(toneRows));
    return Semantics(
      liveRegion: true,
      label: spoken,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: ModernGriotRadius.borderXl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (toneRows.isNotEmpty && toneStatus != null)
              ToneOverlayView(
                status: toneStatus!,
                syllables: toneRows,
              ),
            if (feedback != null && feedback!.isNotEmpty) ...[
              if (toneRows.isNotEmpty) SizedBox(height: PanAfricanSpacing.xs),
              Text(
                feedback!,
                style: ModernGriotTypography.bodyMedium(context: context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DuelScoringUnavailable extends StatelessWidget {
  const _DuelScoringUnavailable({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          _PronPracticeBanner._copy['pron.unavailable']!,
          style: ModernGriotTypography.bodyMedium(context: context),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: PanAfricanSpacing.sm),
        GriotGradientButton(
          label: 'Retry',
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

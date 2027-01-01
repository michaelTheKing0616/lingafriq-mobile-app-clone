import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/brand_fill.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import '../../models/game/phrase_card_model.dart';
import '../../models/game/game_session_model.dart';
import '../../providers/dio_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/user_provider.dart';
import 'word_match_game.dart' show wordMatchVocabularyWritebackMetadata;
import '../../services/voice/audio_recording_service.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../utils/pan_african_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import '../../widgets/game/game_widgets.dart';
import '../pronunciation/tone_overlay_view.dart';
import 'base_game_screen.dart';

const Set<String> _kFallbackCardTags = {
  'universal-fallback',
  'language-words',
};

/// True when [card] is tagged as universal-fallback or language-words content.
bool pronunciationDuelIsFallbackCard(PhraseCard card) {
  return card.tags.any(_kFallbackCardTags.contains);
}

/// Session cards that are real learner or verified content.
///
/// Fallback-tagged cards are excluded. Empty prompt or gloss cards are skipped.
/// Does not invent cards, audio, or scores.
List<PhraseCard> selectPronunciationDuelCards(List<PhraseCard> loadedCards) {
  final selected = <PhraseCard>[];
  final seen = <String>{};
  for (final card in loadedCards) {
    if (pronunciationDuelIsFallbackCard(card)) continue;
    final text = card.text.trim();
    final gloss = card.gloss.trim();
    if (text.isEmpty || gloss.isEmpty) continue;
    if (!seen.add(card.cardId)) continue;
    selected.add(card);
  }
  return selected;
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool pronunciationDuelHasRealRecording(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

class PronunciationDuelGame extends BaseGameScreen {
  const PronunciationDuelGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.loadedCardsResolver,
    this.playNativeAudio,
    @visibleForTesting this.recordingForTesting,
  });

  final Future<String?> Function()? recordingForTesting;

  final List<PhraseCard> Function()? loadedCardsResolver;
  final Future<void> Function(String audioPath)? playNativeAudio;

  static const Key emptyKey = ValueKey<String>('pronunciation-duel-empty');
  static const Key retryKey = ValueKey<String>('pronunciation-duel-retry');
  static const Key audioMissingKey =
      ValueKey<String>('pronunciation-duel-audio-missing');
  static const Key playAudioKey =
      ValueKey<String>('pronunciation-duel-play-audio');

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
  bool _isScoring = false;
  bool _scoringUnavailable = false;
  bool _contentEmpty = false;
  String? _lastAudioPath;
  String? _scorerFeedback;
  String? _audioNotice;
  List<SyllableToneOverlayRow> _toneRows = [];
  ToneOverlayStatus? _toneStatus;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;
  AudioPlayer? _audioPlayer;
  StreamSubscription<double>? _amplitudeSub;
  StreamSubscription<PlayerState>? _playerStateSub;

  /// Real recorder amplitudes only. Empty until the mic reports a sample.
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
  }

  @override
  Future<void> onGameInitialized() async {
    _bindSessionCards();
  }

  void _bindSessionCards() {
    final loaded = widget.loadedCardsResolver?.call() ??
        ref.read(gameProvider.notifier).availableCards;
    final selected = selectPronunciationDuelCards(loaded);
    _cards
      ..clear()
      ..addAll(selected);
    _currentIndex = 0;
    _contentEmpty = _cards.isEmpty;
    _userAmplitudes = [];
    _clearScoreResult();
    _scoringUnavailable = false;
    _isScoring = false;
    _lastAudioPath = null;
    _audioNotice = _cards.isEmpty ? null : _missingAudioNotice(_cards.first);
    if (mounted) setState(() {});
  }

  String? _missingAudioNotice(PhraseCard card) {
    if (pronunciationDuelHasRealRecording(card.audioNativeUrl)) return null;
    return l10nOf(context).pronunciationDuel073AudioMissing;
  }

  /// P-143: one outcome per card, taken only from the scorer's verified
  /// per-syllable correctness. Unsure or missing verdicts record nothing.
  final List<({String vocabId, bool correct})> _verifiedOutcomes =
      <({String vocabId, bool correct})>[];
  bool _outcomesWritten = false;
  bool _finishingDuel = false;
  bool _advancingDuel = false;
  final Map<String, bool> _duelProgress = <String, bool>{};

  void _recordVerifiedOutcome(List<SyllableToneOverlayRow> rows) {
    final card = _currentCard;
    final id = card?.cardId.trim() ?? '';
    if (id.isEmpty || rows.isEmpty) return;
    if (rows.any((row) => row.isUnsure || row.correct == null)) return;
    _duelProgress[id] = rows.every((row) => row.correct == true);
    _verifiedOutcomes.add((
      vocabId: id,
      correct: rows.every((row) => row.correct == true),
    ));
  }

  String? _storedLearnerId() {
    try {
      return ref.read(userProvider)?.id.toString();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> finishGame() async {
    if (_finishingDuel) return;
    _finishingDuel = true;
    final progress = Map<String, bool>.of(_duelProgress);
    await waitForGameSession();
    if (!mounted) return;
    for (var i = 0; i < _cards.length; i++) {
      final card = _cards[i];
      final correct = progress[card.cardId.trim()];
      // Skipped, unavailable and unsure attempts are not mastery evidence.
      if (correct == null) continue;
      await recordRoundTurn(
        index: i,
        cardId: card.cardId,
        result: correct ? GameResult.correct : GameResult.incorrect,
        confidence: correct ? 1.0 : 0.0,
        feedback: turnFeedbackWithWord(
          const <String, dynamic>{},
          word: card.text,
          audioPath: card.audioNativeUrl,
        ),
        deferred: true,
      );
      if (!mounted) return;
    }
    if (!_outcomesWritten && _verifiedOutcomes.isNotEmpty) {
      _outcomesWritten = true;
      await wordMatchVocabularyWritebackMetadata(
        sessionId:
            'pronunciation_duel_${DateTime.now().millisecondsSinceEpoch}',
        learnerId: _storedLearnerId(),
        outcomes: List.of(_verifiedOutcomes),
        base: const <String, dynamic>{},
      );
    }
    if (!mounted) return;
    await super.finishGame();
  }

  PhraseCard? get _currentCard =>
      _currentIndex < _cards.length ? _cards[_currentIndex] : null;

  Future<void> _playNative() async {
    if (_isPlayingNative) return;
    final card = _currentCard;
    final path = card?.audioNativeUrl?.trim();
    if (path == null ||
        path.isEmpty ||
        !pronunciationDuelHasRealRecording(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).pronunciationDuel073AudioMissing;
      });
      return;
    }

    HapticFeedback.lightImpact();
    try {
      final custom = widget.playNativeAudio;
      if (custom != null) {
        setState(() => _isPlayingNative = true);
        await custom(path);
        if (!mounted) return;
        setState(() {
          _isPlayingNative = false;
          _audioNotice = null;
        });
        return;
      }
      await _playExistingAudio(path);
      if (!mounted) return;
      setState(() => _audioNotice = null);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPlayingNative = false;
        _audioNotice = l10nOf(context).pronunciationDuel073AudioMissing;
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
    _playerStateSub?.cancel();
    _playerStateSub = player.playerStateStream.listen((state) {
      if (!mounted) return;
      final playing = state.playing &&
          state.processingState != ProcessingState.completed;
      if (_isPlayingNative != playing) {
        setState(() => _isPlayingNative = playing);
      }
    });
    if (mounted) setState(() => _isPlayingNative = true);
    await player.play();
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
    if (_finishingDuel || _advancingDuel || _isScoring) return;
    final testRecording = widget.recordingForTesting;
    final path = testRecording != null
        ? await testRecording()
        : await _recorder.startRecording();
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
    _amplitudeSub?.cancel();
    setState(() {
      _isRecording = true;
      _lastAudioPath = path;
      _clearScoreResult();
      _scoringUnavailable = false;
      _userAmplitudes = [];
    });
    if (!(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
      _pulseController.repeat(reverse: true);
    }
    _amplitudeSub = _recorder.amplitudeStream.listen((amplitude) {
      if (!mounted || !_isRecording) return;
      setState(() {
        final next = List<double>.from(_userAmplitudes)..add(amplitude);
        _userAmplitudes =
            next.length > 16 ? next.sublist(next.length - 16) : next;
      });
    });
  }

  Future<void> _stopRecording() async {
    _pulseController.stop();
    _pulseController.value = 0;
    await _amplitudeSub?.cancel();
    _amplitudeSub = null;
    final testRecording = widget.recordingForTesting;
    final path = testRecording != null
        ? await testRecording()
        : await _recorder.stopRecording();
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

    _recordVerifiedOutcome(rows);
    setState(() {
      _toneRows = rows;
      _toneStatus = rows.isEmpty ? null : ToneOverlayStatus.scored;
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

  Future<void> _nextCard() async {
    if (_advancingDuel || _finishingDuel || _isRecording || _isScoring) return;
    _advancingDuel = true;
    try {
      await _advanceCard();
    } finally {
      _advancingDuel = false;
    }
  }

  Future<void> _advanceCard() async {
    if (_currentIndex < _cards.length - 1) {
      await _audioPlayer?.stop();
      if (!mounted) return;
      setState(() {
        _currentIndex++;
        _userAmplitudes = [];
        _clearScoreResult();
        _scoringUnavailable = false;
        _isScoring = false;
        _isPlayingNative = false;
        _lastAudioPath = null;
        final next = _currentCard;
        _audioNotice = next == null ? null : _missingAudioNotice(next);
      });
    } else {
      await finishGame();
    }
  }

  bool get _hasHonestResult =>
      (_scorerFeedback != null && _scorerFeedback!.isNotEmpty) ||
      _toneRows.isNotEmpty;

  @override
  void dispose() {
    _amplitudeSub?.cancel();
    _playerStateSub?.cancel();
    _audioPlayer?.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  String? get appBarTitle {
    final l10n = l10nOf(context);
    if (_cards.isEmpty) return l10n.pronunciationDuel073Title;
    return l10n.pronunciationDuel073Progress(
      _currentIndex + 1,
      _cards.length,
    );
  }

  @override
  String? get shellScoreLabel => null;

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    if (_contentEmpty || _cards.isEmpty) {
      return SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingEmptyState(
              key: PronunciationDuelGame.emptyKey,
              title: l10n.pronunciationDuel073EmptyTitle,
              whatHappened: l10n.pronunciationDuel073EmptyWhat,
              why: l10n.pronunciationDuel073EmptyWhy,
              whatToDo: l10n.pronunciationDuel073EmptyNext,
              actionLabel: l10n.pronunciationDuel073Retry,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _bindSessionCards,
            ),
          ),
        ),
      );
    }

    final card = _currentCard;
    if (card == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final progress = _cards.isEmpty ? 0.0 : (_currentIndex + 1) / _cards.length;
    final hasNativeRecording =
        pronunciationDuelHasRealRecording(card.audioNativeUrl);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
        child: Column(
          children: [
            SizedBox(height: PanAfricanSpacing.sm),
            GriotProgressBar(value: progress, height: 6, showGlowTip: false),
            SizedBox(height: PanAfricanSpacing.sm),
            _PronPracticeBanner(
              scoringUnavailable: _scoringUnavailable,
              hasResult: _hasHonestResult,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            Text(card.text,
                style: ModernGriotTypography.headlineLarge(context: context),
                textAlign: TextAlign.center),
            if (card.ipa != null) ...[
              SizedBox(height: PanAfricanSpacing.xxs),
              Text('/${card.ipa}/',
                  style: ModernGriotTypography.bodyMedium(
                      context: context,
                      color: ModernGriotColors.onSurfaceVariant)),
            ],
            SizedBox(height: PanAfricanSpacing.xs),
            Text(card.gloss,
                style: ModernGriotTypography.bodyLarge(
                    context: context,
                    color: ModernGriotColors.onSurfaceVariant),
                textAlign: TextAlign.center),
            SizedBox(height: PanAfricanSpacing.lg),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: ModernGriotRadius.borderXl,
                border: Border.all(
                    color:
                        ModernGriotColors.outlineVariant.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.record_voice_over_rounded,
                          size: 18.sp, color: ModernGriotColors.secondary),
                      SizedBox(width: 6.w),
                      Text(l10n.pronunciationDuel073NativeSpeaker,
                          style: ModernGriotTypography.labelLarge(
                              context: context,
                              color: ModernGriotColors.secondary)),
                      const Spacer(),
                      IconButton(
                        key: PronunciationDuelGame.playAudioKey,
                        tooltip: l10n.pronunciationDuel073PlayRecording,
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
                  if (_audioNotice != null || !hasNativeRecording) ...[
                    SizedBox(height: PanAfricanSpacing.xs),
                    Text(
                      _audioNotice ?? l10n.pronunciationDuel073AudioMissing,
                      key: PronunciationDuelGame.audioMissingKey,
                      style: ModernGriotTypography.bodySmall(context: context),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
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
                      Text(l10n.pronunciationDuel073YourAttempt,
                          style: ModernGriotTypography.labelLarge(
                              context: context,
                              color: ModernGriotColors.tertiary)),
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
                        child: Text(l10n.pronunciationDuel073TapToRecord,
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
              child: Semantics(
                button: true,
                label: _isRecording ? 'Stop recording' : 'Start recording',
                child: GestureDetector(
                onTap: _isScoring ? null : _toggleRecording,
                child: Container(
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording
                        ? ModernGriotColors.error
                        : LingBrandFill.fill,
                  ),
                  child: Icon(
                    _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                    color: LingBrandFill.onFill,
                    size: 32.sp,
                  ),
                ),
              ),
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            _DuelActionButton(
              label: _currentIndex < _cards.length - 1
                  ? l10n.pronunciationDuel073NextWord
                  : l10n.pronunciationDuel073Finish,
              icon: Icons.arrow_forward_rounded,
              onPressed: (_isRecording || _isScoring) ? null : _nextCard,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            if (card.contextExamples.isNotEmpty)
              GameCulturalNoteCard(
                title: l10n.pronunciationDuel073Tip,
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

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final practiceMode = l10n.pron_practice_mode;
    final scoringSoon = l10n.pron_scoring_soon;
    final unavailable = l10n.pron_unavailable;
    final subtitle = scoringUnavailable
        ? unavailable
        : hasResult
            ? l10n.pronunciationDuel073ScoringResult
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
    final l10n = l10nOf(context);
    final cs = Theme.of(context).colorScheme;
    final spoken = feedback ??
        (toneRows.isEmpty
            ? l10n.pronunciationDuel073ScoringResult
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
            if (toneRows.isNotEmpty &&
                !toneRows.any((row) => row.isUnsure || row.correct == null))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(
                      toneRows.every((row) => row.correct == true)
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined,
                      size: 20,
                      color: toneRows.every((row) => row.correct == true)
                          ? const Color(0xFF1E7A3C)
                          : cs.error,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        toneRows.every((row) => row.correct == true)
                            ? 'Correct'
                            : 'Incorrect',
                        style: ModernGriotTypography.bodyMedium(context: context),
                      ),
                    ),
                  ],
                ),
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
    final l10n = l10nOf(context);
    return Column(
      children: [
        Text(
          l10n.pron_unavailable,
          style: ModernGriotTypography.bodyMedium(context: context),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: PanAfricanSpacing.sm),
        _DuelActionButton(
          label: l10n.pronunciationDuel073Retry,
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

class _DuelActionButton extends StatelessWidget {
  const _DuelActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: LingBrandFill.fill,
        foregroundColor: LingBrandFill.onFill,
        minimumSize: const Size(48, 48),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

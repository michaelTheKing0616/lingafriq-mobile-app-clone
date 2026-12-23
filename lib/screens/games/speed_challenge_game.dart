import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/games/speed_round_game.dart';
import 'package:lingafriq/screens/games/word_match_game.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/services/sound_effects_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Minimum due or reviewed words needed to deal a real Speed Challenge round.
const int kSpeedChallengeMinWords = 2;

/// Cap a round so the option list stays usable on a phone.
const int kSpeedChallengeMaxQuestions = 20;

/// Existing session length. Adaptive pacing is not invented here.
const int kSpeedChallengeRoundSeconds = 60;

/// F-062 AC1: seconds added to the sprint countdown after an answer while
/// accuracy is below 80%.
const int kSpeedChallengeAdaptiveExtraSeconds = 5;

/// Extra seconds for adaptive pacing: while accuracy is under 80% the
/// interval lengthens; from 85% it returns to the normal countdown.
/// Between 80% and 85% the current pacing is kept.
int speedChallengeAdaptiveExtraSeconds({
  required bool adaptive,
  required bool calm,
  required int answered,
  required int correct,
  required bool currentlyLengthened,
}) {
  if (!adaptive || calm || answered <= 0) return 0;
  final accuracy = correct / answered;
  if (accuracy < 0.80) return kSpeedChallengeAdaptiveExtraSeconds;
  if (accuracy >= 0.85) return 0;
  return currentlyLengthened ? kSpeedChallengeAdaptiveExtraSeconds : 0;
}

/// Modes inside the single Speed Challenge entry (F-063).
enum SpeedChallengeMode { sprint, rounds }

/// Speed Challenge. Content comes from due or reviewed learner words only.
class SpeedChallengeGame extends ConsumerStatefulWidget {
  /// Null when opened from a Play route that only carries the language name.
  final Language? language;

  /// Play route language name, used when [language] is null.
  final String? languageName;
  final VocabularyStore? vocabularyStore;
  final Future<void> Function()? ensureLocalStore;
  final List<LocalVocabulary> Function(String language)? dueWordsResolver;
  final List<LocalVocabulary> Function(String language)? reviewedWordsResolver;

  /// Mode selected when the entry opens. Legacy Speed Round links open Rounds.
  final SpeedChallengeMode initialMode;

  const SpeedChallengeGame({
    super.key,
    this.initialMode = SpeedChallengeMode.sprint,
    this.language,
    this.languageName,
    this.vocabularyStore,
    this.ensureLocalStore,
    this.dueWordsResolver,
    this.reviewedWordsResolver,
  });

  static const Key emptyKey = ValueKey<String>('speed-challenge-empty');
  static const Key unavailableKey =
      ValueKey<String>('speed-challenge-unavailable');
  static const Key loadingKey = ValueKey<String>('speed-challenge-loading');
  static const Key startKey = ValueKey<String>('speed-challenge-start');
  static const Key countdownKey = ValueKey<String>('speed-challenge-countdown');
  static const Key sprintModeKey = ValueKey<String>('speed-challenge-mode-sprint');
  static const Key roundsModeKey = ValueKey<String>('speed-challenge-mode-rounds');
  static const Key calmModeKey = ValueKey<String>('speed-challenge-calm-mode');
  static const Key adaptiveModeKey =
      ValueKey<String>('speed-challenge-adaptive-mode');

  @override
  ConsumerState<SpeedChallengeGame> createState() => _SpeedChallengeGameState();
}

enum _SpeedChallengeLoadStatus { loading, empty, unavailable, ready }

class _SpeedChallengeGameState extends ConsumerState<SpeedChallengeGame> {
  static const Color _accentColor = PanAfricanColors.kenteBlue;
  List<SpeedQuestion> _questions = [];
  int _currentIndex = 0;
  String? _selectedAnswer;
  int _timeRemaining = kSpeedChallengeRoundSeconds;
  bool _gameStarted = false;
  bool _roundOpen = false;
  bool _calmMode = false;
  bool _adaptiveMode = false;
  bool _adaptiveLengthened = false;
  int _answered = 0;
  int _correct = 0;
  final List<({String vocabId, bool correct})> _vocabOutcomes = [];
  late SpeedChallengeMode _mode = widget.initialMode;
  bool _roundsOpen = false;
  Timer? _timer;
  DateTime? _roundStartedAt;
  _SpeedChallengeLoadStatus _status = _SpeedChallengeLoadStatus.loading;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRound());
  }

  String? _storedLearnerId() {
    try {
      return ref.read(userProvider)?.id.toString();
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _languageKey => widget.language?.name ?? widget.languageName ?? '';
  String get _languageTitle => widget.language?.name ?? widget.languageName ?? '';
  String get _sessionLanguageId =>
      widget.language?.id.toString() ?? widget.languageName ?? '';

  Future<void> _loadRound() async {
    _timer?.cancel();
    setState(() {
      _status = _SpeedChallengeLoadStatus.loading;
      _questions = [];
      _currentIndex = 0;
      _selectedAnswer = null;
      _timeRemaining = kSpeedChallengeRoundSeconds;
      _gameStarted = false;
      _roundOpen = false;
      _roundStartedAt = null;
    });
    try {
      final dueResolver = widget.dueWordsResolver;
      final reviewedResolver = widget.reviewedWordsResolver;
      if (dueResolver == null && reviewedResolver == null) {
        final ensure = widget.ensureLocalStore;
        if (ensure != null) {
          await ensure();
        } else {
          await LocalDatabaseService().init();
        }
      }
      final store = widget.vocabularyStore ?? VocabularyStore();
      final due = dueResolver != null
          ? dueResolver(_languageKey)
          : store.getWordsDueForReview(_languageKey);
      var questions = _questionsFromVocabulary(due);
      if (questions.length < kSpeedChallengeMinWords) {
        final reviewed = reviewedResolver != null
            ? reviewedResolver(_languageKey)
            : store
                .getVocabularyByLanguage(_languageKey)
                .where(_isReviewedWord)
                .toList();
        questions = _questionsFromVocabulary([...due, ...reviewed]);
      }
      if (!mounted) return;
      if (questions.length < kSpeedChallengeMinWords) {
        setState(() {
          _status = _SpeedChallengeLoadStatus.empty;
          _questions = [];
        });
        return;
      }
      setState(() {
        _questions = questions.take(kSpeedChallengeMaxQuestions).toList();
        _status = _SpeedChallengeLoadStatus.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _SpeedChallengeLoadStatus.unavailable;
        _questions = [];
        _roundOpen = false;
        _gameStarted = false;
      });
    }
  }

  bool _isReviewedWord(LocalVocabulary word) {
    return word.lastReviewedAt != null || word.totalReviews > 0;
  }

  List<SpeedQuestion> _questionsFromVocabulary(List<LocalVocabulary> words) {
    final items = <({String prompt, String answer, String vocabId})>[];
    final seen = <String>{};
    for (final word in words) {
      final prompt = word.translation.trim();
      final answer = word.word.trim();
      if (prompt.isEmpty || answer.isEmpty) continue;
      final key = '${prompt.toLowerCase()}|${answer.toLowerCase()}';
      if (!seen.add(key)) continue;
      items.add((prompt: prompt, answer: answer, vocabId: word.id.trim()));
    }
    if (items.length < kSpeedChallengeMinWords) {
      return const [];
    }
    final shuffled =
        List<({String prompt, String answer, String vocabId})>.from(items)
      ..shuffle();
    return shuffled.map((item) {
      final wrongOptions = shuffled
          .where((other) => other.answer != item.answer)
          .map((other) => other.answer)
          .take(3)
          .toList();
      final options = [item.answer, ...wrongOptions]..shuffle();
      return SpeedQuestion(
        prompt: item.prompt,
        correctAnswer: item.answer,
        options: options,
        vocabId: item.vocabId.isEmpty ? null : item.vocabId,
      );
    }).toList();
  }

  void _startGame() {
    if (_status != _SpeedChallengeLoadStatus.ready || _questions.isEmpty) {
      return;
    }
    setState(() {
      _gameStarted = true;
      _roundOpen = true;
      _currentIndex = 0;
      _selectedAnswer = null;
      _timeRemaining = kSpeedChallengeRoundSeconds;
      _roundStartedAt = DateTime.now();
      _adaptiveLengthened = false;
      _answered = 0;
      _correct = 0;
    });
    _vocabOutcomes.clear();

    // Calm mode: no countdown runs and the round ends only when every word is answered.
    if (_calmMode) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_roundOpen) {
        timer.cancel();
        return;
      }
      setState(() {
        _timeRemaining--;
      });
      if (_timeRemaining <= 0) {
        unawaited(_finishRealRound());
      }
    });
  }

  Future<void> _finishRealRound() async {
    if (!_roundOpen) return;
    _roundOpen = false;
    _timer?.cancel();
    if (!mounted) return;
    await _openSharedResults();
  }

  Future<void> _openSharedResults() async {
    if (!mounted) return;
    final started = _roundStartedAt ?? DateTime.now();
    final sessionId =
        'speed_challenge_${_sessionLanguageId}_${started.millisecondsSinceEpoch}';
    final learnerId = _storedLearnerId();
    final metadata = await wordMatchVocabularyWritebackMetadata(
      sessionId: sessionId,
      learnerId: learnerId,
      outcomes: List.of(_vocabOutcomes),
      base: const {'practice_not_scored': true},
    );
    if (!mounted) return;
    final session = GameSession(
      sessionId: sessionId,
      userId: learnerId ?? 'local',
      gameId: 'speed_challenge',
      language: _languageKey,
      startTime: started,
      metadata: metadata,
    );
    final payload = GameMasteryResultsPayload(
      session: session,
      skillDeltas: skillDeltasFromGameSession(session),
      practiceNotScored: true,
    );
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameMasteryResultsScreen(payload: payload),
      ),
    );
  }

  void _selectAnswer(String answer) {
    if (!_gameStarted || !_roundOpen) return;

    setState(() {
      _selectedAnswer = answer;
    });

    final isCorrect = answer == _questions[_currentIndex].correctAnswer;
    _answered++;
    if (isCorrect) _correct++;
    final vocabId = _questions[_currentIndex].vocabId;
    if (vocabId != null) {
      _vocabOutcomes.add((vocabId: vocabId, correct: isCorrect));
    }
    final extra = speedChallengeAdaptiveExtraSeconds(
      adaptive: _adaptiveMode,
      calm: _calmMode,
      answered: _answered,
      correct: _correct,
      currentlyLengthened: _adaptiveLengthened,
    );
    if (extra > 0) {
      setState(() {
        _timeRemaining += extra;
        _adaptiveLengthened = true;
      });
    } else {
      _adaptiveLengthened = false;
    }
    final soundEffects = ref.read(soundEffectsProvider);
    if (isCorrect) {
      soundEffects.playCorrect();
    } else {
      soundEffects.playIncorrect();
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted || !_roundOpen) return;
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedAnswer = null;
        });
      } else {
        unawaited(_finishRealRound());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final colorScheme = Theme.of(context).colorScheme;

    if (_roundsOpen) {
      // Rounds mode runs the existing Speed Round inside this entry.
      return SpeedRoundGame(
        key: const ValueKey<String>('speed-challenge-rounds'),
        language: _languageKey,
        vocabularyStore: widget.vocabularyStore,
        ensureLocalStore: widget.ensureLocalStore,
        reviewedWordsResolver: widget.reviewedWordsResolver,
        onBack: () {
          if (mounted) setState(() => _roundsOpen = false);
        },
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          await _handleExitRequest();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: Semantics(
            label: l10n.speedChallenge062Back,
            button: true,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios,
                  semanticLabel: l10n.speedChallenge062Back,
                ),
                onPressed: _handleExitRequest,
              ),
            ),
          ),
          title: Text(l10n.speedChallenge062Title(_languageTitle)),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_accentColor, ModernGriotColors.primary],
              ),
            ),
          ),
        ),
        body: _buildBody(l10n, colorScheme),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, ColorScheme colorScheme) {
    switch (_status) {
      case _SpeedChallengeLoadStatus.loading:
        return Center(
          key: SpeedChallengeGame.loadingKey,
          child: Text(l10n.speedChallenge062Loading),
        );
      case _SpeedChallengeLoadStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingEmptyState(
              key: SpeedChallengeGame.emptyKey,
              title: l10n.speedChallenge062EmptyTitle,
              whatHappened: l10n.speedChallenge062EmptyWhat,
              why: l10n.speedChallenge062EmptyWhy,
              whatToDo: l10n.speedChallenge062EmptyNext,
              actionLabel: l10n.tryAgain,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadRound,
            ),
          ),
        );
      case _SpeedChallengeLoadStatus.unavailable:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingErrorState(
              key: SpeedChallengeGame.unavailableKey,
              whatHappened: l10n.speedChallenge062UnavailableWhat,
              why: l10n.speedChallenge062UnavailableWhy,
              whatToDo: l10n.speedChallenge062UnavailableNext,
              actionLabel: l10n.tryAgain,
              onAction: _loadRound,
            ),
          ),
        );
      case _SpeedChallengeLoadStatus.ready:
        if (!_gameStarted) {
          return _buildReadyIntro(l10n, colorScheme);
        }
        return _buildPlay(l10n);
    }
  }

  Widget _buildReadyIntro(AppLocalizations l10n, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.sp),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flash_on, size: 80.sp, color: _accentColor),
            SizedBox(height: 24.sp),
            Text(
              l10n.speedChallenge062Headline,
              style: TextStyle(
                fontSize: 32.sp,
                fontWeight: FontWeight.bold,
                color: context.adaptive,
              ),
            ),
            SizedBox(height: 12.sp),
            Text(
              l10n.speedChallenge062Intro,
              style: TextStyle(
                fontSize: 18.sp,
                color: context.adaptive54,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.sp),
            SegmentedButton<SpeedChallengeMode>(
              segments: [
                ButtonSegment<SpeedChallengeMode>(
                  value: SpeedChallengeMode.sprint,
                  label: Text(
                    l10n.speedChallenge062ModeSprint,
                    key: SpeedChallengeGame.sprintModeKey,
                  ),
                ),
                ButtonSegment<SpeedChallengeMode>(
                  value: SpeedChallengeMode.rounds,
                  label: Text(
                    l10n.speedChallenge062ModeRounds,
                    key: SpeedChallengeGame.roundsModeKey,
                  ),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (modes) =>
                  setState(() => _mode = modes.first),
            ),
            if (_mode == SpeedChallengeMode.sprint) ...[
            SizedBox(height: 16.sp),
            SwitchListTile(
              key: SpeedChallengeGame.adaptiveModeKey,
              value: _adaptiveMode,
              onChanged: _calmMode
                  ? null
                  : (value) => setState(() => _adaptiveMode = value),
              title: Text(l10n.speedChallenge062AdaptiveMode),
              activeThumbColor: _accentColor,
            ),
            SwitchListTile(
              key: SpeedChallengeGame.calmModeKey,
              value: _calmMode,
              onChanged: (value) => setState(() => _calmMode = value),
              title: Text(l10n.speedChallenge062CalmMode),
              activeThumbColor: _accentColor,
            ),
            ],
            SizedBox(height: 16.sp),
            SafeArea(
              top: false,
              minimum: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewPadding.bottom,
                ),
                child: Semantics(
                  label: l10n.speedChallenge062Start,
                  button: true,
                  child: PanAfricanButton(
                    key: SpeedChallengeGame.startKey,
                    onPressed: _mode == SpeedChallengeMode.rounds
                        ? () => setState(() => _roundsOpen = true)
                        : _startGame,
                    label: l10n.speedChallenge062Start,
                    backgroundColor: _accentColor,
                    foregroundColor: colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlay(AppLocalizations l10n) {
    final question = _questions[_currentIndex];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(16.sp),
        child: Column(
          children: [
            Row(
              children: [
                Semantics(
                  label: l10n.speedChallenge062Close,
                  button: true,
                  child: IconButton(
                    icon: Icon(
                      Icons.close,
                      color: context.adaptive,
                      semanticLabel: l10n.speedChallenge062Close,
                    ),
                    onPressed: _handleExitRequest,
                  ),
                ),
                if (_calmMode)
                  const Spacer()
                else
                Expanded(
                  child: Container(
                    key: SpeedChallengeGame.countdownKey,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _timeRemaining <= 10
                          ? context.panError.withValues(alpha: 0.2)
                          : _accentColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _timeRemaining <= 10
                            ? context.panError
                            : _accentColor,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.timer,
                          color: _timeRemaining <= 10
                              ? context.panError
                              : _accentColor,
                          size: 20.sp,
                          semanticLabel: l10n.speedChallenge062Timer,
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          label: l10n.speedChallenge062TimeRemaining(
                            _timeRemaining,
                          ),
                          child: Text(
                            '$_timeRemaining',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: _timeRemaining <= 10
                                  ? context.panError
                                  : _accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.sp),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.speedChallenge062Prompt(question.prompt),
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: context.adaptive,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 32.sp),
                  ...question.options.map((option) {
                    final isSelected = _selectedAnswer == option;
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.sp),
                      child: Semantics(
                        label: l10n.speedChallenge062AnswerOption(option),
                        button: true,
                        selected: isSelected,
                        child: PanAfricanCard(
                          onTap: () => _selectAnswer(option),
                          child: Container(
                            padding: EdgeInsets.all(16.sp),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _accentColor.withValues(alpha: 0.2)
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? _accentColor
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              option,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                                color: context.adaptive,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleExitRequest() async {
    if (!_gameStarted || !_roundOpen) {
      if (mounted) Navigator.pop(context);
      return;
    }
    final l10n = l10nOf(context);
    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.speedChallenge062ExitTitle),
        content: Text(l10n.speedChallenge062ExitBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.speedChallenge062Exit),
          ),
        ],
      ),
    );
    if (shouldPop == true && mounted) {
      Navigator.pop(context);
    }
  }
}

class SpeedQuestion {
  final String prompt;
  final String correctAnswer;
  final List<String> options;

  /// Stored learner vocabulary id, or null when the saved word has none.
  final String? vocabId;

  SpeedQuestion({
    required this.prompt,
    required this.correctAnswer,
    required this.options,
  this.vocabId,
  });
}

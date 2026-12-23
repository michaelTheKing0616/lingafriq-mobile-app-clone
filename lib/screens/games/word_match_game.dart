import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/learning/learner_model/learner_model_service.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/services/sound_effects_service.dart';
import 'package:lingafriq/services/quiz/diacritic_grader.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/gamification/combo_display_widget.dart';
import 'package:lingafriq/widgets/gamification/combo_tracker.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Minimum due or reviewed pairs needed to start a real match round.
const int kWordMatchMinPairs = 2;

/// Cap a round so the two columns stay usable on a phone.
const int kWordMatchMaxPairs = 6;

/// F-057 AC3: writes one verified learner-model event per recorded outcome for
/// the signed-in learner and returns metadata with measured skill snapshots.
/// Without a stored learner id nothing is written and progress is not claimed.
Future<Map<String, dynamic>> wordMatchVocabularyWritebackMetadata({
required String sessionId,
required String? learnerId,
required List<({String vocabId, bool correct})> outcomes,
required Map<String, dynamic> base,
LearnerModelService? learnerModel,
}) async {
  if (learnerId == null || outcomes.isEmpty) return base;
  try {
    final model = learnerModel ?? LearnerModelService.instance;
    if (!model.isInitialized) await model.initialize();
    final snapshots = <String, dynamic>{};
    final recorded = <String>[];
    for (var i = 0; i < outcomes.length; i++) {
      final outcome = outcomes[i];
      final skillId = outcome.vocabId;
      final prior = snapshots[skillId];
      final before = prior is Map && prior['before'] is num
          ? (prior['before'] as num).toDouble()
          : model.getState(learnerId: learnerId, skillId: skillId).mastery;
      final turnId = '${sessionId}_vocab_$i';
      await model.recordPracticeEvent(
        turnId: turnId,
        sessionId: sessionId,
        learnerId: learnerId,
        itemId: skillId,
        skillId: skillId,
        wasCorrect: outcome.correct,
        source: 'word_match',
      );
      final after =
          model.getState(learnerId: learnerId, skillId: skillId).mastery;
      snapshots[skillId] = {'before': before, 'after': after};
      recorded.add(turnId);
    }
    return {
      ...base,
      'recorded_turn_ids': recorded,
      'learner_events_recorded': recorded.length,
      'skill_mastery_snapshots': snapshots,
    };
  } catch (_) {
    return {...base, kLearnerProgressNotSavedKey: true};
  }
}

/// Word Match. Content comes from due or reviewed learner words only.
class WordMatchGame extends ConsumerStatefulWidget {
  final Language language;
  final VocabularyStore? vocabularyStore;
  final Future<void> Function()? ensureLocalStore;
  final List<LocalVocabulary> Function(String language)? dueWordsResolver;
  final List<LocalVocabulary> Function(String language)? reviewedWordsResolver;
  final Future<void> Function(String audioPath)? playWordAudio;

  const WordMatchGame({
    super.key,
    required this.language,
    this.vocabularyStore,
    this.ensureLocalStore,
    this.dueWordsResolver,
    this.reviewedWordsResolver,
    this.playWordAudio,
  });

  static const Key emptyKey = ValueKey<String>('word-match-empty');
  static const Key unavailableKey = ValueKey<String>('word-match-unavailable');
  static const Key loadingKey = ValueKey<String>('word-match-loading');
  static const Key audioMissingKey = ValueKey<String>('word-match-audio-missing');
  static const Key toneTwinStartKey = ValueKey<String>('word-match-tone-twin-start');
  static const Key toneTwinBoardKey = ValueKey<String>('word-match-tone-twin-board');
  static const Key toneTwinReplayKey = ValueKey<String>('word-match-tone-twin-replay');
  static Key toneTwinOptionKey(String word) =>
      ValueKey<String>('word-match-tone-twin-option-$word');

  @override
  ConsumerState<WordMatchGame> createState() => _WordMatchGameState();
}

enum _WordMatchLoadStatus { loading, empty, unavailable, ready }

class _WordMatchGameState extends ConsumerState<WordMatchGame> {
  List<WordPair> _wordPairs = [];
  /// F-057 AC3: verified outcomes per stored vocabulary id, in play order.
  final List<({String vocabId, bool correct})> _vocabOutcomes = [];
  List<WordCard> _leftCards = [];
  List<WordCard> _rightCards = [];
  WordCard? _selectedLeft;
  WordCard? _selectedRight;
  int _matches = 0;
  bool _roundOpen = false;
  _WordMatchLoadStatus _status = _WordMatchLoadStatus.loading;
  String? _audioNotice;
  late final ComboTracker _comboTracker;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;
  List<List<WordPair>> _toneTwinGroups = const [];
  bool _toneTwinMode = false;
  int _toneTwinIndex = 0;
  List<WordPair> _toneTwinOptions = const [];
  WordPair? _toneTwinTarget;
  WordPair? _toneTwinSelected;
  final List<GameSessionWord> _toneTwinMistakes = [];
  final List<GameSessionWord> _toneTwinMatched = [];

  @override
  void initState() {
    super.initState();
    _comboTracker = ComboTracker();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRound());
  }

  @override
  void dispose() {
    _comboTracker.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  String get _languageKey => widget.language.name;

  Future<void> _loadRound() async {
    setState(() {
      _status = _WordMatchLoadStatus.loading;
      _audioNotice = null;
      _roundOpen = false;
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
      var pairs = _pairsFromVocabulary(due);
      if (pairs.length < kWordMatchMinPairs) {
        final reviewed = reviewedResolver != null
            ? reviewedResolver(_languageKey)
            : store
                .getVocabularyByLanguage(_languageKey)
                .where(_isReviewedWord)
                .toList();
        pairs = _pairsFromVocabulary([...due, ...reviewed]);
      }
      if (!mounted) return;
      if (pairs.length < kWordMatchMinPairs) {
        setState(() {
          _status = _WordMatchLoadStatus.empty;
          _wordPairs = [];
          _leftCards = [];
          _rightCards = [];
        });
        return;
      }
      _startRound(pairs.take(kWordMatchMaxPairs).toList());
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _WordMatchLoadStatus.unavailable;
        _wordPairs = [];
        _leftCards = [];
        _rightCards = [];
      });
    }
  }

  bool _isReviewedWord(LocalVocabulary word) {
    return word.lastReviewedAt != null || word.totalReviews > 0;
  }

  List<WordPair> _pairsFromVocabulary(List<LocalVocabulary> words) {
    final seen = <String>{};
    final pairs = <WordPair>[];
    for (final word in words) {
      final prompt = word.translation.trim();
      final target = word.word.trim();
      if (prompt.isEmpty || target.isEmpty) continue;
      final key = '${prompt.toLowerCase()}|${target.toLowerCase()}';
      if (!seen.add(key)) continue;
      pairs.add(
        WordPair(
          english: prompt,
          translation: target,
          audioPath: word.audioPath,
          vocabId: word.id.trim().isEmpty ? null : word.id.trim(),
        ),
      );
    }
    return pairs;
  }

  void _startRound(List<WordPair> pairs) {
    _wordPairs = pairs;
    _toneTwinGroups = wordMatchToneTwinGroups(pairs);
    _toneTwinMode = false;
    _vocabOutcomes.clear();
    final shuffledPairs = List<WordPair>.from(_wordPairs)..shuffle();
    _leftCards = shuffledPairs
        .map(
          (pair) => WordCard(
            text: pair.english,
            pair: pair,
            isLeft: true,
          ),
        )
        .toList();

    final shuffledTranslations = List<WordPair>.from(_wordPairs)..shuffle();
    _rightCards = shuffledTranslations
        .map(
          (pair) => WordCard(
            text: pair.translation,
            pair: pair,
            isLeft: false,
          ),
        )
        .toList();

    setState(() {
      _matches = 0;
      _roundOpen = true;
      _selectedLeft = null;
      _selectedRight = null;
      _status = _WordMatchLoadStatus.ready;
      _roundStartedAt = DateTime.now();
    });
  }

  Future<void> _selectCard(WordCard card) async {
    if (!_roundOpen || card.isMatched || _toneTwinMode) return;

    await _announceOrPlayAudio(card);

    setState(() {
      if (card.isLeft) {
        if (_selectedLeft == card) {
          _selectedLeft = null;
        } else {
          _selectedLeft = card;
          if (_selectedRight != null) {
            _checkMatch();
          }
        }
      } else {
        if (_selectedRight == card) {
          _selectedRight = null;
        } else {
          _selectedRight = card;
          if (_selectedLeft != null) {
            _checkMatch();
          }
        }
      }
    });
  }

  Future<void> _announceOrPlayAudio(WordCard card) async {
    if (card.isLeft) {
      return;
    }
    final path = card.pair.audioPath?.trim();
    if (path == null || path.isEmpty) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).wordMatch057AudioMissing;
      });
      return;
    }
    try {
      final play = widget.playWordAudio;
      if (play != null) {
        await play(path);
      } else {
        await _playExistingAudio(path);
      }
      if (!mounted) return;
      setState(() => _audioNotice = null);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).wordMatch057AudioMissing;
      });
    }
  }

  Future<void> _playExistingAudio(String audioPath) async {
    final player = _audioPlayer ??= AudioPlayer();
    final resolved = resolveMediaUrl(audioPath);
    if (resolved == null || resolved.isEmpty) {
      throw StateError('missing audio');
    }
    final lower = resolved.toLowerCase();
    if (lower.startsWith('file:') || resolved.startsWith('/')) {
      final filePath =
          lower.startsWith('file:') ? Uri.parse(resolved).toFilePath() : resolved;
      await player.setFilePath(filePath);
    } else {
      await player.setUrl(resolved);
    }
    await player.play();
  }

  void _checkMatch() {
    if (_selectedLeft == null || _selectedRight == null) return;

    final isMatch = _selectedLeft!.pair == _selectedRight!.pair;
    final leftVocabId = _selectedLeft!.pair.vocabId;
    if (leftVocabId != null) {
      _vocabOutcomes.add((vocabId: leftVocabId, correct: isMatch));
    }
    final soundEffects = ref.read(soundEffectsProvider);

    if (isMatch) {
      soundEffects.playCorrect();
      _comboTracker.recordCorrect();

      setState(() {
        _selectedLeft!.isMatched = true;
        _selectedRight!.isMatched = true;
        _matches++;
        _selectedLeft = null;
        _selectedRight = null;
      });

      if (_matches == _wordPairs.length) {
        _finishRealRound();
      }
    } else {
      soundEffects.playIncorrect();
      _comboTracker.recordIncorrect();

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _selectedLeft = null;
            _selectedRight = null;
          });
        }
      });
    }
  }

  Future<void> _finishRealRound() async {
    if (!_roundOpen) return;
    _roundOpen = false;
    try {
      await ref.read(gamificationProvider.notifier).awardXP(
            'game_complete',
            multiplier: _comboTracker.currentMultiplier,
            sourceId:
                'word_match_${widget.language.id}_${DateTime.now().millisecondsSinceEpoch}',
          );
    } catch (_) {
      // XP is optional. A failed award must not invent a results score.
    }
    _comboTracker.reset();
    if (!mounted) return;
    await _openSharedResults();
  }

  String? _storedLearnerId() {
    try {
      final id = ref.read(userProvider)?.id;
      return id?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<void> _openSharedResults() async {
    if (!mounted) return;
    final started = _roundStartedAt ?? DateTime.now();
    final sessionId =
        'word_match_${widget.language.id}_${started.millisecondsSinceEpoch}';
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
        gameId: 'word_match',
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

  Future<bool> _playPairAudio(WordPair pair) async {
    final path = pair.audioPath?.trim();
    if (path == null || !_wordMatchHasRealAudio(path)) return false;
    try {
      final play = widget.playWordAudio;
      if (play != null) {
        await play(path);
      } else {
        await _playExistingAudio(path);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _startToneTwinRound() async {
    if (_toneTwinGroups.isEmpty) return;
    _vocabOutcomes.clear();
    setState(() {
      _toneTwinMode = true;
      _toneTwinIndex = 0;
      _toneTwinMistakes.clear();
      _toneTwinMatched.clear();
      _audioNotice = null;
    });
    await _prepareToneTwinTurn();
  }

  Future<void> _prepareToneTwinTurn() async {
    final group = _toneTwinGroups[_toneTwinIndex];
    final options = List<WordPair>.from(group)..shuffle();
    final target = group[_toneTwinIndex % group.length];
    setState(() {
      _toneTwinOptions = options;
      _toneTwinTarget = target;
      _toneTwinSelected = null;
    });
    final played = await _playPairAudio(target);
    if (!mounted || played) return;
    setState(() {
      _audioNotice = l10nOf(context).wordMatch057AudioMissing;
    });
  }

  Future<void> _selectToneTwin(WordPair choice) async {
    final target = _toneTwinTarget;
    if (!_toneTwinMode || target == null || _toneTwinSelected != null) return;
    setState(() => _toneTwinSelected = choice);
    // F-057 AC2: both minimal-pair words play when the learner selects a card.
    for (final option in _toneTwinOptions) {
      if (!mounted) return;
      await _playPairAudio(option);
    }
    if (!mounted) return;
    final correct =
        nfc(choice.translation.trim()) == nfc(target.translation.trim());
    final targetVocabId = target.vocabId;
    if (targetVocabId != null) {
      _vocabOutcomes.add((vocabId: targetVocabId, correct: correct));
    }
    final word = GameSessionWord(
      cardId: 'tone_twin_${target.translation}',
      word: target.translation,
      audioPath: target.audioPath,
    );
    setState(() {
      if (correct) {
        _toneTwinMatched.add(word);
      } else {
        _toneTwinMistakes.add(word);
      }
    });
    final soundEffects = ref.read(soundEffectsProvider);
    if (correct) {
      soundEffects.playCorrect();
    } else {
      soundEffects.playIncorrect();
    }
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    if (_toneTwinIndex < _toneTwinGroups.length - 1) {
      _toneTwinIndex++;
      await _prepareToneTwinTurn();
    } else {
      await _finishToneTwinRound();
    }
  }

  Future<void> _finishToneTwinRound() async {
    if (!_roundOpen) return;
    _roundOpen = false;
    if (!mounted) return;
    final started = _roundStartedAt ?? DateTime.now();
    final sessionId =
        'word_match_tone_twin_${widget.language.id}_${started.millisecondsSinceEpoch}';
    final learnerId = _storedLearnerId();
    final metadata = await wordMatchVocabularyWritebackMetadata(
      sessionId: sessionId,
      learnerId: learnerId,
      outcomes: List.of(_vocabOutcomes),
      base: {
      'practice_not_scored': true,
      kSessionMatchedWordsKey: [
        for (final w in _toneTwinMatched) w.toJson(),
      ],
      kSessionMistakeWordsKey: [
        for (final w in _toneTwinMistakes) w.toJson(),
      ],
    });
    if (!mounted) return;
    final session = GameSession(
        sessionId: sessionId,
        userId: learnerId ?? 'local',
        gameId: 'word_match',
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

  Widget _buildToneTwinBoard() {
    final target = _toneTwinTarget;
    final selected = _toneTwinSelected;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        key: WordMatchGame.toneTwinBoardKey,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tone twins: listen, then choose the word you heard.',
            style: TextStyle(fontSize: 16.sp),
          ),
          const SizedBox(height: 8),
          Text(
            'Round ${_toneTwinIndex + 1}/${_toneTwinGroups.length}',
            style: TextStyle(fontSize: 14.sp, color: context.adaptive54),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: WordMatchGame.toneTwinReplayKey,
            onPressed: target == null ? null : () => _playPairAudio(target),
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('Play again'),
          ),
          const SizedBox(height: 16),
          for (final option in _toneTwinOptions)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                key: WordMatchGame.toneTwinOptionKey(option.translation),
                onPressed:
                    selected == null ? () => _selectToneTwin(option) : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: selected == null || target == null
                      ? null
                      : nfc(option.translation.trim()) ==
                              nfc(target.translation.trim())
                          ? Colors.green.withValues(alpha: 0.18)
                          : option == selected
                              ? Colors.red.withValues(alpha: 0.18)
                              : null,
                ),
                child:
                    Text(option.translation, style: TextStyle(fontSize: 20.sp)),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.wordMatch057Title(widget.language.name)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ModernGriotColors.primary,
                context.panSecondary,
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          _buildBody(l10n),
          if (_status == _WordMatchLoadStatus.ready)
            ComboDisplayWidget(comboTracker: _comboTracker),
        ],
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    switch (_status) {
      case _WordMatchLoadStatus.loading:
        return Center(
          key: WordMatchGame.loadingKey,
          child: Text(l10n.wordMatch057Loading),
        );
      case _WordMatchLoadStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingEmptyState(
              key: WordMatchGame.emptyKey,
              title: l10n.wordMatch057EmptyTitle,
              whatHappened: l10n.wordMatch057EmptyWhat,
              why: l10n.wordMatch057EmptyWhy,
              whatToDo: l10n.wordMatch057EmptyNext,
              actionLabel: l10n.tryAgain,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadRound,
            ),
          ),
        );
      case _WordMatchLoadStatus.unavailable:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingErrorState(
              key: WordMatchGame.unavailableKey,
              whatHappened: l10n.wordMatch057UnavailableWhat,
              why: l10n.wordMatch057UnavailableWhy,
              whatToDo: l10n.wordMatch057UnavailableNext,
              actionLabel: l10n.tryAgain,
              onAction: _loadRound,
            ),
          ),
        );
      case _WordMatchLoadStatus.ready:
        return Column(
          children: [
            if (_toneTwinMode)
              Expanded(child: _buildToneTwinBoard())
            else ...[
            _buildProgressBar(),
            if (_toneTwinGroups.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: OutlinedButton.icon(
                  key: WordMatchGame.toneTwinStartKey,
                  onPressed: _startToneTwinRound,
                  icon: const Icon(Icons.graphic_eq_rounded),
                  label: const Text('Tone twins'),
                ),
              ),
            if (_audioNotice != null)
              Padding(
                key: WordMatchGame.audioMissingKey,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  _audioNotice!,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: context.adaptive54,
                  ),
                ),
              ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _buildCardColumn(_leftCards, true),
                  ),
                  Container(
                    width: 2,
                    color: context.adaptive12,
                  ),
                  Expanded(
                    child: _buildCardColumn(_rightCards, false),
                  ),
                ],
              ),
            ),
            ],
          ],
        );
    }
  }

  Widget _buildProgressBar() {
    final l10n = l10nOf(context);
    final label = l10n.wordMatch057Matches;
    final value = '$_matches/${_wordPairs.length}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.adaptive12,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Semantics(
        label: '$label: $value',
        child: Column(
          children: [
            Icon(
              Icons.check_circle,
              color: ModernGriotColors.primary,
              size: 24.sp,
              semanticLabel: label,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.adaptive,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: context.adaptive54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardColumn(List<WordCard> cards, bool isLeft) {
    final l10n = l10nOf(context);
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        final isSelected = (isLeft && _selectedLeft == card) ||
            (!isLeft && _selectedRight == card);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Semantics(
            label: card.isMatched
                ? l10n.wordMatch057MatchedWord(card.text)
                : l10n.wordMatch057WordOption(card.text),
            button: true,
            selected: isSelected,
            child: PanAfricanCard(
              onTap: () => _selectCard(card),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: card.isMatched
                      ? context.panSuccess.withValues(alpha: 0.2)
                      : isSelected
                          ? ModernGriotColors.primary.withValues(alpha: 0.2)
                          : null,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: card.isMatched
                        ? context.panSuccess
                        : isSelected
                            ? ModernGriotColors.primary
                            : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (card.isMatched)
                      Icon(
                        Icons.check_circle,
                        color: context.panSuccess,
                        size: 20.sp,
                        semanticLabel: l10n.wordMatch057Matched,
                      ),
                    if (card.isMatched) const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        card.text,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: context.adaptive,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


const Map<String, String> _kToneBaseLetters = {
  'à': 'a', 'á': 'a', 'ā': 'a', 'À': 'A', 'Á': 'A',
  'è': 'e', 'é': 'e', 'ē': 'e', 'É': 'E',
  'ì': 'i', 'í': 'i', 'ī': 'i',
  'ò': 'o', 'ó': 'o', 'ō': 'o',
  'ù': 'u', 'ú': 'u', 'ū': 'u',
  'ń': 'n', 'ǹ': 'n',
};

final RegExp _kCombiningToneMarks = RegExp('[\\u0300\\u0301\\u0304]');

/// Letters of [word] with tone marks (grave, acute, macron) removed.
/// Dot-below and other letter distinctions are kept.
String wordMatchToneBase(String word) {
  final buffer = StringBuffer();
  for (final rune in nfc(word.trim()).runes) {
    final ch = String.fromCharCode(rune);
    if (_kCombiningToneMarks.hasMatch(ch)) continue;
    buffer.write(_kToneBaseLetters[ch] ?? ch);
  }
  return buffer.toString().toLowerCase();
}

bool _wordMatchHasRealAudio(String? path) {
  final resolved = resolveMediaUrl(path);
  return resolved != null && resolved.isNotEmpty;
}

/// Tone-twin groups among [pairs]: same letters, different tone marks, and a
/// real stored recording for every member. Groups keep stored order.
List<List<WordPair>> wordMatchToneTwinGroups(List<WordPair> pairs) {
  final byBase = <String, List<WordPair>>{};
  for (final pair in pairs) {
    if (!_wordMatchHasRealAudio(pair.audioPath)) continue;
    final group =
        byBase.putIfAbsent(wordMatchToneBase(pair.translation), () => []);
    final form = nfc(pair.translation.trim());
    if (group.any((p) => nfc(p.translation.trim()) == form)) continue;
    group.add(pair);
  }
  return [
    for (final group in byBase.values)
      if (group.map((p) => nfc(p.translation.trim())).toSet().length >= 2 &&
          group.map((p) => wordMatchToneBase(p.translation)).first.isNotEmpty)
        group,
  ];
}

class WordPair {
  final String english;
  final String translation;
  final String? audioPath;

  /// Stored learner vocabulary id, or null when the saved word has none.
  final String? vocabId;

  WordPair({
    required this.english,
    required this.translation,
    this.audioPath,
    this.vocabId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordPair &&
          runtimeType == other.runtimeType &&
          english == other.english &&
          translation == other.translation;

  @override
  int get hashCode => english.hashCode ^ translation.hashCode;
}

class WordCard {
  final String text;
  final WordPair pair;
  final bool isLeft;
  bool isMatched;

  WordCard({
    required this.text,
    required this.pair,
    required this.isLeft,
    this.isMatched = false,
  });
}

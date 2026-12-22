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
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/services/sound_effects_service.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/gamification/combo_display_widget.dart';
import 'package:lingafriq/widgets/gamification/combo_tracker.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';

/// Minimum due or reviewed pairs needed to start a real match round.
const int kWordMatchMinPairs = 2;

/// Cap a round so the two columns stay usable on a phone.
const int kWordMatchMaxPairs = 6;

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

  @override
  ConsumerState<WordMatchGame> createState() => _WordMatchGameState();
}

enum _WordMatchLoadStatus { loading, empty, unavailable, ready }

class _WordMatchGameState extends ConsumerState<WordMatchGame> {
  List<WordPair> _wordPairs = [];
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
        ),
      );
    }
    return pairs;
  }

  void _startRound(List<WordPair> pairs) {
    _wordPairs = pairs;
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
    if (!_roundOpen || card.isMatched) return;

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

  Future<void> _openSharedResults() async {
    if (!mounted) return;
    final started = _roundStartedAt ?? DateTime.now();
    final payload = GameMasteryResultsPayload(
      session: GameSession(
        sessionId:
            'word_match_${widget.language.id}_${started.millisecondsSinceEpoch}',
        userId: 'local',
        gameId: 'word_match',
        language: _languageKey,
        startTime: started,
        metadata: const {'practice_not_scored': true},
      ),
      skillDeltas: const [],
      practiceNotScored: true,
    );
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameMasteryResultsScreen(payload: payload),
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
                PanAfricanColors.primary,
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
            _buildProgressBar(),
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
              color: PanAfricanColors.primary,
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
                          ? PanAfricanColors.primary.withValues(alpha: 0.2)
                          : null,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: card.isMatched
                        ? context.panSuccess
                        : isSelected
                            ? PanAfricanColors.primary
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

class WordPair {
  final String english;
  final String translation;
  final String? audioPath;

  WordPair({
    required this.english,
    required this.translation,
    this.audioPath,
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

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';

/// Cap a round so the listen-and-choose list stays usable on a phone.
const int kPronunciationGameMaxItems = 10;

const Set<String> _kFallbackCardTags = {
  'universal-fallback',
  'language-words',
};

/// One reviewed learner word or verified card used in live play.
class PronunciationGameItem {
  const PronunciationGameItem({
    required this.id,
    required this.target,
    required this.gloss,
    this.audioPath,
  });

  final String id;
  final String target;
  final String gloss;
  final String? audioPath;
}

/// True when [card] is tagged as universal-fallback or language-words content.
bool pronunciationGameIsFallbackCard(PhraseCard card) {
  return card.tags.any(_kFallbackCardTags.contains);
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool pronunciationGameHasRealRecording(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Selects due/reviewed words, then already-loaded non-fallback cards.
///
/// Does not invent words, audio, scores, or points. Empty prompt or gloss
/// items are skipped. Fallback-tagged cards are excluded.
List<PronunciationGameItem> selectPronunciationGameItems({
  required List<LocalVocabulary> due,
  required List<LocalVocabulary> reviewed,
  required List<PhraseCard> loadedCards,
}) {
  final fromVocab = _itemsFromVocabulary([...due, ...reviewed]);
  if (fromVocab.isNotEmpty) {
    return fromVocab.take(kPronunciationGameMaxItems).toList();
  }
  return _itemsFromLoadedCards(loadedCards)
      .take(kPronunciationGameMaxItems)
      .toList();
}

List<PronunciationGameItem> _itemsFromVocabulary(List<LocalVocabulary> words) {
  final seen = <String>{};
  final items = <PronunciationGameItem>[];
  for (final word in words) {
    final target = word.word.trim();
    final gloss = word.translation.trim();
    if (target.isEmpty || gloss.isEmpty) continue;
    final key = '${target.toLowerCase()}|${gloss.toLowerCase()}';
    if (!seen.add(key)) continue;
    items.add(
      PronunciationGameItem(
        id: word.id,
        target: target,
        gloss: gloss,
        audioPath: word.audioPath,
      ),
    );
  }
  return items;
}

List<PronunciationGameItem> _itemsFromLoadedCards(List<PhraseCard> cards) {
  final seen = <String>{};
  final items = <PronunciationGameItem>[];
  for (final card in cards) {
    if (pronunciationGameIsFallbackCard(card)) continue;
    final target = card.text.trim();
    final gloss = card.gloss.trim();
    if (target.isEmpty || gloss.isEmpty) continue;
    if (!seen.add(card.cardId)) continue;
    items.add(
      PronunciationGameItem(
        id: card.cardId,
        target: target,
        gloss: gloss,
        audioPath: card.audioNativeUrl,
      ),
    );
  }
  return items;
}

/// Pronunciation Practice. Content comes from due or reviewed learner words,
/// or from verified cards already loaded for the session.
class PronunciationGame extends ConsumerStatefulWidget {
  final Language language;
  final VocabularyStore? vocabularyStore;
  final Future<void> Function()? ensureLocalStore;
  final List<LocalVocabulary> Function(String language)? dueWordsResolver;
  final List<LocalVocabulary> Function(String language)? reviewedWordsResolver;
  final List<PhraseCard> Function()? loadedCardsResolver;
  final Future<void> Function(String audioPath)? playWordAudio;

  const PronunciationGame({
    super.key,
    required this.language,
    this.vocabularyStore,
    this.ensureLocalStore,
    this.dueWordsResolver,
    this.reviewedWordsResolver,
    this.loadedCardsResolver,
    this.playWordAudio,
  });

  static const Key emptyKey = ValueKey<String>('pronunciation-game-empty');
  static const Key unavailableKey =
      ValueKey<String>('pronunciation-game-unavailable');
  static const Key loadingKey = ValueKey<String>('pronunciation-game-loading');
  static const Key audioMissingKey =
      ValueKey<String>('pronunciation-game-audio-missing');
  static const Key playAudioKey =
      ValueKey<String>('pronunciation-game-play-audio');

  @override
  ConsumerState<PronunciationGame> createState() => _PronunciationGameState();
}

enum _PronunciationGameStatus { loading, empty, unavailable, ready }

class _PronunciationGameState extends ConsumerState<PronunciationGame> {
  List<PronunciationGameItem> _items = [];
  List<String> _options = [];
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _isPlaying = false;
  bool _roundOpen = false;
  _PronunciationGameStatus _status = _PronunciationGameStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRound());
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }

  String get _languageKey => widget.language.name;

  Future<void> _loadRound() async {
    setState(() {
      _status = _PronunciationGameStatus.loading;
      _audioNotice = null;
      _roundOpen = false;
      _selectedAnswer = null;
      _isPlaying = false;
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
      final reviewed = reviewedResolver != null
          ? reviewedResolver(_languageKey)
          : store
              .getVocabularyByLanguage(_languageKey)
              .where(_isReviewedWord)
              .toList();
      final loadedCards = widget.loadedCardsResolver != null
          ? widget.loadedCardsResolver!()
          : ref.read(gameProvider.notifier).availableCards;
      final selected = selectPronunciationGameItems(
        due: due,
        reviewed: reviewed,
        loadedCards: loadedCards,
      );
      if (!mounted) return;
      if (selected.isEmpty) {
        setState(() {
          _status = _PronunciationGameStatus.empty;
          _items = [];
          _options = [];
        });
        return;
      }
      _startRound(selected);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _PronunciationGameStatus.unavailable;
        _items = [];
        _options = [];
      });
    }
  }

  bool _isReviewedWord(LocalVocabulary word) {
    return word.lastReviewedAt != null || word.totalReviews > 0;
  }

  void _startRound(List<PronunciationGameItem> items) {
    _items = items;
    _currentIndex = 0;
    _selectedAnswer = null;
    _roundOpen = true;
    _roundStartedAt = DateTime.now();
    _options = _optionsForCurrent();
    final current = _items.first;
    _audioNotice = pronunciationGameHasRealRecording(current.audioPath)
        ? null
        : l10nOf(context).pronunciationGame074AudioMissing;
    setState(() {
      _status = _PronunciationGameStatus.ready;
    });
  }

  List<String> _optionsForCurrent() {
    if (_items.isEmpty || _currentIndex >= _items.length) return const [];
    final current = _items[_currentIndex];
    final glosses = <String>{current.gloss};
    for (final item in _items) {
      if (item.gloss == current.gloss) continue;
      glosses.add(item.gloss);
      if (glosses.length >= 4) break;
    }
    final options = glosses.toList()..shuffle();
    return options;
  }

  PronunciationGameItem? get _currentItem =>
      _currentIndex < _items.length ? _items[_currentIndex] : null;

  Future<void> _playRecording() async {
    if (_isPlaying) return;
    final item = _currentItem;
    final path = item?.audioPath?.trim();
    if (path == null ||
        path.isEmpty ||
        !pronunciationGameHasRealRecording(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).pronunciationGame074AudioMissing;
      });
      return;
    }

    setState(() {
      _isPlaying = true;
    });
    try {
      final play = widget.playWordAudio;
      if (play != null) {
        await play(path);
      } else {
        await _playExistingAudio(path);
      }
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _audioNotice = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _audioNotice = l10nOf(context).pronunciationGame074AudioMissing;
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
    await player.play();
  }

  void _selectAnswer(String answer) {
    if (!_roundOpen) return;
    setState(() {
      _selectedAnswer = answer;
    });
  }

  Future<void> _submitAnswer() async {
    if (_selectedAnswer == null || !_roundOpen) return;
    if (_currentIndex < _items.length - 1) {
      await _audioPlayer?.stop();
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _isPlaying = false;
        _options = _optionsForCurrent();
        final next = _currentItem;
        _audioNotice = next == null ||
                pronunciationGameHasRealRecording(next.audioPath)
            ? null
            : l10nOf(context).pronunciationGame074AudioMissing;
      });
      return;
    }
    await _finishReviewedRound();
  }

  Future<void> _finishReviewedRound() async {
    if (!_roundOpen) return;
    _roundOpen = false;
    if (!mounted) return;
    await _openSharedResults();
  }

  /// Opens shared results without inventing mastery, scores, or points.
  Future<void> _openSharedResults() async {
    if (!mounted) return;
    final started = _roundStartedAt ?? DateTime.now();
    final payload = GameMasteryResultsPayload(
      session: GameSession(
        sessionId:
            'pronunciation_${widget.language.id}_${started.millisecondsSinceEpoch}',
        userId: 'local',
        gameId: 'pronunciation',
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

  Future<void> _handleExitRequest() async {
    if (_status != _PronunciationGameStatus.ready) {
      if (mounted) Navigator.pop(context);
      return;
    }
    final l10n = l10nOf(context);
    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.pronunciationGame074ExitTitle),
        content: Text(l10n.pronunciationGame074ExitBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.pronunciationGame074Cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.pronunciationGame074Exit),
          ),
        ],
      ),
    );
    if (shouldPop == true && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          await _handleExitRequest();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            tooltip: l10n.pronunciationGame074Close,
            onPressed: _handleExitRequest,
          ),
          title: Text(l10n.pronunciationGame074Title(widget.language.name)),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [context.panTertiary, context.panError],
              ),
            ),
          ),
        ),
        body: _buildBody(l10n),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    switch (_status) {
      case _PronunciationGameStatus.loading:
        return Center(
          key: PronunciationGame.loadingKey,
          child: Text(l10n.pronunciationGame074Loading),
        );
      case _PronunciationGameStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingEmptyState(
              key: PronunciationGame.emptyKey,
              title: l10n.pronunciationGame074EmptyTitle,
              whatHappened: l10n.pronunciationGame074EmptyWhat,
              why: l10n.pronunciationGame074EmptyWhy,
              whatToDo: l10n.pronunciationGame074EmptyNext,
              actionLabel: l10n.pronunciationGame074Retry,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadRound,
            ),
          ),
        );
      case _PronunciationGameStatus.unavailable:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingErrorState(
              key: PronunciationGame.unavailableKey,
              whatHappened: l10n.pronunciationGame074UnavailableWhat,
              why: l10n.pronunciationGame074UnavailableWhy,
              whatToDo: l10n.pronunciationGame074UnavailableNext,
              actionLabel: l10n.pronunciationGame074Retry,
              onAction: _loadRound,
            ),
          ),
        );
      case _PronunciationGameStatus.ready:
        return _buildReady(l10n);
    }
  }

  Widget _buildReady(AppLocalizations l10n) {
    final item = _currentItem;
    if (item == null) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    final hasRecording = pronunciationGameHasRealRecording(item.audioPath);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(16.sp),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.pronunciationGame074Progress(
                  _currentIndex + 1,
                  _items.length,
                ),
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 24.sp),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Semantics(
                      label: l10n.pronunciationGame074PlayRecording,
                      button: true,
                      child: GestureDetector(
                        key: PronunciationGame.playAudioKey,
                        onTap: _playRecording,
                        child: Container(
                          width: 120.sp,
                          height: 120.sp,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [context.panTertiary, context.panError],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: _isPlaying
                              ? Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colorScheme.onPrimary,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.volume_up,
                                  color: colorScheme.onPrimary,
                                  size: 48.sp,
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.sp),
                    Text(
                      l10n.pronunciationGame074HearPrompt,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: context.adaptive54,
                      ),
                    ),
                    if (_audioNotice != null || !hasRecording) ...[
                      SizedBox(height: 8.sp),
                      Text(
                        _audioNotice ?? l10n.pronunciationGame074AudioMissing,
                        key: PronunciationGame.audioMissingKey,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: context.adaptive54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    SizedBox(height: 8.sp),
                    Text(
                      item.target,
                      style: TextStyle(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.bold,
                        color: context.adaptive,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.sp),
                    Text(
                      l10n.pronunciationGame074WhatWord,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: context.adaptive,
                      ),
                    ),
                    SizedBox(height: 16.sp),
                    ..._options.map((option) {
                      final isSelected = _selectedAnswer == option;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.sp),
                        child: Semantics(
                          label: l10n.pronunciationGame074AnswerOption(option),
                          button: true,
                          selected: isSelected,
                          child: PanAfricanCard(
                            onTap: () => _selectAnswer(option),
                            child: Container(
                              padding: EdgeInsets.all(16.sp),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? context.panTertiary.withValues(alpha: 0.2)
                                    : null,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? context.panTertiary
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
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewPadding.bottom,
                ),
                child: PanAfricanButton(
                  onPressed: _selectedAnswer != null ? _submitAnswer : null,
                  label: _currentIndex < _items.length - 1
                      ? l10n.pronunciationGame074Next
                      : l10n.pronunciationGame074Finish,
                  backgroundColor: _selectedAnswer != null
                      ? context.panTertiary
                      : context.panTertiary.withValues(alpha: 0.5),
                  foregroundColor: colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

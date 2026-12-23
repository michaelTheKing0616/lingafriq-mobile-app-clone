import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import '../../models/game/game_session_model.dart';
import '../../providers/game_provider.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../utils/pan_african_design_system.dart';
import 'base_game_screen.dart';

/// Minimum due, reviewed, or already-loaded pairs needed to start a round.
const int kWordMatchAudioMinPairs = 2;

/// Cap a round so the two columns stay usable on a phone.
const int kWordMatchAudioMaxPairs = 5;

const Set<String> _kFallbackCardTags = {
  'universal-fallback',
  'language-words',
};

/// Outcome of binding Word Match Audio to learner content.
enum WordMatchAudioLoadKind { empty, audioUnavailable, ready }

/// One target-language prompt and its meaning, with an optional real audio path.
class WordMatchAudioPair {
  const WordMatchAudioPair({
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

/// Result of [selectWordMatchAudioPairs]. [pairs] is empty unless [kind] is ready.
class WordMatchAudioLoadResult {
  const WordMatchAudioLoadResult({
    required this.kind,
    this.pairs = const [],
  });

  final WordMatchAudioLoadKind kind;
  final List<WordMatchAudioPair> pairs;
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool wordMatchAudioHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Selects due/reviewed words, or already-loaded non-fallback cards.
///
/// Sample and fallback cards are ignored. A round is ready only when at least
/// [kWordMatchAudioMinPairs] items have real audio. Does not invent content,
/// audio, scores, or learner-model writes.
WordMatchAudioLoadResult selectWordMatchAudioPairs({
  required List<LocalVocabulary> due,
  required List<LocalVocabulary> reviewed,
  required List<PhraseCard> loadedCards,
}) {
  var vocabPairs = _pairsFromVocabulary(due);
  if (vocabPairs.length < kWordMatchAudioMinPairs) {
    vocabPairs = _pairsFromVocabulary([...due, ...reviewed]);
  }
  final loadedPairs = _pairsFromLoadedCards(loadedCards);
  final contentPairs =
      vocabPairs.length >= kWordMatchAudioMinPairs ? vocabPairs : loadedPairs;
  if (contentPairs.length < kWordMatchAudioMinPairs) {
    return const WordMatchAudioLoadResult(kind: WordMatchAudioLoadKind.empty);
  }

  final playable = contentPairs
      .where((pair) => wordMatchAudioHasRealAudio(pair.audioPath))
      .take(kWordMatchAudioMaxPairs)
      .toList();
  if (playable.length < kWordMatchAudioMinPairs) {
    return const WordMatchAudioLoadResult(
      kind: WordMatchAudioLoadKind.audioUnavailable,
    );
  }
  return WordMatchAudioLoadResult(
    kind: WordMatchAudioLoadKind.ready,
    pairs: playable,
  );
}

List<WordMatchAudioPair> _pairsFromVocabulary(List<LocalVocabulary> words) {
  final seen = <String>{};
  final pairs = <WordMatchAudioPair>[];
  for (final word in words) {
    final target = word.word.trim();
    final gloss = word.translation.trim();
    if (target.isEmpty || gloss.isEmpty) continue;
    final key = '${target.toLowerCase()}|${gloss.toLowerCase()}';
    if (!seen.add(key)) continue;
    pairs.add(
      WordMatchAudioPair(
        id: word.id,
        target: target,
        gloss: gloss,
        audioPath: word.audioPath,
      ),
    );
  }
  return pairs;
}

List<WordMatchAudioPair> _pairsFromLoadedCards(List<PhraseCard> cards) {
  final seen = <String>{};
  final pairs = <WordMatchAudioPair>[];
  for (final card in cards) {
    if (card.tags.any(_kFallbackCardTags.contains)) continue;
    final target = card.text.trim();
    final gloss = card.gloss.trim();
    if (target.isEmpty || gloss.isEmpty) continue;
    final key = '${target.toLowerCase()}|${gloss.toLowerCase()}';
    if (!seen.add(key)) continue;
    pairs.add(
      WordMatchAudioPair(
        id: card.cardId,
        target: target,
        gloss: gloss,
        audioPath: card.audioNativeUrl,
      ),
    );
  }
  return pairs;
}

/// Word Match Audio. Content comes from due or reviewed words, or from cards
/// the session already loaded. Sample and fallback pools are not learner content.
class WordMatchAudioGame extends BaseGameScreen {
  const WordMatchAudioGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.vocabularyStore,
    this.ensureLocalStore,
    this.dueWordsResolver,
    this.reviewedWordsResolver,
    this.loadedCardsResolver,
    this.playWordAudio,
  });

  final VocabularyStore? vocabularyStore;
  final Future<void> Function()? ensureLocalStore;
  final List<LocalVocabulary> Function(String language)? dueWordsResolver;
  final List<LocalVocabulary> Function(String language)? reviewedWordsResolver;
  final List<PhraseCard> Function()? loadedCardsResolver;
  final Future<void> Function(String audioPath)? playWordAudio;

  static const Key emptyKey = ValueKey<String>('word-match-audio-empty');
  static const Key unavailableKey =
      ValueKey<String>('word-match-audio-unavailable');
  static const Key audioUnavailableKey =
      ValueKey<String>('word-match-audio-audio-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('word-match-audio-audio-missing');

  @override
  GameType getGameType() => GameType.wordMatchAudio;

  @override
  ConsumerState<WordMatchAudioGame> createState() => _WordMatchAudioGameState();
}

enum _WordMatchAudioStatus { empty, unavailable, audioUnavailable, ready }

class _WordMatchAudioGameState
    extends BaseGameScreenState<WordMatchAudioGame> {
  List<_MatchTile> _leftTiles = [];
  List<_MatchTile> _rightTiles = [];
  String? _selectedLeft;
  String? _selectedRight;
  final Set<String> _matchedIds = {};
  final Set<String> _errorIds = {};
  int _consecutiveCorrect = 0;
  bool _showStreakBadge = false;
  _WordMatchAudioStatus _status = _WordMatchAudioStatus.empty;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;

  @override
  int getCardCount() => 10;

  /// Phrase-card fallback would inject a sample deck when the session is empty.
  @override
  bool get requiresPhraseCards => false;

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _audioNotice = null;
    _matchedIds.clear();
    _errorIds.clear();
    _selectedLeft = null;
    _selectedRight = null;
    _promptAudioPlayed.clear();
    _consecutiveCorrect = 0;
    _showStreakBadge = false;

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
          ? dueResolver(widget.language)
          : store.getWordsDueForReview(widget.language);
      final reviewed = reviewedResolver != null
          ? reviewedResolver(widget.language)
          : store
              .getVocabularyByLanguage(widget.language)
              .where(_isReviewedWord)
              .toList();
      final loadedCards = widget.loadedCardsResolver != null
          ? widget.loadedCardsResolver!()
          : ref.read(gameProvider.notifier).availableCards;
      final selected = selectWordMatchAudioPairs(
        due: due,
        reviewed: reviewed,
        loadedCards: loadedCards,
      );
      if (selected.kind == WordMatchAudioLoadKind.empty) {
        if (!mounted) return;
        setState(() {
          _status = _WordMatchAudioStatus.empty;
          _leftTiles = [];
          _rightTiles = [];
        });
        return;
      }
      if (selected.kind == WordMatchAudioLoadKind.audioUnavailable) {
        if (!mounted) return;
        setState(() {
          _status = _WordMatchAudioStatus.audioUnavailable;
          _leftTiles = [];
          _rightTiles = [];
        });
        return;
      }

      _startRound(selected.pairs);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _WordMatchAudioStatus.unavailable;
        _leftTiles = [];
        _rightTiles = [];
      });
    }
  }

  bool _isReviewedWord(LocalVocabulary word) {
    return word.lastReviewedAt != null || word.totalReviews > 0;
  }

  void _startRound(List<WordMatchAudioPair> pairs) {
    setState(() {
      _leftTiles = pairs
          .map(
            (pair) => _MatchTile(
              id: pair.id,
              label: pair.target,
              audioUrl: pair.audioPath,
            ),
          )
          .toList()
        ..shuffle(Random());
      _rightTiles = pairs
          .map((pair) => _MatchTile(id: pair.id, label: pair.gloss))
          .toList()
        ..shuffle(Random());
      _status = _WordMatchAudioStatus.ready;
    });
  }

  Future<void> _selectTile(String side, String id) async {
    if (_matchedIds.contains(id)) return;
    // F-058 AC1: meaning choices stay locked until the selected prompt's
    // stored recording has played.
    if (side == 'right' &&
        (_selectedLeft == null || !_promptAudioPlayed.contains(_selectedLeft))) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _errorIds.clear();
      if (side == 'left') {
        _selectedLeft = _selectedLeft == id ? null : id;
      } else {
        _selectedRight = _selectedRight == id ? null : id;
      }
    });
    if (side == 'left') {
      if (_selectedLeft == id) {
        final played = await _playTileAudio(id);
        if (!mounted) return;
        if (played) setState(() => _promptAudioPlayed.add(id));
      } else if (_selectedRight != null) {
        setState(() => _selectedRight = null);
      }
    }
  }

  /// Left prompt ids whose stored recording finished playing this round.
  final Set<String> _promptAudioPlayed = <String>{};

  /// Plays the stored recording for left prompt [id]. Returns true only when
  /// playback ran without error.
  Future<bool> _playTileAudio(String id) async {
    _MatchTile? tile;
    for (final candidate in _leftTiles) {
      if (candidate.id == id) {
        tile = candidate;
        break;
      }
    }
    final path = tile?.audioUrl?.trim();
    if (path == null || path.isEmpty || !wordMatchAudioHasRealAudio(path)) {
      if (!mounted) return false;
      setState(() {
        _audioNotice = AppLocalizations.of(context)!.wordMatch058AudioMissing;
      });
      return false;
    }
    try {
      final play = widget.playWordAudio;
      if (play != null) {
        await play(path);
      } else {
        await _playExistingAudio(path);
      }
      if (!mounted) return false;
      setState(() => _audioNotice = null);
      return true;
    } catch (_) {
      if (!mounted) return false;
      setState(() {
        _audioNotice = AppLocalizations.of(context)!.wordMatch058AudioMissing;
      });
      return false;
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

  /// Stored target word and recording of the left tile [id], if present.
  Map<String, dynamic> _turnWordFeedback(String id) {
    for (final tile in _leftTiles) {
      if (tile.id == id) {
        return turnFeedbackWithWord(
          null,
          word: tile.label,
          audioPath: tile.audioUrl,
        );
      }
    }
    return const <String, dynamic>{};
  }

  void _checkPairs() {
    if (_selectedLeft == null || _selectedRight == null) return;
    if (!_promptAudioPlayed.contains(_selectedLeft)) return;
    HapticFeedback.mediumImpact();

    final correct = _selectedLeft == _selectedRight;
    final duration = startTime != null
        ? DateTime.now().difference(startTime!).inMilliseconds
        : 0;

    completeTurn(
      cardId: _selectedLeft!,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: duration,
      confidence: correct ? 1.0 : 0.0,
      userAction: 'matched_pair',
      feedback: _turnWordFeedback(_selectedLeft!),
    );

    setState(() {
      if (correct) {
        _matchedIds.add(_selectedLeft!);
        _consecutiveCorrect++;
        if (_consecutiveCorrect >= 3 && !_showStreakBadge) {
          _showStreakBadge = true;
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) setState(() => _showStreakBadge = false);
          });
        }
      } else {
        _consecutiveCorrect = 0;
        _errorIds.addAll({_selectedLeft!, _selectedRight!});
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) setState(() => _errorIds.clear());
        });
      }
      _selectedLeft = null;
      _selectedRight = null;
    });

    if (_matchedIds.length == _leftTiles.length) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) finishGame();
      });
    }
  }

  _TileState _tileState(String id, bool isLeft) {
    if (_matchedIds.contains(id)) return _TileState.matched;
    if (_errorIds.contains(id)) return _TileState.error;
    final selected = isLeft ? _selectedLeft : _selectedRight;
    if (selected == id) return _TileState.selected;
    return _TileState.idle;
  }

  Widget _statusScaffold({required Widget child}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (_status) {
      case _WordMatchAudioStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: WordMatchAudioGame.emptyKey,
            title: l10n.wordMatch058EmptyTitle,
            whatHappened: l10n.wordMatch058EmptyWhat,
            why: l10n.wordMatch058EmptyWhy,
            whatToDo: l10n.wordMatch058EmptyNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _WordMatchAudioStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: WordMatchAudioGame.unavailableKey,
            whatHappened: l10n.wordMatch058UnavailableWhat,
            why: l10n.wordMatch058UnavailableWhy,
            whatToDo: l10n.wordMatch058UnavailableNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _WordMatchAudioStatus.audioUnavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: WordMatchAudioGame.audioUnavailableKey,
            whatHappened: l10n.wordMatch058AudioUnavailableWhat,
            why: l10n.wordMatch058AudioUnavailableWhy,
            whatToDo: l10n.wordMatch058UnavailableNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _WordMatchAudioStatus.ready:
        break;
    }

    if (_leftTiles.isEmpty) {
      return _statusScaffold(
        child: LingEmptyState(
          key: WordMatchAudioGame.emptyKey,
          title: l10n.wordMatch058EmptyTitle,
          whatHappened: l10n.wordMatch058EmptyWhat,
          why: l10n.wordMatch058EmptyWhy,
          whatToDo: l10n.wordMatch058EmptyNext,
          actionLabel: l10n.tryAgain,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: _loadRound,
        ),
      );
    }

    final progress =
        _leftTiles.isEmpty ? 0.0 : _matchedIds.length / _leftTiles.length;
    final canCheck = _selectedLeft != null &&
        _selectedRight != null &&
        _promptAudioPlayed.contains(_selectedLeft);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return SafeArea(
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
            child: Column(
              children: [
                SizedBox(height: PanAfricanSpacing.sm),
                Container(
                  height: 10,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ModernGriotColors.surfaceContainerHighest,
                    borderRadius: ModernGriotRadius.borderPill,
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: progress.clamp(0, 1),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: ModernGriotGradients.signatureGradient,
                        borderRadius: ModernGriotRadius.borderPill,
                        boxShadow: [
                          BoxShadow(
                            color: ModernGriotColors.secondary.withValues(alpha: 0.22),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.lg),
                Column(
                  children: [
                    Text(
                      l10n.gameWordMatchConnectMeaningTitle,
                      textAlign: TextAlign.center,
                      style: ModernGriotTypography.headlineSmall(
                        context: context,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: PanAfricanSpacing.xxs),
                    Text(
                      l10n.gameWordMatchConnectMeaningSubtitle,
                      textAlign: TextAlign.center,
                      style: ModernGriotTypography.bodyMedium(
                        context: context,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (_audioNotice != null)
                  Padding(
                    key: WordMatchAudioGame.audioMissingKey,
                    padding: EdgeInsets.only(top: PanAfricanSpacing.sm),
                    child: Text(
                      _audioNotice!,
                      textAlign: TextAlign.center,
                      style: ModernGriotTypography.bodyMedium(
                        context: context,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                SizedBox(height: PanAfricanSpacing.lg),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final gap = isWide ? 32.0 : 12.0;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      widget.language,
                                      style: ModernGriotTypography.labelSmall(
                                        context: context,
                                        color: ModernGriotColors.primary
                                            .withValues(alpha: 0.7),
                                      ).copyWith(
                                        letterSpacing: 1.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: ModernGriotColors.outlineVariant
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: PanAfricanSpacing.sm),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: _leftTiles.length,
                                    separatorBuilder: (_, __) =>
                                        SizedBox(height: PanAfricanSpacing.sm),
                                    itemBuilder: (_, i) {
                                      final tile = _leftTiles[i];
                                      return _WordTile(
                                        label: tile.label,
                                        state: _tileState(tile.id, true),
                                        showSpeaker: true,
                                        onPlayAudio: () => _playTileAudio(tile.id),
                                        useIndigoStyle: true,
                                        onTap: () => _selectTile('left', tile.id),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: gap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: ModernGriotColors.outlineVariant
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.gameWordMatchEnglishLabel,
                                      style: ModernGriotTypography.labelSmall(
                                        context: context,
                                        color: ModernGriotColors.secondary
                                            .withValues(alpha: 0.7),
                                      ).copyWith(
                                        letterSpacing: 1.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: PanAfricanSpacing.sm),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: _rightTiles.length,
                                    separatorBuilder: (_, __) =>
                                        SizedBox(height: PanAfricanSpacing.sm),
                                    itemBuilder: (_, i) {
                                      final tile = _rightTiles[i];
                                      return _WordTile(
                                        label: tile.label,
                                        state: _tileState(tile.id, false),
                                        useBubbleStyle: true,
                                        onTap: () => _selectTile('right', tile.id),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 92),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  PanAfricanSpacing.md,
                  PanAfricanSpacing.sm,
                  PanAfricanSpacing.md,
                  PanAfricanSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, -8),
                    ),
                  ],
                ),
                child: FilledButton(
                  onPressed: canCheck ? _checkPairs : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: ModernGriotColors.outlineVariant,
                    foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: ModernGriotRadius.borderLg,
                    ),
                  ).copyWith(
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.disabled)
                          ? ModernGriotColors.outlineVariant.withValues(alpha: 0.6)
                          : ModernGriotColors.outlineVariant,
                    ),
                    foregroundColor: WidgetStateProperty.resolveWith(
                      (states) => Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant
                          .withValues(alpha: states.contains(WidgetState.disabled) ? 0.6 : 1),
                    ),
                  ),
                  child: Text(
                    l10n.wordMatch058CheckPairs,
                    style: ModernGriotTypography.titleSmall(context: context).copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_showStreakBadge)
            Positioned(
              top: 60.h,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: PanAfricanSpacing.lg,
                    vertical: PanAfricanSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    gradient: ModernGriotGradients.signatureGradient,
                    borderRadius: ModernGriotRadius.borderPill,
                    boxShadow: ModernGriotShadows.lg,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_fire_department_rounded,
                          color: ModernGriotColors.onPrimary, size: 20.sp),
                      SizedBox(width: 6.w),
                      Text(l10n.wordMatch058PerfectStreak,
                          style: ModernGriotTypography.titleSmall(
                              context: context, color: ModernGriotColors.onPrimary)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum _TileState { idle, selected, matched, error }

class _WordTile extends StatelessWidget {
  final String label;
  final _TileState state;
  final bool showSpeaker;
  final bool useIndigoStyle;
  final bool useBubbleStyle;
  final VoidCallback onTap;
  final VoidCallback? onPlayAudio;

  const _WordTile({
    required this.label,
    required this.state,
    this.showSpeaker = false,
    this.useIndigoStyle = false,
    this.useBubbleStyle = false,
    required this.onTap,
    this.onPlayAudio,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMatched = state == _TileState.matched;
    final isSelected = state == _TileState.selected;
    final isError = state == _TileState.error;

    Color bg;
    Color borderColor;
    double borderWidth;
    if (isMatched) {
      bg = ModernGriotColors.secondary.withValues(alpha: 0.12);
      borderColor = ModernGriotColors.secondary;
      borderWidth = 1.5;
    } else if (isSelected) {
      bg = useBubbleStyle
          ? ModernGriotColors.primary
          : ModernGriotColors.primaryContainer.withValues(alpha: 0.25);
      borderColor = ModernGriotColors.primary;
      borderWidth = 2.0;
    } else if (isError) {
      bg = ModernGriotColors.error.withValues(alpha: 0.1);
      borderColor = ModernGriotColors.error;
      borderWidth = 2.0;
    } else {
      bg = useIndigoStyle
          ? ModernGriotColors.primaryFixed.withValues(alpha: 0.55)
          : (useBubbleStyle
              ? ModernGriotColors.surfaceContainerLow
              : ModernGriotColors.surfaceContainerLowest);
      borderColor = ModernGriotColors.outlineVariant.withValues(alpha: 0.3);
      borderWidth = 1.0;
    }

    return GestureDetector(
      onTap: isMatched ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.sm,
          vertical: PanAfricanSpacing.md,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: useBubbleStyle
              ? BorderRadius.circular(32)
              : ModernGriotRadius.borderLg,
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: isSelected ? ModernGriotShadows.sm : ModernGriotShadows.xs,
        ),
        child: Opacity(
          opacity: isMatched ? 0.6 : 1.0,
          child: Row(
            children: [
              if (showSpeaker) ...[
                IconButton(
                  tooltip: l10n.lessonListen,
                  icon: const Icon(Icons.volume_up_outlined, size: 20),
                  onPressed: isMatched ? null : onPlayAudio,
                ),
                SizedBox(width: 6.w),
              ],
              Expanded(
                child: Text(
                  label,
                  textAlign: useBubbleStyle ? TextAlign.center : TextAlign.start,
                  style: ModernGriotTypography.bodyMedium(context: context).copyWith(
                    color: isSelected && useBubbleStyle
                        ? ModernGriotColors.onPrimary
                        : isError
                            ? ModernGriotColors.error
                            : (useIndigoStyle
                                ? ModernGriotColors.onPrimaryFixed
                                : ModernGriotColors.onSurface),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (isMatched)
                Icon(Icons.check_circle_rounded,
                    size: 18.sp, color: ModernGriotColors.secondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchTile {
  final String id;
  final String label;
  final String? audioUrl;
  const _MatchTile({required this.id, required this.label, this.audioUrl});
}

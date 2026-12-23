import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../models/game/game_session_model.dart';
import '../../providers/game_provider.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import 'base_game_screen.dart';

/// Minimum reviewed or already-loaded pairs needed to deal a Memory Map board.
const int kMemoryMapMinPairs = 3;

/// Cap a board so the 3×4 grid stays usable on a phone.
const int kMemoryMapMaxPairs = 6;

const Set<String> _kFallbackCardTags = {
  'universal-fallback',
  'language-words',
  'fallback',
  'sample',
};

const Set<String> _kFamilyLexiconMarkers = {
  'family',
  'kinship',
  'relative',
  'relatives',
};

/// Deck requested for a Memory Map session.
enum MemoryMapDeck { standard, family }

/// Outcome of binding Memory Map to learner content.
enum MemoryMapLoadKind { empty, familyUnavailable, ready }

/// One target-language term and its meaning, with an optional real audio path.
class MemoryMapPair {
  const MemoryMapPair({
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

/// Result of [selectMemoryMapPairs]. [pairs] is empty unless [kind] is ready.
class MemoryMapLoadResult {
  const MemoryMapLoadResult({
    required this.kind,
    this.pairs = const [],
  });

  final MemoryMapLoadKind kind;
  final List<MemoryMapPair> pairs;
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool memoryMapHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// True when [card] is fallback, sample, or universal-fallback content.
bool memoryMapIsFallbackCard(PhraseCard card) {
  if (card.tags.any(_kFallbackCardTags.contains)) {
    return true;
  }
  final id = card.cardId.toLowerCase();
  return id.contains('fallback') || id.contains('sample');
}

/// True when a reviewed word or loaded card is marked as family/kinship.
bool memoryMapIsFamilyItem({
  String? category,
  List<String> tags = const [],
}) {
  final categoryKey = category?.trim().toLowerCase() ?? '';
  if (_kFamilyLexiconMarkers.contains(categoryKey)) {
    return true;
  }
  for (final tag in tags) {
    if (_kFamilyLexiconMarkers.contains(tag.trim().toLowerCase())) {
      return true;
    }
  }
  return false;
}

/// Selects reviewed words, or already-loaded non-fallback cards.
///
/// Sample and fallback cards are ignored. A family deck uses only reviewed
/// kinship items. Does not invent content, audio, scores, or learner-model
/// writes.
MemoryMapLoadResult selectMemoryMapPairs({
  required List<LocalVocabulary> reviewed,
  required List<PhraseCard> loadedCards,
  MemoryMapDeck deck = MemoryMapDeck.standard,
}) {
  if (deck == MemoryMapDeck.family) {
    final familyPairs = _pairsFromVocabulary(
      reviewed.where(
        (word) => memoryMapIsFamilyItem(category: word.category),
      ),
    );
    if (familyPairs.length < kMemoryMapMinPairs) {
      return const MemoryMapLoadResult(kind: MemoryMapLoadKind.familyUnavailable);
    }
    return MemoryMapLoadResult(
      kind: MemoryMapLoadKind.ready,
      pairs: familyPairs.take(kMemoryMapMaxPairs).toList(),
    );
  }

  final reviewedPairs = _pairsFromVocabulary(reviewed);
  final loadedPairs = _pairsFromLoadedCards(loadedCards);
  final contentPairs = reviewedPairs.length >= kMemoryMapMinPairs
      ? reviewedPairs
      : loadedPairs;
  if (contentPairs.length < kMemoryMapMinPairs) {
    return const MemoryMapLoadResult(kind: MemoryMapLoadKind.empty);
  }
  return MemoryMapLoadResult(
    kind: MemoryMapLoadKind.ready,
    pairs: contentPairs.take(kMemoryMapMaxPairs).toList(),
  );
}

List<MemoryMapPair> _pairsFromVocabulary(Iterable<LocalVocabulary> words) {
  final seen = <String>{};
  final pairs = <MemoryMapPair>[];
  for (final word in words) {
    final target = word.word.trim();
    final gloss = word.translation.trim();
    if (target.isEmpty || gloss.isEmpty) continue;
    final key = '${target.toLowerCase()}|${gloss.toLowerCase()}';
    if (!seen.add(key)) continue;
    pairs.add(
      MemoryMapPair(
        id: word.id,
        target: target,
        gloss: gloss,
        audioPath: word.audioPath,
      ),
    );
  }
  return pairs;
}

List<MemoryMapPair> _pairsFromLoadedCards(List<PhraseCard> cards) {
  final seen = <String>{};
  final pairs = <MemoryMapPair>[];
  for (final card in cards) {
    if (memoryMapIsFallbackCard(card)) continue;
    final target = card.text.trim();
    final gloss = card.gloss.trim();
    if (target.isEmpty || gloss.isEmpty) continue;
    final key = '${target.toLowerCase()}|${gloss.toLowerCase()}';
    if (!seen.add(key)) continue;
    pairs.add(
      MemoryMapPair(
        id: card.cardId,
        target: target,
        gloss: gloss,
        audioPath: card.audioNativeUrl,
      ),
    );
  }
  return pairs;
}

/// Memory Map — a card-matching game where players flip tiles to find
/// word ↔ meaning pairs in a 3×4 grid.
///
/// Content comes from reviewed words or cards the session already loaded.
/// Sample and fallback pools are not learner content.
class MemoryMapGame extends BaseGameScreen {
  const MemoryMapGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.deck = MemoryMapDeck.standard,
    this.vocabularyStore,
    this.ensureLocalStore,
    this.reviewedWordsResolver,
    this.loadedCardsResolver,
    this.playWordAudio,
  });

  final MemoryMapDeck deck;
  final VocabularyStore? vocabularyStore;
  final Future<void> Function()? ensureLocalStore;
  final List<LocalVocabulary> Function(String language)? reviewedWordsResolver;
  final List<PhraseCard> Function()? loadedCardsResolver;
  final Future<void> Function(String audioPath)? playWordAudio;

  static const Key emptyKey = ValueKey<String>('memory-map-empty');
  static const Key unavailableKey = ValueKey<String>('memory-map-unavailable');
  static const Key familyUnavailableKey =
      ValueKey<String>('memory-map-family-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('memory-map-audio-missing');

  @override
  GameType getGameType() => GameType.memoryMap;

  @override
  ConsumerState<MemoryMapGame> createState() => _MemoryMapGameState();
}

enum _MemoryMapStatus { loading, empty, unavailable, familyUnavailable, ready }

class _MemoryMapGameState extends BaseGameScreenState<MemoryMapGame> {
  List<_MemoryTile> _tiles = [];
  final List<int> _flippedIndices = [];
  int _moves = 0;
  int _pairsFound = 0;
  int _totalPairs = 0;
  bool _isChecking = false;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _clockTimer;
  int _elapsedSeconds = 0;
  _MemoryMapStatus _status = _MemoryMapStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;

  /// Phrase-card fallback would inject a sample deck when the session is empty.
  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => 12;

  @override
  Future<void> onGameInitialized() async {
    await _loadBoard();
  }

  Future<void> _loadBoard() async {
    _stopwatch.stop();
    _clockTimer?.cancel();
    _flippedIndices.clear();
    _isChecking = false;
    _audioNotice = null;
    _status = _MemoryMapStatus.loading;
    _tiles = [];

    try {
      final reviewedResolver = widget.reviewedWordsResolver;
      if (reviewedResolver == null) {
        final ensure = widget.ensureLocalStore;
        if (ensure != null) {
          await ensure();
        } else {
          await LocalDatabaseService().init();
        }
      }

      final store = widget.vocabularyStore ?? VocabularyStore();
      final reviewed = reviewedResolver != null
          ? reviewedResolver(widget.language)
          : store
              .getVocabularyByLanguage(widget.language)
              .where(_isReviewedWord)
              .toList();
      final loadedCards = widget.loadedCardsResolver != null
          ? widget.loadedCardsResolver!()
          : ref.read(gameProvider.notifier).availableCards;
      final selected = selectMemoryMapPairs(
        reviewed: reviewed,
        loadedCards: loadedCards,
        deck: widget.deck,
      );
      if (selected.kind == MemoryMapLoadKind.empty) {
        if (!mounted) return;
        setState(() {
          _status = _MemoryMapStatus.empty;
          _tiles = [];
        });
        return;
      }
      if (selected.kind == MemoryMapLoadKind.familyUnavailable) {
        if (!mounted) return;
        setState(() {
          _status = _MemoryMapStatus.familyUnavailable;
          _tiles = [];
        });
        return;
      }

      _dealBoard(selected.pairs);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _MemoryMapStatus.unavailable;
        _tiles = [];
      });
    }
  }

  bool _isReviewedWord(LocalVocabulary word) {
    return word.lastReviewedAt != null || word.totalReviews > 0;
  }

  void _dealBoard(List<MemoryMapPair> pairs) {
    final shuffledPairs = pairs.toList()..shuffle(Random());
    final tiles = <_MemoryTile>[];
    for (final pair in shuffledPairs) {
      tiles.add(
        _MemoryTile(
          text: pair.target,
          pairId: pair.id,
          isForeign: true,
          cardId: pair.id,
          audioPath: pair.audioPath,
        ),
      );
      tiles.add(
        _MemoryTile(
          text: pair.gloss,
          pairId: pair.id,
          isForeign: false,
          cardId: pair.id,
          audioPath: pair.audioPath,
        ),
      );
    }
    tiles.shuffle(Random());

    setState(() {
      _tiles = tiles;
      _totalPairs = shuffledPairs.length;
      _pairsFound = 0;
      _moves = 0;
      _elapsedSeconds = 0;
      _status = _MemoryMapStatus.ready;
    });

    _stopwatch
      ..reset()
      ..start();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds = _stopwatch.elapsed.inSeconds);
    });
  }

  Future<void> _flipTile(int index) async {
    if (_isChecking) return;
    final tile = _tiles[index];
    if (tile.isFlipped || tile.isMatched) return;
    if (_flippedIndices.length >= 2) return;

    HapticFeedback.lightImpact();
    setState(() {
      tile.isFlipped = true;
      _flippedIndices.add(index);
    });

    await _playTileAudio(tile);

    if (_flippedIndices.length == 2) {
      _moves++;
      await _checkMatch();
    }
  }

  Future<void> _playTileAudio(_MemoryTile tile) async {
    final path = tile.audioPath?.trim();
    if (path == null || path.isEmpty || !memoryMapHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).memoryMap061AudioMissing;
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
        _audioNotice = l10nOf(context).memoryMap061AudioMissing;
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

  /// Target-language text of [tile]'s pair (the foreign side).
  String _targetTextFor(_MemoryTile tile) {
    for (final t in _tiles) {
      if (t.pairId == tile.pairId && t.isForeign) return t.text;
    }
    return tile.text;
  }

  /// Stored recording of [tile]'s pair, or null when none exists.
  String? _audioFor(_MemoryTile tile) {
    for (final t in _tiles) {
      if (t.pairId == tile.pairId && memoryMapHasRealAudio(t.audioPath)) {
        return t.audioPath;
      }
    }
    return null;
  }

  Future<void> _checkMatch() async {
    _isChecking = true;
    final a = _tiles[_flippedIndices[0]];
    final b = _tiles[_flippedIndices[1]];
    final matched = a.pairId == b.pairId && a.isForeign != b.isForeign;

    await Future.delayed(
      matched
          ? const Duration(milliseconds: 400)
          : const Duration(milliseconds: 1000),
    );
    if (!mounted) return;

    final durationMs = _stopwatch.elapsed.inMilliseconds;

    if (matched) {
      HapticFeedback.mediumImpact();
      setState(() {
        a.isMatched = true;
        b.isMatched = true;
        _pairsFound++;
      });
      await completeTurn(
        cardId: a.cardId,
        result: GameResult.correct,
        durationMs: durationMs,
        confidence: 1.0,
        feedback: {
          'pair': a.pairId,
          'moves': _moves,
          'word': _targetTextFor(a),
          if (_audioFor(a) != null) 'audio_path': _audioFor(a),
        },
      );
    } else {
      setState(() {
        a.isFlipped = false;
        b.isFlipped = false;
      });
      await completeTurn(
        cardId: a.cardId,
        result: GameResult.incorrect,
        durationMs: durationMs,
        confidence: 0.0,
        feedback: {
          'attempted_a': a.text,
          'attempted_b': b.text,
          'moves': _moves,
          'word': _targetTextFor(a),
          if (_audioFor(a) != null) 'audio_path': _audioFor(a),
        },
      );
    }

    _flippedIndices.clear();
    _isChecking = false;

    if (_pairsFound >= _totalPairs) {
      _stopwatch.stop();
      _clockTimer?.cancel();
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) finishGame();
    }
  }

  void _resetMap() {
    HapticFeedback.mediumImpact();
    _loadBoard();
  }

  @override
  void dispose() {
    _stopwatch.stop();
    _clockTimer?.cancel();
    _audioPlayer?.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final m = _elapsedSeconds ~/ 60;
    final s = _elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  String? get appBarTitle {
    if (_status != _MemoryMapStatus.ready || _tiles.isEmpty) {
      return null;
    }
    return l10nOf(context).memoryMap061Progress(_pairsFound, _totalPairs);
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
    final l10n = l10nOf(context);
    switch (_status) {
      case _MemoryMapStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _MemoryMapStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: MemoryMapGame.emptyKey,
            title: l10n.memoryMap061EmptyTitle,
            whatHappened: l10n.memoryMap061EmptyWhat,
            why: l10n.memoryMap061EmptyWhy,
            whatToDo: l10n.memoryMap061EmptyNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadBoard,
          ),
        );
      case _MemoryMapStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: MemoryMapGame.unavailableKey,
            whatHappened: l10n.memoryMap061UnavailableWhat,
            why: l10n.memoryMap061UnavailableWhy,
            whatToDo: l10n.memoryMap061UnavailableNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadBoard,
          ),
        );
      case _MemoryMapStatus.familyUnavailable:
        return _statusScaffold(
          child: LingEmptyState(
            key: MemoryMapGame.familyUnavailableKey,
            title: l10n.memoryMap061FamilyUnavailableTitle,
            whatHappened: l10n.memoryMap061FamilyUnavailableWhat,
            why: l10n.memoryMap061FamilyUnavailableWhy,
            whatToDo: l10n.memoryMap061FamilyUnavailableNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadBoard,
          ),
        );
      case _MemoryMapStatus.ready:
        break;
    }

    if (_tiles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final cs = Theme.of(context).colorScheme;

    return GriotSvgPatternBackground(
      pattern: GriotPattern.diamonds,
      child: Column(
        children: [
          _buildBoardHeader(context, l10n),
          if (_audioNotice != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: Text(
                _audioNotice!,
                key: MemoryMapGame.audioMissingKey,
                style: ModernGriotTypography.bodySmall(context: context),
                textAlign: TextAlign.center,
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: GriotBentoGrid(
              gap: 10,
              items: [
                GriotBentoItem(
                  span: 4,
                  child: GriotStatCard(
                    icon: Icons.timer_rounded,
                    iconColor: cs.tertiary,
                    value: _formattedTime,
                    label: l10n.memoryMap061Time,
                  ),
                ),
                GriotBentoItem(
                  span: 4,
                  child: GriotStatCard(
                    icon: Icons.layers_rounded,
                    iconColor: ModernGriotColors.secondary,
                    value: '$_pairsFound/$_totalPairs',
                    label: l10n.memoryMap061Pairs,
                  ),
                ),
                GriotBentoItem(
                  span: 4,
                  child: GriotStatCard(
                    icon: Icons.touch_app_rounded,
                    iconColor: cs.primary,
                    value: '$_moves',
                    label: l10n.memoryMap061Moves,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10.h,
                  crossAxisSpacing: 10.w,
                  childAspectRatio: 0.78,
                ),
                itemCount: _tiles.length,
                itemBuilder: (context, index) => _buildFlipCard(index),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 16.h),
            child: Row(
              children: [
                Expanded(
                  child: GriotSecondaryButton(
                    label: l10n.memoryMap061Reset,
                    icon: Icons.refresh_rounded,
                    onPressed: _resetMap,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: GriotGradientButton(
                    label: l10n.memoryMap061Finish,
                    icon: Icons.arrow_forward_rounded,
                    onPressed:
                        _pairsFound >= _totalPairs ? () => finishGame() : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoardHeader(BuildContext context, AppLocalizations l10n) {
    final cs = Theme.of(context).colorScheme;
    final progress = _totalPairs > 0 ? _pairsFound / _totalPairs : 0.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 4.h, 8.w, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.memoryMap061Close,
            onPressed: () => (widget.onBack ?? () => Navigator.pop(context))(),
            icon: const Icon(Icons.close_rounded),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 8.h,
                backgroundColor: cs.surfaceContainerHighest,
              ),
            ),
          ),
          SizedBox(width: 12.w),
        ],
      ),
    );
  }

  Widget _buildFlipCard(int index) {
    final tile = _tiles[index];
    final isRevealed = tile.isFlipped || tile.isMatched;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _flipTile(index),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: isRevealed
            ? _buildTileFront(tile, index, cs)
            : _buildTileBack(index, cs),
      ),
    );
  }

  Widget _buildTileBack(int index, ColorScheme cs) {
    return Container(
      key: ValueKey('back_$index'),
      decoration: BoxDecoration(
        gradient: ModernGriotGradients.signatureGradient,
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.sm,
      ),
      child: Center(
        child: Icon(
          Icons.diamond_rounded,
          size: 28.sp,
          color: Colors.white.withAlpha(80),
        ),
      ),
    );
  }

  Widget _buildTileFront(_MemoryTile tile, int index, ColorScheme cs) {
    final matched = tile.isMatched;

    Color bg = cs.surfaceContainerLowest;
    Color borderClr = cs.primary;
    if (matched) {
      bg = ModernGriotColors.secondaryContainer;
      borderClr = ModernGriotColors.secondary;
    }

    return Container(
      key: ValueKey('front_$index'),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: ModernGriotRadius.borderXl,
        border: Border.all(color: borderClr, width: 2),
        boxShadow: matched
            ? ModernGriotShadows.glow(ModernGriotColors.secondary)
            : ModernGriotShadows.sm,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.all(8.r),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (tile.isForeign)
                  Icon(
                    Icons.translate_rounded,
                    size: 16.sp,
                    color: cs.primary.withAlpha(120),
                  )
                else
                  Icon(
                    Icons.abc_rounded,
                    size: 16.sp,
                    color: cs.tertiary.withAlpha(120),
                  ),
                SizedBox(height: 6.h),
                Text(
                  tile.text,
                  style: ModernGriotTypography.titleSmall(
                    context: context,
                    color: tile.isForeign ? cs.primary : cs.onSurface,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (matched)
            Positioned(
              top: 6.r,
              right: 6.r,
              child: Icon(
                Icons.check_circle_rounded,
                size: 18.sp,
                color: ModernGriotColors.secondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _MemoryTile {
  final String text;
  final String pairId;
  final bool isForeign;
  final String cardId;
  final String? audioPath;
  bool isFlipped;
  bool isMatched;

  _MemoryTile({
    required this.text,
    required this.pairId,
    required this.isForeign,
    required this.cardId,
    this.audioPath,
  })  : isFlipped = false,
        isMatched = false;
}

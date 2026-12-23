import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../models/game/game_session_model.dart';
import '../../providers/game_provider.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../utils/pan_african_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import '../../widgets/game/game_widgets.dart';
import 'base_game_screen.dart';

/// Minimum reviewed or already-loaded items needed to start a Speed Round.
const int kSpeedRoundMinItems = 1;

/// Cap a round so the timed pass stays usable on a phone.
const int kSpeedRoundMaxItems = 20;

/// Existing session length. Adaptive pacing is not invented here.
const int kSpeedRoundSeconds = 60;

const Set<String> _kFallbackCardTags = {
  'universal-fallback',
  'language-words',
  'fallback',
  'sample',
};

/// Outcome of binding Speed Round to learner content.
enum SpeedRoundLoadKind { empty, ready }

/// One target-language item and its meaning, with an optional real audio path.
class SpeedRoundItem {
  const SpeedRoundItem({
    required this.id,
    required this.target,
    required this.gloss,
    this.ipa,
    this.audioPath,
  });

  final String id;
  final String target;
  final String gloss;
  final String? ipa;
  final String? audioPath;
}

/// Result of [selectSpeedRoundItems]. [items] is empty unless [kind] is ready.
class SpeedRoundLoadResult {
  const SpeedRoundLoadResult({
    required this.kind,
    this.items = const [],
  });

  final SpeedRoundLoadKind kind;
  final List<SpeedRoundItem> items;
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool speedRoundHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// True when [card] is fallback, sample, or LanguageWords content.
bool speedRoundIsFallbackCard(PhraseCard card) {
  if (card.tags.any(_kFallbackCardTags.contains)) {
    return true;
  }
  final id = card.cardId.toLowerCase();
  return id.contains('fallback') || id.contains('sample');
}

/// Selects reviewed words, or already-loaded non-fallback cards.
///
/// Sample and fallback cards are ignored. Does not invent content, audio,
/// scores, or learner-model writes.
SpeedRoundLoadResult selectSpeedRoundItems({
  required List<LocalVocabulary> reviewed,
  required List<PhraseCard> loadedCards,
}) {
  final reviewedItems = _itemsFromVocabulary(reviewed);
  final loadedItems = _itemsFromLoadedCards(loadedCards);
  final contentItems = reviewedItems.length >= kSpeedRoundMinItems
      ? reviewedItems
      : loadedItems;
  if (contentItems.length < kSpeedRoundMinItems) {
    return const SpeedRoundLoadResult(kind: SpeedRoundLoadKind.empty);
  }
  return SpeedRoundLoadResult(
    kind: SpeedRoundLoadKind.ready,
    items: contentItems.take(kSpeedRoundMaxItems).toList(),
  );
}

List<SpeedRoundItem> _itemsFromVocabulary(Iterable<LocalVocabulary> words) {
  final seen = <String>{};
  final items = <SpeedRoundItem>[];
  for (final word in words) {
    final target = word.word.trim();
    final gloss = word.translation.trim();
    if (target.isEmpty || gloss.isEmpty) continue;
    final key = '${target.toLowerCase()}|${gloss.toLowerCase()}';
    if (!seen.add(key)) continue;
    items.add(
      SpeedRoundItem(
        id: word.id,
        target: target,
        gloss: gloss,
        ipa: word.pronunciation,
        audioPath: word.audioPath,
      ),
    );
  }
  return items;
}

List<SpeedRoundItem> _itemsFromLoadedCards(List<PhraseCard> cards) {
  final seen = <String>{};
  final items = <SpeedRoundItem>[];
  for (final card in cards) {
    if (speedRoundIsFallbackCard(card)) continue;
    final target = card.text.trim();
    final gloss = card.gloss.trim();
    if (target.isEmpty || gloss.isEmpty) continue;
    final key = '${target.toLowerCase()}|${gloss.toLowerCase()}';
    if (!seen.add(key)) continue;
    items.add(
      SpeedRoundItem(
        id: card.cardId,
        target: target,
        gloss: gloss,
        ipa: card.ipa,
        audioPath: card.audioNativeUrl,
      ),
    );
  }
  return items;
}

/// Speed Round. Content comes from reviewed words or cards the session already
/// loaded. Sample and fallback pools are not learner content.
class SpeedRoundGame extends BaseGameScreen {
  const SpeedRoundGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.vocabularyStore,
    this.ensureLocalStore,
    this.reviewedWordsResolver,
    this.loadedCardsResolver,
    this.playWordAudio,
  });

  final VocabularyStore? vocabularyStore;
  final Future<void> Function()? ensureLocalStore;
  final List<LocalVocabulary> Function(String language)? reviewedWordsResolver;
  final List<PhraseCard> Function()? loadedCardsResolver;
  final Future<void> Function(String audioPath)? playWordAudio;

  static const Key emptyKey = ValueKey<String>('speed-round-empty');
  static const Key unavailableKey = ValueKey<String>('speed-round-unavailable');
  static const Key audioMissingKey = ValueKey<String>('speed-round-audio-missing');
  static const Key correctKey = ValueKey<String>('speed-round-correct');
  static const Key incorrectKey = ValueKey<String>('speed-round-incorrect');

  @override
  GameType getGameType() => GameType.speedRoundRemix;

  @override
  ConsumerState<SpeedRoundGame> createState() => _SpeedRoundGameState();
}

enum _SpeedRoundStatus { loading, empty, unavailable, ready }

class _SpeedRoundGameState extends BaseGameScreenState<SpeedRoundGame>
    with TickerProviderStateMixin {
  final List<SpeedRoundItem> _items = [];
  int _currentIndex = 0;
  Timer? _timer;
  int _timeLeft = kSpeedRoundSeconds;
  bool _roundClosed = false;
  _SpeedRoundStatus _status = _SpeedRoundStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;

  late final AnimationController _bgController;
  late final Animation<Color?> _bgColor1;
  late final Animation<Color?> _bgColor2;

  /// Phrase-card fallback would inject a sample deck when the session is empty.
  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => kSpeedRoundMaxItems;

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _bgColor1 = ColorTween(
      begin: ModernGriotColors.primaryContainer.withValues(alpha: 0.15),
      end: ModernGriotColors.secondaryContainer.withValues(alpha: 0.12),
    ).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut));
    _bgColor2 = ColorTween(
      begin: ModernGriotColors.tertiaryContainer.withValues(alpha: 0.08),
      end: ModernGriotColors.primaryContainer.withValues(alpha: 0.10),
    ).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut));
  }

  bool _isReviewedWord(LocalVocabulary word) {
    return word.lastReviewedAt != null || word.totalReviews > 0;
  }

  Future<void> _loadRound() async {
    _timer?.cancel();
    _roundClosed = false;
    _audioNotice = null;
    _currentIndex = 0;
    _timeLeft = kSpeedRoundSeconds;
    _status = _SpeedRoundStatus.loading;
    _items.clear();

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
      final selected = selectSpeedRoundItems(
        reviewed: reviewed,
        loadedCards: loadedCards,
      );
      if (selected.kind == SpeedRoundLoadKind.empty) {
        if (!mounted) return;
        setState(() {
          _status = _SpeedRoundStatus.empty;
          _items.clear();
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(selected.items);
        _status = _SpeedRoundStatus.ready;
      });
      _startTimer();
      await _announceCurrentAudio();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _SpeedRoundStatus.unavailable;
        _items.clear();
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        unawaited(_endRound());
      }
    });
  }

  SpeedRoundItem? get _currentItem =>
      _currentIndex < _items.length ? _items[_currentIndex] : null;

  Future<void> _answer(bool claimedCorrect) async {
    if (_roundClosed || _currentItem == null) return;
    HapticFeedback.lightImpact();

    final item = _currentItem!;
    final duration = startTime != null
        ? DateTime.now().difference(startTime!).inMilliseconds
        : 0;

    await completeTurn(
      cardId: item.id,
      result: claimedCorrect ? GameResult.correct : GameResult.incorrect,
      durationMs: duration,
      confidence: claimedCorrect ? 1.0 : 0.0,
      userAction: claimedCorrect ? 'correct_tap' : 'incorrect_tap',
      feedback: turnFeedbackWithWord(
        null,
        word: item.target,
        audioPath: item.audioPath,
      ),
    );

    if (!mounted) return;
    setState(() => _currentIndex++);
    if (_currentIndex >= _items.length) {
      await _endRound();
      return;
    }
    await _announceCurrentAudio();
  }

  Future<void> _announceCurrentAudio() async {
    final item = _currentItem;
    if (item == null) return;
    final path = item.audioPath?.trim();
    if (path == null || path.isEmpty || !speedRoundHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).speedRound063AudioMissing;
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
        _audioNotice = l10nOf(context).speedRound063AudioMissing;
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

  Future<void> _endRound() async {
    _timer?.cancel();
    if (_roundClosed) return;
    _roundClosed = true;
    await finishGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer?.dispose();
    _bgController.dispose();
    super.dispose();
  }

  @override
  String? get appBarTitle {
    if (_status != _SpeedRoundStatus.ready || _items.isEmpty) {
      return null;
    }
    return l10nOf(context).speedRound063Progress(
      _currentIndex + 1,
      _items.length,
    );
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
      case _SpeedRoundStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _SpeedRoundStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: SpeedRoundGame.emptyKey,
            title: l10n.speedRound063EmptyTitle,
            whatHappened: l10n.speedRound063EmptyWhat,
            why: l10n.speedRound063EmptyWhy,
            whatToDo: l10n.speedRound063EmptyNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _SpeedRoundStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: SpeedRoundGame.unavailableKey,
            whatHappened: l10n.speedRound063UnavailableWhat,
            why: l10n.speedRound063UnavailableWhy,
            whatToDo: l10n.speedRound063UnavailableNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _SpeedRoundStatus.ready:
        break;
    }

    final item = _currentItem;
    if (item == null) return const SizedBox.shrink();
    final progress = _items.isEmpty ? 0.0 : _currentIndex / _items.length;
    final cs = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _bgColor1.value ?? Colors.transparent,
                _bgColor2.value ?? Colors.transparent,
              ],
            ),
          ),
          child: child,
        );
      },
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: PanAfricanSpacing.md,
                vertical: PanAfricanSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: cs.surface.withValues(alpha: 0.82),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: l10n.speedRound063Close,
                        onPressed: widget.onBack,
                        icon: const Icon(
                          Icons.close_rounded,
                          color: ModernGriotColors.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: ModernGriotColors.error,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ModernGriotColors.errorContainer,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ModernGriotColors.error.withValues(alpha: 0.25),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$_timeLeft',
                      style: ModernGriotTypography.titleLarge(
                        context: context,
                        color: ModernGriotColors.onError,
                      ).copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
            if (_audioNotice != null)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: PanAfricanSpacing.md,
                  vertical: PanAfricanSpacing.xs,
                ),
                child: Text(
                  _audioNotice!,
                  key: SpeedRoundGame.audioMissingKey,
                  style: ModernGriotTypography.bodySmall(context: context),
                  textAlign: TextAlign.center,
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  PanAfricanSpacing.md,
                  PanAfricanSpacing.md,
                  PanAfricanSpacing.md,
                  PanAfricanSpacing.md,
                ),
                child: Column(
                  children: [
                    GriotProgressBar(
                      value: progress,
                      height: 6,
                      showGlowTip: true,
                    ),
                    SizedBox(height: PanAfricanSpacing.lg),
                    Expanded(
                      child: GameQuestionCard(
                        question: item.target,
                        subtitle: item.gloss,
                        hint: item.ipa != null
                            ? l10n.speedRound063Phonetic(item.ipa!)
                            : null,
                      ),
                    ),
                    SizedBox(height: PanAfricanSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            key: SpeedRoundGame.correctKey,
                            label: l10n.speedRound063Correct,
                            icon: Icons.check_rounded,
                            color: ModernGriotColors.secondary,
                            onTap: () => unawaited(_answer(true)),
                          ),
                        ),
                        SizedBox(width: PanAfricanSpacing.sm),
                        Expanded(
                          child: _ActionButton(
                            key: SpeedRoundGame.incorrectKey,
                            label: l10n.speedRound063Incorrect,
                            icon: Icons.close_rounded,
                            color: ModernGriotColors.error,
                            onTap: () => unawaited(_answer(false)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: PanAfricanSpacing.lg),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: ModernGriotRadius.borderXl,
        child: Ink(
          height: 64.h,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: ModernGriotRadius.borderXl,
            border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                label,
                style: ModernGriotTypography.labelLarge(
                  context: context,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

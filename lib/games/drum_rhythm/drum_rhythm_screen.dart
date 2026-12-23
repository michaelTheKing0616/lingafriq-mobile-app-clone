import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../screens/games/base_game_screen.dart';
import '../../models/game/game_session_model.dart' show GameType, GameResult;
import '../../services/polie_game_client.dart';
import '../../services/rive_gamification_service.dart';
import '../gamekit/game_session.dart';
import '../gamekit/game_animation_bridge.dart';
import '../gamekit/game_result.dart';
import '../animation/rive_game_guide.dart';
import 'drum_rhythm_game.dart';
import 'drum_rhythm_models.dart';
import '../../games/widgets/game_answer_tile.dart';

/// Drum Rhythm (F-101 / P-171).
///
/// Live play uses expert-reviewed Drum Rhythm packs only, each with a stored
/// rhythm pattern, stored correct word, and stored options. Polie-generated
/// rounds, fallback patterns, fallback words, invented distractors, invented
/// scores, invented accuracy percents, and TTS-as-recording are not shown.
class DrumRhythmScreen extends BaseGameScreen {
  const DrumRhythmScreen({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.playItemAudio,
  });

  final Future<List<DrumRhythmContent>> Function(String language)?
      reviewedItemsResolver;
  final Future<void> Function(String audioPath)? playItemAudio;

  static const Key emptyKey = ValueKey<String>('drum-rhythm-empty');
  static const Key unavailableKey =
      ValueKey<String>('drum-rhythm-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('drum-rhythm-audio-missing');
  static const Key playAudioKey = ValueKey<String>('drum-rhythm-play-audio');
  static const Key finishKey = ValueKey<String>('drum-rhythm-finish');
  static const Key nextKey = ValueKey<String>('drum-rhythm-next');

  static Key optionKey(String option) =>
      ValueKey<String>('drum-rhythm-option-$option');

  @override
  GameType getGameType() => GameType.drumRhythmShadowing;

  @override
  ConsumerState<DrumRhythmScreen> createState() => _DrumRhythmScreenState();
}

enum _DrumRhythmStatus { loading, empty, unavailable, ready }

class _DrumRhythmScreenState extends BaseGameScreenState<DrumRhythmScreen> {
  late DrumRhythmGame _game;
  late PolieGameClient _polieClient;
  late GameAnimationBridge _animationBridge;
  late RiveGameGuideController _guideController;

  List<DrumRhythmContent> _items = const [];
  int _currentIndex = 0;
  String? _selectedWord;
  bool _showResult = false;
  GameTurnResult? _lastResult;
  _DrumRhythmStatus _status = _DrumRhythmStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  static const String _underReviewTitle = 'Content under review';
  static const String _audioMissingCopy =
      'Audio is missing. This build has no real recording for this reviewed Drum Rhythm item. Synthetic voice is not used.';

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

  DrumRhythmContent? get _currentContent =>
      _items.isEmpty ? null : _items[_currentIndex];

  @override
  void initState() {
    super.initState();
    _guideController = RiveGameGuideController();
    _animationBridge = GameAnimationBridge(guideController: _guideController);
    _polieClient = PolieGameClient();
    _game = DrumRhythmGameFactory.create(
      polieClient: _polieClient,
      animationBridge: _animationBridge,
      reviewedItemsLoader: widget.reviewedItemsResolver,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final riveService = ref.read(riveGamificationServiceProvider);
      riveService.setController(_guideController);
    });
  }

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
    _currentIndex = 0;
    _selectedWord = null;
    _showResult = false;
    _lastResult = null;
    _audioNotice = null;
    _status = _DrumRhythmStatus.loading;
    _items = const [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadDrumRhythmReviewedItems(widget.language);
      if (!mounted) return;
      final playable =
          reviewed.where((item) => item.hasStoredPlayFields).toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _DrumRhythmStatus.empty;
          _items = const [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _DrumRhythmStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _DrumRhythmStatus.unavailable;
        _items = const [];
      });
    }
  }

  void _prepareCurrentItem() {
    if (_items.isEmpty) return;
    final item = _items[_currentIndex];
    _roundStartedAt = DateTime.now();
    _audioNotice =
        drumRhythmHasRealAudio(item.audioPath) ? null : _audioMissingCopy;
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _playCurrentAudio() async {
    final item = _currentContent;
    if (item == null) return;
    final path = item.audioPath.trim();
    if (!drumRhythmHasRealAudio(path)) {
      if (!mounted) return;
      setState(() => _audioNotice = _audioMissingCopy);
      return;
    }

    try {
      final custom = widget.playItemAudio;
      if (custom != null) {
        await custom(path);
      } else {
        await _playResolvedAudio(path);
      }
      if (!mounted) return;
      setState(() => _audioNotice = null);
    } catch (_) {
      if (!mounted) return;
      setState(() => _audioNotice = _audioMissingCopy);
    }
  }

  Future<void> _playResolvedAudio(String path) async {
    final resolved = resolveMediaUrl(path);
    if (resolved == null || resolved.isEmpty) {
      throw StateError('missing audio');
    }
    final player = _audioPlayer ??= AudioPlayer();
    await player.stop();
    if (resolved.startsWith('assets/')) {
      await player.setAsset(resolved);
    } else if (resolved.startsWith('http://') ||
        resolved.startsWith('https://')) {
      await player.setUrl(resolved);
    } else {
      await player.setFilePath(resolved);
    }
    await player.play();
  }

  Future<void> _selectWord(String word) async {
    final content = _currentContent;
    if (_showResult || content == null || session == null) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _selectedWord = word;
    });

    try {
      final gameSession = GameSession(
        sessionId: session!.sessionId,
        userId: session!.userId,
        gameId: _game.config.gameId,
        language: widget.language,
        level: widget.level,
        startTime: session!.startTime,
        turns: [],
      );

      final input = DrumRhythmInput(selectedWord: word);
      final result = await _game.playTurn(content, input, gameSession);
      if (!mounted) return;

      setState(() {
        _lastResult = result;
        _showResult = true;
      });

      final started = _roundStartedAt ?? startTime;
      final durationMs = started == null
          ? 0
          : DateTime.now().difference(started).inMilliseconds;

      await completeTurn(
        cardId: content.contentId,
        result: result.score.isCorrect ? GameResult.correct : GameResult.incorrect,
        durationMs: durationMs,
        feedback: {
          'pattern': content.pattern,
          'selected': word,
          'correct': content.correctWord,
        'word': content.correctWord,
        if (drumRhythmHasRealAudio(content.audioPath))
          'audio_path': content.audioPath,
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _DrumRhythmStatus.unavailable;
      });
    }
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedWord = null;
        _showResult = false;
        _lastResult = null;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  Widget _statusScaffold({required Widget child}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _DrumRhythmStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _DrumRhythmStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: DrumRhythmScreen.emptyKey,
            title: _underReviewTitle,
            whatHappened: l10n.practiceStatusEmptyWhat,
            why: l10n.practiceStatusEmptyWhy,
            whatToDo: l10n.practiceStatusEmptyNext,
            actionLabel: l10n.shellRetry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _DrumRhythmStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: DrumRhythmScreen.unavailableKey,
            whatHappened: l10n.practiceStatusErrorWhat,
            why: l10n.practiceStatusErrorWhy,
            whatToDo: l10n.commonActionTryAgain,
            actionLabel: l10n.shellRetry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _DrumRhythmStatus.ready:
        break;
    }

    final content = _currentContent;
    if (content == null) return const SizedBox.shrink();
    final hasAudio = drumRhythmHasRealAudio(content.audioPath);
    final isLastRound = _currentIndex >= _items.length - 1;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.music_note, size: 48, color: Colors.orange),
                  const SizedBox(height: 8),
                  Text(
                    content.pattern,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (content.context.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      content.context,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (hasAudio)
                    FilledButton.icon(
                      key: DrumRhythmScreen.playAudioKey,
                      onPressed: _playCurrentAudio,
                      icon: const Icon(Icons.volume_up),
                      label: Text(l10nOf(context).callResponse084PlayAudio),
                    )
                  else
                    Text(
                      _audioNotice ?? _audioMissingCopy,
                      key: DrumRhythmScreen.audioMissingKey,
                      textAlign: TextAlign.center,
                    ),
                  if (hasAudio && _audioNotice != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _audioNotice!,
                      key: DrumRhythmScreen.audioMissingKey,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Which stored word matches this rhythm?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ...content.options.map((word) {
            final isSelected = _selectedWord == word;
            final isCorrectOption = word == content.correctWord;

            return GameAnswerTile(
              key: DrumRhythmScreen.optionKey(word),
              text: word,
              isCorrect: isCorrectOption,
              isSelected: isSelected,
              showResult: _showResult,
              onTap: () => _selectWord(word),
            );
          }),
          if (_showResult && _lastResult != null) ...[
            const SizedBox(height: 8),
            Card(
              color: _lastResult!.score.isCorrect
                  ? Colors.green.withValues(alpha: 0.2)
                  : Colors.red.withValues(alpha: 0.2),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      _lastResult!.score.isCorrect
                          ? Icons.check_circle
                          : Icons.cancel,
                      color:
                          _lastResult!.score.isCorrect ? Colors.green : Colors.red,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _lastResult!.feedback.message,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _lastResult!.score.isCorrect
                            ? Colors.green
                            : Colors.red,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      key: isLastRound
                          ? DrumRhythmScreen.finishKey
                          : DrumRhythmScreen.nextKey,
                      onPressed: _advanceAfterResult,
                      child: Text(isLastRound ? 'Finish' : 'Next'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

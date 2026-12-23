import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/learning/learner_model/learner_model_service.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/games/fill_in_the_blank_content.dart';
import 'package:lingafriq/screens/games/word_match_game.dart'
    show wordMatchVocabularyWritebackMetadata;
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Blank marker used in reviewed cloze sentences.
const String kFillInTheBlankMarker = '_____';

/// One reviewed cloze item. Expected answers are never invented here.
class FillInTheBlankItem {
  const FillInTheBlankItem({
    required this.sentenceWithBlank,
    required this.expectedAnswer,
    this.translation,
    this.audioPath,
    this.dialogueSource,
    this.grammarSkillId,
  });

  final String sentenceWithBlank;
  final String expectedAnswer;
  final String? translation;
  final String? audioPath;

  /// Stored dialogue or pattern source tag, or null when none is stored.
  final String? dialogueSource;

  /// Stored grammar skill/pattern id this cloze practises, or null.
  final String? grammarSkillId;
}

/// Fill in the Blank. Content comes from reviewed cloze or dialogue items only.
class FillInTheBlankGame extends ConsumerStatefulWidget {
  final Language language;
  final List<FillInTheBlankItem> Function(String language)? itemsResolver;
  final Future<void> Function(String audioPath)? playHintAudio;
  final Future<List<FillInTheBlankItem>> Function(String language)?
      defaultItemsLoader;
  final LearnerModelService? learnerModel;

  const FillInTheBlankGame({
    super.key,
    required this.language,
    this.itemsResolver,
    this.playHintAudio,
    this.defaultItemsLoader,
    this.learnerModel,
  });

  static const Key emptyKey = ValueKey<String>('fill-blank-empty');
  static const Key unavailableKey = ValueKey<String>('fill-blank-unavailable');
  static const Key loadingKey = ValueKey<String>('fill-blank-loading');
  static const Key audioMissingKey = ValueKey<String>('fill-blank-audio-missing');
  static const Key answerFieldKey = ValueKey<String>('fill-blank-answer');
  static const Key checkKey = ValueKey<String>('fill-blank-check');
  static const Key hintKey = ValueKey<String>('fill-blank-hint');

  @override
  ConsumerState<FillInTheBlankGame> createState() => _FillInTheBlankGameState();
}

enum _FillBlankLoadStatus { loading, empty, unavailable, ready }

class _FillInTheBlankGameState extends ConsumerState<FillInTheBlankGame> {
  List<FillInTheBlankItem> _items = [];
  int _currentIndex = 0;
  bool _showResult = false;
  bool _lastCorrect = false;
  String _typedAnswer = '';
  bool _roundOpen = false;
  _FillBlankLoadStatus _status = _FillBlankLoadStatus.loading;
  String? _audioNotice;
  DateTime? _roundStartedAt;
  AudioPlayer? _audioPlayer;
  final TextEditingController _answerController = TextEditingController();
  final List<({String vocabId, bool correct})> _grammarOutcomes = [];
  final Set<String> _dialogueSources = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRound());
  }

  @override
  void dispose() {
    _answerController.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  String get _languageKey => widget.language.name;

  Future<void> _loadRound() async {
    setState(() {
      _status = _FillBlankLoadStatus.loading;
      _audioNotice = null;
      _roundOpen = false;
      _items = [];
      _grammarOutcomes.clear();
      _dialogueSources.clear();
      _currentIndex = 0;
      _showResult = false;
      _lastCorrect = false;
      _typedAnswer = '';
      _answerController.clear();
    });
    try {
      final resolver = widget.itemsResolver;
      final loaded = resolver != null
          ? resolver(_languageKey)
          : await (widget.defaultItemsLoader ??
              const FillInTheBlankContentLoader().load)(_languageKey);
      final items = _reviewedItems(loaded);
      if (!mounted) return;
      if (items.isEmpty) {
        setState(() {
          _status = _FillBlankLoadStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = items;
        _status = _FillBlankLoadStatus.ready;
        _roundOpen = true;
        _roundStartedAt = DateTime.now();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _FillBlankLoadStatus.unavailable;
        _items = [];
        _roundOpen = false;
      });
    }
  }

  List<FillInTheBlankItem> _reviewedItems(List<FillInTheBlankItem> loaded) {
    final items = <FillInTheBlankItem>[];
    for (final item in loaded) {
      final sentence = item.sentenceWithBlank.trim();
      final expected = item.expectedAnswer.trim();
      if (sentence.isEmpty || expected.isEmpty) continue;
      if (!sentence.contains(kFillInTheBlankMarker)) continue;
      items.add(
        FillInTheBlankItem(
          sentenceWithBlank: sentence,
          expectedAnswer: expected,
          translation: item.translation?.trim(),
          audioPath: item.audioPath?.trim(),
          dialogueSource: _nonEmpty(item.dialogueSource),
          grammarSkillId: _nonEmpty(item.grammarSkillId),
        ),
      );
    }
    return items;
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// Exact match after trim. Diacritics and tone marks stay in the comparison.
  bool _answersMatch(String typed, String expected) {
    return typed.trim() == expected.trim();
  }

  void _checkAnswer() {
    if (_showResult || _status != _FillBlankLoadStatus.ready) return;
    final typed = _answerController.text;
    final expected = _items[_currentIndex].expectedAnswer;
    setState(() {
      _typedAnswer = typed;
      _lastCorrect = _answersMatch(typed, expected);
      _showResult = true;
      _audioNotice = null;
    });
    final item = _items[_currentIndex];
    final skill = item.grammarSkillId;
    if (skill != null) {
      _grammarOutcomes.add((vocabId: skill, correct: _lastCorrect));
    }
    final source = item.dialogueSource;
    if (source != null) _dialogueSources.add(source);
  }

  Future<void> _playHint() async {
    if (_status != _FillBlankLoadStatus.ready) return;
    final l10n = l10nOf(context);
    final path = _items[_currentIndex].audioPath;
    if (path == null || path.isEmpty) {
      setState(() {
        _audioNotice = l10n.fillBlank059AudioMissing;
      });
      return;
    }
    try {
      final play = widget.playHintAudio;
      if (play != null) {
        await play(path);
      } else {
        await _playExistingAudio(path);
      }
      if (!mounted) return;
      setState(() {
        _audioNotice = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10n.fillBlank059AudioMissing;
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

  Future<void> _nextItem() async {
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _showResult = false;
        _lastCorrect = false;
        _typedAnswer = '';
        _audioNotice = null;
        _answerController.clear();
      });
      return;
    }
    await _finishRealRound();
  }

  Future<void> _finishRealRound() async {
    if (!_roundOpen) return;
    _roundOpen = false;
    if (!mounted) return;
    await _openSharedResults();
  }

  Future<void> _openSharedResults() async {
    if (!mounted) return;
    final started = _roundStartedAt ?? DateTime.now();
    final sessionId =
        'fill_in_blank_${widget.language.id}_${started.millisecondsSinceEpoch}';
    final learnerId = _storedLearnerId();
    // F-059 AC3: grammar skill updates keyed by the stored pattern/skill id,
    // tagged with the dialogue sources the items came from.
    final written = await wordMatchVocabularyWritebackMetadata(
      sessionId: sessionId,
      learnerId: learnerId,
      outcomes: List.of(_grammarOutcomes),
      base: {
        'practice_not_scored': true,
        if (_dialogueSources.isNotEmpty)
          'dialogue_sources': (_dialogueSources.toList()..sort()),
      },
      learnerModel: widget.learnerModel,
    );
    if (!mounted) return;
    final session = GameSession(
      sessionId: sessionId,
      userId: learnerId ?? 'local',
      gameId: 'fill_in_blank',
      language: _languageKey,
      startTime: started,
      metadata: written,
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

  String? _storedLearnerId() {
    try {
      return ref.read(userProvider)?.id.toString();
    } catch (_) {
      return null;
    }
  }

  String _sentenceForDisplay(FillInTheBlankItem item) {
    if (!_showResult) {
      return item.sentenceWithBlank;
    }
    final fill = _lastCorrect ? item.expectedAnswer : _typedAnswer.trim();
    final shown = fill.isEmpty ? kFillInTheBlankMarker : fill;
    return item.sentenceWithBlank.replaceAll(kFillInTheBlankMarker, shown);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final isDark = context.isDarkMode;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fillBlank059Title(widget.language.name)),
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
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.grey[900]!,
                    Colors.grey[800]!,
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ModernGriotColors.primary.withValues(alpha: 0.1),
                    context.panSecondary.withValues(alpha: 0.1),
                  ],
                ),
        ),
        child: ResponsiveSafeArea(
          child: _buildBody(l10n),
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    switch (_status) {
      case _FillBlankLoadStatus.loading:
        return Center(
          key: FillInTheBlankGame.loadingKey,
          child: Text(l10n.fillBlank059Loading),
        );
      case _FillBlankLoadStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingEmptyState(
              key: FillInTheBlankGame.emptyKey,
              title: l10n.fillBlank059EmptyTitle,
              whatHappened: l10n.fillBlank059EmptyWhat,
              why: l10n.fillBlank059EmptyWhy,
              whatToDo: l10n.fillBlank059EmptyNext,
              actionLabel: l10n.tryAgain,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadRound,
            ),
          ),
        );
      case _FillBlankLoadStatus.unavailable:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LingErrorState(
              key: FillInTheBlankGame.unavailableKey,
              whatHappened: l10n.fillBlank059UnavailableWhat,
              why: l10n.fillBlank059UnavailableWhy,
              whatToDo: l10n.fillBlank059UnavailableNext,
              actionLabel: l10n.tryAgain,
              onAction: _loadRound,
            ),
          ),
        );
      case _FillBlankLoadStatus.ready:
        return _buildRound(l10n);
    }
  }

  Widget _buildRound(AppLocalizations l10n) {
    final item = _items[_currentIndex];
    final colorScheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: l10n.fillBlank059QuestionProgress(
              _currentIndex + 1,
              _items.length,
            ),
            child: Text(
              l10n.fillBlank059QuestionProgress(
                _currentIndex + 1,
                _items.length,
              ),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: context.adaptive,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _items.length,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(
              ModernGriotColors.primary,
            ),
          ),
          if (_audioNotice != null) ...[
            SizedBox(height: 12.h),
            Text(
              _audioNotice!,
              key: FillInTheBlankGame.audioMissingKey,
              style: TextStyle(
                fontSize: 14.sp,
                color: context.adaptive54,
              ),
            ),
          ],
          SizedBox(height: 24.h),
          PanAfricanCard(
            child: Padding(
              padding: EdgeInsets.all(20.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.fillBlank059Prompt,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: context.adaptive,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    _sentenceForDisplay(item),
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w500,
                      color: context.adaptive,
                    ),
                  ),
                  if (_showResult) ...[
                    SizedBox(height: 16.h),
                    Text(
                      _lastCorrect
                          ? l10n.fillBlank059Correct
                          : l10n.fillBlank059Incorrect(
                              _typedAnswer.trim(),
                              item.expectedAnswer,
                            ),
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: context.adaptive,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: 24.h),
          if (!_showResult) ...[
            TextField(
              key: FillInTheBlankGame.answerFieldKey,
              controller: _answerController,
              decoration: InputDecoration(
                labelText: l10n.fillBlank059AnswerLabel,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _checkAnswer(),
            ),
            SizedBox(height: 16.h),
            PanAfricanButton(
              key: FillInTheBlankGame.checkKey,
              label: l10n.fillBlank059Check,
              onPressed: _checkAnswer,
              backgroundColor: ModernGriotColors.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            SizedBox(height: 12.h),
            PanAfricanButton(
              key: FillInTheBlankGame.hintKey,
              label: l10n.fillBlank059Hint,
              onPressed: _playHint,
              backgroundColor: context.panSecondary,
              foregroundColor: colorScheme.onSecondary,
            ),
          ] else ...[
            PanAfricanButton(
              label: l10n.fillBlank059Next,
              onPressed: _nextItem,
              backgroundColor: ModernGriotColors.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
          ],
        ],
      ),
    );
  }
}

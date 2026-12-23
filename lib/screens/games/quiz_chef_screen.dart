import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../models/game/game_session_model.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/game/game_widgets.dart';
import 'base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kQuizChefReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Quiz Chef may play. Other reviewed packs are ignored.
const Set<String> kQuizChefItemKinds = {
  'recipe',
  'recipe_step',
  'listening',
  'listening_item',
};

/// Asset folders that may hold reviewed recipe or listening packs.
const List<String> kQuizChefReviewedAssetFolders = [
  'assets/data/quiz_chef',
  'assets/data/recipes',
  'assets/data/listening',
];

/// One reviewed recipe step or listening item. Choices come from stored data.
class QuizChefReviewedItem {
  const QuizChefReviewedItem({
    required this.id,
    required this.stepText,
    required this.choices,
    required this.correctChoice,
    this.culturalNote,
    this.audioPath,
  });

  final String id;
  final String stepText;
  final List<String> choices;
  final String correctChoice;
  final String? culturalNote;
  final String? audioPath;
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool quizChefHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> quizChefAssetCodes(String language) {
  final normalized = language.trim().toLowerCase();
  const aliases = <String, List<String>>{
    'yoruba': ['yo', 'yoruba'],
    'yo': ['yo', 'yoruba'],
    'hausa': ['ha', 'hausa'],
    'ha': ['ha', 'hausa'],
    'igbo': ['ig', 'igbo'],
    'ig': ['ig', 'igbo'],
    'swahili': ['sw', 'swahili'],
    'sw': ['sw', 'swahili'],
    'zulu': ['zu', 'zulu', 'isizulu'],
    'isizulu': ['zu', 'zulu', 'isizulu'],
    'zu': ['zu', 'zulu', 'isizulu'],
    'xhosa': ['xh', 'xhosa', 'isixhosa'],
    'isixhosa': ['xh', 'xhosa', 'isixhosa'],
    'xh': ['xh', 'xhosa', 'isixhosa'],
    'pidgin': ['pcm', 'pidgin'],
    'pcm': ['pcm', 'pidgin'],
    'amharic': ['am', 'amharic'],
    'am': ['am', 'amharic'],
    'twi': ['tw', 'twi', 'akan'],
    'akan': ['tw', 'twi', 'akan'],
    'tw': ['tw', 'twi', 'akan'],
    'wolof': ['wo', 'wolof'],
    'wo': ['wo', 'wolof'],
    'afrikaans': ['af', 'afrikaans'],
    'af': ['af', 'afrikaans'],
  };
  return aliases[normalized] ?? [normalized];
}

/// Parses reviewed recipe or listening items. Unreviewed rows are skipped.
///
/// Does not invent recipes, ingredients, steps, audio, scores, or notes.
List<QuizChefReviewedItem> parseQuizChefReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = quizChefAssetCodes(wanted).toSet();
  final packLanguage = (decoded['language'] as String?)?.trim().toLowerCase();
  if (packLanguage != null &&
      packLanguage.isNotEmpty &&
      packLanguage != wanted &&
      !codes.contains(packLanguage)) {
    return const [];
  }

  final rows = <Map<String, dynamic>>[];
  void collect(Object? value) {
    if (value is List) {
      for (final entry in value) {
        if (entry is Map<String, dynamic>) rows.add(entry);
      }
    }
  }

  collect(decoded['items']);
  collect(decoded['recipes']);
  collect(decoded['listening']);
  collect(decoded['steps']);

  final items = <QuizChefReviewedItem>[];
  for (final row in rows) {
    items.addAll(_itemsFromReviewedRow(row, wanted: wanted, codes: codes));
  }
  return items;
}

List<QuizChefReviewedItem> _itemsFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return const [];
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kQuizChefItemKinds.contains(kind)) return const [];

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return const [];
  }

  final nestedSteps = row['steps'];
  if (nestedSteps is List && nestedSteps.isNotEmpty) {
    final items = <QuizChefReviewedItem>[];
    for (var i = 0; i < nestedSteps.length; i++) {
      final step = nestedSteps[i];
      if (step is! Map<String, dynamic>) continue;
      final merged = <String, dynamic>{...row, ...step};
      final item = _itemFromFields(
        merged,
        fallbackId: '${row['id'] ?? 'recipe'}.$i',
      );
      if (item != null) items.add(item);
    }
    return items;
  }

  final item = _itemFromFields(row, fallbackId: '${row['id'] ?? 'item'}');
  return item == null ? const [] : [item];
}

QuizChefReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final stepText = _firstNonEmpty([
    row['instruction'],
    row['step'],
    row['prompt'],
    row['text'],
  ]);
  if (stepText == null) return null;

  final choices = _stringList(row['choices'] ?? row['options']);
  if (choices.length < 2) return null;

  final correct = _firstNonEmpty([
        row['correct'],
        row['correct_choice'],
        row['correctChoice'],
        row['expected_response'],
        row['answer'],
      ]) ??
      _correctFromIndexedChoices(row, choices);
  if (correct == null || !choices.contains(correct)) return null;

  final note = _firstNonEmpty([row['cultural_note'], row['culturalNote']]);
  final audio = _firstNonEmpty([
    row['audio_path'],
    row['audioPath'],
    row['audio'],
  ]);

  return QuizChefReviewedItem(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : fallbackId,
    stepText: stepText,
    choices: List<String>.unmodifiable(choices),
    correctChoice: correct,
    culturalNote: note,
    audioPath: audio,
  );
}

bool _hasReviewedMarker(Map<String, dynamic> row) {
  final candidates = [
    row['label'],
    row['review'],
    row['review_status'],
    row['verification_status'],
    row['status'],
  ];
  for (final candidate in candidates) {
    if (candidate is String &&
        kQuizChefReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kQuizChefReviewedMarkers.contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return false;
}

String? _correctFromIndexedChoices(
  Map<String, dynamic> row,
  List<String> choices,
) {
  final index = row['correct_index'] ?? row['correctIndex'];
  if (index is int && index >= 0 && index < choices.length) {
    return choices[index];
  }
  return null;
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  final out = <String>[];
  for (final entry in value) {
    if (entry is String && entry.trim().isNotEmpty) {
      out.add(entry.trim());
    } else if (entry is Map<String, dynamic>) {
      final text = _firstNonEmpty([entry['text'], entry['label']]);
      if (text != null) out.add(text);
    }
  }
  return out;
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Loads reviewed recipe or listening packs already in the asset bundle.
///
/// Missing packs return an empty list. Bundled QuizChef scenarios and
/// hardcoded recipe templates are not read.
Future<List<QuizChefReviewedItem>> loadQuizChefReviewedItems(
  String language,
) async {
  final items = <QuizChefReviewedItem>[];
  final codes = quizChefAssetCodes(language);
  for (final folder in kQuizChefReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseQuizChefReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// Quiz Chef (F-069 / P-139).
///
/// Live play uses expert-reviewed recipe or listening items only. Unreviewed
/// bundled QuizChef scenarios, hardcoded recipe templates, padded options,
/// invented notes, XP, and made-up scores are not shown.
class QuizChefGame extends BaseGameScreen {
  const QuizChefGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.playStepAudio,
  });

  final Future<List<QuizChefReviewedItem>> Function(String language)?
      reviewedItemsResolver;
  final Future<void> Function(String audioPath)? playStepAudio;

  static const Key emptyKey = ValueKey<String>('quiz-chef-empty');
  static const Key unavailableKey = ValueKey<String>('quiz-chef-unavailable');
  static const Key audioMissingKey = ValueKey<String>('quiz-chef-audio-missing');
  static const Key retryKey = ValueKey<String>('quiz-chef-retry');
  static const Key playAudioKey = ValueKey<String>('quiz-chef-play-audio');

  @override
  GameType getGameType() => GameType.quizChef;

  @override
  ConsumerState<QuizChefGame> createState() => _QuizChefGameState();
}

enum _QuizChefStatus { loading, empty, unavailable, ready }

class _QuizChefGameState extends BaseGameScreenState<QuizChefGame> {
  List<QuizChefReviewedItem> _items = [];
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _showResult = false;
  bool _isCorrect = false;
  bool _choicesUnlocked = false;
  _QuizChefStatus _status = _QuizChefStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _stepStartedAt;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _loadRound() async {
    _currentIndex = 0;
    _selectedAnswer = null;
    _showResult = false;
    _isCorrect = false;
    _choicesUnlocked = false;
    _audioNotice = null;
    _status = _QuizChefStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadQuizChefReviewedItems(widget.language);
      if (!mounted) return;
      if (reviewed.isEmpty) {
        setState(() {
          _status = _QuizChefStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = reviewed;
        _status = _QuizChefStatus.ready;
      });
      await _prepareCurrentStep();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _QuizChefStatus.unavailable;
        _items = [];
      });
    }
  }

  Future<void> _prepareCurrentStep() async {
    if (_items.isEmpty) return;
    final item = _items[_currentIndex];
    _stepStartedAt = DateTime.now();
    _choicesUnlocked = false;
    _audioNotice = null;

    if (!quizChefHasRealAudio(item.audioPath)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).quizChef069AudioMissing;
        _choicesUnlocked = true;
      });
      return;
    }

    await _playCurrentAudio();
    if (!mounted) return;
    setState(() => _choicesUnlocked = true);
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _QuizChefStatus.ready || _items.isEmpty) return;
    final path = _items[_currentIndex].audioPath?.trim();
    if (path == null || path.isEmpty || !quizChefHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).quizChef069AudioMissing;
      });
      return;
    }

    try {
      final custom = widget.playStepAudio;
      if (custom != null) {
        await custom(path);
      } else {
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
      if (!mounted) return;
      setState(() => _audioNotice = null);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).quizChef069AudioMissing;
      });
    }
  }

  Future<void> _selectAnswer(String answer) async {
    if (_showResult || !_choicesUnlocked || _items.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final correct = answer == item.correctChoice;
    setState(() {
      _selectedAnswer = answer;
      _isCorrect = correct;
      _showResult = true;
    });

    final started = _stepStartedAt ?? startTime;
    final durationMs = started == null
        ? 0
        : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: item.id,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: durationMs,
      confidence: correct ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'step': item.stepText,
        'selected': answer,
        'correct': item.correctChoice,
      }, word: item.stepText, audioPath: item.audioPath),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _showResult = false;
        _isCorrect = false;
        _choicesUnlocked = false;
      });
      await _prepareCurrentStep();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).quizChef069Title;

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
      case _QuizChefStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _QuizChefStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: QuizChefGame.emptyKey,
            title: l10n.quizChef069EmptyTitle,
            whatHappened: l10n.quizChef069EmptyWhat,
            why: l10n.quizChef069EmptyWhy,
            whatToDo: l10n.quizChef069EmptyNext,
            actionLabel: l10n.quizChef069Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _QuizChefStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: QuizChefGame.unavailableKey,
            whatHappened: l10n.quizChef069UnavailableWhat,
            why: l10n.quizChef069UnavailableWhy,
            whatToDo: l10n.quizChef069UnavailableNext,
            actionLabel: l10n.quizChef069Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _QuizChefStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.quizChef069Progress(_currentIndex + 1, _items.length),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              children: [
                _buildStepCard(item),
                SizedBox(height: 16.h),
                if (_audioNotice != null) ...[
                  Text(
                    _audioNotice!,
                    key: QuizChefGame.audioMissingKey,
                    style: ModernGriotTypography.bodySmall(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: QuizChefGame.playAudioKey,
                    onPressed: () => _playCurrentAudio(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.quizChef069PlayAudio),
                  ),
                ),
                SizedBox(height: 16.h),
                if (_choicesUnlocked) _buildChoices(cs, item),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _isCorrect
                        ? l10n.quizChef069Correct
                        : l10n.quizChef069WrongFeedback(item.stepText),
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _items.length - 1
                          ? l10n.quizChef069Next
                          : l10n.quizChef069Finish,
                    ),
                  ),
                ],
                if (item.culturalNote != null) ...[
                  SizedBox(height: 16.h),
                  GameCulturalNoteCard(
                    title: l10n.quizChef069ReviewedNote,
                    body: item.culturalNote!,
                    icon: Icons.restaurant_rounded,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepCard(QuizChefReviewedItem item) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: ModernGriotColors.surface,
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.md,
      ),
      child: Text(
        item.stepText,
        style: ModernGriotTypography.titleLarge(context: context),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildChoices(ColorScheme cs, QuizChefReviewedItem item) {
    return Column(
      children: [
        for (final option in item.choices)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _ChoiceCard(
              text: option,
              state: _choiceState(option, item),
              onTap: _showResult ? null : () => _selectAnswer(option),
            ),
          ),
      ],
    );
  }

  GameOptionState _choiceState(String option, QuizChefReviewedItem item) {
    if (!_showResult) {
      return _selectedAnswer == option
          ? GameOptionState.selected
          : GameOptionState.idle;
    }
    if (option == item.correctChoice) return GameOptionState.correct;
    if (option == _selectedAnswer && !_isCorrect) return GameOptionState.wrong;
    return GameOptionState.idle;
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.text,
    required this.state,
    this.onTap,
  });

  final String text;
  final GameOptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color bgColor;
    Color borderColor;
    Color fgColor;
    double borderWidth;

    switch (state) {
      case GameOptionState.idle:
        bgColor = cs.surfaceContainerLowest;
        borderColor = cs.outlineVariant;
        fgColor = cs.onSurface;
        borderWidth = 1;
        break;
      case GameOptionState.selected:
        bgColor = ModernGriotColors.primary.withAlpha(20);
        borderColor = ModernGriotColors.primary;
        fgColor = cs.onSurface;
        borderWidth = 2;
        break;
      case GameOptionState.correct:
        bgColor = ModernGriotColors.secondary.withAlpha(25);
        borderColor = ModernGriotColors.secondary;
        fgColor = ModernGriotColors.secondary;
        borderWidth = 2;
        break;
      case GameOptionState.wrong:
        bgColor = ModernGriotColors.error.withAlpha(25);
        borderColor = ModernGriotColors.error;
        fgColor = ModernGriotColors.error;
        borderWidth = 2;
        break;
    }

    return GestureDetector(
      onTap: () {
        if (onTap != null) {
          HapticFeedback.selectionClick();
          onTap!();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: ModernGriotRadius.borderXl,
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: Text(
          text,
          style: ModernGriotTypography.titleMedium(context: context).copyWith(
            color: fgColor,
          ),
        ),
      ),
    );
  }
}

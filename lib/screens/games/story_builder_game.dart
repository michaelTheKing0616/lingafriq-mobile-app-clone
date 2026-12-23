import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/offline/local_lesson.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../models/game/game_session_model.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import '../../widgets/game/game_widgets.dart';
import 'base_game_screen.dart';
import 'story_builder_circle_share.dart';

/// Minimum reviewed dialogue or story items needed to start Story Builder.
const int kStoryBuilderMinItems = 1;

/// Cap a round so chapter choices stay usable on a phone.
const int kStoryBuilderMaxItems = 5;

const Set<String> _kReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

const Set<String> _kDialogueOrStoryKinds = {
  'dialogue',
  'story',
  'story_item',
  'dialogue_item',
};

/// Outcome of binding Story Builder to reviewed learner content.
enum StoryBuilderLoadKind { empty, ready }

/// One reviewed dialogue or story beat, with optional real audio and notes.
class StoryBuilderItem {
  const StoryBuilderItem({
    required this.id,
    required this.prompt,
    required this.expectedResponse,
    this.title,
    this.translation,
    this.culturalNote,
    this.audioPath,
  });

  final String id;
  final String prompt;
  final String expectedResponse;
  final String? title;
  final String? translation;
  final String? culturalNote;
  final String? audioPath;
}

/// Result of [selectStoryBuilderItems]. [items] is empty unless [kind] is ready.
class StoryBuilderLoadResult {
  const StoryBuilderLoadResult({
    required this.kind,
    this.items = const [],
  });

  final StoryBuilderLoadKind kind;
  final List<StoryBuilderItem> items;
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool storyBuilderHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Selects reviewed dialogue or story items. Does not invent content, audio,
/// locations, cultural notes, distractors, scores, or learner-model writes.
StoryBuilderLoadResult selectStoryBuilderItems({
  required List<StoryBuilderItem> reviewed,
}) {
  final items = _dedupeItems(reviewed);
  if (items.length < kStoryBuilderMinItems) {
    return const StoryBuilderLoadResult(kind: StoryBuilderLoadKind.empty);
  }
  return StoryBuilderLoadResult(
    kind: StoryBuilderLoadKind.ready,
    items: items.take(kStoryBuilderMaxItems).toList(),
  );
}

/// Pulls reviewed dialogue or story beats already stored on [lessons].
///
/// Lessons without an explicit review marker and a dialogue/story kind are
/// ignored. Bundled StoryBuilder scenarios are not read here.
List<StoryBuilderItem> storyBuilderItemsFromLessons({
  required List<LocalLesson> lessons,
  required String language,
}) {
  final wanted = language.trim().toLowerCase();
  final items = <StoryBuilderItem>[];
  for (final lesson in lessons) {
    if (lesson.language.trim().toLowerCase() != wanted) continue;
    items.addAll(_itemsFromLesson(lesson));
  }
  return _dedupeItems(items);
}

List<StoryBuilderItem> _dedupeItems(Iterable<StoryBuilderItem> source) {
  final seen = <String>{};
  final items = <StoryBuilderItem>[];
  for (final item in source) {
    final prompt = item.prompt.trim();
    final expected = item.expectedResponse.trim();
    if (prompt.isEmpty || expected.isEmpty) continue;
    final key = '${prompt.toLowerCase()}|${expected.toLowerCase()}';
    if (!seen.add(key)) continue;
    items.add(
      StoryBuilderItem(
        id: item.id,
        prompt: prompt,
        expectedResponse: expected,
        title: _nonEmpty(item.title),
        translation: _nonEmpty(item.translation),
        culturalNote: _nonEmpty(item.culturalNote),
        audioPath: _nonEmpty(item.audioPath),
      ),
    );
  }
  return items;
}

List<StoryBuilderItem> _itemsFromLesson(LocalLesson lesson) {
  final items = <StoryBuilderItem>[];
  if (_isReviewedDialogueOrStory(lesson.metadata)) {
    final fromLesson = _itemFromMap(
      id: lesson.id,
      map: {
        ...lesson.metadata,
        'prompt': lesson.metadata['prompt'] ?? lesson.content,
        'title': lesson.metadata['title'] ?? lesson.title,
        'audioPath': lesson.metadata['audioPath'] ??
            (lesson.audioPaths.isNotEmpty ? lesson.audioPaths.first : null),
      },
    );
    if (fromLesson != null) items.add(fromLesson);
  }
  for (var i = 0; i < lesson.exercises.length; i++) {
    final exercise = lesson.exercises[i];
    if (!_isReviewedDialogueOrStory(exercise) &&
        !_isReviewedDialogueOrStory(lesson.metadata)) {
      continue;
    }
    if (!_isReviewedDialogueOrStory(exercise) &&
        !_looksLikeDialogueOrStory(exercise)) {
      continue;
    }
    final item = _itemFromMap(
      id: '${lesson.id}_$i',
      map: exercise,
    );
    if (item != null) items.add(item);
  }
  return items;
}

StoryBuilderItem? _itemFromMap({
  required String id,
  required Map<String, dynamic> map,
}) {
  final prompt = _stringField(map, const [
    'prompt',
    'dialogue',
    'story',
    'text',
    'sentence',
    'content',
  ]);
  final expected = _stringField(map, const [
    'expectedResponse',
    'expected_response',
    'expected',
    'continuation',
    'response',
    'answer',
  ]);
  if (prompt == null || expected == null) return null;
  return StoryBuilderItem(
    id: id,
    prompt: prompt,
    expectedResponse: expected,
    title: _stringField(map, const ['title', 'location']),
    translation: _stringField(map, const [
      'translation',
      'gloss',
      'english',
    ]),
    culturalNote: _stringField(map, const [
      'culturalNote',
      'cultural_note',
    ]),
    audioPath: _stringField(map, const [
      'audioPath',
      'audio_path',
      'audio',
      'audioUrl',
      'audio_url',
    ]),
  );
}

bool _isReviewedDialogueOrStory(Map<String, dynamic> map) {
  return _hasReviewedMarker(map) && _looksLikeDialogueOrStory(map);
}

bool _hasReviewedMarker(Map<String, dynamic> map) {
  if (map['reviewed'] == true ||
      map['native_reviewed'] == true ||
      map['nativeReviewed'] == true) {
    return true;
  }
  final status = _stringField(map, const [
        'verificationStatus',
        'review_status',
        'reviewStatus',
        'native_review',
        'label',
      ])
          ?.toLowerCase() ??
      '';
  if (_kReviewedMarkers.contains(status)) return true;
  return status.contains('native') && status.contains('review');
}

bool _looksLikeDialogueOrStory(Map<String, dynamic> map) {
  final kind = _stringField(map, const ['type', 'kind', 'itemType', 'item_type'])
          ?.toLowerCase() ??
      '';
  if (_kDialogueOrStoryKinds.contains(kind)) return true;
  return kind.contains('dialogue') || kind.contains('story');
}

String? _stringField(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
  }
  return null;
}

String? _nonEmpty(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

/// Story Builder. Content comes from reviewed dialogue or story items already
/// in the learner store. Fallback cards and the unreviewed bundled pool are
/// not learner content.
class StoryBuilderGame extends BaseGameScreen {
  const StoryBuilderGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.ensureLocalStore,
    this.reviewedItemsResolver,
    this.lessonsResolver,
    this.playItemAudio,
    this.shareCirclesLoader,
    this.sharePoster,
  });

  final Future<void> Function()? ensureLocalStore;
  final List<StoryBuilderItem> Function(String language)? reviewedItemsResolver;
  final List<LocalLesson> Function(String language)? lessonsResolver;
  final Future<void> Function(String audioPath)? playItemAudio;

  /// Test seams for circle sharing.
  final StoryShareCirclesLoader? shareCirclesLoader;
  final StorySharePoster? sharePoster;

  static const Key emptyKey = ValueKey<String>('story-builder-empty');
  static const Key unavailableKey = ValueKey<String>('story-builder-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('story-builder-audio-missing');
  static const Key readAloudKey = ValueKey<String>('story-builder-read-aloud');
  static const Key choiceKey = ValueKey<String>('story-builder-choice');

  @override
  GameType getGameType() => GameType.storyBuilder;

  @override
  ConsumerState<StoryBuilderGame> createState() => _StoryBuilderGameState();
}

enum _StoryBuilderStatus { loading, empty, unavailable, ready }

class _StoryBuilderGameState extends BaseGameScreenState<StoryBuilderGame> {
  int _currentChapter = 0;
  int _selectedChoice = -1;
  final List<String> _storySegments = [];
  final List<String> _translationSegments = [];
  String? _culturalNote;
  String? _locationName;
  List<StoryBuilderItem> _items = [];
  List<_StoryChoice> _choices = [];
  _StoryBuilderStatus _status = _StoryBuilderStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  bool _roundClosed = false;

  static const _sceneColors = [
    LingAfriqTokens.hexFFD4A574,
    LingAfriqTokens.hexFFC48B5C,
    LingAfriqTokens.hexFFB87A4B,
    LingAfriqTokens.hexFFAA6939,
    LingAfriqTokens.hexFF9C5828,
  ];

  /// Phrase-card fallback would inject a sample deck when the session is empty.
  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => kStoryBuilderMaxItems;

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
    _roundClosed = false;
    _audioNotice = null;
    _currentChapter = 0;
    _selectedChoice = -1;
    _storySegments.clear();
    _translationSegments.clear();
    _culturalNote = null;
    _locationName = null;
    _choices = [];
    _status = _StoryBuilderStatus.loading;
    _items = [];

    try {
      final reviewedResolver = widget.reviewedItemsResolver;
      List<StoryBuilderItem> reviewed;
      if (reviewedResolver != null) {
        reviewed = reviewedResolver(widget.language);
      } else {
        final ensure = widget.ensureLocalStore;
        if (ensure != null) {
          await ensure();
        } else {
          await LocalDatabaseService().init();
        }
        final lessons = widget.lessonsResolver != null
            ? widget.lessonsResolver!(widget.language)
            : LocalDatabaseService().getAllLessons();
        reviewed = storyBuilderItemsFromLessons(
          lessons: lessons,
          language: widget.language,
        );
      }

      final selected = selectStoryBuilderItems(reviewed: reviewed);
      if (selected.kind == StoryBuilderLoadKind.empty) {
        if (!mounted) return;
        setState(() {
          _status = _StoryBuilderStatus.empty;
          _items = [];
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        _items = selected.items;
        _status = _StoryBuilderStatus.ready;
      });
      _prepareChapter();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _StoryBuilderStatus.unavailable;
        _items = [];
      });
    }
  }

  void _prepareChapter() {
    if (_currentChapter >= _items.length) {
      unawaited(_endRound());
      return;
    }

    final item = _items[_currentChapter];
    _storySegments.add(item.prompt);
    if (item.translation != null) {
      _translationSegments.add(item.translation!);
    }
    _culturalNote = item.culturalNote;
    _locationName = item.title;

    final correct = _StoryChoice(
      letter: 'A',
      text: item.expectedResponse,
      isCorrect: true,
    );
    final distractors = _items
        .where((other) => other.id != item.id)
        .map((other) => other.expectedResponse)
        .where((text) => text.isNotEmpty && text != item.expectedResponse)
        .toSet()
        .map(
          (text) => _StoryChoice(
            letter: '',
            text: text,
            isCorrect: false,
          ),
        )
        .toList();

    final all = [correct, ...distractors]..shuffle(Random());
    for (var i = 0; i < all.length; i++) {
      all[i] = _StoryChoice(
        letter: String.fromCharCode(65 + i),
        text: all[i].text,
        isCorrect: all[i].isCorrect,
      );
    }

    setState(() {
      _selectedChoice = -1;
      _choices = all;
      _audioNotice = null;
    });
  }

  Future<void> _onChoiceTap(int index) async {
    if (_selectedChoice >= 0 || _roundClosed) return;
    HapticFeedback.lightImpact();
    final choice = _choices[index];

    setState(() => _selectedChoice = index);

    final duration = startTime != null
        ? DateTime.now().difference(startTime!).inMilliseconds
        : 0;

    await completeTurn(
      cardId: _items[_currentChapter].id,
      result: choice.isCorrect ? GameResult.correct : GameResult.incorrect,
      durationMs: duration,
      feedback: turnFeedbackWithWord({'chapter': _currentChapter, 'selected': choice.letter}, word: _items[_currentChapter].expectedResponse, audioPath: _items[_currentChapter].audioPath),
    );

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    _currentChapter++;
    _prepareChapter();
  }

  Future<void> _readAloud() async {
    if (_status != _StoryBuilderStatus.ready || _items.isEmpty) return;
    final item = _items[_currentChapter.clamp(0, _items.length - 1)];
    final path = item.audioPath?.trim();
    if (path == null || path.isEmpty || !storyBuilderHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).storyBuilder064AudioMissing;
      });
      return;
    }
    try {
      final play = widget.playItemAudio;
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
        _audioNotice = l10nOf(context).storyBuilder064AudioMissing;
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

  /// F-064 AC2: finished stories can be shared to a joined circle from results.
  @override
  Widget? buildResultsExtraAction() {
    final story = _storySegments.join(' ').trim();
    if (story.isEmpty) return null;
    return StoryBuilderCircleShareButton(
      storyText: story,
      circlesLoader: widget.shareCirclesLoader,
      poster: widget.sharePoster,
    );
  }

  Future<void> _endRound() async {
    if (_roundClosed) return;
    _roundClosed = true;
    await finishGame();
  }

  @override
  String? get appBarTitle {
    if (_status != _StoryBuilderStatus.ready) {
      return l10nOf(context).storyBuilder064Title;
    }
    return l10nOf(context).storyBuilder064Title;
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
      case _StoryBuilderStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _StoryBuilderStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: StoryBuilderGame.emptyKey,
            title: l10n.storyBuilder064EmptyTitle,
            whatHappened: l10n.storyBuilder064EmptyWhat,
            why: l10n.storyBuilder064EmptyWhy,
            whatToDo: l10n.storyBuilder064EmptyNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _StoryBuilderStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: StoryBuilderGame.unavailableKey,
            whatHappened: l10n.storyBuilder064UnavailableWhat,
            why: l10n.storyBuilder064UnavailableWhy,
            whatToDo: l10n.storyBuilder064UnavailableNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _StoryBuilderStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(16.w, 72.h, 16.w, 100.h),
          children: [
            _heroSceneCard(),
            SizedBox(height: 16.h),
            _storyCanvas(),
            if (_audioNotice != null) ...[
              SizedBox(height: 12.h),
              Text(
                _audioNotice!,
                key: StoryBuilderGame.audioMissingKey,
                style: ModernGriotTypography.bodySmall(context: context),
                textAlign: TextAlign.center,
              ),
            ],
            SizedBox(height: 20.h),
            ..._choiceCards(cs),
            if (_culturalNote != null) ...[
              SizedBox(height: 16.h),
              GameCulturalNoteCard(
                title: l10n.storyBuilder064Insight,
                body: _culturalNote!,
              ),
            ],
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GameTopBar(
            onClose: () => (widget.onBack ?? () => Navigator.pop(context))(),
            currentStep: _currentChapter + 1,
            totalSteps: _items.length,
          ),
        ),
        Positioned(
          bottom: 24.h,
          right: 20.w,
          child: _readAloudFab(l10n.storyBuilder064ReadAloud),
        ),
      ],
    );
  }

  Widget _heroSceneCard() {
    final bgColor = _sceneColors[_currentChapter % _sceneColors.length];
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: ModernGriotRadius.borderXl,
          boxShadow: ModernGriotShadows.md,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: ModernGriotRadius.borderXl,
                child: CustomPaint(painter: _TrianglePatternPainter(bgColor)),
              ),
            ),
            Center(
              child: Icon(Icons.landscape_rounded,
                  size: 80.sp, color: Colors.white.withValues(alpha: 0.2)),
            ),
            if (_locationName != null)
              Positioned(
                bottom: 20.h,
                left: 20.w,
                right: 20.w,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: ModernGriotRadius.borderLg,
                  ),
                  child: Text(
                    _locationName!,
                    style: ModernGriotTypography.headlineSmall(
                        context: context, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _storyCanvas() {
    final l10n = l10nOf(context);
    return GriotCard(
      surfaceLevel: 1,
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories_rounded,
                  size: 20.sp, color: ModernGriotColors.primary),
              SizedBox(width: 8.w),
              Text(l10n.storyBuilder064Canvas,
                  style: ModernGriotTypography.titleSmall(context: context)),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            _storySegments.join(' '),
            style: ModernGriotTypography.bodyLarge(context: context),
          ),
          if (_translationSegments.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              _translationSegments.join(' '),
              style: ModernGriotTypography.bodyMedium(context: context).copyWith(
                color: ModernGriotColors.onSurfaceVariant.withValues(alpha: 0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _choiceCards(ColorScheme cs) {
    return List.generate(_choices.length, (i) {
      final choice = _choices[i];
      final isSelected = _selectedChoice == i;
      final revealed = _selectedChoice >= 0;

      Color? borderColor;
      if (revealed && choice.isCorrect) {
        borderColor = ModernGriotColors.secondary;
      } else if (revealed && isSelected && !choice.isCorrect) {
        borderColor = ModernGriotColors.error;
      } else if (isSelected) {
        borderColor = ModernGriotColors.primary;
      }

      return Padding(
        padding: EdgeInsets.only(bottom: 10.h),
        child: GestureDetector(
          key: i == 0 ? StoryBuilderGame.choiceKey : null,
          onTap: _selectedChoice < 0 ? () => unawaited(_onChoiceTap(i)) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: ModernGriotRadius.borderXl,
              border: borderColor != null
                  ? Border.all(color: borderColor, width: 2)
                  : Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.15),
                      width: 1),
              boxShadow: ModernGriotShadows.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ModernGriotColors.primary
                        : ModernGriotColors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      choice.letter,
                      style: ModernGriotTypography.labelLarge(
                        context: context,
                        color: isSelected
                            ? ModernGriotColors.onPrimary
                            : ModernGriotColors.onSurface,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(choice.text,
                      style:
                          ModernGriotTypography.bodyMedium(context: context)),
                ),
                if (revealed && choice.isCorrect)
                  Icon(Icons.check_circle_rounded,
                      color: ModernGriotColors.secondary, size: 22.sp),
                if (revealed && isSelected && !choice.isCorrect)
                  Icon(Icons.cancel_rounded,
                      color: ModernGriotColors.error, size: 22.sp),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _readAloudFab(String tooltip) {
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        key: StoryBuilderGame.readAloudKey,
        onTap: () => unawaited(_readAloud()),
        child: Container(
          width: 56.r,
          height: 56.r,
          decoration: BoxDecoration(
            gradient: ModernGriotGradients.signatureGradient,
            shape: BoxShape.circle,
            boxShadow: ModernGriotShadows.fab,
          ),
          child: Icon(Icons.volume_up_rounded,
              color: ModernGriotColors.onPrimary, size: 26.sp),
        ),
      ),
    );
  }
}

class _StoryChoice {
  final String letter;
  final String text;
  final bool isCorrect;
  const _StoryChoice(
      {required this.letter, required this.text, required this.isCorrect});
}

class _TrianglePatternPainter extends CustomPainter {
  final Color baseColor;
  _TrianglePatternPainter(this.baseColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    const step = 40.0;
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        final path = Path()
          ..moveTo(x, y + step)
          ..lineTo(x + step / 2, y)
          ..lineTo(x + step, y + step)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

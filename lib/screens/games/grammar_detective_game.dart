import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/offline/local_lesson.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../models/game/game_session_model.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import '../../widgets/game/game_widgets.dart';
import 'base_game_screen.dart';
import '../../services/learning/pattern_library_store.dart';

/// Minimum reviewed grammar cases needed to start Grammar Detective.
const int kGrammarDetectiveMinItems = 1;

/// Cap a round so case review stays usable on a phone.
const int kGrammarDetectiveMaxItems = 8;

const Set<String> _kReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

const Set<String> _kGrammarCaseKinds = {
  'grammar',
  'grammar_case',
  'grammar_detective',
  'grammar_error',
};

/// Outcome of binding Grammar Detective to reviewed learner content.
enum GrammarDetectiveLoadKind { empty, ready }

/// One reviewed grammar case. Errors come from stored data, never from mangling.
class GrammarDetectiveCase {
  const GrammarDetectiveCase({
    required this.id,
    required this.words,
    required this.errorIndices,
    required this.corrections,
    this.translation,
    this.culturalNote,
    this.grammarPattern,
    this.audioPath,
    this.mistakeAudioPath,
  });

  final String id;
  final List<String> words;
  final Set<int> errorIndices;
  final Map<int, GrammarDetectiveCorrection> corrections;
  final String? translation;
  final String? culturalNote;
  final String? grammarPattern;
  final String? audioPath;
  final String? mistakeAudioPath;
}

/// Stored error and correction pair for one marked word.
class GrammarDetectiveCorrection {
  const GrammarDetectiveCorrection({
    required this.errorWord,
    required this.correctWord,
  });

  final String errorWord;
  final String correctWord;
}

/// Result of [selectGrammarDetectiveCases]. [items] is empty unless [kind] is ready.
class GrammarDetectiveLoadResult {
  const GrammarDetectiveLoadResult({
    required this.kind,
    this.items = const [],
  });

  final GrammarDetectiveLoadKind kind;
  final List<GrammarDetectiveCase> items;
}

/// True when [audioPath] resolves to an existing media URL or file path.
bool grammarDetectiveHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Selects reviewed grammar cases. Does not invent errors, notes, audio,
/// scores, accuracy, or learner-model writes.
GrammarDetectiveLoadResult selectGrammarDetectiveCases({
  required List<GrammarDetectiveCase> reviewed,
}) {
  final items = _dedupeCases(reviewed);
  if (items.length < kGrammarDetectiveMinItems) {
    return const GrammarDetectiveLoadResult(kind: GrammarDetectiveLoadKind.empty);
  }
  return GrammarDetectiveLoadResult(
    kind: GrammarDetectiveLoadKind.ready,
    items: items.take(kGrammarDetectiveMaxItems).toList(),
  );
}

/// Pulls reviewed grammar cases already stored on [lessons].
///
/// Lessons without an explicit review marker and a grammar-case kind are
/// ignored. Bundled game content and phrase-card fallbacks are not read here.
List<GrammarDetectiveCase> grammarDetectiveCasesFromLessons({
  required List<LocalLesson> lessons,
  required String language,
}) {
  final wanted = language.trim().toLowerCase();
  final items = <GrammarDetectiveCase>[];
  for (final lesson in lessons) {
    if (lesson.language.trim().toLowerCase() != wanted) continue;
    items.addAll(_casesFromLesson(lesson));
  }
  return _dedupeCases(items);
}

List<GrammarDetectiveCase> _dedupeCases(Iterable<GrammarDetectiveCase> source) {
  final seen = <String>{};
  final items = <GrammarDetectiveCase>[];
  for (final item in source) {
    if (item.words.isEmpty || item.errorIndices.isEmpty) continue;
    if (item.corrections.isEmpty) continue;
    final key = item.words.join(' ').toLowerCase();
    if (!seen.add(key)) continue;
    items.add(item);
  }
  return items;
}

List<GrammarDetectiveCase> _casesFromLesson(LocalLesson lesson) {
  final items = <GrammarDetectiveCase>[];
  if (_isReviewedGrammarCase(lesson.metadata)) {
    final fromLesson = _caseFromMap(
      id: lesson.id,
      map: {
        ...lesson.metadata,
        'sentence': lesson.metadata['sentence'] ??
            lesson.metadata['text'] ??
            lesson.content,
        'audioPath': lesson.metadata['audioPath'] ??
            (lesson.audioPaths.isNotEmpty ? lesson.audioPaths.first : null),
      },
    );
    if (fromLesson != null) items.add(fromLesson);
  }
  for (var i = 0; i < lesson.exercises.length; i++) {
    final exercise = lesson.exercises[i];
    if (!_isReviewedGrammarCase(exercise) &&
        !_isReviewedGrammarCase(lesson.metadata)) {
      continue;
    }
    if (!_isReviewedGrammarCase(exercise) && !_looksLikeGrammarCase(exercise)) {
      continue;
    }
    final item = _caseFromMap(
      id: '${lesson.id}_$i',
      map: exercise,
    );
    if (item != null) items.add(item);
  }
  return items;
}

GrammarDetectiveCase? _caseFromMap({
  required String id,
  required Map<String, dynamic> map,
}) {
  final sentence = _stringField(map, const [
    'sentence',
    'errorSentence',
    'error_sentence',
    'incorrectSentence',
    'incorrect_sentence',
    'text',
    'content',
  ]);
  if (sentence == null) return null;

  final words = sentence.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return null;

  final corrections = _correctionsFromMap(map, words);
  if (corrections.isEmpty) return null;

  return GrammarDetectiveCase(
    id: id,
    words: words,
    errorIndices: corrections.keys.toSet(),
    corrections: corrections,
    translation: _stringField(map, const [
      'translation',
      'gloss',
      'english',
    ]),
    culturalNote: _stringField(map, const [
      'culturalNote',
      'cultural_note',
    ]),
    grammarPattern: _stringField(map, const [
      'grammarPattern',
      'grammar_pattern',
      'pattern',
      'grammarPoint',
      'grammar_point',
    ]),
    audioPath: _stringField(map, const [
      'audioPath',
      'audio_path',
      'audio',
      'audioUrl',
      'audio_url',
    ]),
    mistakeAudioPath: _stringField(map, const [
      'mistakeAudioPath',
      'mistake_audio_path',
      'mistakeAudio',
      'mistake_audio',
    ]),
  );
}

Map<int, GrammarDetectiveCorrection> _correctionsFromMap(
  Map<String, dynamic> map,
  List<String> words,
) {
  final corrections = <int, GrammarDetectiveCorrection>{};

  final rawCorrections = map['corrections'] ?? map['errors'];
  if (rawCorrections is List) {
    for (final entry in rawCorrections) {
      if (entry is! Map) continue;
      final typed = Map<String, dynamic>.from(entry);
      final index = _intField(typed, const ['index', 'wordIndex', 'word_index']);
      final errorWord = _stringField(typed, const [
            'errorWord',
            'error_word',
            'error',
            'incorrect',
          ]) ??
          (index != null && index >= 0 && index < words.length
              ? words[index]
              : null);
      final correctWord = _stringField(typed, const [
        'correctWord',
        'correct_word',
        'correct',
        'correction',
      ]);
      if (index == null ||
          index < 0 ||
          index >= words.length ||
          errorWord == null ||
          correctWord == null) {
        continue;
      }
      corrections[index] = GrammarDetectiveCorrection(
        errorWord: errorWord,
        correctWord: correctWord,
      );
    }
  } else if (rawCorrections is Map) {
    rawCorrections.forEach((key, value) {
      final index = int.tryParse(key.toString());
      if (index == null || index < 0 || index >= words.length) return;
      if (value is Map) {
        final typed = Map<String, dynamic>.from(value);
        final errorWord = _stringField(typed, const [
              'errorWord',
              'error_word',
              'error',
            ]) ??
            words[index];
        final correctWord = _stringField(typed, const [
          'correctWord',
          'correct_word',
          'correct',
          'correction',
        ]);
        if (correctWord == null) return;
        corrections[index] = GrammarDetectiveCorrection(
          errorWord: errorWord,
          correctWord: correctWord,
        );
      } else if (value is String && value.trim().isNotEmpty) {
        corrections[index] = GrammarDetectiveCorrection(
          errorWord: words[index],
          correctWord: value.trim(),
        );
      }
    });
  }

  if (corrections.isNotEmpty) return corrections;

  final correctSentence = _stringField(map, const [
    'correctSentence',
    'correct_sentence',
    'corrected',
    'answer',
  ]);
  if (correctSentence == null) return corrections;

  final correctWords =
      correctSentence.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (correctWords.length != words.length) return corrections;

  for (var i = 0; i < words.length; i++) {
    if (words[i] == correctWords[i]) continue;
    corrections[i] = GrammarDetectiveCorrection(
      errorWord: words[i],
      correctWord: correctWords[i],
    );
  }
  return corrections;
}

bool _isReviewedGrammarCase(Map<String, dynamic> map) {
  return _hasReviewedMarker(map) && _looksLikeGrammarCase(map);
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

bool _looksLikeGrammarCase(Map<String, dynamic> map) {
  final kind = _stringField(map, const ['type', 'kind', 'itemType', 'item_type'])
          ?.toLowerCase() ??
      '';
  if (_kGrammarCaseKinds.contains(kind)) return true;
  return kind.contains('grammar');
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

int? _intField(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value.trim());
      if (parsed != null) return parsed;
    }
  }
  return null;
}

String? _nonEmpty(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

/// Grammar Detective. Content comes from reviewed grammar cases already in the
/// learner store. Fallback cards and the unreviewed bundled pool are not
/// learner content.
class GrammarDetectiveGame extends BaseGameScreen {
  const GrammarDetectiveGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.ensureLocalStore,
    this.reviewedCasesResolver,
    this.lessonsResolver,
    this.playCaseAudio,
  });

  final Future<void> Function()? ensureLocalStore;
  final List<GrammarDetectiveCase> Function(String language)?
      reviewedCasesResolver;
  final List<LocalLesson> Function(String language)? lessonsResolver;
  final Future<void> Function(String audioPath)? playCaseAudio;

  static const Key emptyKey = ValueKey<String>('grammar-detective-empty');
  static const Key unavailableKey =
      ValueKey<String>('grammar-detective-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('grammar-detective-audio-missing');
  static const Key wordKey = ValueKey<String>('grammar-detective-word');
  static const Key submitKey = ValueKey<String>('grammar-detective-submit');
  static const Key nextKey = ValueKey<String>('grammar-detective-next');
  static const Key playAudioKey =
      ValueKey<String>('grammar-detective-play-audio');

  @override
  GameType getGameType() => GameType.grammarDetective;

  @override
  ConsumerState<GrammarDetectiveGame> createState() =>
      _GrammarDetectiveGameState();
}

enum _GrammarDetectiveStatus { loading, empty, unavailable, ready }

class _GrammarDetectiveGameState
    extends BaseGameScreenState<GrammarDetectiveGame> {
  List<GrammarDetectiveCase> _cases = [];
  int _currentIndex = 0;
  final Set<int> _markedWords = {};
  bool _submitted = false;
  _GrammarDetectiveStatus _status = _GrammarDetectiveStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  bool _roundClosed = false;

  /// Phrase-card fallback would inject a sample deck when the session is empty.
  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => kGrammarDetectiveMaxItems;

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
    _currentIndex = 0;
    _markedWords.clear();
    _submitted = false;
    _status = _GrammarDetectiveStatus.loading;
    _cases = [];

    try {
      final reviewedResolver = widget.reviewedCasesResolver;
      List<GrammarDetectiveCase> reviewed;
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
        reviewed = grammarDetectiveCasesFromLessons(
          lessons: lessons,
          language: widget.language,
        );
      }

      final selected = selectGrammarDetectiveCases(reviewed: reviewed);
      if (selected.kind == GrammarDetectiveLoadKind.empty) {
        if (!mounted) return;
        setState(() {
          _status = _GrammarDetectiveStatus.empty;
          _cases = [];
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        _cases = selected.items
            .map(
              (item) => GrammarDetectiveCase(
                id: item.id,
                words: item.words,
                errorIndices: item.errorIndices,
                corrections: item.corrections,
                translation: _nonEmpty(item.translation),
                culturalNote: _nonEmpty(item.culturalNote),
                grammarPattern: _nonEmpty(item.grammarPattern),
                audioPath: _nonEmpty(item.audioPath),
                mistakeAudioPath: _nonEmpty(item.mistakeAudioPath),
              ),
            )
            .toList();
        _status = _GrammarDetectiveStatus.ready;
        _audioNotice = _missingAudioNotice(_cases.first);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _GrammarDetectiveStatus.unavailable;
        _cases = [];
      });
    }
  }

  String? _missingAudioNotice(GrammarDetectiveCase grammarCase) {
    if (grammarDetectiveHasRealAudio(grammarCase.audioPath)) return null;
    return l10nOf(context).grammarDetective065AudioMissing;
  }

  void _toggleWord(int index) {
    if (_submitted) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (_markedWords.contains(index)) {
        _markedWords.remove(index);
      } else {
        _markedWords.add(index);
      }
    });
  }

  Future<void> _submitCorrections() async {
    if (_submitted) return;
    HapticFeedback.mediumImpact();
    final grammarCase = _cases[_currentIndex];
    final correctHits =
        _markedWords.intersection(grammarCase.errorIndices).length;
    final falseAlarms =
        _markedWords.difference(grammarCase.errorIndices).length;
    final isGood =
        correctHits == grammarCase.errorIndices.length && falseAlarms == 0;

    setState(() => _submitted = true);

    final duration = startTime != null
        ? DateTime.now().difference(startTime!).inMilliseconds
        : 0;

    await completeTurn(
      cardId: grammarCase.id,
      result: isGood ? GameResult.correct : GameResult.incorrect,
      durationMs: duration,
      feedback: turnFeedbackWithWord({
        'marked': _markedWords.toList(),
        'errors': grammarCase.errorIndices.toList(),
        if (grammarCase.grammarPattern != null)
          'pattern': grammarCase.grammarPattern,
      }, word: grammarCase.words.join(' '), audioPath: grammarCase.audioPath),
    );

    if (isGood) {
      // F-065 AC2: a solved case unlocks its stored grammar pattern.
      await PatternLibraryStore.unlock(
        pattern: grammarCase.grammarPattern,
        language: widget.language,
        caseId: grammarCase.id,
      );
    }

    if (!isGood) {
      await _replayMistakeAudio(grammarCase);
    }
  }

  Future<void> _replayMistakeAudio(GrammarDetectiveCase grammarCase) async {
    final path = grammarCase.mistakeAudioPath ?? grammarCase.audioPath;
    if (!grammarDetectiveHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).grammarDetective065MistakeAudioMissing;
      });
      return;
    }
    await _playPath(path!);
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _GrammarDetectiveStatus.ready || _cases.isEmpty) return;
    final grammarCase = _cases[_currentIndex];
    final path = grammarCase.audioPath?.trim();
    if (path == null || path.isEmpty || !grammarDetectiveHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).grammarDetective065AudioMissing;
      });
      return;
    }
    await _playPath(path);
  }

  Future<void> _playPath(String path) async {
    try {
      final play = widget.playCaseAudio;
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
        _audioNotice = l10nOf(context).grammarDetective065AudioMissing;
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

  Future<void> _nextSentence() async {
    if (_currentIndex < _cases.length - 1) {
      setState(() {
        _currentIndex++;
        _markedWords.clear();
        _submitted = false;
        _audioNotice = _missingAudioNotice(_cases[_currentIndex]);
      });
      return;
    }
    await _endRound();
  }

  Future<void> _endRound() async {
    if (_roundClosed) return;
    _roundClosed = true;
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).grammarDetective065Title;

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
      case _GrammarDetectiveStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _GrammarDetectiveStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: GrammarDetectiveGame.emptyKey,
            title: l10n.grammarDetective065EmptyTitle,
            whatHappened: l10n.grammarDetective065EmptyWhat,
            why: l10n.grammarDetective065EmptyWhy,
            whatToDo: l10n.grammarDetective065EmptyNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _GrammarDetectiveStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: GrammarDetectiveGame.unavailableKey,
            whatHappened: l10n.grammarDetective065UnavailableWhat,
            why: l10n.grammarDetective065UnavailableWhy,
            whatToDo: l10n.grammarDetective065UnavailableNext,
            actionLabel: l10n.tryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _GrammarDetectiveStatus.ready:
        break;
    }

    if (_cases.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final grammarCase = _cases[_currentIndex];

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(16.w, 72.h, 16.w, 100.h),
          children: [
            _parchmentBlock(cs, grammarCase),
            SizedBox(height: 16.h),
            if (_audioNotice != null) ...[
              Text(
                _audioNotice!,
                key: GrammarDetectiveGame.audioMissingKey,
                style: ModernGriotTypography.bodySmall(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: GrammarDetectiveGame.playAudioKey,
                onPressed: () => unawaited(_playCurrentAudio()),
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(l10n.grammarDetective065PlayAudio),
              ),
            ),
            if (_submitted) _correctionGuide(cs, grammarCase),
            if (_submitted) SizedBox(height: 16.h),
            if (grammarCase.culturalNote != null) ...[
              GameCulturalNoteCard(
                title: l10n.grammarDetective065Insight,
                body: grammarCase.culturalNote!,
              ),
              SizedBox(height: 16.h),
            ],
            SizedBox(height: 24.h),
            if (!_submitted)
              GriotGradientButton(
                key: GrammarDetectiveGame.submitKey,
                label: l10n.grammarDetective065Submit,
                icon: Icons.search_rounded,
                onPressed: _markedWords.isNotEmpty
                    ? () => unawaited(_submitCorrections())
                    : null,
              )
            else
              GriotGradientButton(
                key: GrammarDetectiveGame.nextKey,
                label: _currentIndex < _cases.length - 1
                    ? l10n.grammarDetective065Next
                    : l10n.grammarDetective065Finish,
                icon: Icons.arrow_forward_rounded,
                onPressed: () => unawaited(_nextSentence()),
              ),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GameTopBar(
            onClose: () => (widget.onBack ?? () => Navigator.pop(context))(),
            currentStep: _currentIndex + 1,
            totalSteps: _cases.length,
          ),
        ),
      ],
    );
  }

  Widget _parchmentBlock(ColorScheme cs, GrammarDetectiveCase grammarCase) {
    final l10n = l10nOf(context);
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: ModernGriotColors.surfaceContainerLow,
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.md,
        image: DecorationImage(
          image: const AssetImage('assets/images/parchment_texture.png'),
          fit: BoxFit.cover,
          opacity: 0.05,
          onError: (_, __) {},
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.policy_rounded,
                  size: 20.sp, color: ModernGriotColors.primary),
              SizedBox(width: 8.w),
              Text(l10n.grammarDetective065FindErrors,
                  style: ModernGriotTypography.titleSmall(context: context)),
            ],
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 8.h,
            children: List.generate(grammarCase.words.length, (i) {
              final isMarked = _markedWords.contains(i);
              final isError = grammarCase.errorIndices.contains(i);
              final showCorrect = _submitted && isError && isMarked;
              final showMissed = _submitted && isError && !isMarked;
              final showFalse = _submitted && !isError && isMarked;

              Color chipBg;
              Color chipText;
              if (showCorrect) {
                chipBg = ModernGriotColors.error.withValues(alpha: 0.15);
                chipText = ModernGriotColors.error;
              } else if (showMissed) {
                chipBg = Colors.orange.withValues(alpha: 0.15);
                chipText = Colors.orange.shade800;
              } else if (showFalse) {
                chipBg =
                    ModernGriotColors.onSurfaceVariant.withValues(alpha: 0.1);
                chipText = ModernGriotColors.onSurfaceVariant;
              } else if (isMarked) {
                chipBg = ModernGriotColors.error.withValues(alpha: 0.12);
                chipText = ModernGriotColors.error;
              } else {
                chipBg = Colors.transparent;
                chipText = ModernGriotColors.onSurface;
              }

              return GestureDetector(
                key: i == 0 ? GrammarDetectiveGame.wordKey : null,
                onTap: () => _toggleWord(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: ModernGriotRadius.borderSm,
                    border: isMarked && !_submitted
                        ? Border.all(
                            color: ModernGriotColors.error, width: 1.5)
                        : null,
                  ),
                  child: Text(
                    grammarCase.words[i],
                    style: ModernGriotTypography.bodyLarge(
                      context: context,
                      color: chipText,
                    ).copyWith(
                      decoration:
                          isMarked ? TextDecoration.underline : null,
                      decorationColor: ModernGriotColors.error,
                      decorationThickness: 2,
                    ),
                  ),
                ),
              );
            }),
          ),
          if (grammarCase.translation != null) ...[
            SizedBox(height: 12.h),
            Text(
              grammarCase.translation!,
              style: ModernGriotTypography.bodySmall(context: context).copyWith(
                fontStyle: FontStyle.italic,
                color:
                    ModernGriotColors.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _correctionGuide(ColorScheme cs, GrammarDetectiveCase grammarCase) {
    final l10n = l10nOf(context);
    final entries = grammarCase.corrections.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return GriotCard(
      surfaceLevel: 1,
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded,
                  size: 20.sp, color: ModernGriotColors.secondary),
              SizedBox(width: 8.w),
              Text(l10n.grammarDetective065Guide,
                  style: ModernGriotTypography.titleSmall(context: context)),
            ],
          ),
          if (grammarCase.grammarPattern != null) ...[
            SizedBox(height: 8.h),
            Text(
              grammarCase.grammarPattern!,
              style: ModernGriotTypography.bodySmall(context: context),
            ),
          ],
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Text(l10n.grammarDetective065Error,
                    style: ModernGriotTypography.labelMedium(
                        context: context, color: ModernGriotColors.error)),
              ),
              Expanded(
                child: Text(l10n.grammarDetective065Correction,
                    style: ModernGriotTypography.labelMedium(
                        context: context,
                        color: ModernGriotColors.secondary)),
              ),
            ],
          ),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.2), height: 16.h),
          ...entries.map((e) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: ModernGriotColors.error.withValues(alpha: 0.08),
                          borderRadius: ModernGriotRadius.borderSm,
                        ),
                        child: Text(
                          e.value.errorWord,
                          style: ModernGriotTypography.bodyMedium(
                            context: context,
                            color: ModernGriotColors.error,
                          ).copyWith(decoration: TextDecoration.lineThrough),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(Icons.arrow_forward_rounded,
                        size: 16.sp,
                        color: ModernGriotColors.onSurfaceVariant),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color:
                              ModernGriotColors.secondary.withValues(alpha: 0.08),
                          borderRadius: ModernGriotRadius.borderSm,
                        ),
                        child: Text(
                          e.value.correctWord,
                          style: ModernGriotTypography.bodyMedium(
                            context: context,
                            color: ModernGriotColors.secondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

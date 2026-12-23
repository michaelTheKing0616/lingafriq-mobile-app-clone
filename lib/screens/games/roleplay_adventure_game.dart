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
const Set<String> kRoleplayAdventureReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Roleplay Adventure may play. Other reviewed packs are ignored.
const Set<String> kRoleplayAdventureItemKinds = {
  'adventure',
  'adventure_scene',
  'roleplay',
  'roleplay_scene',
  'roleplay_adventure',
  'scene',
};

/// Asset folders that may hold reviewed adventure or roleplay scene packs.
const List<String> kRoleplayAdventureReviewedAssetFolders = [
  'assets/data/roleplay_adventure',
  'assets/data/adventure',
  'assets/data/roleplay',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed adventure or roleplay scene. Choices come from stored data.
class RoleplayAdventureReviewedScene {
  const RoleplayAdventureReviewedScene({
    required this.id,
    required this.prompt,
    required this.choices,
    required this.correctChoice,
    this.title,
    this.culturalNote,
    this.audioPath,
  });

  final String id;
  final String prompt;
  final List<String> choices;
  final String correctChoice;
  final String? title;
  final String? culturalNote;
  final String? audioPath;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool roleplayAdventureHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> roleplayAdventureAssetCodes(String language) {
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

/// Parses reviewed adventure or roleplay scenes. Unreviewed rows are skipped.
///
/// Does not invent scenes, locations, choices, audio, scores, or notes.
List<RoleplayAdventureReviewedScene> parseRoleplayAdventureReviewedScenesFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = roleplayAdventureAssetCodes(wanted).toSet();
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
  collect(decoded['scenes']);
  collect(decoded['adventures']);
  collect(decoded['roleplays']);

  final scenes = <RoleplayAdventureReviewedScene>[];
  for (final row in rows) {
    scenes.addAll(_scenesFromReviewedRow(row, wanted: wanted, codes: codes));
  }
  return scenes;
}

List<RoleplayAdventureReviewedScene> _scenesFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return const [];
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kRoleplayAdventureItemKinds.contains(kind)) return const [];

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return const [];
  }

  final nestedScenes = row['scenes'];
  if (nestedScenes is List && nestedScenes.isNotEmpty) {
    final scenes = <RoleplayAdventureReviewedScene>[];
    for (var i = 0; i < nestedScenes.length; i++) {
      final scene = nestedScenes[i];
      if (scene is! Map<String, dynamic>) continue;
      final merged = <String, dynamic>{...row, ...scene};
      final parsed = _sceneFromFields(
        merged,
        fallbackId: '${row['id'] ?? 'adventure'}.$i',
      );
      if (parsed != null) scenes.add(parsed);
    }
    return scenes;
  }

  final parsed = _sceneFromFields(row, fallbackId: '${row['id'] ?? 'scene'}');
  return parsed == null ? const [] : [parsed];
}

RoleplayAdventureReviewedScene? _sceneFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final prompt = _firstNonEmpty([
    row['prompt'],
    row['scene'],
    row['text'],
    row['instruction'],
  ]);
  if (prompt == null) return null;

  final choices = _stringList(row['choices'] ?? row['options']);
  if (choices.length < 2) return null;

  final correct = _firstNonEmpty([
        row['correct'],
        row['correct_choice'],
        row['correctChoice'],
        row['expected_response'],
      ]) ??
      _correctFromIndexedChoices(row, choices);
  if (correct == null || !choices.contains(correct)) return null;

  final note = _firstNonEmpty([row['cultural_note'], row['culturalNote']]);
  final audio = _recordingPathFromRow(row);
  final title = _firstNonEmpty([row['title'], row['name']]);

  return RoleplayAdventureReviewedScene(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : fallbackId,
    prompt: prompt,
    choices: List<String>.unmodifiable(choices),
    correctChoice: correct,
    title: title,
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
        kRoleplayAdventureReviewedMarkers
            .contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kRoleplayAdventureReviewedMarkers
              .contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return false;
}

String? _recordingPathFromRow(Map<String, dynamic> row) {
  final audio = row['audio'];
  if (audio is Map<String, dynamic>) {
    final kind = (audio['kind'] as String? ?? audio['type'] as String? ?? '')
        .trim()
        .toLowerCase();
    if (_kSyntheticAudioKinds.contains(kind) || kind.contains('tts')) {
      return null;
    }
    return _firstNonEmpty([
      audio['uri'],
      audio['path'],
      audio['url'],
      audio['audio_path'],
    ]);
  }
  return _firstNonEmpty([
    row['audio_path'],
    row['audioPath'],
    row['audio'],
  ]);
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

/// Loads reviewed adventure or roleplay scene packs already in the asset bundle.
///
/// Missing packs return an empty list. Bundled RoleplayAdventure scenarios and
/// hardcoded fallback scenes are not read.
Future<List<RoleplayAdventureReviewedScene>> loadRoleplayAdventureReviewedScenes(
  String language,
) async {
  final scenes = <RoleplayAdventureReviewedScene>[];
  final codes = roleplayAdventureAssetCodes(language);
  for (final folder in kRoleplayAdventureReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        scenes.addAll(
          parseRoleplayAdventureReviewedScenesFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return scenes;
}

/// Roleplay Adventure (F-070 / P-140).
///
/// Live play uses expert-reviewed adventure or roleplay scenes only. Unreviewed
/// bundled RoleplayAdventure scenarios, hardcoded fallback scenes, invented
/// options, invented cultural notes, respect points, and a respect percent
/// are not shown.
class RoleplayAdventureGame extends BaseGameScreen {
  const RoleplayAdventureGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedScenesResolver,
    this.playSceneAudio,
  });

  final Future<List<RoleplayAdventureReviewedScene>> Function(String language)?
      reviewedScenesResolver;
  final Future<void> Function(String audioPath)? playSceneAudio;

  static const Key emptyKey = ValueKey<String>('roleplay-adventure-empty');
  static const Key unavailableKey =
      ValueKey<String>('roleplay-adventure-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('roleplay-adventure-audio-missing');
  static const Key retryKey = ValueKey<String>('roleplay-adventure-retry');
  static const Key playAudioKey =
      ValueKey<String>('roleplay-adventure-play-audio');

  @override
  GameType getGameType() => GameType.roleplayAdventure;

  @override
  ConsumerState<RoleplayAdventureGame> createState() =>
      _RoleplayAdventureGameState();
}

enum _RoleplayAdventureStatus { loading, empty, unavailable, ready }

class _RoleplayAdventureGameState
    extends BaseGameScreenState<RoleplayAdventureGame> {
  List<RoleplayAdventureReviewedScene> _scenes = [];
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _showResult = false;
  bool _isCorrect = false;
  bool _choicesUnlocked = false;
  _RoleplayAdventureStatus _status = _RoleplayAdventureStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _sceneStartedAt;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _scenes.isEmpty ? 1 : _scenes.length;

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
    _status = _RoleplayAdventureStatus.loading;
    _scenes = [];

    try {
      final resolver = widget.reviewedScenesResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadRoleplayAdventureReviewedScenes(widget.language);
      if (!mounted) return;
      if (reviewed.isEmpty) {
        setState(() {
          _status = _RoleplayAdventureStatus.empty;
          _scenes = [];
        });
        return;
      }
      setState(() {
        _scenes = reviewed;
        _status = _RoleplayAdventureStatus.ready;
      });
      await _prepareCurrentScene();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _RoleplayAdventureStatus.unavailable;
        _scenes = [];
      });
    }
  }

  Future<void> _prepareCurrentScene() async {
    if (_scenes.isEmpty) return;
    final scene = _scenes[_currentIndex];
    _sceneStartedAt = DateTime.now();
    _choicesUnlocked = false;
    _audioNotice = null;

    if (!roleplayAdventureHasRealAudio(scene.audioPath)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).roleplayAdventure070AudioMissing;
        _choicesUnlocked = true;
      });
      return;
    }

    await _playCurrentAudio();
    if (!mounted) return;
    setState(() => _choicesUnlocked = true);
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _RoleplayAdventureStatus.ready || _scenes.isEmpty) return;
    final path = _scenes[_currentIndex].audioPath?.trim();
    if (path == null || path.isEmpty || !roleplayAdventureHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).roleplayAdventure070AudioMissing;
      });
      return;
    }

    try {
      final custom = widget.playSceneAudio;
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
        _audioNotice = l10nOf(context).roleplayAdventure070AudioMissing;
      });
    }
  }

  Future<void> _selectAnswer(String answer) async {
    if (_showResult || !_choicesUnlocked || _scenes.isEmpty) return;
    HapticFeedback.mediumImpact();

    final scene = _scenes[_currentIndex];
    final correct = answer == scene.correctChoice;
    setState(() {
      _selectedAnswer = answer;
      _isCorrect = correct;
      _showResult = true;
    });

    final started = _sceneStartedAt ?? startTime;
    final durationMs = started == null
        ? 0
        : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: scene.id,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: durationMs,
      confidence: correct ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'scene': scene.prompt,
        'selected': answer,
        'correct': scene.correctChoice,
      }, word: scene.correctChoice, audioPath: scene.audioPath),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _scenes.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _showResult = false;
        _isCorrect = false;
        _choicesUnlocked = false;
      });
      await _prepareCurrentScene();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).roleplayAdventure070Title;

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
      case _RoleplayAdventureStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _RoleplayAdventureStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: RoleplayAdventureGame.emptyKey,
            title: l10n.roleplayAdventure070EmptyTitle,
            whatHappened: l10n.roleplayAdventure070EmptyWhat,
            why: l10n.roleplayAdventure070EmptyWhy,
            whatToDo: l10n.roleplayAdventure070EmptyNext,
            actionLabel: l10n.roleplayAdventure070Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _RoleplayAdventureStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: RoleplayAdventureGame.unavailableKey,
            whatHappened: l10n.roleplayAdventure070UnavailableWhat,
            why: l10n.roleplayAdventure070UnavailableWhy,
            whatToDo: l10n.roleplayAdventure070UnavailableNext,
            actionLabel: l10n.roleplayAdventure070Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _RoleplayAdventureStatus.ready:
        break;
    }

    if (_scenes.isEmpty) return const SizedBox.shrink();
    final scene = _scenes[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.roleplayAdventure070Progress(
              _currentIndex + 1,
              _scenes.length,
            ),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              children: [
                _buildSceneCard(scene),
                SizedBox(height: 16.h),
                if (_audioNotice != null) ...[
                  Text(
                    _audioNotice!,
                    key: RoleplayAdventureGame.audioMissingKey,
                    style: ModernGriotTypography.bodySmall(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: RoleplayAdventureGame.playAudioKey,
                    onPressed: () => _playCurrentAudio(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.roleplayAdventure070PlayAudio),
                  ),
                ),
                SizedBox(height: 16.h),
                if (_choicesUnlocked) _buildChoices(scene),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _isCorrect
                        ? l10n.roleplayAdventure070Correct
                        : l10n.roleplayAdventure070WrongFeedback(
                            scene.correctChoice,
                          ),
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _scenes.length - 1
                          ? l10n.roleplayAdventure070Next
                          : l10n.roleplayAdventure070Finish,
                    ),
                  ),
                ],
                if (scene.culturalNote != null) ...[
                  SizedBox(height: 16.h),
                  GameCulturalNoteCard(
                    title: l10n.roleplayAdventure070ReviewedNote,
                    body: scene.culturalNote!,
                    icon: Icons.menu_book_rounded,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSceneCard(RoleplayAdventureReviewedScene scene) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: ModernGriotColors.surface,
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.md,
      ),
      child: Column(
        children: [
          if (scene.title != null) ...[
            Text(
              scene.title!,
              style: ModernGriotTypography.titleMedium(context: context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
          ],
          Text(
            scene.prompt,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChoices(RoleplayAdventureReviewedScene scene) {
    return Column(
      children: [
        for (final option in scene.choices)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _ChoiceCard(
              text: option,
              state: _choiceState(option, scene),
              onTap: _showResult ? null : () => _selectAnswer(option),
            ),
          ),
      ],
    );
  }

  GameOptionState _choiceState(
    String option,
    RoleplayAdventureReviewedScene scene,
  ) {
    if (!_showResult) {
      return _selectedAnswer == option
          ? GameOptionState.selected
          : GameOptionState.idle;
    }
    if (option == scene.correctChoice) return GameOptionState.correct;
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
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: ModernGriotRadius.borderXl,
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: Text(
          text,
          style: ModernGriotTypography.bodyMedium(context: context).copyWith(
            color: fgColor,
          ),
        ),
      ),
    );
  }
}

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
const Set<String> kEldersBlessingsReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Elders' Blessings may play. Other reviewed packs are ignored.
const Set<String> kEldersBlessingsItemKinds = {
  'blessing',
  'blessing_scenario',
  'elders_blessing',
  'elders_blessings',
  'etiquette',
  'etiquette_scenario',
  'cultural_etiquette',
};

/// Asset folders that may hold reviewed blessing or etiquette packs.
const List<String> kEldersBlessingsReviewedAssetFolders = [
  'assets/data/elders_blessings',
  'assets/data/blessings',
  'assets/data/etiquette',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed blessing or etiquette scenario. Choices come from stored data.
class EldersBlessingsReviewedScenario {
  const EldersBlessingsReviewedScenario({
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
bool eldersBlessingsHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> eldersBlessingsAssetCodes(String language) {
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

/// Parses reviewed blessing or etiquette scenarios. Unreviewed rows are skipped.
///
/// Does not invent scenes, answers, cultural notes, audio, scores, or ranks.
List<EldersBlessingsReviewedScenario>
    parseEldersBlessingsReviewedScenariosFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = eldersBlessingsAssetCodes(wanted).toSet();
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
  collect(decoded['scenarios']);
  collect(decoded['blessings']);
  collect(decoded['etiquette']);

  final scenarios = <EldersBlessingsReviewedScenario>[];
  for (final row in rows) {
    scenarios.addAll(
      _scenariosFromReviewedRow(row, wanted: wanted, codes: codes),
    );
  }
  return scenarios;
}

List<EldersBlessingsReviewedScenario> _scenariosFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return const [];
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kEldersBlessingsItemKinds.contains(kind)) return const [];

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return const [];
  }

  final nested = row['scenarios'] ?? row['scenes'];
  if (nested is List && nested.isNotEmpty) {
    final scenarios = <EldersBlessingsReviewedScenario>[];
    for (var i = 0; i < nested.length; i++) {
      final scene = nested[i];
      if (scene is! Map<String, dynamic>) continue;
      final merged = <String, dynamic>{...row, ...scene};
      final parsed = _scenarioFromFields(
        merged,
        fallbackId: '${row['id'] ?? 'blessing'}.$i',
      );
      if (parsed != null) scenarios.add(parsed);
    }
    return scenarios;
  }

  final parsed = _scenarioFromFields(
    row,
    fallbackId: '${row['id'] ?? 'scenario'}',
  );
  return parsed == null ? const [] : [parsed];
}

EldersBlessingsReviewedScenario? _scenarioFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final prompt = _firstNonEmpty([
    row['prompt'],
    row['scene'],
    row['text'],
    row['instruction'],
    row['question'],
  ]);
  if (prompt == null) return null;

  final choices = _stringList(row['choices'] ?? row['options'] ?? row['responses']);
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

  return EldersBlessingsReviewedScenario(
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
        kEldersBlessingsReviewedMarkers
            .contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kEldersBlessingsReviewedMarkers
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

/// Loads reviewed blessing or etiquette packs already in the asset bundle.
///
/// Missing packs return an empty list. Bundled EldersBlessings scenarios and
/// hardcoded fallback scenes are not read.
Future<List<EldersBlessingsReviewedScenario>>
    loadEldersBlessingsReviewedScenarios(String language) async {
  final scenarios = <EldersBlessingsReviewedScenario>[];
  final codes = eldersBlessingsAssetCodes(language);
  for (final folder in kEldersBlessingsReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        scenarios.addAll(
          parseEldersBlessingsReviewedScenariosFromJson(
            raw,
            language: language,
          ),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return scenarios;
}

/// Elders' Blessings (F-077 / P-147).
///
/// Live play uses expert-reviewed blessing or etiquette scenarios only.
/// Unreviewed bundled EldersBlessings scenarios, hardcoded fallback scenes,
/// invented answers, invented cultural notes, respect points, and ranks
/// are not shown.
class EldersBlessingsGame extends BaseGameScreen {
  const EldersBlessingsGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedScenariosResolver,
    this.playScenarioAudio,
  });

  final Future<List<EldersBlessingsReviewedScenario>> Function(String language)?
      reviewedScenariosResolver;
  final Future<void> Function(String audioPath)? playScenarioAudio;

  static const Key emptyKey = ValueKey<String>('elders-blessings-empty');
  static const Key unavailableKey =
      ValueKey<String>('elders-blessings-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('elders-blessings-audio-missing');
  static const Key retryKey = ValueKey<String>('elders-blessings-retry');
  static const Key playAudioKey =
      ValueKey<String>('elders-blessings-play-audio');

  @override
  GameType getGameType() => GameType.eldersBlessingsChallenge;

  @override
  ConsumerState<EldersBlessingsGame> createState() =>
      _EldersBlessingsGameState();
}

enum _EldersBlessingsStatus { loading, empty, unavailable, ready }

class _EldersBlessingsGameState
    extends BaseGameScreenState<EldersBlessingsGame> {
  List<EldersBlessingsReviewedScenario> _scenarios = [];
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _showResult = false;
  bool _isCorrect = false;
  _EldersBlessingsStatus _status = _EldersBlessingsStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _scenarioStartedAt;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _scenarios.isEmpty ? 1 : _scenarios.length;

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
    _audioNotice = null;
    _status = _EldersBlessingsStatus.loading;
    _scenarios = [];

    try {
      final resolver = widget.reviewedScenariosResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadEldersBlessingsReviewedScenarios(widget.language);
      if (!mounted) return;
      if (reviewed.isEmpty) {
        setState(() {
          _status = _EldersBlessingsStatus.empty;
          _scenarios = [];
        });
        return;
      }
      setState(() {
        _scenarios = reviewed;
        _status = _EldersBlessingsStatus.ready;
      });
      _prepareCurrentScenario();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _EldersBlessingsStatus.unavailable;
        _scenarios = [];
      });
    }
  }

  void _prepareCurrentScenario() {
    if (_scenarios.isEmpty) return;
    final scenario = _scenarios[_currentIndex];
    _scenarioStartedAt = DateTime.now();
    _audioNotice = eldersBlessingsHasRealAudio(scenario.audioPath)
        ? null
        : l10nOf(context).eldersBlessings077AudioMissing;
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _EldersBlessingsStatus.ready || _scenarios.isEmpty) return;
    final path = _scenarios[_currentIndex].audioPath?.trim();
    if (path == null || path.isEmpty || !eldersBlessingsHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).eldersBlessings077AudioMissing;
      });
      return;
    }

    try {
      final custom = widget.playScenarioAudio;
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
        _audioNotice = l10nOf(context).eldersBlessings077AudioMissing;
      });
    }
  }

  Future<void> _selectAnswer(String answer) async {
    if (_showResult || _scenarios.isEmpty) return;
    HapticFeedback.mediumImpact();

    final scenario = _scenarios[_currentIndex];
    final correct = answer == scenario.correctChoice;
    setState(() {
      _selectedAnswer = answer;
      _isCorrect = correct;
      _showResult = true;
    });

    final started = _scenarioStartedAt ?? startTime;
    final durationMs = started == null
        ? 0
        : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: scenario.id,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: durationMs,
      confidence: correct ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'scenario': scenario.prompt,
        'selected': answer,
        'correct': scenario.correctChoice,
      }, word: scenario.correctChoice, audioPath: scenario.audioPath),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _scenarios.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _showResult = false;
        _isCorrect = false;
      });
      _prepareCurrentScenario();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).eldersBlessings077Title;

  Widget _statusScaffold({required Widget child}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  Widget _audioMissingBanner(String message) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text(
        message,
        key: EldersBlessingsGame.audioMissingKey,
        style: ModernGriotTypography.bodySmall(context: context),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _EldersBlessingsStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _EldersBlessingsStatus.empty:
        return Column(
          children: [
            _audioMissingBanner(l10n.eldersBlessings077AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingEmptyState(
                  key: EldersBlessingsGame.emptyKey,
                  title: l10n.eldersBlessings077UnderReview,
                  whatHappened: l10n.eldersBlessings077EmptyWhat,
                  why: l10n.eldersBlessings077EmptyWhy,
                  whatToDo: l10n.eldersBlessings077EmptyNext,
                  actionLabel: l10n.eldersBlessings077Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _EldersBlessingsStatus.unavailable:
        return Column(
          children: [
            _audioMissingBanner(l10n.eldersBlessings077AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingErrorState(
                  key: EldersBlessingsGame.unavailableKey,
                  whatHappened: l10n.eldersBlessings077UnavailableWhat,
                  why: l10n.eldersBlessings077UnavailableWhy,
                  whatToDo: l10n.eldersBlessings077UnavailableNext,
                  actionLabel: l10n.eldersBlessings077Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _EldersBlessingsStatus.ready:
        break;
    }

    if (_scenarios.isEmpty) return const SizedBox.shrink();
    final scenario = _scenarios[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.eldersBlessings077Progress(
              _currentIndex + 1,
              _scenarios.length,
            ),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              children: [
                _buildScenarioCard(scenario),
                SizedBox(height: 16.h),
                if (_audioNotice != null) ...[
                  Text(
                    _audioNotice!,
                    key: EldersBlessingsGame.audioMissingKey,
                    style: ModernGriotTypography.bodySmall(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: EldersBlessingsGame.playAudioKey,
                    onPressed: () => _playCurrentAudio(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.eldersBlessings077PlayAudio),
                  ),
                ),
                SizedBox(height: 16.h),
                _buildChoices(scenario),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _isCorrect
                        ? l10n.eldersBlessings077Correct
                        : l10n.eldersBlessings077WrongFeedback(
                            scenario.correctChoice,
                          ),
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _scenarios.length - 1
                          ? l10n.eldersBlessings077Next
                          : l10n.eldersBlessings077Finish,
                    ),
                  ),
                ],
                if (scenario.culturalNote != null) ...[
                  SizedBox(height: 16.h),
                  GameCulturalNoteCard(
                    title: l10n.eldersBlessings077ReviewedNote,
                    body: scenario.culturalNote!,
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

  Widget _buildScenarioCard(EldersBlessingsReviewedScenario scenario) {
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
          if (scenario.title != null) ...[
            Text(
              scenario.title!,
              style: ModernGriotTypography.titleMedium(context: context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
          ],
          Text(
            scenario.prompt,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChoices(EldersBlessingsReviewedScenario scenario) {
    return Column(
      children: [
        for (final option in scenario.choices)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _ChoiceCard(
              label: option,
              selected: _selectedAnswer == option,
              showResult: _showResult,
              isCorrectChoice: option == scenario.correctChoice,
              onTap: () => _selectAnswer(option),
            ),
          ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.label,
    required this.selected,
    required this.showResult,
    required this.isCorrectChoice,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool showResult;
  final bool isCorrectChoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color border = ModernGriotColors.outlineVariant;
    if (showResult && isCorrectChoice) {
      border = ModernGriotColors.secondary;
    } else if (showResult && selected && !isCorrectChoice) {
      border = ModernGriotColors.error;
    } else if (selected) {
      border = ModernGriotColors.primary;
    }

    return Material(
      color: ModernGriotColors.surface,
      borderRadius: ModernGriotRadius.borderXl,
      child: InkWell(
        onTap: showResult ? null : onTap,
        borderRadius: ModernGriotRadius.borderXl,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: ModernGriotRadius.borderXl,
            border: Border.all(color: border, width: selected ? 2 : 1),
          ),
          child: Text(
            label,
            style: ModernGriotTypography.bodyMedium(context: context),
          ),
        ),
      ),
    );
  }
}

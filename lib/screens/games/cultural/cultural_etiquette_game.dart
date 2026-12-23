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

import '../../../models/game/game_session_model.dart';
import '../../../utils/modern_griot_design_system.dart';
import '../base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kCulturalEtiquetteReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Cultural Etiquette may play. Other reviewed packs are ignored.
const Set<String> kCulturalEtiquetteItemKinds = {
  'cultural_etiquette',
  'cultural-etiquette',
  'culturaletiquette',
  'etiquette',
  'etiquette_scenario',
  'etiquette-scenario',
};

/// Asset folders that may hold reviewed cultural etiquette packs.
const List<String> kCulturalEtiquetteReviewedAssetFolders = [
  'assets/data/cultural_etiquette',
  'assets/data/cultural-etiquette',
  'assets/data/etiquette',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed cultural etiquette scenario. Scenario, options, correct
/// response, kind consequence, and audio come from stored data.
class CulturalEtiquetteReviewedScenario {
  const CulturalEtiquetteReviewedScenario({
    required this.id,
    required this.scenario,
    required this.responseOptions,
    required this.correctResponse,
    required this.kindConsequence,
    required this.audioPath,
  });

  final String id;
  final String scenario;
  final List<String> responseOptions;
  final String correctResponse;
  final String kindConsequence;
  final String audioPath;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool culturalEtiquetteHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> culturalEtiquetteAssetCodes(String language) {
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

/// Parses reviewed cultural etiquette scenarios. Unreviewed rows are skipped.
///
/// Does not invent scenarios, options, consequences, scores, or audio.
List<CulturalEtiquetteReviewedScenario>
    parseCulturalEtiquetteReviewedScenariosFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = culturalEtiquetteAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final scenarios = <CulturalEtiquetteReviewedScenario>[];
  for (final row in _collectRows(decoded)) {
    final scenario = _scenarioFromReviewedRow(
      row,
      wanted: wanted,
      codes: codes,
    );
    if (scenario != null) scenarios.add(scenario);
  }
  return scenarios;
}

bool _packLanguageMatches(
  Map<String, dynamic> decoded, {
  required String wanted,
  required Set<String> codes,
}) {
  final packLanguage = (decoded['language'] as String?)?.trim().toLowerCase();
  if (packLanguage == null || packLanguage.isEmpty) return true;
  return packLanguage == wanted || codes.contains(packLanguage);
}

List<Map<String, dynamic>> _collectRows(Map<String, dynamic> decoded) {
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
  collect(decoded['etiquette']);
  collect(decoded['rounds']);
  return rows;
}

CulturalEtiquetteReviewedScenario? _scenarioFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ??
          row['type'] as String? ??
          row['game'] as String? ??
          '')
      .trim()
      .toLowerCase()
      .replaceAll(' ', '_');
  if (kind.isNotEmpty && !kCulturalEtiquetteItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _scenarioFromFields(
    row,
    fallbackId: '${row['id'] ?? 'cultural_etiquette'}',
  );
}

CulturalEtiquetteReviewedScenario? _scenarioFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final scenario = _firstNonEmpty([
    row['scenario'],
    row['prompt'],
    row['scene'],
    row['text'],
    row['title'],
  ]);
  if (scenario == null) return null;

  final options = _stringList(
    row['response_options'] ??
        row['responseOptions'] ??
        row['options'] ??
        row['choices'] ??
        row['responses'],
  );
  if (options.length < 2) return null;

  final correct = _firstNonEmpty([
        row['correct_response'],
        row['correctResponse'],
        row['correct'],
        row['expected_response'],
        row['expectedResponse'],
      ]) ??
      _correctFromIndexedChoices(row, options);
  if (correct == null || !options.contains(correct)) return null;

  final consequence = _firstNonEmpty([
    row['kind_consequence'],
    row['kindConsequence'],
    row['kind_consequence_copy'],
    row['consequence'],
    row['consequence_copy'],
    row['consequenceCopy'],
  ]);
  if (consequence == null) return null;

  final audio = _recordingPathFromRow(row);
  if (audio == null || !culturalEtiquetteHasRealAudio(audio)) return null;

  return CulturalEtiquetteReviewedScenario(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : fallbackId,
    scenario: scenario,
    responseOptions: List<String>.unmodifiable(options),
    correctResponse: correct,
    kindConsequence: consequence,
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
        kCulturalEtiquetteReviewedMarkers
            .contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kCulturalEtiquetteReviewedMarkers
              .contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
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
    row['recording'],
    row['recording_path'],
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
      final text = _firstNonEmpty([
        entry['text'],
        entry['label'],
        entry['response'],
        entry['name'],
      ]);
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

/// Loads reviewed cultural etiquette packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json
/// CulturalEtiquette rows, Polie-generated content, fallback scenarios,
/// fallback options, fallback-tagged cards, universal-fallback,
/// language-words, and unreviewed availableCards are not read.
Future<List<CulturalEtiquetteReviewedScenario>>
    loadCulturalEtiquetteReviewedScenarios(String language) async {
  final scenarios = <CulturalEtiquetteReviewedScenario>[];
  final codes = culturalEtiquetteAssetCodes(language);
  for (final folder in kCulturalEtiquetteReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        scenarios.addAll(
          parseCulturalEtiquetteReviewedScenariosFromJson(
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

/// Cultural Etiquette (F-085 / P-155).
///
/// Live play uses expert-reviewed cultural etiquette packs only, each with a
/// stored scenario, stored response options, stored correct response, stored
/// kind consequence copy, and a real recording. Unreviewed game_content.json
/// CulturalEtiquette rows, Polie-generated content, fallback scenarios,
/// fallback options, fallback-tagged cards, universal-fallback,
/// language-words, unreviewed availableCards, invented accuracy percents, and
/// TTS-as-recording are not shown. Learner-model writeback stays remaining
/// work.
class CulturalEtiquetteGame extends BaseGameScreen {
  const CulturalEtiquetteGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedScenariosResolver,
    this.playScenarioAudio,
  });

  final Future<List<CulturalEtiquetteReviewedScenario>> Function(
    String language,
  )? reviewedScenariosResolver;
  final Future<void> Function(String audioPath)? playScenarioAudio;

  static const Key emptyKey = ValueKey<String>('cultural-etiquette-empty');
  static const Key unavailableKey =
      ValueKey<String>('cultural-etiquette-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('cultural-etiquette-audio-missing');
  static const Key retryKey = ValueKey<String>('cultural-etiquette-retry');
  static const Key playAudioKey =
      ValueKey<String>('cultural-etiquette-play-audio');

  @override
  GameType getGameType() => GameType.culturalEtiquetteScenarios;

  @override
  ConsumerState<CulturalEtiquetteGame> createState() =>
      _CulturalEtiquetteGameState();
}

enum _CulturalEtiquetteStatus { loading, empty, unavailable, ready }

class _CulturalEtiquetteGameState
    extends BaseGameScreenState<CulturalEtiquetteGame> {
  List<CulturalEtiquetteReviewedScenario> _scenarios = [];
  int _currentIndex = 0;
  String? _selectedResponse;
  bool _showResult = false;
  bool _matchesStored = false;
  _CulturalEtiquetteStatus _status = _CulturalEtiquetteStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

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
    _selectedResponse = null;
    _showResult = false;
    _matchesStored = false;
    _audioNotice = null;
    _status = _CulturalEtiquetteStatus.loading;
    _scenarios = [];

    try {
      final resolver = widget.reviewedScenariosResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadCulturalEtiquetteReviewedScenarios(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.scenario.trim().isNotEmpty &&
                item.responseOptions.length >= 2 &&
                item.responseOptions.contains(item.correctResponse) &&
                item.kindConsequence.trim().isNotEmpty &&
                culturalEtiquetteHasRealAudio(item.audioPath),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _CulturalEtiquetteStatus.empty;
          _scenarios = [];
          _audioNotice = l10nOf(context).culturalEtiquette085AudioMissing;
        });
        return;
      }
      setState(() {
        _scenarios = playable;
        _status = _CulturalEtiquetteStatus.ready;
      });
      _prepareCurrentScenario();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _CulturalEtiquetteStatus.unavailable;
        _scenarios = [];
        _audioNotice = l10nOf(context).culturalEtiquette085AudioMissing;
      });
    }
  }

  void _prepareCurrentScenario() {
    if (_scenarios.isEmpty) return;
    final item = _scenarios[_currentIndex];
    _roundStartedAt = DateTime.now();
    _audioNotice = culturalEtiquetteHasRealAudio(item.audioPath)
        ? null
        : l10nOf(context).culturalEtiquette085AudioMissing;
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _CulturalEtiquetteStatus.ready || _scenarios.isEmpty) {
      return;
    }
    final path = _scenarios[_currentIndex].audioPath.trim();
    if (path.isEmpty || !culturalEtiquetteHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).culturalEtiquette085AudioMissing;
      });
      return;
    }

    try {
      final custom = widget.playScenarioAudio;
      if (custom != null) {
        await custom(path);
      } else {
        await _playResolvedAudio(path);
      }
      if (!mounted) return;
      setState(() => _audioNotice = null);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).culturalEtiquette085AudioMissing;
      });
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

  Future<void> _selectResponse(String response) async {
    if (_showResult || _scenarios.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _scenarios[_currentIndex];
    final matchesStored = response == item.correctResponse;
    setState(() {
      _selectedResponse = response;
      _matchesStored = matchesStored;
      _showResult = true;
    });

    final started = _roundStartedAt ?? startTime;
    final durationMs =
        started == null ? 0 : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: item.id,
      result: matchesStored ? GameResult.correct : GameResult.incorrect,
      durationMs: durationMs,
      confidence: matchesStored ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'scenario': item.scenario,
        'selected': response,
        'correct': item.correctResponse,
        'kind_consequence': item.kindConsequence,
      }, word: item.correctResponse, audioPath: item.audioPath),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _scenarios.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedResponse = null;
        _showResult = false;
        _matchesStored = false;
      });
      _prepareCurrentScenario();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).culturalEtiquette085Title;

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
        key: CulturalEtiquetteGame.audioMissingKey,
        style: ModernGriotTypography.bodySmall(context: context),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _CulturalEtiquetteStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _CulturalEtiquetteStatus.empty:
        return Column(
          children: [
            _audioMissingBanner(l10n.culturalEtiquette085AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingEmptyState(
                  key: CulturalEtiquetteGame.emptyKey,
                  title: l10n.culturalEtiquette085UnderReview,
                  whatHappened: l10n.culturalEtiquette085EmptyWhat,
                  why: l10n.culturalEtiquette085EmptyWhy,
                  whatToDo: l10n.culturalEtiquette085EmptyNext,
                  actionLabel: l10n.culturalEtiquette085Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _CulturalEtiquetteStatus.unavailable:
        return Column(
          children: [
            _audioMissingBanner(l10n.culturalEtiquette085AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingErrorState(
                  key: CulturalEtiquetteGame.unavailableKey,
                  whatHappened: l10n.culturalEtiquette085UnavailableWhat,
                  why: l10n.culturalEtiquette085UnavailableWhy,
                  whatToDo: l10n.culturalEtiquette085UnavailableNext,
                  actionLabel: l10n.culturalEtiquette085Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _CulturalEtiquetteStatus.ready:
        break;
    }

    if (_scenarios.isEmpty) return const SizedBox.shrink();
    final item = _scenarios[_currentIndex];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.culturalEtiquette085Progress(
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
                _buildScenarioCard(item),
                SizedBox(height: 16.h),
                if (_audioNotice != null) ...[
                  Text(
                    _audioNotice!,
                    key: CulturalEtiquetteGame.audioMissingKey,
                    style: ModernGriotTypography.bodySmall(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: CulturalEtiquetteGame.playAudioKey,
                    onPressed: () => _playCurrentAudio(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.culturalEtiquette085PlayAudio),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  l10n.culturalEtiquette085SelectResponse,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                _buildResponses(item),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  Text(
                    _matchesStored
                        ? l10n.culturalEtiquette085MatchesStored
                        : l10n.culturalEtiquette085DoesNotMatchStored(
                            item.correctResponse,
                          ),
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    item.kindConsequence,
                    style: ModernGriotTypography.bodyMedium(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _scenarios.length - 1
                          ? l10n.culturalEtiquette085Next
                          : l10n.culturalEtiquette085Finish,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScenarioCard(CulturalEtiquetteReviewedScenario item) {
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
          Text(
            l10nOf(context).culturalEtiquette085ListenPrompt,
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            item.scenario,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResponses(CulturalEtiquetteReviewedScenario item) {
    return Column(
      children: [
        for (final response in item.responseOptions)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _ResponseCard(
              label: response,
              selected: _selectedResponse == response,
              showResult: _showResult,
              isCorrectChoice: response == item.correctResponse,
              onTap: () => _selectResponse(response),
            ),
          ),
      ],
    );
  }
}

class _ResponseCard extends StatelessWidget {
  const _ResponseCard({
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

import 'dart:convert';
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
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../models/game/game_session_model.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import '../../widgets/game/game_widgets.dart';
import 'base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kFolktaleReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Folktale Reconstruction may play. Other reviewed packs are ignored.
const Set<String> kFolktaleItemKinds = {
  'folktale',
  'folktale_scene',
  'folktale_reconstruction',
  'hadithi',
  'alo',
  'àlọ́',
  'iintsomi',
  'tale',
};

/// Asset folders that may hold reviewed folktale packs.
const List<String> kFolktaleReviewedAssetFolders = [
  'assets/data/folktales',
  'assets/data/folktale',
  'assets/data/living_archive',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

const int _kMinScenesPerTale = 2;

/// One reviewed folktale scene. Order comes from stored metadata only.
class FolktaleReviewedScene {
  const FolktaleReviewedScene({
    required this.id,
    required this.text,
    required this.order,
    this.caption,
    this.illustrationPath,
    this.audioPath,
  });

  final String id;
  final String text;
  final int order;
  final String? caption;
  final String? illustrationPath;
  final String? audioPath;
}

/// One reviewed folktale whose scenes have a stored correct order.
class FolktaleReviewedTale {
  const FolktaleReviewedTale({
    required this.id,
    required this.scenes,
    this.title,
  });

  final String id;
  final String? title;
  final List<FolktaleReviewedScene> scenes;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool folktaleHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// True when [illustrationPath] is a stored illustration path.
bool folktaleHasIllustration(String? illustrationPath) {
  final path = illustrationPath?.trim();
  return path != null && path.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> folktaleAssetCodes(String language) {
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

/// Parses reviewed folktale tales. Unreviewed rows are skipped.
///
/// Does not invent captions, scene order, illustrations, audio, or scores.
List<FolktaleReviewedTale> parseFolktaleReviewedTalesFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = folktaleAssetCodes(wanted).toSet();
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
  collect(decoded['tales']);
  collect(decoded['folktales']);
  collect(decoded['scenes']);

  final tales = <FolktaleReviewedTale>[];
  for (final row in rows) {
    final tale = _taleFromReviewedRow(row, wanted: wanted, codes: codes);
    if (tale != null) tales.add(tale);
  }
  return tales;
}

FolktaleReviewedTale? _taleFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kFolktaleItemKinds.contains(kind)) return null;

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  final nested = row['scenes'] ?? row['panels'];
  if (nested is! List || nested.isEmpty) return null;

  final scenes = <FolktaleReviewedScene>[];
  final seenOrders = <int>{};
  for (var i = 0; i < nested.length; i++) {
    final scene = nested[i];
    if (scene is! Map<String, dynamic>) continue;
    if (_hasExplicitUnreviewedMarker(scene)) continue;
    final parsed = _sceneFromFields(
      scene,
      fallbackId: '${row['id'] ?? 'folktale'}.$i',
    );
    if (parsed == null) continue;
    if (!seenOrders.add(parsed.order)) return null;
    scenes.add(parsed);
  }
  if (scenes.length < _kMinScenesPerTale) return null;

  scenes.sort((a, b) => a.order.compareTo(b.order));
  return FolktaleReviewedTale(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : 'folktale',
    title: _firstNonEmpty([row['title'], row['name']]),
    scenes: List<FolktaleReviewedScene>.unmodifiable(scenes),
  );
}

FolktaleReviewedScene? _sceneFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final text = _firstNonEmpty([
    row['text'],
    row['scene'],
    row['prompt'],
    row['line'],
  ]);
  if (text == null) return null;

  final order = _storedOrder(row);
  if (order == null) return null;

  return FolktaleReviewedScene(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : fallbackId,
    text: text,
    order: order,
    caption: _firstNonEmpty([row['caption'], row['label_text'], row['heading']]),
    illustrationPath: _illustrationPathFromRow(row),
    audioPath: _recordingPathFromRow(row),
  );
}

int? _storedOrder(Map<String, dynamic> row) {
  final value = row['order'] ?? row['scene_order'] ?? row['sequence'];
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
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
        kFolktaleReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kFolktaleReviewedMarkers.contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return false;
}

bool _hasExplicitUnreviewedMarker(Map<String, dynamic> row) {
  final candidates = [
    row['label'],
    row['review'],
    row['review_status'],
    row['verification_status'],
    row['status'],
  ];
  for (final candidate in candidates) {
    if (candidate is String) {
      final value = candidate.trim().toLowerCase();
      if (value.isEmpty) continue;
      if (!kFolktaleReviewedMarkers.contains(value)) return true;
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

String? _illustrationPathFromRow(Map<String, dynamic> row) {
  final image = row['illustration'] ?? row['image'];
  if (image is Map<String, dynamic>) {
    return _firstNonEmpty([
      image['uri'],
      image['path'],
      image['url'],
      image['image_path'],
    ]);
  }
  return _firstNonEmpty([
    row['illustration_path'],
    row['illustrationPath'],
    row['image_path'],
    row['imageUrl'],
    row['illustration'],
    row['image'],
  ]);
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Loads reviewed folktale packs already in the asset bundle.
///
/// Missing packs return an empty list. Fallback cards, game_content.json,
/// and unreviewed availableCards are not read.
Future<List<FolktaleReviewedTale>> loadFolktaleReviewedTales(
  String language,
) async {
  final tales = <FolktaleReviewedTale>[];
  final codes = folktaleAssetCodes(language);
  for (final folder in kFolktaleReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        tales.addAll(
          parseFolktaleReviewedTalesFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return tales;
}

/// Folktale Reconstruction (F-078 / P-148).
///
/// Live play uses expert-reviewed folktale scenes only, with a stored correct
/// order. Fallback-tagged cards, universal-fallback, language-words, unreviewed
/// availableCards, invented captions, invented illustrations, TTS-as-recording,
/// and invented scores are not shown.
class FolktaleGame extends BaseGameScreen {
  const FolktaleGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedTalesResolver,
    this.playSceneAudio,
  });

  final Future<List<FolktaleReviewedTale>> Function(String language)?
      reviewedTalesResolver;
  final Future<void> Function(String audioPath)? playSceneAudio;

  static const Key emptyKey = ValueKey<String>('folktale-empty');
  static const Key unavailableKey = ValueKey<String>('folktale-unavailable');
  static const Key audioMissingKey = ValueKey<String>('folktale-audio-missing');
  static const Key illustrationMissingKey =
      ValueKey<String>('folktale-illustration-missing');
  static const Key retryKey = ValueKey<String>('folktale-retry');
  static const Key playAudioKey = ValueKey<String>('folktale-play-audio');

  @override
  GameType getGameType() => GameType.folktaleReconstruction;

  @override
  ConsumerState<FolktaleGame> createState() => _FolktaleGameState();
}

enum _FolktaleStatus { loading, empty, unavailable, ready }

class _FolktaleGameState extends BaseGameScreenState<FolktaleGame> {
  List<FolktaleReviewedTale> _tales = [];
  int _taleIndex = 0;
  List<_ScenePanel> _scenePanels = [];
  List<_ScenePanel?> _timelineSlots = [];
  List<double> _panelRotations = [];
  bool _showResult = false;
  bool _isCorrectOrder = false;
  _FolktaleStatus _status = _FolktaleStatus.loading;
  String? _audioNotice;
  String? _illustrationNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  static const _warmColors = [
    LingAfriqTokens.hexFFD4A574,
    LingAfriqTokens.hexFFC48B5C,
    LingAfriqTokens.hexFFB87A4B,
    LingAfriqTokens.hexFFAA6939,
  ];

  @override
  int getCardCount() => _tales.isEmpty ? 1 : _tales.length;

  @override
  bool get requiresPhraseCards => false;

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
    _taleIndex = 0;
    _showResult = false;
    _isCorrectOrder = false;
    _audioNotice = null;
    _illustrationNotice = null;
    _status = _FolktaleStatus.loading;
    _tales = [];
    _scenePanels = [];
    _timelineSlots = [];

    try {
      final resolver = widget.reviewedTalesResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadFolktaleReviewedTales(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where((tale) => tale.scenes.length >= _kMinScenesPerTale)
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _FolktaleStatus.empty;
          _tales = [];
        });
        return;
      }
      setState(() {
        _tales = playable;
        _status = _FolktaleStatus.ready;
      });
      _prepareRound();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _FolktaleStatus.unavailable;
        _tales = [];
      });
    }
  }

  void _prepareRound() {
    if (_tales.isEmpty) return;
    final tale = _tales[_taleIndex];
    final rng = Random();
    final ordered = List<FolktaleReviewedScene>.of(tale.scenes)
      ..sort((a, b) => a.order.compareTo(b.order));

    final correctOrder = List.generate(ordered.length, (i) {
      final scene = ordered[i];
      return _ScenePanel(
        id: i,
        sceneId: scene.id,
        text: scene.text,
        caption: scene.caption,
        color: _warmColors[i % _warmColors.length],
        illustrationPath: scene.illustrationPath,
        audioPath: scene.audioPath,
      );
    });

    _panelRotations = List.generate(
      correctOrder.length,
      (_) => (rng.nextDouble() * 6 - 3) * (pi / 180),
    );

    final missingAudio =
        ordered.any((scene) => !folktaleHasRealAudio(scene.audioPath));
    final missingIllustration =
        ordered.any((scene) => !folktaleHasIllustration(scene.illustrationPath));

    _roundStartedAt = DateTime.now();
    setState(() {
      _scenePanels = List.of(correctOrder)..shuffle(rng);
      _timelineSlots = List.filled(correctOrder.length, null);
      _showResult = false;
      _isCorrectOrder = false;
      _audioNotice =
          missingAudio ? l10nOf(context).folktale078AudioMissing : null;
      _illustrationNotice = missingIllustration
          ? l10nOf(context).folktale078IllustrationMissing
          : null;
    });
  }

  bool get _allSlotsFilled =>
      _timelineSlots.isNotEmpty && _timelineSlots.every((s) => s != null);

  void _onPanelDropped(int slotIndex, _ScenePanel panel) {
    if (_showResult) return;
    HapticFeedback.selectionClick();
    setState(() {
      final existingSlot = _timelineSlots.indexOf(panel);
      if (existingSlot >= 0) _timelineSlots[existingSlot] = null;

      final displaced = _timelineSlots[slotIndex];
      _timelineSlots[slotIndex] = panel;

      if (displaced != null) {
        _scenePanels.add(displaced);
      }
      _scenePanels.remove(panel);
    });
  }

  void _returnToPool(_ScenePanel panel) {
    if (_showResult) return;
    HapticFeedback.selectionClick();
    setState(() {
      final slotIdx = _timelineSlots.indexOf(panel);
      if (slotIdx >= 0) _timelineSlots[slotIdx] = null;
      if (!_scenePanels.contains(panel)) _scenePanels.add(panel);
    });
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _FolktaleStatus.ready || _tales.isEmpty) return;
    final tale = _tales[_taleIndex];
    FolktaleReviewedScene? withAudio;
    for (final scene in tale.scenes) {
      if (folktaleHasRealAudio(scene.audioPath)) {
        withAudio = scene;
        break;
      }
    }
    final path = withAudio?.audioPath?.trim();
    if (path == null || path.isEmpty || !folktaleHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).folktale078AudioMissing;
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
        _audioNotice = l10nOf(context).folktale078AudioMissing;
      });
    }
  }

  Future<void> _checkOrder() async {
    if (!_allSlotsFilled || _showResult || _tales.isEmpty) return;
    HapticFeedback.mediumImpact();
    final correct = List.generate(
      _timelineSlots.length,
      (i) => _timelineSlots[i]!.id == i,
    ).every((v) => v);

    setState(() {
      _showResult = true;
      _isCorrectOrder = correct;
    });

    final started = _roundStartedAt ?? startTime;
    await completeTurn(
      cardId: _tales[_taleIndex].id,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: started != null
          ? DateTime.now().difference(started).inMilliseconds
          : 0,
      feedback: turnFeedbackWithWord({
        'order': _timelineSlots.map((s) => s?.sceneId ?? '').toList(),
        'correct': correct,
      }, word: _tales[_taleIndex].title),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (!_isCorrectOrder) {
      _prepareRound();
      return;
    }
    if (_taleIndex < _tales.length - 1) {
      setState(() {
        _taleIndex++;
      });
      _prepareRound();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).folktale078Title;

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
      case _FolktaleStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _FolktaleStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: FolktaleGame.emptyKey,
            title: l10n.folktale078UnderReview,
            whatHappened: l10n.folktale078EmptyWhat,
            why: l10n.folktale078EmptyWhy,
            whatToDo: l10n.folktale078EmptyNext,
            actionLabel: l10n.folktale078Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _FolktaleStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: FolktaleGame.unavailableKey,
            whatHappened: l10n.folktale078UnavailableWhat,
            why: l10n.folktale078UnavailableWhy,
            whatToDo: l10n.folktale078UnavailableNext,
            actionLabel: l10n.folktale078Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _FolktaleStatus.ready:
        break;
    }

    if (_tales.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final tale = _tales[_taleIndex];
    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(16.w, 72.h, 16.w, 24.h),
          children: [
            if (tale.title != null) ...[
              Text(
                tale.title!,
                style: ModernGriotTypography.titleMedium(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
            ],
            if (_audioNotice != null) ...[
              Text(
                _audioNotice!,
                key: FolktaleGame.audioMissingKey,
                style: ModernGriotTypography.bodySmall(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
            ],
            if (_illustrationNotice != null) ...[
              Text(
                _illustrationNotice!,
                key: FolktaleGame.illustrationMissingKey,
                style: ModernGriotTypography.bodySmall(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: FolktaleGame.playAudioKey,
                onPressed: () => _playCurrentAudio(),
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(l10n.folktale078PlayAudio),
              ),
            ),
            SizedBox(height: 12.h),
            _scatteredPanelsGrid(cs),
            SizedBox(height: 24.h),
            _threadOfTimeline(cs),
            SizedBox(height: 24.h),
            if (_showResult) _resultCard(cs),
            if (_showResult) SizedBox(height: 16.h),
            GriotGradientButton(
              label: _showResult
                  ? (_isCorrectOrder
                      ? (_taleIndex < _tales.length - 1
                          ? l10n.folktale078Next
                          : l10n.folktale078Finish)
                      : l10n.folktale078TryAgain)
                  : l10n.folktale078CheckOrder,
              icon: _showResult
                  ? (_isCorrectOrder
                      ? Icons.celebration_rounded
                      : Icons.refresh_rounded)
                  : Icons.fact_check_rounded,
              onPressed: _showResult
                  ? () {
                      _advanceAfterResult();
                    }
                  : (_allSlotsFilled
                      ? () {
                          _checkOrder();
                        }
                      : null),
            ),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GameTopBar(
            onClose: () => (widget.onBack ?? () => Navigator.pop(context))(),
            currentStep: _taleIndex + 1,
            totalSteps: _tales.length,
          ),
        ),
      ],
    );
  }

  Widget _scatteredPanelsGrid(ColorScheme cs) {
    if (_scenePanels.isEmpty && !_allSlotsFilled) {
      return SizedBox(height: 40.h);
    }
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12.w,
      runSpacing: 12.h,
      children: _scenePanels.map((panel) {
        final rotIdx = panel.id % _panelRotations.length;
        return Draggable<_ScenePanel>(
          data: panel,
          feedback: Material(
            color: Colors.transparent,
            child: _panelCard(panel, rotIdx, isDragging: true),
          ),
          childWhenDragging: Opacity(
            opacity: 0.3,
            child: _panelCard(panel, rotIdx),
          ),
          child: _panelCard(panel, rotIdx),
        );
      }).toList(),
    );
  }

  Widget _panelCard(_ScenePanel panel, int rotIdx, {bool isDragging = false}) {
    final rotation =
        _panelRotations[rotIdx.clamp(0, _panelRotations.length - 1)];
    final hasIllustration = folktaleHasIllustration(panel.illustrationPath);
    return Transform.rotate(
      angle: isDragging ? 0 : rotation,
      child: Container(
        width: 150.w,
        height: 120.h,
        decoration: BoxDecoration(
          color: panel.color,
          borderRadius: ModernGriotRadius.borderLg,
          boxShadow: isDragging ? ModernGriotShadows.xl : ModernGriotShadows.sm,
        ),
        child: Stack(
          children: [
            if (hasIllustration)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: ModernGriotRadius.borderLg,
                  child: _illustrationImage(panel.illustrationPath!),
                ),
              )
            else
              Center(
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Text(
                    l10nOf(context).folktale078IllustrationMissing,
                    style: ModernGriotTypography.labelSmall(
                      context: context,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(ModernGriotRadius.lg),
                    bottomRight: Radius.circular(ModernGriotRadius.lg),
                  ),
                ),
                child: Text(
                  panel.caption ?? panel.text,
                  style: ModernGriotTypography.labelSmall(
                    context: context,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _illustrationImage(String path) {
    final trimmed = path.trim();
    if (trimmed.startsWith('assets/')) {
      return Image.asset(trimmed, fit: BoxFit.cover);
    }
    final resolved = resolveMediaUrl(trimmed);
    if (resolved != null &&
        (resolved.startsWith('http://') || resolved.startsWith('https://'))) {
      return Image.network(resolved, fit: BoxFit.cover);
    }
    return Center(
      child: Text(
        l10nOf(context).folktale078IllustrationMissing,
        style: ModernGriotTypography.labelSmall(
          context: context,
          color: Colors.white,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _threadOfTimeline(ColorScheme cs) {
    final l10n = l10nOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
          child: Row(
            children: [
              Icon(Icons.timeline_rounded,
                  size: 20.sp, color: ModernGriotColors.primary),
              SizedBox(width: 8.w),
              Text(
                l10n.folktale078ThreadOfTime,
                style: ModernGriotTypography.titleSmall(context: context),
              ),
            ],
          ),
        ),
        ...List.generate(_timelineSlots.length, (i) {
          final slot = _timelineSlots[i];
          final isLast = i == _timelineSlots.length - 1;
          final isTarget = slot == null;
          final isCompleted = slot != null;

          Color leftBorderColor;
          if (_showResult && isCompleted) {
            leftBorderColor = slot.id == i
                ? ModernGriotColors.secondary
                : ModernGriotColors.error;
          } else if (isCompleted) {
            leftBorderColor = ModernGriotColors.secondary;
          } else {
            leftBorderColor = Colors.transparent;
          }

          return Column(
            children: [
              DragTarget<_ScenePanel>(
                onAcceptWithDetails: (details) =>
                    _onPanelDropped(i, details.data),
                builder: (context, candidateData, rejectedData) {
                  final isHovering = candidateData.isNotEmpty;
                  return GestureDetector(
                    onTap: isCompleted ? () => _returnToPool(slot) : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: isHovering
                            ? ModernGriotColors.primaryContainer
                                .withValues(alpha: 0.15)
                            : isCompleted
                                ? cs.surfaceContainerLow
                                : cs.surfaceContainerHighest
                                    .withValues(alpha: 0.4),
                        borderRadius: ModernGriotRadius.borderXl,
                        border: isTarget
                            ? Border.all(
                                color: isHovering
                                    ? ModernGriotColors.primary
                                    : cs.outlineVariant.withValues(alpha: 0.3),
                                width: 1.5,
                                strokeAlign: BorderSide.strokeAlignInside,
                              )
                            : Border(
                                left: BorderSide(
                                  color: leftBorderColor,
                                  width: 3,
                                ),
                              ),
                        boxShadow: isCompleted ? ModernGriotShadows.sm : null,
                      ),
                      child: isCompleted
                          ? Row(
                              children: [
                                Container(
                                  width: 28.r,
                                  height: 28.r,
                                  decoration: BoxDecoration(
                                    color:
                                        leftBorderColor.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${i + 1}',
                                      style: ModernGriotTypography.labelMedium(
                                        context: context,
                                        color: leftBorderColor,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        slot.text,
                                        style: ModernGriotTypography.bodyMedium(
                                          context: context,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (slot.caption != null) ...[
                                        SizedBox(height: 2.h),
                                        Text(
                                          slot.caption!,
                                          style:
                                              ModernGriotTypography.labelSmall(
                                            context: context,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Center(
                              child: Text(
                                l10n.folktale078DropScene(i + 1),
                                style: ModernGriotTypography.bodySmall(
                                  context: context,
                                  color: ModernGriotColors.onSurfaceVariant
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                    ),
                  );
                },
              ),
              if (!isLast)
                SizedBox(
                  height: 20.h,
                  child: CustomPaint(
                    painter: _DashedLinePainter(
                      color: cs.outlineVariant.withValues(alpha: 0.3),
                    ),
                    size: Size(2.w, 20.h),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _resultCard(ColorScheme cs) {
    final l10n = l10nOf(context);
    return GriotCard(
      surfaceLevel: 1,
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          Icon(
            _isCorrectOrder
                ? Icons.check_circle_rounded
                : Icons.info_rounded,
            color: _isCorrectOrder
                ? ModernGriotColors.secondary
                : ModernGriotColors.error,
            size: 28.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              _isCorrectOrder
                  ? l10n.folktale078Restored
                  : l10n.folktale078NotQuite,
              style: ModernGriotTypography.bodyMedium(context: context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenePanel {
  final int id;
  final String sceneId;
  final String text;
  final String? caption;
  final Color color;
  final String? illustrationPath;
  final String? audioPath;

  const _ScenePanel({
    required this.id,
    required this.sceneId,
    required this.text,
    required this.caption,
    required this.color,
    required this.illustrationPath,
    required this.audioPath,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is _ScenePanel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    const dashHeight = 4.0;
    const gap = 3.0;
    double y = 0;
    final x = size.width / 2;
    while (y < size.height) {
      canvas.drawLine(Offset(x, y), Offset(x, y + dashHeight), paint);
      y += dashHeight + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

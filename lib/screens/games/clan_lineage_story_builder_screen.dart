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
import '../../widgets/griot/griot_widgets.dart';
import '../../widgets/game/game_widgets.dart';
import 'base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kClanLineageReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Clan Lineage may play. Other reviewed packs are ignored.
const Set<String> kClanLineageItemKinds = {
  'clan',
  'clan_lineage',
  'clan_story',
  'kinship',
  'kinship_item',
  'lineage',
  'lineage_item',
  'lineage_story',
};

/// Asset folders that may hold reviewed clan, kinship, or lineage packs.
const List<String> kClanLineageReviewedAssetFolders = [
  'assets/data/clan',
  'assets/data/clan_lineage',
  'assets/data/kinship',
  'assets/data/lineage',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

const int _kMinChoices = 2;

/// One reviewed clan, kinship, or lineage prompt with stored choices.
class ClanLineageReviewedItem {
  const ClanLineageReviewedItem({
    required this.id,
    required this.prompt,
    required this.choices,
    required this.correctChoice,
    this.name,
    this.role,
    this.audioPath,
  });

  final String id;
  final String prompt;
  final List<String> choices;
  final String correctChoice;
  final String? name;
  final String? role;
  final String? audioPath;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool clanLineageHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> clanLineageAssetCodes(String language) {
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

/// Parses reviewed clan, kinship, or lineage items. Unreviewed rows are skipped.
///
/// Does not invent ancestors, roles, narrative choices, journal lines, audio,
/// or scores.
List<ClanLineageReviewedItem> parseClanLineageReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = clanLineageAssetCodes(wanted).toSet();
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
  collect(decoded['clans']);
  collect(decoded['kinship']);
  collect(decoded['lineage']);
  collect(decoded['ancestors']);

  final items = <ClanLineageReviewedItem>[];
  for (final row in rows) {
    final item = _itemFromReviewedRow(row, wanted: wanted, codes: codes);
    if (item != null) items.add(item);
  }
  return items;
}

ClanLineageReviewedItem? _itemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kClanLineageItemKinds.contains(kind)) return null;

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(row, fallbackId: '${row['id'] ?? 'clan_lineage'}');
}

ClanLineageReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final prompt = _firstNonEmpty([
    row['prompt'],
    row['text'],
    row['line'],
    row['story'],
  ]);
  if (prompt == null) return null;

  final choices = _stringList(row['choices'] ?? row['options']);
  if (choices.length < _kMinChoices) return null;

  final correct = _firstNonEmpty([
    row['correct'],
    row['correct_choice'],
    row['correctChoice'],
    row['expected_response'],
    row['answer'],
  ]);
  if (correct == null || !choices.contains(correct)) return null;

  return ClanLineageReviewedItem(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : fallbackId,
    prompt: prompt,
    choices: List<String>.unmodifiable(choices),
    correctChoice: correct,
    name: _firstNonEmpty([row['name'], row['ancestor'], row['title']]),
    role: _firstNonEmpty([row['role'], row['kinship_role']]),
    audioPath: _recordingPathFromRow(row),
  );
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  final out = <String>[];
  for (final entry in value) {
    if (entry is String && entry.trim().isNotEmpty) {
      out.add(entry.trim());
    } else if (entry is Map<String, dynamic>) {
      final text = _firstNonEmpty([entry['text'], entry['label'], entry['choice']]);
      if (text != null) out.add(text);
    }
  }
  return out;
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
        kClanLineageReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kClanLineageReviewedMarkers.contains(nested.trim().toLowerCase())) {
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
  if (audio is List) return null;
  return _firstNonEmpty([
    row['audio_path'],
    row['audioPath'],
    row['audio'],
  ]);
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Loads reviewed clan, kinship, or lineage packs already in the asset bundle.
///
/// Missing packs return an empty list. VillageQuest bundled scenarios,
/// fallback-tagged cards, universal-fallback, language-words, game_content.json,
/// culture tutorial cards, word-repo ClanLineage tags, and unreviewed
/// availableCards are not read.
Future<List<ClanLineageReviewedItem>> loadClanLineageReviewedItems(
  String language,
) async {
  final items = <ClanLineageReviewedItem>[];
  final codes = clanLineageAssetCodes(language);
  for (final folder in kClanLineageReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseClanLineageReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// Clan Lineage Story Builder (F-079 / P-149).
///
/// Live play uses expert-reviewed clan, kinship, or lineage packs only.
/// VillageQuest bundled scenarios, fallback-tagged cards, universal-fallback,
/// language-words, unreviewed availableCards, invented ancestors, invented
/// roles, invented narrative choices, invented journal lines, TTS-as-recording,
/// and always-correct turns are not shown. Griot's Story Chain is not Clan
/// Lineage content.
class ClanStoryGame extends BaseGameScreen {
  const ClanStoryGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.playItemAudio,
  });

  final Future<List<ClanLineageReviewedItem>> Function(String language)?
      reviewedItemsResolver;
  final Future<void> Function(String audioPath)? playItemAudio;

  static const Key emptyKey = ValueKey<String>('clan-lineage-empty');
  static const Key unavailableKey = ValueKey<String>('clan-lineage-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('clan-lineage-audio-missing');
  static const Key retryKey = ValueKey<String>('clan-lineage-retry');
  static const Key playAudioKey = ValueKey<String>('clan-lineage-play-audio');

  @override
  GameType getGameType() => GameType.clanLineageStoryBuilder;

  @override
  ConsumerState<ClanStoryGame> createState() => _ClanStoryGameState();
}

enum _ClanLineageStatus { loading, empty, unavailable, ready }

class _ClanStoryGameState extends BaseGameScreenState<ClanStoryGame> {
  List<ClanLineageReviewedItem> _items = [];
  int _currentIndex = 0;
  String? _selectedChoice;
  bool _showResult = false;
  bool _isCorrect = false;
  _ClanLineageStatus _status = _ClanLineageStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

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
    _currentIndex = 0;
    _selectedChoice = null;
    _showResult = false;
    _isCorrect = false;
    _audioNotice = null;
    _status = _ClanLineageStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadClanLineageReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.choices.length >= _kMinChoices &&
                item.choices.contains(item.correctChoice),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _ClanLineageStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _ClanLineageStatus.ready;
      });
      _prepareRound();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _ClanLineageStatus.unavailable;
        _items = [];
      });
    }
  }

  void _prepareRound() {
    if (_items.isEmpty) return;
    final item = _items[_currentIndex];
    _roundStartedAt = DateTime.now();
    setState(() {
      _selectedChoice = null;
      _showResult = false;
      _isCorrect = false;
      _audioNotice = clanLineageHasRealAudio(item.audioPath)
          ? null
          : l10nOf(context).clanLineage079AudioMissing;
    });
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _ClanLineageStatus.ready || _items.isEmpty) return;
    final path = _items[_currentIndex].audioPath?.trim();
    if (path == null || path.isEmpty || !clanLineageHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).clanLineage079AudioMissing;
      });
      return;
    }

    try {
      final custom = widget.playItemAudio;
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
        _audioNotice = l10nOf(context).clanLineage079AudioMissing;
      });
    }
  }

  Future<void> _choose(String choice) async {
    if (_showResult || _items.isEmpty || _selectedChoice != null) return;
    HapticFeedback.mediumImpact();
    final item = _items[_currentIndex];
    final correct = choice == item.correctChoice;
    setState(() {
      _selectedChoice = choice;
      _showResult = true;
      _isCorrect = correct;
    });

    final started = _roundStartedAt ?? startTime;
    await completeTurn(
      cardId: item.id,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: started != null
          ? DateTime.now().difference(started).inMilliseconds
          : 0,
      feedback: turnFeedbackWithWord({
        'choice': choice,
        'correct': correct,
      }, word: item.correctChoice, audioPath: item.audioPath),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _prepareRound();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).clanLineage079Title;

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
      case _ClanLineageStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _ClanLineageStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: ClanStoryGame.emptyKey,
            title: l10n.clanLineage079UnderReview,
            whatHappened: l10n.clanLineage079EmptyWhat,
            why: l10n.clanLineage079EmptyWhy,
            whatToDo: l10n.clanLineage079EmptyNext,
            actionLabel: l10n.clanLineage079Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _ClanLineageStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: ClanStoryGame.unavailableKey,
            whatHappened: l10n.clanLineage079UnavailableWhat,
            why: l10n.clanLineage079UnavailableWhy,
            whatToDo: l10n.clanLineage079UnavailableNext,
            actionLabel: l10n.clanLineage079Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _ClanLineageStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];
    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(16.w, 72.h, 16.w, 24.h),
          children: [
            Text(
              l10n.clanLineage079Progress(_currentIndex + 1, _items.length),
              style: ModernGriotTypography.labelLarge(context: context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            if (item.name != null) ...[
              Text(
                item.name!,
                style: ModernGriotTypography.titleMedium(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4.h),
            ],
            if (item.role != null) ...[
              Text(
                item.role!,
                style: ModernGriotTypography.labelMedium(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
            ],
            Text(
              item.prompt,
              style: ModernGriotTypography.bodyLarge(context: context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            if (_audioNotice != null) ...[
              Text(
                _audioNotice!,
                key: ClanStoryGame.audioMissingKey,
                style: ModernGriotTypography.bodySmall(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: ClanStoryGame.playAudioKey,
                onPressed: () => _playCurrentAudio(),
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(l10n.clanLineage079PlayAudio),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.clanLineage079Choose,
              style: ModernGriotTypography.titleSmall(context: context),
            ),
            SizedBox(height: 10.h),
            ...item.choices.map((choice) {
              GameOptionState state = GameOptionState.idle;
              if (_showResult) {
                if (choice == item.correctChoice) {
                  state = GameOptionState.correct;
                } else if (choice == _selectedChoice) {
                  state = GameOptionState.wrong;
                }
              }
              return Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: GameOptionButton(
                  label: choice,
                  state: state,
                  onTap: _showResult ? null : () => _choose(choice),
                  icon: Icons.auto_stories_rounded,
                ),
              );
            }),
            if (_showResult) ...[
              SizedBox(height: 8.h),
              GriotCard(
                surfaceLevel: 1,
                padding: EdgeInsets.all(16.r),
                child: Text(
                  _isCorrect
                      ? l10n.clanLineage079Correct
                      : l10n.clanLineage079Incorrect,
                  style: ModernGriotTypography.bodyMedium(context: context),
                ),
              ),
              SizedBox(height: 16.h),
              GriotGradientButton(
                label: _currentIndex < _items.length - 1
                    ? l10n.clanLineage079Next
                    : l10n.clanLineage079Finish,
                icon: _currentIndex < _items.length - 1
                    ? Icons.arrow_forward_rounded
                    : Icons.celebration_rounded,
                onPressed: () {
                  _advanceAfterResult();
                },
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
            currentStep: _currentIndex + 1,
            totalSteps: _items.length,
          ),
        ),
      ],
    );
  }
}

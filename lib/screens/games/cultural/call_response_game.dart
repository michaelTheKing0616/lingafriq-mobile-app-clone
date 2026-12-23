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

import '../../../games/gamekit/game_scoring.dart';
import '../../../models/game/game_session_model.dart';
import '../../../utils/modern_griot_design_system.dart';
import '../base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kCallResponseReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Call & Response may play. Other reviewed packs are ignored.
const Set<String> kCallResponseItemKinds = {
  'call_and_response',
  'call-and-response',
  'call_response',
  'call-response',
  'callandresponse',
};

/// Asset folders that may hold reviewed call-and-response packs.
const List<String> kCallResponseReviewedAssetFolders = [
  'assets/data/call_response',
  'assets/data/call_and_response',
  'assets/data/call-and-response',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed call-and-response item. Call, options, answer, and audio
/// come from stored data.
class CallResponseReviewedItem {
  const CallResponseReviewedItem({
    required this.id,
    required this.call,
    required this.responseOptions,
    required this.correctResponse,
    required this.audioPath,
  });

  final String id;
  final String call;
  final List<String> responseOptions;
  final String correctResponse;
  final String audioPath;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool callResponseHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> callResponseAssetCodes(String language) {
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

/// Parses reviewed call-and-response items. Unreviewed rows are skipped.
///
/// Does not invent calls, responses, scores, or audio.
List<CallResponseReviewedItem> parseCallResponseReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = callResponseAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <CallResponseReviewedItem>[];
  for (final row in _collectRows(decoded)) {
    final item = _itemFromReviewedRow(row, wanted: wanted, codes: codes);
    if (item != null) items.add(item);
  }
  return items;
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
  collect(decoded['prompts']);
  collect(decoded['rounds']);
  collect(decoded['calls']);
  collect(decoded['scenarios']);
  return rows;
}

CallResponseReviewedItem? _itemFromReviewedRow(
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
  if (kind.isNotEmpty && !kCallResponseItemKinds.contains(kind)) return null;

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(row, fallbackId: '${row['id'] ?? 'call_response'}');
}

CallResponseReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final call = _firstNonEmpty([
    row['call'],
    row['call_phrase'],
    row['callPhrase'],
    row['prompt'],
    row['title'],
  ]);
  if (call == null) return null;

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
        row['response'],
      ]) ??
      _correctFromIndexedChoices(row, options);
  if (correct == null || !options.contains(correct)) return null;

  final audio = _recordingPathFromRow(row);
  if (audio == null || !callResponseHasRealAudio(audio)) return null;

  return CallResponseReviewedItem(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : fallbackId,
    call: call,
    responseOptions: List<String>.unmodifiable(options),
    correctResponse: correct,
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
        kCallResponseReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kCallResponseReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

/// Loads reviewed call-and-response packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json
/// CallAndResponse rows, Polie-generated content, fallback calls, fallback
/// responses, fallback-tagged cards, universal-fallback, language-words, and
/// unreviewed availableCards are not read.
Future<List<CallResponseReviewedItem>> loadCallResponseReviewedItems(
  String language,
) async {
  final items = <CallResponseReviewedItem>[];
  final codes = callResponseAssetCodes(language);
  for (final folder in kCallResponseReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseCallResponseReviewedItemsFromJson(
            raw,
            language: language,
          ),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// Call & Response (F-084 / P-154).
///
/// Live play uses expert-reviewed call-and-response packs only, each with a
/// stored call, stored response options, stored correct response, and a real
/// recording. Unreviewed game_content.json CallAndResponse rows,
/// Polie-generated content, fallback calls, fallback responses,
/// fallback-tagged cards, universal-fallback, language-words, unreviewed
/// availableCards, invented accuracy percents, and TTS-as-recording are not
/// shown. Rhythm and tone scoring via Scorer, licensed singer stems, and
/// learner-model writeback stay remaining work.
class CallResponseGame extends BaseGameScreen {
  const CallResponseGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.playItemAudio,
    this.scorerAvailable,
  });

  final Future<List<CallResponseReviewedItem>> Function(String language)?
      reviewedItemsResolver;
  final Future<void> Function(String audioPath)? playItemAudio;

  /// When false, a scored round shows an honest unavailable state.
  /// Defaults to whether the live GameKit speaking scorer is on.
  final bool? scorerAvailable;

  static const Key emptyKey = ValueKey<String>('call-response-empty');
  static const Key unavailableKey =
      ValueKey<String>('call-response-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('call-response-audio-missing');
  static const Key retryKey = ValueKey<String>('call-response-retry');
  static const Key playAudioKey = ValueKey<String>('call-response-play-audio');
  static const Key scorerUnavailableKey =
      ValueKey<String>('call-response-scorer-unavailable');

  @override
  GameType getGameType() => GameType.callAndResponse;

  @override
  ConsumerState<CallResponseGame> createState() => _CallResponseGameState();
}

enum _CallResponseStatus { loading, empty, unavailable, ready }

class _CallResponseGameState extends BaseGameScreenState<CallResponseGame> {
  List<CallResponseReviewedItem> _items = [];
  int _currentIndex = 0;
  String? _selectedResponse;
  bool _showResult = false;
  bool _matchesStored = false;
  _CallResponseStatus _status = _CallResponseStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

  bool get _scorerIsAvailable {
    final override = widget.scorerAvailable;
    if (override != null) return override;
    return gameKitRealScorerLiveForGame(
      featureFlagOn: false,
      gameId: 'call_and_response',
      isSpeakingGame: true,
    );
  }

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
    _status = _CallResponseStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadCallResponseReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.call.trim().isNotEmpty &&
                item.responseOptions.length >= 2 &&
                item.responseOptions.contains(item.correctResponse) &&
                callResponseHasRealAudio(item.audioPath),
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _CallResponseStatus.empty;
          _items = [];
          _audioNotice = l10nOf(context).callResponse084AudioMissing;
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _CallResponseStatus.ready;
      });
      _prepareCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _CallResponseStatus.unavailable;
        _items = [];
        _audioNotice = l10nOf(context).callResponse084AudioMissing;
      });
    }
  }

  void _prepareCurrentItem() {
    if (_items.isEmpty) return;
    final item = _items[_currentIndex];
    _roundStartedAt = DateTime.now();
    _audioNotice = callResponseHasRealAudio(item.audioPath)
        ? null
        : l10nOf(context).callResponse084AudioMissing;
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _CallResponseStatus.ready || _items.isEmpty) return;
    final path = _items[_currentIndex].audioPath.trim();
    if (path.isEmpty || !callResponseHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).callResponse084AudioMissing;
      });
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
      setState(() {
        _audioNotice = l10nOf(context).callResponse084AudioMissing;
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
    if (_showResult || _items.isEmpty) return;
    HapticFeedback.mediumImpact();

    final item = _items[_currentIndex];
    final matchesStored = response == item.correctResponse;
    setState(() {
      _selectedResponse = response;
      _matchesStored = matchesStored;
      _showResult = true;
    });

    if (!_scorerIsAvailable) {
      return;
    }

    final started = _roundStartedAt ?? startTime;
    final durationMs =
        started == null ? 0 : DateTime.now().difference(started).inMilliseconds;

    await completeTurn(
      cardId: item.id,
      result: matchesStored ? GameResult.correct : GameResult.incorrect,
      durationMs: durationMs,
      confidence: matchesStored ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord({
        'call': item.call,
        'selected': response,
        'correct': item.correctResponse,
      }, word: item.call, audioPath: item.audioPath),
    );
  }

  Future<void> _advanceAfterResult() async {
    if (!_showResult) return;
    if (_currentIndex < _items.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedResponse = null;
        _showResult = false;
        _matchesStored = false;
      });
      _prepareCurrentItem();
      return;
    }
    await finishGame();
  }

  @override
  String? get appBarTitle => l10nOf(context).callResponse084Title;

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
        key: CallResponseGame.audioMissingKey,
        style: ModernGriotTypography.bodySmall(context: context),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _scorerUnavailableBanner(String message) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text(
        message,
        key: CallResponseGame.scorerUnavailableKey,
        style: ModernGriotTypography.bodySmall(context: context),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _CallResponseStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _CallResponseStatus.empty:
        return Column(
          children: [
            _audioMissingBanner(l10n.callResponse084AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingEmptyState(
                  key: CallResponseGame.emptyKey,
                  title: l10n.callResponse084UnderReview,
                  whatHappened: l10n.callResponse084EmptyWhat,
                  why: l10n.callResponse084EmptyWhy,
                  whatToDo: l10n.callResponse084EmptyNext,
                  actionLabel: l10n.callResponse084Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _CallResponseStatus.unavailable:
        return Column(
          children: [
            _audioMissingBanner(l10n.callResponse084AudioMissing),
            Expanded(
              child: _statusScaffold(
                child: LingErrorState(
                  key: CallResponseGame.unavailableKey,
                  whatHappened: l10n.callResponse084UnavailableWhat,
                  why: l10n.callResponse084UnavailableWhy,
                  whatToDo: l10n.callResponse084UnavailableNext,
                  actionLabel: l10n.callResponse084Retry,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _loadRound,
                ),
              ),
            ),
          ],
        );
      case _CallResponseStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_currentIndex];
    final scorerUnavailable = !_scorerIsAvailable;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            l10n.callResponse084Progress(
              _currentIndex + 1,
              _items.length,
            ),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        if (scorerUnavailable)
          _scorerUnavailableBanner(l10n.callResponse084ScorerUnavailable),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              children: [
                _buildCallCard(item),
                SizedBox(height: 16.h),
                if (_audioNotice != null) ...[
                  Text(
                    _audioNotice!,
                    key: CallResponseGame.audioMissingKey,
                    style: ModernGriotTypography.bodySmall(context: context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: CallResponseGame.playAudioKey,
                    onPressed: () => _playCurrentAudio(),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.callResponse084PlayAudio),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  l10n.callResponse084SelectResponse,
                  style: ModernGriotTypography.titleMedium(context: context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                _buildResponses(item),
                if (_showResult) ...[
                  SizedBox(height: 16.h),
                  if (scorerUnavailable)
                    Text(
                      l10n.callResponse084ScorerUnavailable,
                      key: CallResponseGame.scorerUnavailableKey,
                      style: ModernGriotTypography.bodyMedium(context: context),
                      textAlign: TextAlign.center,
                    )
                  else
                    Text(
                      _matchesStored
                          ? l10n.callResponse084MatchesStored
                          : l10n.callResponse084DoesNotMatchStored(
                              item.correctResponse,
                            ),
                      style: ModernGriotTypography.bodyMedium(context: context),
                      textAlign: TextAlign.center,
                    ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: _advanceAfterResult,
                    child: Text(
                      _currentIndex < _items.length - 1
                          ? l10n.callResponse084Next
                          : l10n.callResponse084Finish,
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

  Widget _buildCallCard(CallResponseReviewedItem item) {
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
            l10nOf(context).callResponse084ListenPrompt,
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            item.call,
            style: ModernGriotTypography.titleLarge(context: context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResponses(CallResponseReviewedItem item) {
    return Column(
      children: [
        for (final response in item.responseOptions)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _ResponseCard(
              label: response,
              selected: _selectedResponse == response,
              showResult: _showResult && _scorerIsAvailable,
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

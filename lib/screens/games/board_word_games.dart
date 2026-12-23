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
import 'base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kBoardWordReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Market Monopoly Challenge may play.
const Set<String> kMarketMonopolyItemKinds = {
  'market',
  'market_monopoly',
  'market-monopoly',
  'market_event',
  'market_challenge',
  'market_monopoly_challenge',
};

/// Item kinds Scrabble Sprint Arena may play.
const Set<String> kScrabbleSprintItemKinds = {
  'board_word',
  'board-word',
  'scrabble',
  'scrabble_sprint',
  'scrabble-sprint',
  'scrabble_sprint_arena',
  'word_board',
};

/// Asset folders that may hold reviewed market packs.
const List<String> kMarketMonopolyReviewedAssetFolders = [
  'assets/data/market',
  'assets/data/market_monopoly',
  'assets/data/board_word',
  'assets/data/board_words',
];

/// Asset folders that may hold reviewed board-word packs.
const List<String> kScrabbleSprintReviewedAssetFolders = [
  'assets/data/board_word',
  'assets/data/board_words',
  'assets/data/scrabble',
  'assets/data/scrabble_sprint',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed Market Monopoly Challenge round.
class MarketMonopolyReviewedItem {
  const MarketMonopolyReviewedItem({
    required this.id,
    required this.marketEvent,
    required this.targetBid,
    this.startingBank,
    this.bidMin,
    this.bidMax,
    this.acceptedMin,
    this.acceptedMax,
    this.audioPath,
  });

  final String id;
  final String marketEvent;
  final int targetBid;
  final int? startingBank;
  final int? bidMin;
  final int? bidMax;
  final int? acceptedMin;
  final int? acceptedMax;
  final String? audioPath;
}

/// One reviewed Scrabble Sprint Arena board.
class ScrabbleSprintReviewedItem {
  const ScrabbleSprintReviewedItem({
    required this.id,
    required this.letters,
    required this.word,
    this.hint,
    this.audioPath,
  });

  final String id;
  final String letters;
  final String word;
  final String? hint;
  final String? audioPath;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool boardWordHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> boardWordAssetCodes(String language) {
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

/// Parses reviewed Market Monopoly items. Unreviewed rows are skipped.
///
/// Does not invent events, bids, banks, scores, or audio.
List<MarketMonopolyReviewedItem> parseMarketMonopolyReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = boardWordAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <MarketMonopolyReviewedItem>[];
  for (final row in _collectRows(decoded)) {
    final item = _marketItemFromReviewedRow(row, wanted: wanted, codes: codes);
    if (item != null) items.add(item);
  }
  return items;
}

/// Parses reviewed Scrabble Sprint items. Unreviewed rows are skipped.
///
/// Does not invent words, hints, scores, or audio.
List<ScrabbleSprintReviewedItem> parseScrabbleSprintReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = boardWordAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <ScrabbleSprintReviewedItem>[];
  for (final row in _collectRows(decoded)) {
    final item = _scrabbleItemFromReviewedRow(row, wanted: wanted, codes: codes);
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
  collect(decoded['rounds']);
  collect(decoded['events']);
  collect(decoded['boards']);
  collect(decoded['words']);
  return rows;
}

MarketMonopolyReviewedItem? _marketItemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kMarketMonopolyItemKinds.contains(kind)) return null;
  if (!_rowLanguageMatches(row, wanted: wanted, codes: codes)) return null;

  final marketEvent = _firstNonEmpty([
    row['market_event'],
    row['event'],
    row['prompt'],
    row['text'],
  ]);
  final targetBid = _asInt(row['target_bid'] ?? row['targetBid'] ?? row['bid']);
  if (marketEvent == null || targetBid == null) return null;

  return MarketMonopolyReviewedItem(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : 'market_monopoly',
    marketEvent: marketEvent,
    targetBid: targetBid,
    startingBank: _asInt(
      row['starting_bank'] ?? row['startingBank'] ?? row['bank'],
    ),
    bidMin: _asInt(row['bid_min'] ?? row['bidMin']),
    bidMax: _asInt(row['bid_max'] ?? row['bidMax']),
    acceptedMin: _asInt(row['accepted_min'] ?? row['acceptedMin']),
    acceptedMax: _asInt(row['accepted_max'] ?? row['acceptedMax']),
    audioPath: _recordingPathFromRow(row),
  );
}

ScrabbleSprintReviewedItem? _scrabbleItemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kScrabbleSprintItemKinds.contains(kind)) return null;
  if (!_rowLanguageMatches(row, wanted: wanted, codes: codes)) return null;

  final word = _firstNonEmpty([
    row['word'],
    row['target'],
    row['answer'],
    row['text'],
  ]);
  final letters = _firstNonEmpty([
        row['letters'],
        row['board'],
        row['tiles'],
      ]) ??
      word;
  if (word == null || letters == null) return null;

  return ScrabbleSprintReviewedItem(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : 'scrabble_sprint',
    letters: letters,
    word: word,
    hint: _firstNonEmpty([row['hint'], row['clue'], row['gloss']]),
    audioPath: _recordingPathFromRow(row),
  );
}

bool _rowLanguageMatches(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage == null || rowLanguage.isEmpty) return true;
  return rowLanguage == wanted || codes.contains(rowLanguage);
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
        kBoardWordReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kBoardWordReviewedMarkers.contains(nested.trim().toLowerCase())) {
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

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String _normalizeBoardWord(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');
}

bool _marketBidMatches(MarketMonopolyReviewedItem item, int bid) {
  final min = item.acceptedMin;
  final max = item.acceptedMax;
  if (min != null && max != null) {
    return bid >= min && bid <= max;
  }
  return bid == item.targetBid;
}

/// Loads reviewed Market Monopoly packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json rows,
/// fallback-tagged cards, universal-fallback, language-words, hardcoded
/// market events, and unreviewed availableCards are not read.
Future<List<MarketMonopolyReviewedItem>> loadMarketMonopolyReviewedItems(
  String language,
) async {
  final items = <MarketMonopolyReviewedItem>[];
  final codes = boardWordAssetCodes(language);
  for (final folder in kMarketMonopolyReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseMarketMonopolyReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// Loads reviewed Scrabble Sprint packs already in the asset bundle.
///
/// Missing packs return an empty list. Hardcoded language word banks,
/// the Swahili fallback bank, fallback-tagged cards, universal-fallback,
/// language-words, game_content.json, and unreviewed availableCards are
/// not read.
Future<List<ScrabbleSprintReviewedItem>> loadScrabbleSprintReviewedItems(
  String language,
) async {
  final items = <ScrabbleSprintReviewedItem>[];
  final codes = boardWordAssetCodes(language);
  for (final folder in kScrabbleSprintReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseScrabbleSprintReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

enum _BoardWordStatus { loading, empty, unavailable, ready }

/// Market Monopoly Challenge (F-081 / P-151).
///
/// Live play uses expert-reviewed market packs only. Invented market events,
/// random target bids, a starting bank of 180 cowries, invented profit or
/// loss, invented duration and confidence, hardcoded Strong trade feedback,
/// fallback-tagged cards, universal-fallback, language-words, unreviewed
/// availableCards, and TTS-as-recording are not shown. Diacritic Wordle
/// mechanics and learner-model writeback stay remaining work.
class MarketMonopolyChallengeGame extends BaseGameScreen {
  const MarketMonopolyChallengeGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.playItemAudio,
  });

  final Future<List<MarketMonopolyReviewedItem>> Function(String language)?
      reviewedItemsResolver;
  final Future<void> Function(String audioPath)? playItemAudio;

  static const Key emptyKey = ValueKey<String>('market-monopoly-empty');
  static const Key unavailableKey =
      ValueKey<String>('market-monopoly-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('market-monopoly-audio-missing');
  static const Key retryKey = ValueKey<String>('market-monopoly-retry');
  static const Key playAudioKey =
      ValueKey<String>('market-monopoly-play-audio');
  static const Key bidKey = ValueKey<String>('market-monopoly-bid');
  static const Key submitKey = ValueKey<String>('market-monopoly-submit');

  @override
  GameType getGameType() => GameType.marketMonopolyChallenge;

  @override
  ConsumerState<MarketMonopolyChallengeGame> createState() =>
      _MarketMonopolyChallengeGameState();
}

class _MarketMonopolyChallengeGameState
    extends BaseGameScreenState<MarketMonopolyChallengeGame> {
  final _controller = TextEditingController();
  List<MarketMonopolyReviewedItem> _items = [];
  int _itemIndex = 0;
  _BoardWordStatus _status = _BoardWordStatus.loading;
  bool _resolvedRound = false;
  String? _feedback;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

  @override
  bool get requiresPhraseCards => false;

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _itemIndex = 0;
    _resolvedRound = false;
    _feedback = null;
    _audioNotice = null;
    _status = _BoardWordStatus.loading;
    _items = [];
    _controller.clear();

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadMarketMonopolyReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where((item) => item.marketEvent.trim().isNotEmpty)
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _BoardWordStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _BoardWordStatus.ready;
      });
      _prepareTurn();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _BoardWordStatus.unavailable;
        _items = [];
      });
    }
  }

  void _prepareTurn() {
    if (_items.isEmpty) return;
    final item = _items[_itemIndex];
    _roundStartedAt = DateTime.now();
    _controller.clear();
    setState(() {
      _resolvedRound = false;
      _feedback = null;
      _audioNotice = boardWordHasRealAudio(item.audioPath)
          ? null
          : l10nOf(context).boardWord081AudioMissing;
    });
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _BoardWordStatus.ready || _items.isEmpty) return;
    final path = _items[_itemIndex].audioPath?.trim();
    if (path == null || path.isEmpty || !boardWordHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).boardWord081AudioMissing;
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
        _audioNotice = l10nOf(context).boardWord081AudioMissing;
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

  Future<void> _submitBid() async {
    if (_resolvedRound ||
        _status != _BoardWordStatus.ready ||
        _items.isEmpty) {
      return;
    }
    final bid = int.tryParse(_controller.text.trim());
    if (bid == null) return;
    final item = _items[_itemIndex];
    final min = item.bidMin;
    final max = item.bidMax;
    if (min != null && bid < min) return;
    if (max != null && bid > max) return;

    HapticFeedback.lightImpact();
    final matched = _marketBidMatches(item, bid);
    final started = _roundStartedAt ?? startTime;
    await completeTurn(
      cardId: item.id,
      result: matched ? GameResult.correct : GameResult.incorrect,
      durationMs: started != null
          ? DateTime.now().difference(started).inMilliseconds
          : 0,
      feedback: turnFeedbackWithWord({
        'market_event': item.marketEvent,
        'target_bid': item.targetBid,
        'player_bid': bid,
      }, word: item.marketEvent, audioPath: item.audioPath),
      userAction: 'set_bid_$bid',
    );

    if (!mounted) return;
    setState(() {
      _resolvedRound = true;
      _feedback = matched
          ? l10nOf(context).boardWord081MarketMatch
          : l10nOf(context).boardWord081MarketMiss;
    });
  }

  Future<void> _nextRound() async {
    if (!_resolvedRound) return;
    if (_itemIndex >= _items.length - 1) {
      await finishGame();
      return;
    }
    setState(() {
      _itemIndex += 1;
    });
    _prepareTurn();
  }

  @override
  String? get appBarTitle => l10nOf(context).boardWord081MarketTitle;

  @override
  String? get shellProgressLabel {
    if (_status != _BoardWordStatus.ready || _items.isEmpty) return null;
    return l10nOf(context).boardWord081Progress(_itemIndex + 1, _items.length);
  }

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
      case _BoardWordStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _BoardWordStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: MarketMonopolyChallengeGame.emptyKey,
            title: l10n.boardWord081UnderReview,
            whatHappened: l10n.boardWord081MarketEmptyWhat,
            why: l10n.boardWord081MarketEmptyWhy,
            whatToDo: l10n.boardWord081EmptyNext,
            actionLabel: l10n.boardWord081Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _BoardWordStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: MarketMonopolyChallengeGame.unavailableKey,
            whatHappened: l10n.boardWord081MarketUnavailableWhat,
            why: l10n.boardWord081UnavailableWhy,
            whatToDo: l10n.boardWord081UnavailableNext,
            actionLabel: l10n.boardWord081Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _BoardWordStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_itemIndex];
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.boardWord081MarketEventLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.marketEvent,
            style: ModernGriotTypography.titleMedium(context: context),
          ),
          if (item.startingBank != null) ...[
            SizedBox(height: 8.h),
            Text(
              l10n.boardWord081MarketBank(item.startingBank!),
              style: ModernGriotTypography.bodyLarge(context: context),
            ),
          ],
          if (_audioNotice != null) ...[
            SizedBox(height: 8.h),
            Text(
              _audioNotice!,
              key: MarketMonopolyChallengeGame.audioMissingKey,
              style: ModernGriotTypography.bodySmall(context: context),
            ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: MarketMonopolyChallengeGame.playAudioKey,
              onPressed: _playCurrentAudio,
              icon: const Icon(Icons.volume_up_rounded),
              label: Text(l10n.boardWord081PlayAudio),
            ),
          ),
          TextField(
            key: MarketMonopolyChallengeGame.bidKey,
            controller: _controller,
            enabled: !_resolvedRound,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.boardWord081MarketBidLabel,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submitBid(),
          ),
          SizedBox(height: 12.h),
          FilledButton(
            key: MarketMonopolyChallengeGame.submitKey,
            onPressed: _resolvedRound ? null : _submitBid,
            child: Text(l10n.boardWord081MarketPlaceBid),
          ),
          if (_feedback != null) ...[
            SizedBox(height: 8.h),
            Text(
              _feedback!,
              style: ModernGriotTypography.bodyMedium(context: context),
            ),
            SizedBox(height: 8.h),
            OutlinedButton(
              onPressed: _nextRound,
              child: Text(
                _itemIndex >= _items.length - 1
                    ? l10n.boardWord081Finish
                    : l10n.boardWord081NextRound,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Scrabble Sprint Arena (F-081 / P-151).
///
/// Live play uses expert-reviewed board-word packs only. Hardcoded language
/// word banks, the Swahili fallback bank, unreviewed hints, invented scores,
/// invented timers, fallback-tagged cards, universal-fallback, language-words,
/// unreviewed availableCards, and TTS-as-recording are not shown. Diacritic
/// Wordle mechanics and learner-model writeback stay remaining work.
class ScrabbleSprintArenaGame extends BaseGameScreen {
  const ScrabbleSprintArenaGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.playItemAudio,
  });

  final Future<List<ScrabbleSprintReviewedItem>> Function(String language)?
      reviewedItemsResolver;
  final Future<void> Function(String audioPath)? playItemAudio;

  static const Key emptyKey = ValueKey<String>('scrabble-sprint-empty');
  static const Key unavailableKey =
      ValueKey<String>('scrabble-sprint-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('scrabble-sprint-audio-missing');
  static const Key retryKey = ValueKey<String>('scrabble-sprint-retry');
  static const Key playAudioKey = ValueKey<String>('scrabble-sprint-play-audio');
  static const Key inputKey = ValueKey<String>('scrabble-sprint-input');
  static const Key checkKey = ValueKey<String>('scrabble-sprint-check');

  @override
  GameType getGameType() => GameType.scrabbleSprintArena;

  @override
  ConsumerState<ScrabbleSprintArenaGame> createState() =>
      _ScrabbleSprintArenaGameState();
}

class _ScrabbleSprintArenaGameState
    extends BaseGameScreenState<ScrabbleSprintArenaGame> {
  final _controller = TextEditingController();
  List<ScrabbleSprintReviewedItem> _items = [];
  int _itemIndex = 0;
  _BoardWordStatus _status = _BoardWordStatus.loading;
  bool _locked = false;
  String? _resultText;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;
  DateTime? _roundStartedAt;

  @override
  int getCardCount() => _items.isEmpty ? 1 : _items.length;

  @override
  bool get requiresPhraseCards => false;

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  Future<void> _loadRound() async {
    _itemIndex = 0;
    _locked = false;
    _resultText = null;
    _audioNotice = null;
    _status = _BoardWordStatus.loading;
    _items = [];
    _controller.clear();

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadScrabbleSprintReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (item) =>
                item.word.trim().isNotEmpty && item.letters.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _BoardWordStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _BoardWordStatus.ready;
      });
      _prepareTurn();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _BoardWordStatus.unavailable;
        _items = [];
      });
    }
  }

  void _prepareTurn() {
    if (_items.isEmpty) return;
    final item = _items[_itemIndex];
    _roundStartedAt = DateTime.now();
    _controller.clear();
    setState(() {
      _locked = false;
      _resultText = null;
      _audioNotice = boardWordHasRealAudio(item.audioPath)
          ? null
          : l10nOf(context).boardWord081AudioMissing;
    });
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _BoardWordStatus.ready || _items.isEmpty) return;
    final path = _items[_itemIndex].audioPath?.trim();
    if (path == null || path.isEmpty || !boardWordHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).boardWord081AudioMissing;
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
        _audioNotice = l10nOf(context).boardWord081AudioMissing;
      });
    }
  }

  Future<void> _checkWord() async {
    if (_locked || _status != _BoardWordStatus.ready || _items.isEmpty) {
      return;
    }
    final answer = _controller.text.trim();
    if (answer.isEmpty) return;
    HapticFeedback.selectionClick();

    final item = _items[_itemIndex];
    final matched =
        _normalizeBoardWord(answer) == _normalizeBoardWord(item.word);
    final started = _roundStartedAt ?? startTime;
    await completeTurn(
      cardId: item.id,
      result: matched ? GameResult.correct : GameResult.incorrect,
      durationMs: started != null
          ? DateTime.now().difference(started).inMilliseconds
          : 0,
      feedback: turnFeedbackWithWord({
        'letters': item.letters,
        'target': item.word,
        'answer': answer,
      }, word: item.word, audioPath: item.audioPath),
      userAction: 'submit_word',
    );

    if (!mounted) return;
    setState(() {
      _locked = true;
      _resultText = matched
          ? l10nOf(context).boardWord081ScrabbleMatch
          : l10nOf(context).boardWord081ScrabbleMiss;
    });
  }

  Future<void> _continue() async {
    if (!_locked) return;
    if (_itemIndex >= _items.length - 1) {
      await finishGame();
      return;
    }
    setState(() {
      _itemIndex += 1;
    });
    _prepareTurn();
  }

  @override
  String? get appBarTitle => l10nOf(context).boardWord081ScrabbleTitle;

  @override
  String? get shellProgressLabel {
    if (_status != _BoardWordStatus.ready || _items.isEmpty) return null;
    return l10nOf(context).boardWord081Progress(_itemIndex + 1, _items.length);
  }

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
      case _BoardWordStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _BoardWordStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: ScrabbleSprintArenaGame.emptyKey,
            title: l10n.boardWord081UnderReview,
            whatHappened: l10n.boardWord081ScrabbleEmptyWhat,
            why: l10n.boardWord081ScrabbleEmptyWhy,
            whatToDo: l10n.boardWord081EmptyNext,
            actionLabel: l10n.boardWord081Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _BoardWordStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: ScrabbleSprintArenaGame.unavailableKey,
            whatHappened: l10n.boardWord081ScrabbleUnavailableWhat,
            why: l10n.boardWord081UnavailableWhy,
            whatToDo: l10n.boardWord081UnavailableNext,
            actionLabel: l10n.boardWord081Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _BoardWordStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_itemIndex];
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.boardWord081ScrabbleLettersLabel,
            style: ModernGriotTypography.labelLarge(context: context),
          ),
          SizedBox(height: 4.h),
          Text(
            item.letters,
            style: ModernGriotTypography.headlineSmall(context: context),
          ),
          if (item.hint != null) ...[
            SizedBox(height: 4.h),
            Text(
              item.hint!,
              style: ModernGriotTypography.bodyMedium(context: context),
            ),
          ],
          if (_audioNotice != null) ...[
            SizedBox(height: 8.h),
            Text(
              _audioNotice!,
              key: ScrabbleSprintArenaGame.audioMissingKey,
              style: ModernGriotTypography.bodySmall(context: context),
            ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: ScrabbleSprintArenaGame.playAudioKey,
              onPressed: _playCurrentAudio,
              icon: const Icon(Icons.volume_up_rounded),
              label: Text(l10n.boardWord081PlayAudio),
            ),
          ),
          TextField(
            key: ScrabbleSprintArenaGame.inputKey,
            controller: _controller,
            enabled: !_locked,
            decoration: InputDecoration(
              labelText: l10n.boardWord081ScrabbleInputLabel,
              border: const OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _checkWord(),
          ),
          SizedBox(height: 12.h),
          FilledButton(
            key: ScrabbleSprintArenaGame.checkKey,
            onPressed: _locked ? null : _checkWord,
            child: Text(l10n.boardWord081ScrabbleCheck),
          ),
          if (_resultText != null) ...[
            SizedBox(height: 8.h),
            Text(
              _resultText!,
              style: ModernGriotTypography.bodyMedium(context: context),
            ),
            SizedBox(height: 8.h),
            OutlinedButton(
              onPressed: _continue,
              child: Text(
                _itemIndex >= _items.length - 1
                    ? l10n.boardWord081Finish
                    : l10n.boardWord081NextBoard,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

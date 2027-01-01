import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/services/ai_gateway_client.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../models/game/game_session_model.dart';
import '../../utils/modern_griot_design_system.dart';
import 'base_game_screen.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kConversationRelayReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Conversation Relay may play. Other reviewed packs are ignored.
const Set<String> kConversationRelayItemKinds = {
  'conversation_relay',
  'conversation-relay',
  'relay',
  'relay_chain',
  'relay_prompt',
};

/// Asset folders that may hold reviewed Conversation Relay packs.
const List<String> kConversationRelayReviewedAssetFolders = [
  'assets/data/conversation_relay',
  'assets/data/conversation',
  'assets/data/relay',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed Conversation Relay prompt.
class ConversationRelayReviewedItem {
  const ConversationRelayReviewedItem({
    required this.id,
    required this.prompt,
    this.title,
    this.expectedResponse,
    this.culturalNote,
    this.audioPath,
  });

  final String id;
  final String prompt;
  final String? title;
  final String? expectedResponse;
  final String? culturalNote;
  final String? audioPath;
}

/// Outcome of a Conversation Relay turn check.
class ConversationRelayCheckResult {
  const ConversationRelayCheckResult.verified(this.partnerReply)
      : isAvailable = true;

  const ConversationRelayCheckResult.unavailable()
      : isAvailable = false,
        partnerReply = null;

  final bool isAvailable;
  final String? partnerReply;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool conversationRelayHasRealAudio(String? audioPath) {
  final resolved = resolveMediaUrl(audioPath);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> conversationRelayAssetCodes(String language) {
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

/// Parses reviewed Conversation Relay items. Unreviewed rows are skipped.
///
/// Does not invent prompts, expected replies, cultural notes, audio, or scores.
List<ConversationRelayReviewedItem> parseConversationRelayReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = conversationRelayAssetCodes(wanted).toSet();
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
  collect(decoded['relays']);
  collect(decoded['prompts']);
  collect(decoded['scenarios']);

  final items = <ConversationRelayReviewedItem>[];
  for (final row in rows) {
    final item = _itemFromReviewedRow(row, wanted: wanted, codes: codes);
    if (item != null) items.add(item);
  }
  return items;
}

ConversationRelayReviewedItem? _itemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ?? row['type'] as String? ?? '')
      .trim()
      .toLowerCase();
  if (!kConversationRelayItemKinds.contains(kind)) return null;

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(row, fallbackId: '${row['id'] ?? 'conversation_relay'}');
}

ConversationRelayReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final prompt = _firstNonEmpty([
    row['prompt'],
    row['text'],
    row['chain_prompt'],
    row['line'],
  ]);
  if (prompt == null) return null;

  return ConversationRelayReviewedItem(
    id: (row['id'] as String?)?.trim().isNotEmpty == true
        ? (row['id'] as String).trim()
        : fallbackId,
    prompt: prompt,
    title: _firstNonEmpty([row['title'], row['name']]),
    expectedResponse: _firstNonEmpty([
      row['expected_response'],
      row['expectedResponse'],
    ]),
    culturalNote: _firstNonEmpty([
      row['cultural_note'],
      row['culturalNote'],
    ]),
    audioPath: _recordingPathFromRow(row),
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
        kConversationRelayReviewedMarkers
            .contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kConversationRelayReviewedMarkers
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

/// Loads reviewed Conversation Relay packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json
/// ConversationRelay rows, fallback-tagged cards, universal-fallback,
/// language-words, and unreviewed availableCards are not read.
Future<List<ConversationRelayReviewedItem>> loadConversationRelayReviewedItems(
  String language,
) async {
  final items = <ConversationRelayReviewedItem>[];
  final codes = conversationRelayAssetCodes(language);
  for (final folder in kConversationRelayReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseConversationRelayReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

String? _partnerReplyFromGatewayContent(String content) {
  final trimmed = content.trim();
  if (trimmed.isEmpty) return null;
  try {
    final decoded = jsonDecode(trimmed);
    if (decoded is Map<String, dynamic>) {
      return _firstNonEmpty([
        decoded['reply'],
        decoded['partner_reply'],
        decoded['content'],
        decoded['text'],
        decoded['answer'],
      ]);
    }
  } catch (_) {
    return trimmed;
  }
  return trimmed;
}

/// Conversation Relay (F-080 / P-150).
///
/// Live play uses expert-reviewed Conversation Relay packs only. Unreviewed
/// game_content.json ConversationRelay rows, fallback-tagged cards,
/// universal-fallback, language-words, unreviewed availableCards, invented
/// greeting chains, invented partner replies, TTS-as-recording, and fake
/// partial scores are not shown. Classroom voice relay, audio-drama playback,
/// learner-model writeback, and under-18 gating stay remaining work.
class ConversationRelayGame extends BaseGameScreen {
  const ConversationRelayGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.reviewedItemsResolver,
    this.turnChecker,
    this.playItemAudio,
  });

  final Future<List<ConversationRelayReviewedItem>> Function(String language)?
      reviewedItemsResolver;
  final Future<ConversationRelayCheckResult> Function({
    required String language,
    required ConversationRelayReviewedItem item,
    required String userTurn,
  })? turnChecker;
  final Future<void> Function(String audioPath)? playItemAudio;

  static const Key emptyKey = ValueKey<String>('conversation-relay-empty');
  static const Key unavailableKey =
      ValueKey<String>('conversation-relay-unavailable');
  static const Key audioMissingKey =
      ValueKey<String>('conversation-relay-audio-missing');
  static const Key retryKey = ValueKey<String>('conversation-relay-retry');
  static const Key playAudioKey =
      ValueKey<String>('conversation-relay-play-audio');
  static const Key inputKey = ValueKey<String>('conversation-relay-input');
  static const Key sendKey = ValueKey<String>('conversation-relay-send');
  static const Key checkUnavailableKey =
      ValueKey<String>('conversation-relay-check-unavailable');

  @override
  GameType getGameType() => GameType.conversationRelay;

  @override
  ConsumerState<ConversationRelayGame> createState() =>
      _ConversationRelayGameState();
}

enum _ConversationRelayStatus { loading, empty, unavailable, ready }

class _ConversationRelayGameState
    extends BaseGameScreenState<ConversationRelayGame> {
  final List<Map<String, dynamic>> _history = [];
  final _controller = TextEditingController();
  List<ConversationRelayReviewedItem> _items = [];
  int _itemIndex = 0;
  _ConversationRelayStatus _status = _ConversationRelayStatus.loading;
  bool _waiting = false;
  String? _audioNotice;
  String? _checkNotice;
  AudioPlayer? _audioPlayer;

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
    _history.clear();
    _itemIndex = 0;
    _waiting = false;
    _audioNotice = null;
    _checkNotice = null;
    _status = _ConversationRelayStatus.loading;
    _items = [];

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadConversationRelayReviewedItems(widget.language);
      if (!mounted) return;
      final playable =
          reviewed.where((item) => item.prompt.trim().isNotEmpty).toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _ConversationRelayStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable;
        _status = _ConversationRelayStatus.ready;
      });
      _prepareTurn();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _ConversationRelayStatus.unavailable;
        _items = [];
      });
    }
  }

  void _prepareTurn() {
    if (_items.isEmpty) return;
    final item = _items[_itemIndex];
    _history.add({'type': 'system', 'text': item.prompt});
    setState(() {
      _checkNotice = null;
      _audioNotice = conversationRelayHasRealAudio(item.audioPath)
          ? null
          : l10nOf(context).conversationRelay080AudioMissing;
    });
  }

  Future<void> _playCurrentAudio() async {
    if (_status != _ConversationRelayStatus.ready || _items.isEmpty) return;
    final path = _items[_itemIndex].audioPath?.trim();
    if (path == null || path.isEmpty || !conversationRelayHasRealAudio(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).conversationRelay080AudioMissing;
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
        _audioNotice = l10nOf(context).conversationRelay080AudioMissing;
      });
    }
  }

  Future<ConversationRelayCheckResult> _checkTurn({
    required ConversationRelayReviewedItem item,
    required String userTurn,
  }) async {
    final custom = widget.turnChecker;
    if (custom != null) {
      return custom(
        language: widget.language,
        item: item,
        userTurn: userTurn,
      );
    }

    try {
      final gateway = AiGatewayClient(ref.read(client));
      final payload = <String, String>{
        'prompt': item.prompt,
        'learner_turn': userTurn,
        'target_language': widget.language,
      };
      final expected = item.expectedResponse;
      if (expected != null && expected.isNotEmpty) {
        payload['expected_response'] = expected;
      }
      final cultural = item.culturalNote;
      if (cultural != null && cultural.isNotEmpty) {
        payload['cultural_note'] = cultural;
      }
      final data = await gateway.completeChat(
        mode: AiGatewayClient.gatewayModeForPolie('conversation'),
        messages: [
          {'role': 'user', 'content': jsonEncode(payload)},
        ],
        languageCode: widget.language,
        maxTokens: 400,
      );
      final reply = _partnerReplyFromGatewayContent(gateway.extractContent(data));
      if (reply == null || reply.isEmpty) {
        return const ConversationRelayCheckResult.unavailable();
      }
      return ConversationRelayCheckResult.verified(reply);
    } catch (_) {
      return const ConversationRelayCheckResult.unavailable();
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty ||
        _waiting ||
        _status != _ConversationRelayStatus.ready ||
        _items.isEmpty) {
      return;
    }
    _controller.clear();
    HapticFeedback.lightImpact();
    setState(() {
      _waiting = true;
      _checkNotice = null;
      _history.add({'type': 'user', 'text': text});
    });

    final item = _items[_itemIndex];
    ConversationRelayCheckResult check;
    try {
      check = await _checkTurn(item: item, userTurn: text);
    } catch (_) {
      check = const ConversationRelayCheckResult.unavailable();
    }

    if (!mounted) return;
    final reply = check.partnerReply?.trim();
    if (!check.isAvailable || reply == null || reply.isEmpty) {
      setState(() {
        _waiting = false;
        if (_history.isNotEmpty && _history.last['type'] == 'user') {
          _history.removeLast();
        }
        if (_controller.text.isEmpty) {
          _controller.text = text;
          _controller.selection = TextSelection.collapsed(offset: text.length);
        }
        _checkNotice = l10nOf(context).conversationRelay080CheckUnavailable;
      });
      return;
    }

    setState(() {
      _history.add({'type': 'partner', 'text': reply});
    });

    // Keep input locked while saving so the same turn cannot be sent twice.
    await recordRoundTurn(
      index: _itemIndex,
      cardId: item.id,
      result: GameResult.correct,
      confidence: 1.0,
      feedback: turnFeedbackWithWord(
        {'prompt': item.prompt, 'partner_reply': reply},
        word: text,
      ),
      userAction: text,
    );
    if (!mounted) return;

    if (_itemIndex >= _items.length - 1) {
      await finishGame();
      return;
    }

    setState(() {
      _itemIndex++;
      _waiting = false;
    });
    _prepareTurn();
  }

  @override
  String? get appBarTitle => l10nOf(context).conversationRelay080Title;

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
      case _ConversationRelayStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _ConversationRelayStatus.empty:
        return _statusScaffold(
          child: LingEmptyState(
            key: ConversationRelayGame.emptyKey,
            title: l10n.conversationRelay080UnderReview,
            whatHappened: l10n.conversationRelay080EmptyWhat,
            why: l10n.conversationRelay080EmptyWhy,
            whatToDo: l10n.conversationRelay080EmptyNext,
            actionLabel: l10n.conversationRelay080Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _ConversationRelayStatus.unavailable:
        return _statusScaffold(
          child: LingErrorState(
            key: ConversationRelayGame.unavailableKey,
            whatHappened: l10n.conversationRelay080UnavailableWhat,
            why: l10n.conversationRelay080UnavailableWhy,
            whatToDo: l10n.conversationRelay080UnavailableNext,
            actionLabel: l10n.conversationRelay080Retry,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _loadRound,
          ),
        );
      case _ConversationRelayStatus.ready:
        break;
    }

    if (_items.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final item = _items[_itemIndex];
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(12.w),
          child: Text(
            l10n.conversationRelay080Title,
            style: ModernGriotTypography.titleMedium(context: context),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            l10n.conversationRelay080Progress(_itemIndex + 1, _items.length),
            style: ModernGriotTypography.labelLarge(context: context),
          ),
        ),
        if (item.title != null) ...[
          SizedBox(height: 4.h),
          Text(
            item.title!,
            style: ModernGriotTypography.labelMedium(context: context),
          ),
        ],
        if (_audioNotice != null) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            child: Text(
              _audioNotice!,
              key: ConversationRelayGame.audioMissingKey,
              style: ModernGriotTypography.bodySmall(context: context),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: ConversationRelayGame.playAudioKey,
            onPressed: _playCurrentAudio,
            icon: const Icon(Icons.volume_up_rounded),
            label: Text(l10n.conversationRelay080PlayAudio),
          ),
        ),
        if (_checkNotice != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            child: Semantics(
              liveRegion: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      size: 18, color: Color(0xFF8A5A00)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _checkNotice!,
                      key: ConversationRelayGame.checkUnavailableKey,
                      style: ModernGriotTypography.bodySmall(context: context),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: _history.length,
            itemBuilder: (context, i) {
              final e = _history[i];
              final isUser = e['type'] == 'user';
              final isSystem = e['type'] == 'system';
              return Align(
                alignment:
                    isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: EdgeInsets.only(bottom: 8.h),
                  padding: EdgeInsets.all(12.w),
                  constraints: BoxConstraints(maxWidth: 0.85.sw),
                  decoration: BoxDecoration(
                    color: isSystem
                        ? ModernGriotColors.primary.withValues(alpha: 0.08)
                        : isUser
                            ? cs.primaryContainer
                            : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(e['text'] as String? ?? ''),
                ),
              );
            },
          ),
        ),
        if (_waiting)
          const Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(),
          ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: ConversationRelayGame.inputKey,
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: l10n.conversationRelay080YourTurn,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                SizedBox(width: 8.w),
                IconButton.filled(
                  key: ConversationRelayGame.sendKey,
                  onPressed: _waiting ? null : _send,
                  tooltip: l10n.conversationRelay080Send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

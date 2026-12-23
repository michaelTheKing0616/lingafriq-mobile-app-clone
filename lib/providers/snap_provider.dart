import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/models/snap_models.dart';
import 'package:lingafriq/utils/api_identity.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

class SnapState {
  final bool loading;
  final List<SnapMessageModel> inbox;
  final List<SnapStoryModel> stories;
  final List<Map<String, dynamic>> streaks;
  final String? errorMessage;

  const SnapState({
    required this.loading,
    required this.inbox,
    required this.stories,
    required this.streaks,
    this.errorMessage,
  });

  factory SnapState.initial() =>
      const SnapState(loading: false, inbox: [], stories: [], streaks: [], errorMessage: null);

  SnapState copyWith({
    bool? loading,
    List<SnapMessageModel>? inbox,
    List<SnapStoryModel>? stories,
    List<Map<String, dynamic>>? streaks,
    String? errorMessage,
  }) {
    return SnapState(
      loading: loading ?? this.loading,
      inbox: inbox ?? this.inbox,
      stories: stories ?? this.stories,
      streaks: streaks ?? this.streaks,
      errorMessage: errorMessage,
    );
  }
}

class SnapNotifier extends Notifier<SnapState> {
  @override
  SnapState build() => SnapState.initial();

  Future<void> loadInbox() async {
    state = state.copyWith(loading: true, errorMessage: null);
    try {
      final res = await ApiService.get(ApiContract.url(ApiContract.snap.messages));
      final list = _requireList(res);
      state = state.copyWith(
        loading: false,
        inbox: list.map((e) => SnapMessageModel.fromJson(e)).toList(),
        errorMessage: null,
      );
    } catch (error) {
      logger.error('Failed loading snap inbox', tag: 'snap', error: error);
      state = state.copyWith(loading: false, errorMessage: 'Could not load snap inbox.');
    }
  }

  Future<void> loadStories() async {
    state = state.copyWith(loading: true, errorMessage: null);
    try {
      final res = await ApiService.get(ApiContract.url(ApiContract.snap.stories));
      final list = _requireList(res);
      state = state.copyWith(
        loading: false,
        stories: list.map((e) => SnapStoryModel.fromJson(e)).toList(),
        errorMessage: null,
      );
    } catch (error) {
      logger.error('Failed loading snap stories', tag: 'snap', error: error);
      state = state.copyWith(loading: false, errorMessage: 'Could not load stories.');
    }
  }

  Future<bool> sendSnap({
    required String recipientId,
    required String mediaUrl,
    String mediaType = 'image',
    String? caption,
  }) async {
    try {
      final res = await ApiService.post(
        ApiContract.url(ApiContract.snap.messages),
        data: {
          'recipient_id': recipientId,
          'media_url': mediaUrl,
          'media_type': mediaType,
          'caption': caption,
        },
      );
      if (!_isSuccessStatus(res.statusCode)) {
        throw Exception('Snap send was not accepted.');
      }
      final Map<String, dynamic>? created = _createdSnapMap(res.data);
      if (created == null) {
        throw Exception('Snap send did not return a stored snap.');
      }
      final SnapMessageModel createdMsg = SnapMessageModel.fromJson(created);
      if (createdMsg.id.isEmpty || createdMsg.id.startsWith('tmp_')) {
        throw Exception('Snap send did not return a stored snap.');
      }
      state = state.copyWith(
        inbox: [createdMsg, ...state.inbox.where((item) => item.id != createdMsg.id)],
        errorMessage: null,
      );
      return true;
    } catch (error) {
      logger.error('Failed sending snap', tag: 'snap', error: error);
      state = state.copyWith(
        inbox: state.inbox.where((item) => !item.id.startsWith('tmp_')).toList(),
        errorMessage: 'Could not send snap.',
      );
      return false;
    }
  }

  Future<void> loadStreaks() async {
    try {
      final res = await ApiService.get(ApiContract.url(ApiContract.snap.streaks));
      state = state.copyWith(streaks: _requireList(res), errorMessage: null);
    } catch (error) {
      logger.error('Failed loading streaks', tag: 'snap', error: error);
      state = state.copyWith(errorMessage: 'Could not load streaks.');
    }
  }

  Future<void> openMessage(String messageId) async {
    try {
      await ApiService.post(ApiContract.url(ApiContract.snap.openMessage(messageId)));
      state = state.copyWith(
        inbox: state.inbox
            .map((msg) => msg.id == messageId
                ? SnapMessageModel(
                    id: msg.id,
                    senderId: msg.senderId,
                    recipientId: msg.recipientId,
                    mediaUrl: msg.mediaUrl,
                    mediaType: msg.mediaType,
                    caption: msg.caption,
                    opened: true,
                  )
                : msg)
            .toList(),
      );
    } catch (error) {
      logger.error('Failed opening snap message', tag: 'snap', error: error);
    }
  }

  /// Posts a reply to a story via `POST /api/snap/stories/{id}/reply`.
  /// The server applies guardian DM rules. Returns false on failure.
  Future<bool> replyToStory({
    required String storyId,
    required String text,
  }) async {
    return _replyToSnapTarget(
      targetId: storyId,
      text: text,
      path: ApiContract.snap.replyStory(storyId),
      failureMessage: 'Could not send story reply.',
      logLabel: 'Failed sending snap story reply',
    );
  }

  /// Posts a reply to a snap message via `POST /api/snap/messages/{id}/reply`.
  /// Succeeds only after a 2xx. Returns false on failure.
  Future<bool> replyToMessage({
    required String messageId,
    required String text,
  }) async {
    return _replyToSnapTarget(
      targetId: messageId,
      text: text,
      path: ApiContract.snap.replyMessage(messageId),
      failureMessage: 'Could not send snap reply.',
      logLabel: 'Failed sending snap message reply',
    );
  }

  /// Toggles a like on a snap message via `POST /api/snap/messages/{id}/like`.
  /// Returns the stored `liked` value, and `like_count` only when present.
  Future<SnapLikeResult?> likeMessage(String messageId) async {
    return _likeSnapTarget(
      targetId: messageId,
      path: ApiContract.snap.likeMessage(messageId),
      logLabel: 'Failed liking snap message',
    );
  }

  /// Toggles a like on a story via `POST /api/snap/stories/{storyId}/like`.
  /// Returns the stored `liked` value, and `like_count` only when present.
  Future<SnapLikeResult?> likeStory(String storyId) async {
    return _likeSnapTarget(
      targetId: storyId,
      path: ApiContract.snap.likeStory(storyId),
      logLabel: 'Failed liking snap story',
    );
  }

  Future<bool> _replyToSnapTarget({
    required String targetId,
    required String text,
    required String path,
    required String failureMessage,
    required String logLabel,
  }) async {
    final String trimmed = text.trim();
    if (targetId.isEmpty || trimmed.isEmpty) return false;
    try {
      final Response<dynamic> res = await ApiService.post(
        ApiContract.url(path),
        data: <String, String>{
          'text': trimmed,
          'message': trimmed,
        },
      );
      if (!_isSuccessStatus(res.statusCode)) {
        throw Exception('Snap reply was not accepted.');
      }
      state = state.copyWith(errorMessage: null);
      return true;
    } catch (error) {
      logger.error(logLabel, tag: 'snap', error: error);
      state = state.copyWith(errorMessage: failureMessage);
      return false;
    }
  }

  Future<SnapLikeResult?> _likeSnapTarget({
    required String targetId,
    required String path,
    required String logLabel,
  }) async {
    if (targetId.isEmpty) return null;
    try {
      final Response<dynamic> res = await ApiService.post(ApiContract.url(path));
      if (!_isSuccessStatus(res.statusCode)) {
        throw Exception('Snap like was not accepted.');
      }
      final SnapLikeResult? stored = _readStoredLike(res.data);
      if (stored == null) {
        throw Exception('Snap like did not return a stored liked value.');
      }
      state = state.copyWith(errorMessage: null);
      return stored;
    } catch (error) {
      logger.error(logLabel, tag: 'snap', error: error);
      state = state.copyWith(errorMessage: 'Could not update this like.');
      return null;
    }
  }

  SnapLikeResult? _readStoredLike(dynamic raw) {
    final Map<String, dynamic> body = _extractMap(raw);
    if (body.isEmpty) return null;
    final Map<String, dynamic> nested = body['data'] is Map
        ? Map<String, dynamic>.from(body['data'] as Map)
        : const <String, dynamic>{};
    if (body['success'] == false || nested['success'] == false) {
      return null;
    }
    final bool? liked = _readStoredLiked(nested['liked'] ?? body['liked']);
    if (liked == null) return null;
    final bool hasLikeCount = nested.containsKey('like_count') ||
        nested.containsKey('likeCount') ||
        body.containsKey('like_count') ||
        body.containsKey('likeCount');
    final int? likeCount = hasLikeCount
        ? _readOptionalCount(
            nested['like_count'] ??
                nested['likeCount'] ??
                body['like_count'] ??
                body['likeCount'],
          )
        : null;
    return SnapLikeResult(liked: liked, likeCount: likeCount);
  }

  bool? _readStoredLiked(dynamic raw) {
    if (raw is bool) return raw;
    return null;
  }

  int? _readOptionalCount(dynamic raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return null;
  }

  Future<bool> replayMessage(String messageId) async {
    if (messageId.isEmpty) return false;
    try {
      await ApiService.post(ApiContract.url(ApiContract.snap.replayMessage(messageId)));
      state = state.copyWith(errorMessage: null);
      return true;
    } catch (error) {
      logger.error('Failed replaying snap message', tag: 'snap', error: error);
      state = state.copyWith(errorMessage: 'Could not replay this snap.');
      return false;
    }
  }

  Future<bool> deleteMessage(String messageId) async {
    if (messageId.isEmpty) return false;
    try {
      await ApiService.delete(ApiContract.url(ApiContract.snap.deleteMessage(messageId)));
      state = state.copyWith(
        inbox: state.inbox.where((SnapMessageModel msg) => msg.id != messageId).toList(),
        errorMessage: null,
      );
      return true;
    } catch (error) {
      logger.error('Failed deleting snap message', tag: 'snap', error: error);
      state = state.copyWith(errorMessage: 'Could not delete this snap.');
      return false;
    }
  }

  Future<bool> viewStory(String storyId) async {
    if (storyId.isEmpty) return false;
    try {
      await ApiService.post(ApiContract.url(ApiContract.snap.viewStory(storyId)));
      state = state.copyWith(errorMessage: null);
      return true;
    } catch (error) {
      logger.error('Failed recording snap story view', tag: 'snap', error: error);
      state = state.copyWith(errorMessage: 'Could not record this story view.');
      return false;
    }
  }

  Future<bool> deleteStory(String storyId) async {
    if (storyId.isEmpty) return false;
    try {
      await ApiService.delete(ApiContract.url(ApiContract.snap.deleteStory(storyId)));
      state = state.copyWith(
        stories: state.stories.where((SnapStoryModel story) => story.id != storyId).toList(),
        errorMessage: null,
      );
      return true;
    } catch (error) {
      logger.error('Failed deleting snap story', tag: 'snap', error: error);
      state = state.copyWith(errorMessage: 'Could not delete this story.');
      return false;
    }
  }

  bool _isSuccessStatus(int? statusCode) {
    return statusCode != null && statusCode >= 200 && statusCode < 300;
  }

  List<Map<String, dynamic>> _requireList(Response<dynamic> res) {
    if (!_isSuccessStatus(res.statusCode)) {
      throw Exception('Snap load was not successful.');
    }
    final List<Map<String, dynamic>>? list = _extractListOrNull(res.data);
    if (list == null) {
      throw Exception('Snap load returned a malformed body.');
    }
    return list;
  }

  List<Map<String, dynamic>>? _extractListOrNull(dynamic raw) {
    if (raw is List) {
      final List<Map<String, dynamic>> maps =
          raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      if (raw.isNotEmpty && maps.isEmpty) return null;
      return maps;
    }
    if (raw is Map && raw['data'] is List) {
      final List<dynamic> data = raw['data'] as List<dynamic>;
      final List<Map<String, dynamic>> maps =
          data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      if (data.isNotEmpty && maps.isEmpty) return null;
      return maps;
    }
    return null;
  }

  Map<String, dynamic> _extractMap(dynamic raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return const {};
  }

  Map<String, dynamic>? _createdSnapMap(dynamic raw) {
    final Map<String, dynamic> body = _extractMap(raw);
    if (body.isEmpty) return null;
    final dynamic data = body['data'];
    if (data is Map) {
      final Map<String, dynamic> created = Map<String, dynamic>.from(data);
      if (firstNonEmptyId(created, const ['_id', 'id']).isNotEmpty) {
        return created;
      }
    }
    if (firstNonEmptyId(body, const ['_id', 'id']).isNotEmpty) {
      return body;
    }
    return null;
  }
}

/// Stored like result from a snap like route. [likeCount] is null when the
/// server omitted `like_count`.
class SnapLikeResult {
  const SnapLikeResult({
    required this.liked,
    this.likeCount,
  });

  final bool liked;
  final int? likeCount;
}

final snapProvider = NotifierProvider<SnapNotifier, SnapState>(SnapNotifier.new);

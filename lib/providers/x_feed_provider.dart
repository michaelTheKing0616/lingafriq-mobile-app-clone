import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/models/feed_post_model.dart';
import 'package:lingafriq/models/feed_profile_model.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

const Object _kUnset = Object();

/// Feed / notifications / lists / profile state for the X-style module.
///
/// Loading flags are **split** so opening notifications does not flip timeline spinners.
/// Use [copyWith] — pass [_kUnset] for fields that should not change (via [identical] check).
class XFeedState {
  final bool timelineLoading;
  final bool notificationsLoading;
  final bool listsLoading;
  final bool profileLoading;
  final bool trendingLoading;
  final bool searchLoading;
  final bool detailLoading;

  final List<FeedPostModel> posts;
  final FeedPostModel? detailPost;
  final String? detailPostId;
  final List<Map<String, dynamic>> notifications;
  final List<Map<String, dynamic>> lists;
  final List<Map<String, dynamic>> trending;
  final FeedProfileModel? profile;

  /// Last GET /api/feed/explore/search request.
  final String searchActiveQuery;
  final String searchActiveType;
  final List<FeedPostModel> searchPosts;
  final List<Map<String, dynamic>> searchUsers;
  final List<Map<String, dynamic>> searchHashtags;

  final String? timelineError;
  final String? notificationsError;
  final String? listsError;
  final String? profileError;
  final String? searchError;
  final String? trendingError;
  final String? detailError;

  const XFeedState({
    required this.timelineLoading,
    required this.notificationsLoading,
    required this.listsLoading,
    required this.profileLoading,
    required this.trendingLoading,
    required this.searchLoading,
    required this.detailLoading,
    required this.posts,
    required this.notifications,
    required this.lists,
    required this.trending,
    required this.searchActiveQuery,
    required this.searchActiveType,
    required this.searchPosts,
    required this.searchUsers,
    required this.searchHashtags,
    this.detailPost,
    this.detailPostId,
    this.profile,
    this.timelineError,
    this.notificationsError,
    this.listsError,
    this.profileError,
    this.searchError,
    this.trendingError,
    this.detailError,
  });

  factory XFeedState.initial() => const XFeedState(
        timelineLoading: false,
        notificationsLoading: false,
        listsLoading: false,
        profileLoading: false,
        trendingLoading: false,
        searchLoading: false,
        detailLoading: false,
        posts: [],
        notifications: [],
        lists: [],
        trending: [],
        searchActiveQuery: '',
        searchActiveType: 'posts',
        searchPosts: [],
        searchUsers: [],
        searchHashtags: [],
        detailPost: null,
        detailPostId: null,
        profile: null,
        timelineError: null,
        notificationsError: null,
        listsError: null,
        profileError: null,
        searchError: null,
        trendingError: null,
        detailError: null,
      );

  XFeedState copyWith({
    bool? timelineLoading,
    bool? notificationsLoading,
    bool? listsLoading,
    bool? profileLoading,
    bool? trendingLoading,
    bool? searchLoading,
    bool? detailLoading,
    List<FeedPostModel>? posts,
    List<Map<String, dynamic>>? notifications,
    List<Map<String, dynamic>>? lists,
    List<Map<String, dynamic>>? trending,
    String? searchActiveQuery,
    String? searchActiveType,
    List<FeedPostModel>? searchPosts,
    List<Map<String, dynamic>>? searchUsers,
    List<Map<String, dynamic>>? searchHashtags,
    Object? detailPost = _kUnset,
    Object? detailPostId = _kUnset,
    FeedProfileModel? profile,
    Object? timelineError = _kUnset,
    Object? notificationsError = _kUnset,
    Object? listsError = _kUnset,
    Object? profileError = _kUnset,
    Object? searchError = _kUnset,
    Object? trendingError = _kUnset,
    Object? detailError = _kUnset,
  }) {
    String? pickStr(Object? v, String? current) {
      if (identical(v, _kUnset)) return current;
      return v as String?;
    }

    return XFeedState(
      timelineLoading: timelineLoading ?? this.timelineLoading,
      notificationsLoading: notificationsLoading ?? this.notificationsLoading,
      listsLoading: listsLoading ?? this.listsLoading,
      profileLoading: profileLoading ?? this.profileLoading,
      trendingLoading: trendingLoading ?? this.trendingLoading,
      searchLoading: searchLoading ?? this.searchLoading,
      detailLoading: detailLoading ?? this.detailLoading,
      posts: posts ?? this.posts,
      notifications: notifications ?? this.notifications,
      lists: lists ?? this.lists,
      trending: trending ?? this.trending,
      searchActiveQuery: searchActiveQuery ?? this.searchActiveQuery,
      searchActiveType: searchActiveType ?? this.searchActiveType,
      searchPosts: searchPosts ?? this.searchPosts,
      searchUsers: searchUsers ?? this.searchUsers,
      searchHashtags: searchHashtags ?? this.searchHashtags,
      detailPost: identical(detailPost, _kUnset)
          ? this.detailPost
          : detailPost as FeedPostModel?,
      detailPostId: pickStr(detailPostId, this.detailPostId),
      profile: profile ?? this.profile,
      timelineError: pickStr(timelineError, this.timelineError),
      notificationsError: pickStr(notificationsError, this.notificationsError),
      listsError: pickStr(listsError, this.listsError),
      profileError: pickStr(profileError, this.profileError),
      searchError: pickStr(searchError, this.searchError),
      trendingError: pickStr(trendingError, this.trendingError),
      detailError: pickStr(detailError, this.detailError),
    );
  }
}

class XFeedNotifier extends Notifier<XFeedState> {
  @override
  XFeedState build() => XFeedState.initial();

  /// Loads the main feed. When [languageCode] is set, the backend uses `mode: language`
  /// and filters by `language_code`. Otherwise [mode] is sent (`for_you`, `following`, etc.).
  Future<void> loadTimeline({String mode = 'for_you', String? languageCode}) async {
    state = state.copyWith(timelineLoading: true, timelineError: null);
    final lang = languageCode?.trim();
    final effectiveMode = (lang != null && lang.isNotEmpty) ? 'language' : mode;
    try {
      final response = await ApiService.get(
        ApiContract.url(ApiContract.feed.posts),
        queryParameters: {
          'mode': effectiveMode,
          'limit': 30,
          if (lang != null && lang.isNotEmpty) 'languageCode': lang,
        },
      );
      _ensureSuccess(response);
      final rows = _extractList(response.data);
      state = state.copyWith(
        timelineLoading: false,
        posts: rows.map((row) => FeedPostModel.fromJson(row)).toList(),
        timelineError: null,
      );
    } catch (error) {
      logger.error('Failed loading X feed timeline', tag: 'x-feed', error: error);
      state = state.copyWith(
        timelineLoading: false,
        timelineError: 'Could not load your timeline.',
      );
    }
  }

  /// GET `/api/feed/posts/:id` so cold-start detail does not depend on the timeline page.
  Future<void> loadPostById(String postId) async {
    final id = postId.trim();
    if (id.isEmpty) {
      state = state.copyWith(
        detailLoading: false,
        detailPostId: id,
        detailPost: null,
        detailError: 'Could not load this post.',
      );
      return;
    }

    state = state.copyWith(
      detailLoading: true,
      detailPostId: id,
      detailError: null,
    );
    try {
      final response = await ApiService.get(ApiContract.url(ApiContract.feed.post(id)));
      _ensureSuccess(response);
      final payload = _extractMap(response.data);
      final nested = payload['data'] is Map
          ? Map<String, dynamic>.from(payload['data'] as Map)
          : const <String, dynamic>{};
      final postMap = nested.isNotEmpty ? nested : payload;
      if (postMap.isEmpty) {
        throw const FormatException('Feed post payload is malformed');
      }
      final post = FeedPostModel.fromJson(postMap);
      if (post.id.isEmpty) {
        throw StateError('Feed post payload missing id');
      }
      state = state.copyWith(
        detailLoading: false,
        detailPost: post,
        detailPostId: id,
        detailError: null,
        posts: _upsertPost(state.posts, post),
      );
    } catch (error) {
      logger.error('Failed loading feed post by id', tag: 'x-feed', error: error);
      state = state.copyWith(
        detailLoading: false,
        detailError: 'Could not load this post.',
      );
    }
  }

  Future<bool> composePost({
    required String content,
    String type = 'text',
    String visibility = 'public',
    String? languageCode,
  }) async {
    final optimistic = FeedPostModel(
      id: 'tmp_${DateTime.now().millisecondsSinceEpoch}',
      authorId: 'me',
      content: content,
      type: type,
      createdAt: DateTime.now(),
      languageCode: languageCode,
    );
    state = state.copyWith(posts: [optimistic, ...state.posts], timelineError: null);
    try {
      final response = await ApiService.post(
        ApiContract.url(ApiContract.feed.posts),
        data: {
          'content': content,
          'type': type,
          'visibility': visibility,
          if (languageCode != null && languageCode.trim().isNotEmpty)
            'language_code': languageCode.trim(),
        },
      );
      final payload = _extractMap(response.data);
      final created = _extractMap(payload['data']);
      final createdPost = created.isNotEmpty ? FeedPostModel.fromJson(created) : optimistic;
      state = state.copyWith(
        posts: [
          createdPost,
          ...state.posts.where((p) => p.id != optimistic.id),
        ],
      );
      return true;
    } catch (error) {
      logger.error('Failed composing post', tag: 'x-feed', error: error);
      state = state.copyWith(
        posts: state.posts.where((p) => p.id != optimistic.id).toList(),
        timelineError: 'Could not publish your post.',
      );
      return false;
    }
  }

  Future<void> toggleLike(String postId) async {
    final before = _findPost(postId);
    if (before == null) return;
    final previous = before.storedLikeCount;
    if (previous != null) {
      _commitPost(before.copyWith(likeCount: previous + 1));
    }

    try {
      final response = await ApiService.post(ApiContract.url(ApiContract.feed.postLike(postId)));
      final payload = _extractMap(response.data);
      final data = _extractMap(payload['data']);
      final liked = data['liked'] == true;
      final apiCount = _readOptionalCount(data['like_count'] ?? data['likeCount']);
      _commitPost(
        _withLikeCount(
          before,
          _settledToggleCount(
            apiCount: apiCount,
            previous: previous,
            activated: liked,
          ),
        ),
      );
    } catch (error) {
      logger.error('Failed toggling like', tag: 'x-feed', error: error);
      _commitPost(before, timelineError: 'Could not update like.');
    }
  }

  Future<void> toggleRepost(String postId) async {
    final before = _findPost(postId);
    if (before == null) return;
    final previous = before.storedRepostCount;
    if (previous != null) {
      _commitPost(before.copyWith(repostCount: previous + 1));
    }

    try {
      final response = await ApiService.post(ApiContract.url(ApiContract.feed.postRepost(postId)));
      final payload = _extractMap(response.data);
      final data = _extractMap(payload['data']);
      final reposted = data['reposted'] == true;
      final apiCount = _readOptionalCount(data['repostCount'] ?? data['repost_count']);
      _commitPost(
        _withRepostCount(
          before,
          _settledToggleCount(
            apiCount: apiCount,
            previous: previous,
            activated: reposted,
          ),
        ),
      );
    } catch (error) {
      logger.error('Failed toggling repost', tag: 'x-feed', error: error);
      _commitPost(before, timelineError: 'Could not update repost.');
    }
  }

  /// POST `/api/feed/posts/:id/bookmark` — toggles the current user's bookmark.
  Future<void> toggleBookmark(String postId) async {
    final before = _findPost(postId);
    if (before == null) return;
    _commitPost(before.copyWith(isBookmarked: !before.isBookmarked));

    try {
      final response =
          await ApiService.post(ApiContract.url(ApiContract.feed.postBookmark(postId)));
      final payload = _extractMap(response.data);
      final data = _extractMap(payload['data']);
      final hasFlag = data.containsKey('bookmarked') ||
          data.containsKey('isBookmarked') ||
          data.containsKey('is_bookmarked');
      final bookmarked = hasFlag
          ? (data['bookmarked'] == true ||
              data['isBookmarked'] == true ||
              data['is_bookmarked'] == true)
          : !before.isBookmarked;
      _commitPost(before.copyWith(isBookmarked: bookmarked));
    } catch (error) {
      logger.error('Failed toggling bookmark', tag: 'x-feed', error: error);
      _commitPost(before, timelineError: 'Could not update bookmark.');
    }
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(notificationsLoading: true, notificationsError: null);
    try {
      final res = await ApiService.get(ApiContract.url(ApiContract.feed.notifications));
      _ensureSuccess(res);
      final rows = _extractList(res.data);
      state = state.copyWith(
        notificationsLoading: false,
        notifications: rows,
        notificationsError: null,
      );
    } catch (error) {
      logger.error('Failed loading feed notifications', tag: 'x-feed', error: error);
      state = state.copyWith(
        notificationsLoading: false,
        notificationsError: 'Could not load notifications.',
      );
    }
  }

  Future<void> loadLists() async {
    state = state.copyWith(listsLoading: true, listsError: null);
    try {
      final res = await ApiService.get(ApiContract.url(ApiContract.feed.lists));
      _ensureSuccess(res);
      final rows = _extractList(res.data);
      state = state.copyWith(
        listsLoading: false,
        lists: rows,
        listsError: null,
      );
    } catch (error) {
      logger.error('Failed loading feed lists', tag: 'x-feed', error: error);
      state = state.copyWith(
        listsLoading: false,
        listsError: 'Could not load lists.',
      );
    }
  }

  Future<void> loadTrending() async {
    state = state.copyWith(trendingLoading: true, trendingError: null);
    try {
      final res = await ApiService.get(ApiContract.url(ApiContract.feed.trending));
      _ensureSuccess(res);
      final rows = _extractList(res.data);
      state = state.copyWith(
        trendingLoading: false,
        trending: rows,
        trendingError: null,
      );
    } catch (error) {
      logger.error('Failed loading feed trending', tag: 'x-feed', error: error);
      state = state.copyWith(
        trendingLoading: false,
        trending: const [],
        trendingError: 'Could not load trending topics. Pull to retry.',
      );
    }
  }

  /// GET /api/feed/explore/search — [type]: `posts`, `users`, or `hashtags`.
  Future<void> loadFeedSearch({
    required String query,
    String type = 'posts',
  }) async {
    final q = query.trim();
    final t = type.trim().isEmpty ? 'posts' : type.trim();
    if (q.isEmpty) {
      state = state.copyWith(
        searchLoading: false,
        searchActiveQuery: '',
        searchActiveType: t,
        searchPosts: const [],
        searchUsers: const [],
        searchHashtags: const [],
        searchError: null,
      );
      return;
    }

    state = state.copyWith(
      searchLoading: true,
      searchError: null,
      searchActiveQuery: q,
      searchActiveType: t,
    );
    try {
      final res = await ApiService.get(
        ApiContract.url(ApiContract.feed.search),
        queryParameters: {'q': q, 'type': t},
      );
      _ensureSuccess(res);
      final rows = _extractList(res.data);
      if (t == 'users') {
        state = state.copyWith(
          searchLoading: false,
          searchError: null,
          searchUsers: rows,
          searchPosts: const [],
          searchHashtags: const [],
        );
      } else if (t == 'hashtags') {
        state = state.copyWith(
          searchLoading: false,
          searchError: null,
          searchHashtags: rows,
          searchPosts: const [],
          searchUsers: const [],
        );
      } else {
        state = state.copyWith(
          searchLoading: false,
          searchError: null,
          searchPosts: rows.map((row) => FeedPostModel.fromJson(row)).toList(),
          searchUsers: const [],
          searchHashtags: const [],
        );
      }
    } catch (error) {
      logger.error('Failed feed explore search', tag: 'x-feed', error: error);
      state = state.copyWith(
        searchLoading: false,
        searchError: 'Could not search.',
      );
    }
  }

  Future<void> loadProfile({String? userId}) async {
    state = state.copyWith(profileLoading: true, profileError: null);
    try {
      final path = userId == null || userId.isEmpty
          ? ApiContract.feed.profile
          : ApiContract.feed.profileByUser(userId);
      final res = await ApiService.get(ApiContract.url(path));
      _ensureSuccess(res);
      final map = _extractMap(res.data);
      if (map.isEmpty) {
        throw const FormatException('Feed profile payload is malformed');
      }
      final nested = map['data'];
      final profileMap = nested is Map
          ? Map<String, dynamic>.from(nested)
          : map;
      if (profileMap.isEmpty) {
        throw const FormatException('Feed profile payload is malformed');
      }
      state = state.copyWith(
        profileLoading: false,
        profile: FeedProfileModel.fromJson(profileMap),
        profileError: null,
      );
    } catch (error) {
      logger.error('Failed loading feed profile', tag: 'x-feed', error: error);
      state = state.copyWith(
        profileLoading: false,
        profileError: 'Could not load profile.',
      );
    }
  }

  Future<void> markNotificationRead(String id) async {
    final before = state.notifications;
    final optimistic = before
        .map((entry) => entry['_id']?.toString() == id ? {...entry, 'read': true} : entry)
        .toList();
    state = state.copyWith(notifications: optimistic);
    try {
      await ApiService.post(ApiContract.url(ApiContract.feed.notificationRead(id)));
    } catch (error) {
      logger.error('Failed marking notification as read', tag: 'x-feed', error: error);
      state = state.copyWith(
        notifications: before,
        notificationsError: 'Could not update notification.',
      );
    }
  }

  FeedPostModel? _findPost(String postId) {
    if (state.detailPost?.id == postId) return state.detailPost;
    final index = state.posts.indexWhere((p) => p.id == postId);
    if (index == -1) return null;
    return state.posts[index];
  }

  List<FeedPostModel> _upsertPost(List<FeedPostModel> posts, FeedPostModel post) {
    final index = posts.indexWhere((p) => p.id == post.id);
    if (index == -1) return [post, ...posts];
    final next = [...posts];
    next[index] = post;
    return next;
  }

  void _commitPost(FeedPostModel post, {String? timelineError}) {
    final inTimeline = state.posts.any((p) => p.id == post.id);
    state = state.copyWith(
      posts: inTimeline ? _upsertPost(state.posts, post) : state.posts,
      detailPost: state.detailPostId == post.id || state.detailPost?.id == post.id
          ? post
          : state.detailPost,
      timelineError: timelineError ?? state.timelineError,
    );
  }

  void _ensureSuccess(Response response) {
    final code = response.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      throw StateError('Feed request failed with status $code');
    }
  }

  List<Map<String, dynamic>> _extractList(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (raw is Map && raw['data'] is List) {
      return (raw['data'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    throw const FormatException('Feed payload is not a list');
  }

  Map<String, dynamic> _extractMap(dynamic raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return const {};
  }

  /// Missing or unreadable counts stay null. Stored 0 is kept.
  int? _readOptionalCount(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return int.tryParse(trimmed);
    }
    return null;
  }

  /// Prefer the API count, including a stored 0. If the API omitted the count,
  /// keep a missing previous count missing instead of writing 0.
  int? _settledToggleCount({
    required int? apiCount,
    required int? previous,
    required bool activated,
  }) {
    if (apiCount != null) return apiCount;
    if (previous == null) return null;
    if (activated) return previous + 1;
    return previous > 0 ? previous - 1 : 0;
  }

  FeedPostModel _withLikeCount(FeedPostModel post, int? count) {
    if (count == null) return post;
    return post.copyWith(likeCount: count);
  }

  FeedPostModel _withRepostCount(FeedPostModel post, int? count) {
    if (count == null) return post;
    return post.copyWith(repostCount: count);
  }
}

final xFeedProvider = NotifierProvider<XFeedNotifier, XFeedState>(XFeedNotifier.new);

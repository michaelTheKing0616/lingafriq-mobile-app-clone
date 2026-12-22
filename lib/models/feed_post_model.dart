import 'package:lingafriq/utils/api_identity.dart';

/// Normalized feed post for the X-style community timeline.
class FeedPostModel {
  final String id;
  final String authorId;
  final String content;
  final String type;
  final int? _likeCount;
  final int? _replyCount;
  final int? _repostCount;
  final int? _viewCount;
  final DateTime? createdAt;

  /// Populated when `author_id` is expanded by the API; otherwise null.
  final String? authorDisplayName;
  final String? authorUsername;

  final String? languageCode;
  final List<String> mediaUrls;
  final String? audioUrl;
  final bool isBookmarked;

  /// Missing engagement counts stay null. Pass a stored 0 to keep a zero count.
  const FeedPostModel({
    required this.id,
    required this.authorId,
    required this.content,
    required this.type,
    this._likeCount,
    this._replyCount,
    this._repostCount,
    this._viewCount,
    this.createdAt,
    this.authorDisplayName,
    this.authorUsername,
    this.languageCode,
    this.mediaUrls = const [],
    this.audioUrl,
    this.isBookmarked = false,
  });

  /// Stored like count, or 0 when the payload omitted the field.
  ///
  /// UI must use [storedLikeCount] so a missing count stays unlabeled.
  int get likeCount => _likeCount ?? 0;

  /// Stored reply count, or 0 when the payload omitted the field.
  int get replyCount => _replyCount ?? 0;

  /// Stored repost count, or 0 when the payload omitted the field.
  int get repostCount => _repostCount ?? 0;

  /// Stored view count, or 0 when the payload omitted the field.
  int get viewCount => _viewCount ?? 0;

  int? get storedLikeCount => _likeCount;
  int? get storedReplyCount => _replyCount;
  int? get storedRepostCount => _repostCount;
  int? get storedViewCount => _viewCount;

  /// Stored display name or username only. Empty when neither is stored.
  String get displayName {
    if (authorDisplayName != null && authorDisplayName!.trim().isNotEmpty) {
      return authorDisplayName!.trim();
    }
    final u = authorUsername?.trim();
    if (u != null && u.isNotEmpty) return u;
    return '';
  }

  bool get hasStoredAuthorLabel => displayName.isNotEmpty;

  String get handle {
    final u = authorUsername?.trim();
    if (u != null && u.isNotEmpty) return '@$u';
    return '';
  }

  /// Stored language label. Empty when no language code is stored.
  String get languageChipLabel {
    final c = languageCode?.trim();
    if (c == null || c.isEmpty) return '';
    if (c.length == 1) return c.toUpperCase();
    return '${c[0].toUpperCase()}${c.substring(1)}';
  }

  bool get hasStoredLanguage => languageChipLabel.isNotEmpty;

  bool get hasAudio =>
      (audioUrl != null && audioUrl!.trim().isNotEmpty) || type == 'audio';

  bool get hasImage =>
      mediaUrls.isNotEmpty || type == 'image' || type == 'video';

  static String? _storedText(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _readOptionalCount(dynamic value) {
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

  factory FeedPostModel.fromJson(Map<String, dynamic> json) {
    bool readBool(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      if (value is String) {
        final normalized = value.trim().toLowerCase();
        return normalized == 'true' || normalized == '1';
      }
      return false;
    }

    final rawAuthor = json['author_id'] ?? json['authorId'];
    String authorId = '';
    String? authorDisplayName;
    String? authorUsername;
    if (rawAuthor is Map) {
      final m = Map<String, dynamic>.from(rawAuthor);
      authorId = firstNonEmptyId(m, const ['_id', 'id']);
      authorUsername = _storedText(m['username']);
      final storedDisplay = _storedText(
        m['display_name'] ?? m['displayName'] ?? m['name'],
      );
      final fn = (m['first_name'] ?? m['firstName'] ?? '').toString().trim();
      final ln = (m['last_name'] ?? m['lastName'] ?? '').toString().trim();
      final combined = ('$fn $ln').trim();
      authorDisplayName = storedDisplay ?? (combined.isNotEmpty ? combined : null);
    } else {
      authorId = normalizeApiId(rawAuthor);
      authorUsername = _storedText(
        json['author_username'] ?? json['authorUsername'] ?? json['username'],
      );
      authorDisplayName = _storedText(
        json['author_display_name'] ??
            json['authorDisplayName'] ??
            json['display_name'] ??
            json['displayName'],
      );
    }

    final media = <String>[];
    final rawMedia = json['media_urls'] ?? json['mediaUrls'];
    if (rawMedia is List) {
      for (final e in rawMedia) {
        if (e != null) media.add(e.toString());
      }
    }

    final audioRaw = json['audio_url'] ?? json['audioUrl'];
    final audioUrl = audioRaw != null && audioRaw.toString().trim().isNotEmpty
        ? audioRaw.toString().trim()
        : null;

    final langRaw = json['language_code'] ?? json['languageCode'];
    final languageCode =
        langRaw != null && langRaw.toString().trim().isNotEmpty ? langRaw.toString().trim() : null;

    return FeedPostModel(
      id: firstNonEmptyId(json, const ['_id', 'id']),
      authorId: authorId,
      content: (json['content'] ?? '').toString(),
      type: (json['type'] ?? 'text').toString(),
      likeCount: _readOptionalCount(json['like_count'] ?? json['likeCount']),
      replyCount: _readOptionalCount(json['reply_count'] ?? json['replyCount']),
      repostCount: _readOptionalCount(json['repost_count'] ?? json['repostCount']),
      viewCount: _readOptionalCount(json['view_count'] ?? json['viewCount']),
      createdAt: DateTime.tryParse((json['created_at'] ?? json['createdAt'] ?? '').toString()),
      authorDisplayName: authorDisplayName,
      authorUsername: authorUsername,
      languageCode: languageCode,
      mediaUrls: media,
      audioUrl: audioUrl,
      isBookmarked: readBool(
        json['bookmarked'] ?? json['is_bookmarked'] ?? json['isBookmarked'],
      ),
    );
  }

  FeedPostModel copyWith({
    String? id,
    String? authorId,
    String? content,
    String? type,
    int? likeCount,
    int? replyCount,
    int? repostCount,
    int? viewCount,
    DateTime? createdAt,
    String? authorDisplayName,
    String? authorUsername,
    String? languageCode,
    List<String>? mediaUrls,
    String? audioUrl,
    bool? isBookmarked,
  }) {
    return FeedPostModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      content: content ?? this.content,
      type: type ?? this.type,
      likeCount: likeCount ?? storedLikeCount,
      replyCount: replyCount ?? storedReplyCount,
      repostCount: repostCount ?? storedRepostCount,
      viewCount: viewCount ?? storedViewCount,
      createdAt: createdAt ?? this.createdAt,
      authorDisplayName: authorDisplayName ?? this.authorDisplayName,
      authorUsername: authorUsername ?? this.authorUsername,
      languageCode: languageCode ?? this.languageCode,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      audioUrl: audioUrl ?? this.audioUrl,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

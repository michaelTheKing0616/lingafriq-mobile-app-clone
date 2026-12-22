import 'package:lingafriq/utils/api_identity.dart';

class FeedProfileModel {
  final String userId;
  final String username;
  final String displayName;
  /// Public handle (same as `global_id` / accounts handle) when provided by feed API.
  final String? globalId;
  final int? postsCount;
  final int? followersCount;
  final int? followingCount;
  final int unreadNotifications;

  const FeedProfileModel({
    required this.userId,
    required this.username,
    required this.displayName,
    this.globalId,
    this.postsCount,
    this.followersCount,
    this.followingCount,
    required this.unreadNotifications,
  });

  /// Stored display name, otherwise stored username. Empty when neither is stored.
  String get storedLabel {
    final name = displayName.trim();
    if (name.isNotEmpty) return name;
    return username.trim();
  }

  String get storedHandle {
    final gid = globalId?.trim() ?? '';
    if (gid.isNotEmpty) return '@$gid';
    final handle = username.trim();
    if (handle.isNotEmpty) return '@$handle';
    return '';
  }

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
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

  factory FeedProfileModel.fromJson(Map<String, dynamic> json) {
    final first = (json['first_name'] ?? json['firstName'] ?? '').toString().trim();
    final last = (json['last_name'] ?? json['lastName'] ?? '').toString().trim();
    final display = (json['display_name'] ?? json['displayName'] ?? '').toString().trim();
    final gid = json['global_id'] ?? json['globalId'] ?? json['handle'];
    return FeedProfileModel(
      userId: firstNonEmptyId(json, const ['user_id', '_id', 'id']),
      username: (json['username'] ?? '').toString().trim(),
      displayName: display.isNotEmpty ? display : ('$first $last').trim(),
      globalId: gid != null && gid.toString().trim().isNotEmpty ? gid.toString().trim() : null,
      postsCount: _readOptionalCount(json['posts_count'] ?? json['postsCount']),
      followersCount: _readOptionalCount(json['followers_count'] ?? json['followersCount']),
      followingCount: _readOptionalCount(json['following_count'] ?? json['followingCount']),
      unreadNotifications: _readInt(json['unread_notifications']),
    );
  }
}

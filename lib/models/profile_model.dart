// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

import 'package:lingafriq/config/api_contract.dart';

class ProfileModel {
  final int id;
  final String email;
  final String username;
  final String first_name;
  final String last_name;
  final bool is_current_user;
  final int? rank;
  final String nationality;
  final bool agree_to_privacy_terms;
  final String? avatar;
  final int? completed_point;
  final String? global_id; // User's unique handle/identifier
  final String? level; // User's learning level (A0, A1, A2, etc.)
  final String? learningLanguage; // Currently learning language code
  final int? streak;
  final bool emailVerified; // Email verification status
  /// Set when loading own profile (`is_current_user`); used for staff-only UI.
  final bool isAdmin;
  final bool isStaff;

  ProfileModel({
    required this.id,
    required this.email,
    required this.username,
    required this.first_name,
    required this.last_name,
    required this.is_current_user,
    required this.rank,
    required this.nationality,
    required this.agree_to_privacy_terms,
    required this.avatar,
    required this.completed_point,
    this.global_id,
    this.level,
    this.learningLanguage,
    this.streak,
    this.emailVerified = true, // Default to true for backward compatibility
    this.isAdmin = false,
    this.isStaff = false,
  });

  /// Moderation / internal tools (backend: `requireAdminOrStaff`).
  bool get isStaffOrAdmin => isAdmin || isStaff;

  ProfileModel copyWith({
    int? id,
    String? email,
    String? username,
    String? first_name,
    String? last_name,
    bool? is_current_user,
    int? rank,
    String? nationality,
    bool? agree_to_privacy_terms,
    String? avatar,
    int? completed_point,
    String? global_id,
    String? level,
    String? learningLanguage,
    int? streak,
    bool? emailVerified,
    bool? isAdmin,
    bool? isStaff,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      first_name: first_name ?? this.first_name,
      last_name: last_name ?? this.last_name,
      is_current_user: is_current_user ?? this.is_current_user,
      rank: rank ?? this.rank,
      nationality: nationality ?? this.nationality,
      agree_to_privacy_terms: agree_to_privacy_terms ?? this.agree_to_privacy_terms,
      avatar: avatar ?? this.avatar,
      completed_point: completed_point ?? this.completed_point,
      global_id: global_id ?? this.global_id,
      level: level ?? this.level,
      learningLanguage: learningLanguage ?? this.learningLanguage,
      streak: streak ?? this.streak,
      emailVerified: emailVerified ?? this.emailVerified,
      isAdmin: isAdmin ?? this.isAdmin,
      isStaff: isStaff ?? this.isStaff,
    );
  }

  Map<String, dynamic> toMap() {
    final result = <String, dynamic>{};

    result.addAll({'id': id});
    result.addAll({'email': email});
    result.addAll({'username': username});
    result.addAll({'first_name': first_name});
    result.addAll({'last_name': last_name});
    result.addAll({'is_current_user': is_current_user});
    if (rank != null) {
      result.addAll({'rank': rank});
    }
    result.addAll({'nationality': nationality});
    result.addAll({'agree_to_privacy_terms': agree_to_privacy_terms});
    if (avatar != null) {
      result.addAll({'avatar': avatar});
    }
    if (completed_point != null) {
      result.addAll({'completed_point': completed_point});
    }
    if (global_id != null) {
      result.addAll({'global_id': global_id});
    }
    if (level != null) {
      result.addAll({'level': level});
    }
    if (learningLanguage != null) {
      result.addAll({'learning_language': learningLanguage});
    }
    if (streak != null) {
      result.addAll({'streak': streak});
    }
    result.addAll({'emailVerified': emailVerified});
    result.addAll({'is_admin': isAdmin, 'is_staff': isStaff});

    return result;
  }

  static bool _parseBool(dynamic v) {
    if (v == true) return true;
    if (v == false) return false;
    if (v is String) return v.toLowerCase() == 'true' || v == '1';
    return false;
  }

  /// Stored integer, including a stored 0. Omitted, null, or blank stays missing.
  static int? storedProfileInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final String trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return num.parse(trimmed).toInt();
    }
    return null;
  }

  /// Stored rank, including a stored 0. Omitted, null, or blank stays missing.
  static int? storedProfileRank(dynamic rank) => storedProfileInt(rank);

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id']?.toInt() ?? 0,
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      first_name: map['first_name'] ?? '',
      last_name: map['last_name'] ?? '',
      is_current_user: map['is_current_user'] ?? false,
      rank: storedProfileRank(map['rank']),
      nationality: map['nationality'] ?? '',
      agree_to_privacy_terms: map['agree_to_privacy_terms'] ?? false,
      avatar: map['avatar'] ?? map['avater'],
      global_id: map['global_id']?.toString() ?? map['handle']?.toString(),
      level: map['level']?.toString(),
      learningLanguage: map['learning_language']?.toString() ?? map['learningLanguage']?.toString(),
      completed_point: storedProfileInt(map['completed_point']),
      streak: storedProfileInt(map['streak']),
      emailVerified: map['emailVerified'] ?? map['email_verified'] ?? true, // Default to true for backward compatibility
      isAdmin: _parseBool(map['is_admin']),
      isStaff: _parseBool(map['is_staff']),
    );
  }

  String toJson() => json.encode(toMap());

  factory ProfileModel.fromJson(String source) => ProfileModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ProfileModel(id: $id, email: $email, username: $username, first_name: $first_name, last_name: $last_name, is_current_user: $is_current_user, rank: $rank, nationality: $nationality, agree_to_privacy_terms: $agree_to_privacy_terms, avatar: $avatar, completed_point: $completed_point)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProfileModel &&
        other.id == id &&
        // other.email == email &&
        other.username == username;
    //  &&
    // other.first_name == first_name &&
    // other.last_name == last_name &&
    // other.is_current_user == is_current_user &&
    // other.rank == rank &&
    // other.nationality == nationality &&
    // other.agree_to_privacy_terms == agree_to_privacy_terms &&
    // other.avatar == avatar &&
    // other.completed_point == completed_point;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        // email.hashCode ^
        username.hashCode;
    //  ^
    // first_name.hashCode ^
    // last_name.hashCode ^
    // is_current_user.hashCode ^
    // rank.hashCode ^
    // nationality.hashCode ^
    // agree_to_privacy_terms.hashCode ^
    // avatar.hashCode ^
    // completed_point.hashCode;
  }

  String get fullName => "$first_name $last_name";

  /// Rewrites an http avatar onto the current API host.
  String get avatarUrl {
    final a = avatar;
    if (a == null || a.isEmpty) return '';
    final parsed = Uri.tryParse(a);
    if (parsed == null || parsed.scheme != 'http' || parsed.host.isEmpty) return a;
    final base = Uri.parse(ApiContract.baseUrl);
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: parsed.path,
      query: parsed.query.isEmpty ? null : parsed.query,
    ).toString();
  }
}

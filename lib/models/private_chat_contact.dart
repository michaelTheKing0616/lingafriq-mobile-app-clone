import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/services/chat/dm_safety_policy.dart';

class PrivateChatContact {
  final int id;
  final String username;
  final String? globalId;
  final String? email;
  final String? avatarUrl;
  final String? language;
  final DmAgeBand ageBand;

  const PrivateChatContact({
    required this.id,
    required this.username,
    this.globalId,
    this.email,
    this.avatarUrl,
    this.language,
    this.ageBand = DmAgeBand.unknown,
  });

  /// Stored private-chat display name. Missing or blank stays empty.
  /// Prefers a stored username, then a stored first name, then a stored name.
  static String storedName({
    Object? username,
    Object? firstName,
    Object? lastName,
    Object? name,
  }) {
    final String? storedUsername = _storedNonEmpty(username);
    if (storedUsername != null) return storedUsername;
    final String? storedFirst = _storedNonEmpty(firstName);
    if (storedFirst != null) {
      final String? storedLast = _storedNonEmpty(lastName);
      return storedLast == null ? storedFirst : '$storedFirst $storedLast';
    }
    return _storedNonEmpty(name) ?? '';
  }

  static String? _storedNonEmpty(Object? raw) {
    final String value = raw?.toString().trim() ?? '';
    if (value.isEmpty || value == 'null') return null;
    return value;
  }

  factory PrivateChatContact.fromProfile(ProfileModel profile) {
    return PrivateChatContact(
      id: profile.id,
      username: storedName(
        username: profile.username,
        firstName: profile.first_name,
        lastName: profile.last_name,
      ),
      globalId: profile.global_id,
      email: profile.email,
      avatarUrl: profile.avatar,
      language: profile.nationality,
    );
  }

  factory PrivateChatContact.fromOnlineMap(Map<String, dynamic> data) {
    final rawId = data['userId']?.toString() ?? data['id']?.toString() ?? '';
    return PrivateChatContact(
      id: int.tryParse(rawId) ?? -1,
      username: storedName(
        username: data['username'],
        firstName: data['first_name'] ?? data['firstName'],
        lastName: data['last_name'] ?? data['lastName'],
        name: data['name'],
      ),
      globalId: data['global_id']?.toString() ?? data['globalId']?.toString(),
      email: data['email']?.toString(),
      ageBand: dmAgeBandFromMap(data),
    );
  }
}


/// Language Village (Voice Room) model
class LanguageVillage {
  final String id;
  final String name;
  final String language;
  final String description;
  final int? currentParticipants;
  final int? maxParticipants;
  final bool isActive;
  final DateTime? lastActivity;
  final String? hostId;
  final List<String> rules; // Village rules

  LanguageVillage({
    required this.id,
    required this.name,
    required this.language,
    required this.description,
    this.currentParticipants,
    this.maxParticipants,
    this.isActive = true,
    this.lastActivity,
    this.hostId,
    this.rules = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'language': language,
    'description': description,
    if (currentParticipants != null) 'currentParticipants': currentParticipants,
    if (maxParticipants != null) 'maxParticipants': maxParticipants,
    'isActive': isActive,
    'lastActivity': lastActivity?.toIso8601String(),
    'hostId': hostId,
    'rules': rules,
  };

  factory LanguageVillage.fromJson(Map<String, dynamic> json) =>
      LanguageVillage(
        id: json['id'] as String,
        name: json['name'] as String,
        language: json['language'] as String,
        description: json['description'] as String,
        currentParticipants: _parseStoredInt(
          json['currentParticipants'] ?? json['current_participants'],
        ),
        maxParticipants: _parseStoredInt(
          json['maxParticipants'] ?? json['max_participants'],
        ),
        isActive: json['isActive'] as bool? ?? true,
        lastActivity: json['lastActivity'] != null
            ? DateTime.parse(json['lastActivity'] as String)
            : null,
        hostId: json['hostId'] as String?,
        rules:
            (json['rules'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );
}

int? _parseStoredInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

/// Village participant
class VillageParticipant {
  final String userId;
  final String username;
  final String? avatar;
  final bool isHost;
  final bool isSpeaking;
  final DateTime joinedAt;

  VillageParticipant({
    required this.userId,
    required this.username,
    this.avatar,
    this.isHost = false,
    this.isSpeaking = false,
    required this.joinedAt,
  });
}

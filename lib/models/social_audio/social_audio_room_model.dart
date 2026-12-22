/// Social Audio Room Model - Spaces-like room for language practice
class SocialAudioRoom {
  final String id;
  final String name;
  final String description;
  final String language;
  final String? hostId;
  final String? hostName;
  final String? hostAvatar;
  final RoomType type;
  final RoomStatus status;
  final int currentParticipants;
  final int maxParticipants;
  final bool hasStoredType;
  final bool hasStoredStatus;
  final bool hasStoredCurrentParticipants;
  final bool hasStoredMaxParticipants;
  final List<String> speakerIds;
  final List<String> listenerIds;
  final DateTime createdAt;
  final DateTime? scheduledStartTime;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final Map<String, dynamic> metadata;
  final bool isPrivate;
  final List<String> tags;
  final String? coverImageUrl;
  final int? durationMinutes;
  final String? practiceTopic;
  final String? cefrLevel;
  final bool dropIn;
  final String? circleId;
  final bool aiFacilitatorEnabled;
  final bool aiFacilitatorMuted;
  final String? sourceKind;

  SocialAudioRoom({
    required this.id,
    required this.name,
    required this.description,
    required this.language,
    this.hostId,
    this.hostName,
    this.hostAvatar,
    required this.type,
    required this.status,
    this.currentParticipants = 0,
    this.maxParticipants = 50,
    this.hasStoredType = true,
    this.hasStoredStatus = true,
    this.hasStoredCurrentParticipants = true,
    this.hasStoredMaxParticipants = true,
    this.speakerIds = const [],
    this.listenerIds = const [],
    required this.createdAt,
    this.scheduledStartTime,
    this.startedAt,
    this.endedAt,
    this.metadata = const {},
    this.isPrivate = false,
    this.tags = const [],
    this.coverImageUrl,
    this.durationMinutes,
    this.practiceTopic,
    this.cefrLevel,
    this.dropIn = false,
    this.circleId,
    this.aiFacilitatorEnabled = false,
    this.aiFacilitatorMuted = false,
    this.sourceKind,
  });

  bool get isLive => hasStoredStatus && status == RoomStatus.live;
  bool get isScheduled => hasStoredStatus && status == RoomStatus.scheduled;
  bool get isEnded => hasStoredStatus && status == RoomStatus.ended;
  bool get hasSpace => currentParticipants < maxParticipants;
  bool get isFull => currentParticipants >= maxParticipants;
  bool get isPracticeRoom =>
      sourceKind == 'practice_room' || (practiceTopic != null && practiceTopic!.isNotEmpty);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'language': language,
        'host_id': hostId,
        'host_name': hostName,
        'host_avatar': hostAvatar,
        if (hasStoredType) 'type': type.name,
        if (hasStoredStatus) 'status': status.name,
        if (hasStoredCurrentParticipants)
          'current_participants': currentParticipants,
        if (hasStoredMaxParticipants) 'max_participants': maxParticipants,
        'speaker_ids': speakerIds,
        'listener_ids': listenerIds,
        'created_at': createdAt.toIso8601String(),
        'scheduled_start_time': scheduledStartTime?.toIso8601String(),
        'started_at': startedAt?.toIso8601String(),
        'ended_at': endedAt?.toIso8601String(),
        'metadata': metadata,
        'is_private': isPrivate,
        'tags': tags,
        'cover_image_url': coverImageUrl,
        'duration_minutes': durationMinutes,
        'practice_topic': practiceTopic,
        'cefr_level': cefrLevel,
        'drop_in': dropIn,
        'circle_id': circleId,
        'ai_facilitator_enabled': aiFacilitatorEnabled,
        'ai_facilitator_muted': aiFacilitatorMuted,
        'source_kind': sourceKind,
      };

  factory SocialAudioRoom.fromJson(Map<String, dynamic> json) {
    final RoomType? storedType = _parseRoomType(json['type']);
    final RoomStatus? storedStatus = _parseRoomStatus(json['status']);
    final int? storedCurrent = _parseStoredInt(
      json['current_participants'] ?? json['currentParticipants'],
    );
    final int? storedMax = _parseStoredInt(
      json['max_participants'] ?? json['maxParticipants'],
    );
    return SocialAudioRoom(
        id: _readString(json['id']) ?? '',
        name: _readString(json['name']) ?? '',
        description: _readString(json['description']) ?? '',
        language: _readString(json['language']) ?? '',
        hostId: _readString(json['host_id'] ?? json['hostId']),
        hostName: _readString(json['host_name'] ?? json['hostName']),
        hostAvatar: _readString(json['host_avatar'] ?? json['hostAvatar']),
        type: storedType ?? RoomType.practice,
        status: storedStatus ?? RoomStatus.scheduled,
        hasStoredType: storedType != null,
        hasStoredStatus: storedStatus != null,
        currentParticipants: storedCurrent ?? 0,
        maxParticipants: storedMax ?? 50,
        hasStoredCurrentParticipants: storedCurrent != null,
        hasStoredMaxParticipants: storedMax != null,
        speakerIds: (json['speaker_ids'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        listenerIds: (json['listener_ids'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        createdAt: DateTime.tryParse(
              _readString(json['created_at'] ?? json['createdAt']) ?? '',
            ) ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        scheduledStartTime: DateTime.tryParse(
          _readString(json['scheduled_start_time'] ?? json['scheduledStartTime']) ??
              '',
        ),
        startedAt: DateTime.tryParse(
          _readString(json['started_at'] ?? json['startedAt']) ?? '',
        ),
        endedAt: DateTime.tryParse(
          _readString(json['ended_at'] ?? json['endedAt']) ?? '',
        ),
        metadata: json['metadata'] as Map<String, dynamic>? ?? {},
        isPrivate: json['is_private'] as bool? ?? false,
        tags: (json['tags'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        coverImageUrl: json['cover_image_url'] as String?,
        durationMinutes: json['duration_minutes'] as int? ?? json['durationMinutes'] as int?,
        practiceTopic: json['practice_topic'] as String? ?? json['practiceTopic'] as String?,
        cefrLevel: json['cefr_level'] as String? ?? json['cefrLevel'] as String?,
        dropIn: json['drop_in'] as bool? ?? json['dropIn'] as bool? ?? false,
        circleId: json['circle_id'] as String? ?? json['circleId'] as String?,
        aiFacilitatorEnabled: json['ai_facilitator_enabled'] as bool? ??
            json['aiFacilitatorEnabled'] as bool? ??
            false,
        aiFacilitatorMuted: json['ai_facilitator_muted'] as bool? ??
            json['aiFacilitatorMuted'] as bool? ??
            false,
        sourceKind: json['source_kind'] as String? ?? json['sourceKind'] as String?,
      );
  }

  SocialAudioRoom copyWith({
    String? id,
    String? name,
    String? description,
    String? language,
    String? hostId,
    String? hostName,
    String? hostAvatar,
    RoomType? type,
    RoomStatus? status,
    int? currentParticipants,
    int? maxParticipants,
    List<String>? speakerIds,
    List<String>? listenerIds,
    DateTime? createdAt,
    DateTime? scheduledStartTime,
    DateTime? startedAt,
    DateTime? endedAt,
    Map<String, dynamic>? metadata,
    bool? isPrivate,
    List<String>? tags,
    String? coverImageUrl,
    int? durationMinutes,
  }) =>
      SocialAudioRoom(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        language: language ?? this.language,
        hostId: hostId ?? this.hostId,
        hostName: hostName ?? this.hostName,
        hostAvatar: hostAvatar ?? this.hostAvatar,
        type: type ?? this.type,
        status: status ?? this.status,
        currentParticipants: currentParticipants ?? this.currentParticipants,
        maxParticipants: maxParticipants ?? this.maxParticipants,
        speakerIds: speakerIds ?? this.speakerIds,
        listenerIds: listenerIds ?? this.listenerIds,
        createdAt: createdAt ?? this.createdAt,
        scheduledStartTime: scheduledStartTime ?? this.scheduledStartTime,
        startedAt: startedAt ?? this.startedAt,
        endedAt: endedAt ?? this.endedAt,
        metadata: metadata ?? this.metadata,
        isPrivate: isPrivate ?? this.isPrivate,
        tags: tags ?? this.tags,
        coverImageUrl: coverImageUrl ?? this.coverImageUrl,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        hasStoredType: type != null ? true : hasStoredType,
        hasStoredStatus: status != null ? true : hasStoredStatus,
        hasStoredCurrentParticipants: currentParticipants != null
            ? true
            : hasStoredCurrentParticipants,
        hasStoredMaxParticipants:
            maxParticipants != null ? true : hasStoredMaxParticipants,
      );
}

String? _readString(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  return value.toString();
}

int? _parseStoredInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

RoomType? _parseRoomType(Object? value) {
  if (value is! String) return null;
  for (final RoomType type in RoomType.values) {
    if (type.name == value) return type;
  }
  return null;
}

RoomStatus? _parseRoomStatus(Object? value) {
  if (value is! String) return null;
  for (final RoomStatus status in RoomStatus.values) {
    if (status.name == value) return status;
  }
  return null;
}

/// Parses a rooms list payload. Returns null when the body is not a room list.
List<SocialAudioRoom>? parseSocialAudioRoomsPayload(dynamic data) {
  dynamic list = data;
  if (data is Map) {
    list = data['data'] ?? data['results'] ?? data['rooms'];
    if (list is Map) {
      list = list['data'] ?? list['results'] ?? list['rooms'];
    }
  }
  if (list is! List) return null;
  final List<SocialAudioRoom> rooms = <SocialAudioRoom>[];
  for (final Object? item in list) {
    if (item is! Map) return null;
    try {
      rooms.add(
        SocialAudioRoom.fromJson(Map<String, dynamic>.from(item)),
      );
    } catch (_) {
      return null;
    }
  }
  return rooms;
}

enum RoomType {
  practice, // Casual language practice
  lesson, // Structured learning session
  discussion, // Topic-based discussion
  pronunciation, // Pronunciation practice
  storytelling, // Story sharing
  qa, // Q&A session
  cultural, // Cultural exchange
}

enum RoomStatus {
  scheduled, // Upcoming
  live, // Currently active
  ended, // Finished
  cancelled, // Cancelled
}

/// Room Participant Model
class RoomParticipant {
  final String userId;
  final String userName;
  final String? userAvatar;
  final ParticipantRole role;
  final bool isMuted;
  final bool isSpeaking;
  final DateTime joinedAt;
  final String? language; // User's target language

  RoomParticipant({
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.role,
    this.isMuted = false,
    this.isSpeaking = false,
    required this.joinedAt,
    this.language,
  });

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'user_name': userName,
        'user_avatar': userAvatar,
        'role': role.name,
        'is_muted': isMuted,
        'is_speaking': isSpeaking,
        'joined_at': joinedAt.toIso8601String(),
        'language': language,
      };

  factory RoomParticipant.fromJson(Map<String, dynamic> json) => RoomParticipant(
        userId: json['user_id'] as String,
        userName: json['user_name'] as String,
        userAvatar: json['user_avatar'] as String?,
        role: ParticipantRole.values.firstWhere(
          (e) => e.name == json['role'],
          orElse: () => ParticipantRole.listener,
        ),
        isMuted: json['is_muted'] as bool? ?? false,
        isSpeaking: json['is_speaking'] as bool? ?? false,
        joinedAt: DateTime.parse(json['joined_at'] as String),
        language: json['language'] as String?,
      );
}

enum ParticipantRole {
  host, // Room creator/host
  speaker, // Can speak
  listener, // Listen only
  moderator, // Can moderate
}


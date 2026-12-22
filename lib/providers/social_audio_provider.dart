import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import '../models/social_audio/social_audio_room_model.dart';
import '../services/social_audio/social_audio_service.dart';
import '../services/social_audio/social_audio_learning_tracker.dart';
import '../providers/api_provider.dart';
import '../providers/dio_provider.dart';
import '../providers/user_provider.dart';
import '../utils/structured_logger.dart';
import '../utils/transport_error_policy.dart';

final socialAudioServiceProvider = Provider<SocialAudioService>((ref) {
  final api = ref.read(apiProvider.notifier);
  final dio = ref.read(client);
  return SocialAudioService(api, dio);
});

final socialAudioLearningTrackerProvider = Provider<SocialAudioLearningTracker>((ref) {
  final api = ref.read(apiProvider.notifier);
  final dio = ref.read(client);
  return SocialAudioLearningTracker(api, dio);
});

final socialAudioProvider = NotifierProvider<SocialAudioNotifier, SocialAudioState>(() {
  return SocialAudioNotifier();
});

class SocialAudioState {
  final List<SocialAudioRoom> discoveredRooms;
  final List<SocialAudioRoom> scheduledRooms;
  final List<SocialAudioRoom> myRooms;
  final SocialAudioRoom? currentRoom;
  final bool isLoading;
  final String? error;
  final String? discoveredError;
  final String? scheduledError;
  final String? myRoomsError;
  final String? searchQuery;
  final String? selectedLanguage;
  final RoomType? selectedType;

  SocialAudioState({
    this.discoveredRooms = const [],
    this.scheduledRooms = const [],
    this.myRooms = const [],
    this.currentRoom,
    this.isLoading = false,
    this.error,
    this.discoveredError,
    this.scheduledError,
    this.myRoomsError,
    this.searchQuery,
    this.selectedLanguage,
    this.selectedType,
  });

  SocialAudioState copyWith({
    List<SocialAudioRoom>? discoveredRooms,
    List<SocialAudioRoom>? scheduledRooms,
    List<SocialAudioRoom>? myRooms,
    SocialAudioRoom? currentRoom,
    bool? isLoading,
    String? error,
    String? discoveredError,
    String? scheduledError,
    String? myRoomsError,
    String? searchQuery,
    String? selectedLanguage,
    RoomType? selectedType,
    bool clearDiscoveredError = false,
    bool clearScheduledError = false,
    bool clearMyRoomsError = false,
  }) =>
      SocialAudioState(
        discoveredRooms: discoveredRooms ?? this.discoveredRooms,
        scheduledRooms: scheduledRooms ?? this.scheduledRooms,
        myRooms: myRooms ?? this.myRooms,
        currentRoom: currentRoom ?? this.currentRoom,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        discoveredError:
            clearDiscoveredError ? null : (discoveredError ?? this.discoveredError),
        scheduledError:
            clearScheduledError ? null : (scheduledError ?? this.scheduledError),
        myRoomsError:
            clearMyRoomsError ? null : (myRoomsError ?? this.myRoomsError),
        searchQuery: searchQuery ?? this.searchQuery,
        selectedLanguage: selectedLanguage ?? this.selectedLanguage,
        selectedType: selectedType ?? this.selectedType,
      );
}

class SocialAudioNotifier extends Notifier<SocialAudioState> {
  @override
  SocialAudioState build() => SocialAudioState();

  SocialAudioService get _service => ref.read(socialAudioServiceProvider);
  SocialAudioLearningTracker get _learningTracker => ref.read(socialAudioLearningTrackerProvider);

  /// Discover rooms from the live rooms endpoint.
  ///
  /// A non-2xx or malformed body is stored as [SocialAudioState.discoveredError]
  /// and does not become an empty successful list. Cache is not used as a
  /// stand-in for a failed load.
  Future<void> discoverRooms({
    String? language,
    RoomType? type,
    RoomStatus? status,
    String? searchQuery,
    bool forceRefresh = false,
  }) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      clearDiscoveredError: true,
    );

    try {
      final rooms = await _fetchRooms(
        path: ApiContract.socialAudio.rooms,
        query: <String, dynamic>{
          'limit': 20,
          'offset': 0,
          if ((language ?? state.selectedLanguage)?.isNotEmpty ?? false)
            'language': language ?? state.selectedLanguage,
          if ((type ?? state.selectedType) != null)
            'type': (type ?? state.selectedType)!.name,
          if (status != null) 'status': status.name,
          if ((searchQuery ?? state.searchQuery)?.isNotEmpty ?? false)
            'search': searchQuery ?? state.searchQuery,
        },
      );
      state = state.copyWith(
        discoveredRooms: rooms,
        isLoading: false,
        error: null,
        clearDiscoveredError: true,
        searchQuery: searchQuery,
        selectedLanguage: language ?? state.selectedLanguage,
        selectedType: type ?? state.selectedType,
      );
    } catch (e) {
      state = state.copyWith(
        discoveredRooms: const <SocialAudioRoom>[],
        isLoading: false,
        error: e.toString(),
        discoveredError: e.toString(),
      );
    }
  }

  /// Get scheduled rooms. A failed load stays distinguishable from an empty list.
  Future<void> loadScheduledRooms({String? language, bool forceRefresh = false}) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      clearScheduledError: true,
    );

    try {
      final rooms = await _fetchRooms(
        path: ApiContract.socialAudio.roomsScheduled,
        query: <String, dynamic>{
          'status': RoomStatus.scheduled.name,
          'limit': 20,
          if ((language ?? state.selectedLanguage)?.isNotEmpty ?? false)
            'language': language ?? state.selectedLanguage,
          'after': DateTime.now().toIso8601String(),
        },
      );
      state = state.copyWith(
        scheduledRooms: rooms,
        isLoading: false,
        error: null,
        clearScheduledError: true,
      );
    } catch (e) {
      state = state.copyWith(
        scheduledRooms: const <SocialAudioRoom>[],
        isLoading: false,
        error: e.toString(),
        scheduledError: e.toString(),
      );
    }
  }

  /// Get user's rooms. A failed load stays distinguishable from an empty list.
  Future<void> loadMyRooms({bool hostedOnly = false, bool forceRefresh = false}) async {
    final user = ref.read(userProvider);
    if (user == null) return;

    state = state.copyWith(
      isLoading: true,
      error: null,
      clearMyRoomsError: true,
    );

    try {
      final rooms = await _fetchRooms(
        path: ApiContract.socialAudio.roomsUser,
        query: <String, dynamic>{
          'user_id': user.id.toString(),
          if (hostedOnly) 'hosted_only': true,
        },
      );
      state = state.copyWith(
        myRooms: rooms,
        isLoading: false,
        error: null,
        clearMyRoomsError: true,
      );
    } catch (e) {
      state = state.copyWith(
        myRooms: const <SocialAudioRoom>[],
        isLoading: false,
        error: e.toString(),
        myRoomsError: e.toString(),
      );
    }
  }

  /// Loads a rooms list. Throws when the response is non-2xx or malformed.
  Future<List<SocialAudioRoom>> _fetchRooms({
    required String path,
    Map<String, dynamic>? query,
  }) async {
    final Dio dio = ref.read(client);
    try {
      final Response<dynamic> response = await dio.get(
        ApiContract.url(path),
        queryParameters: query,
      );
      final int statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        throw Exception('Room list did not load');
      }
      final List<SocialAudioRoom>? rooms =
          parseSocialAudioRoomsPayload(response.data);
      if (rooms == null) {
        throw Exception('Room list was malformed');
      }
      return rooms;
    } on DioException catch (e) {
      throw Exception(TransportErrorPolicy.toUserMessage(e));
    }
  }

  /// Create room
  Future<SocialAudioRoom?> createRoom({
    required String name,
    required String description,
    required String language,
    RoomType type = RoomType.practice,
    int maxParticipants = 50,
    bool isPrivate = false,
    List<String> tags = const [],
    DateTime? scheduledStartTime,
    int? durationMinutes,
    String? practiceTopic,
    String? cefrLevel,
    bool dropIn = false,
    String? circleId,
    bool aiFacilitatorEnabled = false,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final room = await _service.createRoom(
        name: name,
        description: description,
        language: language,
        type: type,
        maxParticipants: maxParticipants,
        isPrivate: isPrivate,
        tags: tags,
        scheduledStartTime: scheduledStartTime,
        durationMinutes: durationMinutes,
        practiceTopic: practiceTopic,
        cefrLevel: cefrLevel,
        dropIn: dropIn,
        circleId: circleId,
        aiFacilitatorEnabled: aiFacilitatorEnabled,
      );
      state = state.copyWith(
        isLoading: false,
        currentRoom: room,
      );
      // Refresh rooms list (force refresh after creation)
      await discoverRooms(forceRefresh: true);
      await loadMyRooms(forceRefresh: true);
      return room;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  /// Join room with learning tracking
  Future<Map<String, dynamic>?> joinRoom({
    required String roomId,
    ParticipantRole role = ParticipantRole.listener,
  }) async {
    final user = ref.read(userProvider);
    if (user == null) return null;

    state = state.copyWith(isLoading: true, error: null);
    final joinedAt = DateTime.now();
    
    try {
      final result = await _service.joinRoom(
        roomId: roomId,
        userId: user.id.toString(),
        role: role,
      );
      
      final room = result['room'] as SocialAudioRoom;
      state = state.copyWith(
        isLoading: false,
        currentRoom: room,
      );
      
      // Track learning participation
      _learningTracker.trackParticipation(
        userId: user.id.toString(),
        roomId: roomId,
        language: room.language,
        joinedAt: joinedAt,
        role: role,
      ).catchError((e) {
        logger.error('Error tracking participation', tag: 'social-audio', error: e);
        return false;
      });
      
      // Refresh rooms list (force refresh after join)
      await discoverRooms(forceRefresh: true);
      return result;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  /// Leave room with learning tracking
  Future<void> leaveRoom(String roomId) async {
    final user = ref.read(userProvider);
    if (user == null) return;

    state = state.copyWith(isLoading: true, error: null);
    final leftAt = DateTime.now();
    final currentRoom = state.currentRoom;
    
    try {
      await _service.leaveRoom(
        roomId: roomId,
        userId: user.id.toString(),
      );
      
      // Track learning participation end
      if (currentRoom != null) {
        final joinedAt = currentRoom.startedAt ?? currentRoom.createdAt;
        final duration = leftAt.difference(joinedAt).inMinutes;
        
        _learningTracker.trackParticipation(
          userId: user.id.toString(),
          roomId: roomId,
          language: currentRoom.language,
          joinedAt: joinedAt,
          leftAt: leftAt,
          durationMinutes: duration,
        ).catchError((e) {
          logger.error('Error tracking participation end', tag: 'social-audio', error: e);
          return false;
        });
      }
      
      state = state.copyWith(
        isLoading: false,
        currentRoom: null,
      );
      // Refresh rooms list (force refresh after leave)
      await discoverRooms(forceRefresh: true);
      await loadMyRooms(forceRefresh: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Set current room
  void setCurrentRoom(SocialAudioRoom? room) {
    state = state.copyWith(currentRoom: room);
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}


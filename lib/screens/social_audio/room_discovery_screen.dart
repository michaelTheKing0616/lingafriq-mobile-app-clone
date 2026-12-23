import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/social_audio/social_audio_room_model.dart';
import '../../providers/social_audio_provider.dart';
import '../../utils/pan_african_design_system.dart';
import '../../utils/supported_languages.dart';
import '../../widgets/lingafriq_ui_helpers.dart';
import '../../widgets/loading/loading_overlay.dart';
import '../../widgets/responsive_safe_area.dart';
import 'room_detail_screen.dart';
import 'create_room_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Room Discovery Screen - Browse and search for language practice rooms
class RoomDiscoveryScreen extends ConsumerStatefulWidget {
  const RoomDiscoveryScreen({super.key});

  @override
  ConsumerState<RoomDiscoveryScreen> createState() => _RoomDiscoveryScreenState();
}

class _RoomDiscoveryScreenState extends ConsumerState<RoomDiscoveryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String? _selectedLanguage;
  RoomType? _selectedType;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadRooms();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadRooms() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(socialAudioProvider.notifier).discoverRooms();
      ref.read(socialAudioProvider.notifier).loadScheduledRooms();
      ref.read(socialAudioProvider.notifier).loadMyRooms();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(socialAudioProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Language Practice Rooms'),
            Text('LingAfriq', style: TextStyle(fontSize: 12, color: PanAfricanColors.textSecondary)),
          ],
        ),
        actions: [
          Semantics(
            label: 'Create room',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.add, semanticLabel: 'Create room'),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateRoomScreen(),
                  ),
                );
                // CRITICAL FIX: Convert .then() to async/await for better error handling
                if (context.mounted) {
                  _loadRooms();
                }
              },
              tooltip: 'Create Room',
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Live', icon: Icon(Icons.radio)),
            Tab(text: 'Scheduled', icon: Icon(Icons.schedule)),
            Tab(text: 'My Rooms', icon: Icon(Icons.person)),
          ],
        ),
      ),
      body: LoadingOverlay(
        isLoading: state.isLoading,
        child: ResponsiveSafeArea(
          child: Column(
          children: [
            // Search and filters
            _buildSearchAndFilters(context, isDark, state),
            // Rooms list
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildRoomsList(
                    state.discoveredRooms.where((r) => r.isLive).toList(),
                    isDark,
                    error: state.discoveredError,
                  ),
                  _buildRoomsList(
                    state.scheduledRooms,
                    isDark,
                    error: state.scheduledError,
                  ),
                  _buildRoomsList(
                    state.myRooms,
                    isDark,
                    error: state.myRoomsError,
                  ),
                ],
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters(
    BuildContext context,
    bool isDark,
    SocialAudioState state,
  ) {
    return Container(
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Column(
        children: [
          // Search bar
          Semantics(
            label: 'Search rooms',
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search rooms...',
                prefixIcon: const Icon(Icons.search, semanticLabel: 'Search'),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(socialAudioProvider.notifier).discoverRooms(searchQuery: '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(PanAfricanRadius.md),
              ),
            ),
            onChanged: (value) {
              if (value.isEmpty) {
                ref.read(socialAudioProvider.notifier).discoverRooms(searchQuery: '');
              }
            },
            onSubmitted: (value) {
              ref.read(socialAudioProvider.notifier).discoverRooms(searchQuery: value);
            },
            ),
          ),
          SizedBox(height: 2.h),
          // Filters
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  initialValue: _selectedLanguage,
                  decoration: InputDecoration(
                    labelText: 'Language',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All'),
                    ),
                    ...SupportedLanguages.allLanguages.map((langKey) {
                      final info = SupportedLanguages.getLanguageInfo(langKey);
                      final name = info['name'] as String? ?? langKey;
                      return DropdownMenuItem<String?>(
                        value: name,
                        child: Text(name),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedLanguage = value);
                    ref.read(socialAudioProvider.notifier).discoverRooms(language: value);
                  },
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: DropdownButtonFormField<RoomType>(
                  initialValue: _selectedType,
                  decoration: InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All')),
                    ...RoomType.values.map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(_getRoomTypeLabel(type)),
                        )),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedType = value);
                    ref.read(socialAudioProvider.notifier).discoverRooms(type: value);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getRoomTypeLabel(RoomType type) {
    switch (type) {
      case RoomType.practice:
        return 'Practice';
      case RoomType.lesson:
        return 'Lesson';
      case RoomType.discussion:
        return 'Discussion';
      case RoomType.pronunciation:
        return 'Pronunciation';
      case RoomType.storytelling:
        return 'Storytelling';
      case RoomType.qa:
        return 'Q&A';
      case RoomType.cultural:
        return 'Cultural';
    }
  }

  List<SocialAudioRoom> _namedRooms(List<SocialAudioRoom> rooms) {
    return rooms
        .where((SocialAudioRoom room) => room.name.trim().isNotEmpty)
        .toList(growable: false);
  }

  String? _participantCountLabel(SocialAudioRoom room) {
    final bool hasCurrent = room.hasStoredCurrentParticipants;
    final bool hasMax = room.hasStoredMaxParticipants;
    if (hasCurrent && hasMax) {
      return '${room.currentParticipants}/${room.maxParticipants}';
    }
    if (hasCurrent) return '${room.currentParticipants}';
    if (hasMax) return '${room.maxParticipants}';
    return null;
  }

  Widget _buildRoomsList(
    List<SocialAudioRoom> rooms,
    bool isDark, {
    String? error,
  }) {
    if (error != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Rooms did not load.'),
              SizedBox(height: 2.h),
              TextButton(
                onPressed: _loadRooms,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final List<SocialAudioRoom> namedRooms = _namedRooms(rooms);
    if (namedRooms.isEmpty) {
      return LingAfriqEmptyState(
        icon: Icons.radio,
        title: 'No rooms available',
        subtitle: 'Start a LingAfriq practice room and invite others to join.',
        actionLabel: 'Create First Room',
        onAction: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateRoomScreen(),
            ),
          );
          if (context.mounted) _loadRooms();
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(socialAudioProvider.notifier).discoverRooms();
        await ref.read(socialAudioProvider.notifier).loadScheduledRooms();
        await ref.read(socialAudioProvider.notifier).loadMyRooms();
      },
      child: ListView.builder(
        padding: EdgeInsets.all(4.w),
        itemCount: namedRooms.length,
        itemBuilder: (context, index) {
          final room = namedRooms[index];
          return _buildRoomCard(room, isDark);
        },
      ),
    );
  }

  Widget _buildRoomCard(SocialAudioRoom room, bool isDark) {
    final String? countLabel = _participantCountLabel(room);
    final String semanticsLabel = countLabel == null
        ? 'Room: ${room.name}. Tap to view or join.'
        : 'Room: ${room.name}. $countLabel participants. Tap to view or join.';
    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      elevation: 2,
      child: Semantics(
        label: semanticsLabel,
        button: true,
        child: InkWell(
          onTap: () async {
            // CRITICAL FIX: Convert .then() to async/await for better error handling
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RoomDetailScreen(roomId: room.id),
              ),
            );
            if (context.mounted) {
              _loadRooms();
            }
          },
          child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Room status indicator
                  Container(
                    width: 12.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: !room.hasStoredStatus
                          ? Colors.grey
                          : (room.isLive
                              ? Colors.green
                              : (room.isScheduled ? ModernGriotColors.primary : Colors.grey)),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      room.name,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (countLabel != null)
                    Chip(
                      label: Text(countLabel),
                      avatar: const Icon(Icons.people, size: 16),
                    ),
                ],
              ),
              SizedBox(height: 1.h),
              Text(
                room.description,
                style: TextStyle(fontSize: 14.sp),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  // Language badge
                  Chip(
                    label: Text(room.language),
                    backgroundColor: ModernGriotColors.primary.withValues(alpha: 0.1),
                  ),
                  if (room.hasStoredType) ...[
                    SizedBox(width: 2.w),
                    Chip(
                      label: Text(_getRoomTypeLabel(room.type)),
                      backgroundColor: PanAfricanColors.kenteRed.withValues(alpha: 0.1),
                    ),
                  ],
                  const Spacer(),
                  // Host info
                  if (room.hostName != null)
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12.r,
                          backgroundColor: ModernGriotColors.primary,
                          child: Text(
                            room.hostName![0].toUpperCase(),
                            style: TextStyle(fontSize: 10.sp, color: Theme.of(context).colorScheme.onPrimary),
                          ),
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          room.hostName!,
                          style: TextStyle(fontSize: 12.sp),
                        ),
                      ],
                    ),
                ],
              ),
              if (room.isScheduled && room.scheduledStartTime != null) ...[
                SizedBox(height: 1.h),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 14.sp, color: ModernGriotColors.primary),
                    SizedBox(width: 1.w),
                    Text(
                      'Starts ${_formatDateTime(room.scheduledStartTime!)}',
                      style: TextStyle(fontSize: 12.sp, color: ModernGriotColors.primary),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.inDays > 0) {
      return 'in ${difference.inDays} day${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'in ${difference.inHours} hour${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'in ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'now';
    }
  }
}


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/social_audio/social_audio_room_model.dart';
import '../../providers/social_audio_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/pan_african_design_system.dart';
import '../../screens/chat/live_classroom_screen_material3.dart';
import 'moderation_screen.dart';
import 'package:intl/intl.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Room Detail Screen - View room details and join
class RoomDetailScreen extends ConsumerStatefulWidget {
  final String roomId;

  const RoomDetailScreen({
    super.key,
    required this.roomId,
  });

  @override
  ConsumerState<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends ConsumerState<RoomDetailScreen> {
  SocialAudioRoom? _room;
  bool _isLoading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadRoom();
  }

  Future<void> _loadRoom() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
        _loadFailed = false;
      });
    }
    try {
      final service = ref.read(socialAudioServiceProvider);
      final room = await service.getRoom(widget.roomId);
      if (!mounted) return;
      setState(() {
        _room = room;
        _isLoading = false;
        _loadFailed = room == null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _room = null;
        _isLoading = false;
        _loadFailed = true;
      });
    }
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

  bool _storedCountsShowFull(SocialAudioRoom room) {
    if (!room.hasStoredCurrentParticipants || !room.hasStoredMaxParticipants) {
      return false;
    }
    return room.currentParticipants >= room.maxParticipants;
  }

  String _storedRoomName(SocialAudioRoom room) {
    return room.name.trim();
  }

  String _storedLanguage(SocialAudioRoom room) {
    return room.language.trim();
  }

  Future<void> _joinRoom() async {
    final user = ref.read(userProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to join rooms')),
      );
      return;
    }

    if (_room == null) {
      return;
    }

    if (_storedCountsShowFull(_room!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room is full')),
      );
      return;
    }

    if (!_room!.isLive && !_room!.isScheduled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This room is not currently active')),
      );
      return;
    }

    try {
      // Show loading
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(child: CircularProgressIndicator()),
        );
      }

      final result = await ref.read(socialAudioProvider.notifier).joinRoom(
            roomId: widget.roomId,
            role: ParticipantRole.listener,
          );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
      }

      if (result != null && mounted) {
        final room = result['room'] as SocialAudioRoom;
        
        // Navigate to LiveKit room with token
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LiveClassroomScreenMaterial3(
              roomId: room.id,
              roomName: room.name,
              livekitToken: result['livekit_token']?.toString(),
              livekitUrl: result['livekit_url']?.toString(),
            ),
          ),
        );
      } else {
        if (mounted) {
          _showJoinFailure();
        }
      }
    } catch (_) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog if still open
        _showJoinFailure();
      }
    }
  }

  void _showJoinFailure() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Failed to join room.'),
        action: SnackBarAction(
          label: 'Retry',
          onPressed: _joinRoom,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Room Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_loadFailed || _room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Room Details')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Room did not load.'),
              SizedBox(height: 4.h),
              TextButton(
                onPressed: _loadRoom,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final SocialAudioRoom room = _room!;
    final String storedName = _storedRoomName(room);
    final String storedLanguage = _storedLanguage(room);
    final String? countLabel = _participantCountLabel(room);

    return Scaffold(
      appBar: AppBar(
        title: storedName.isEmpty ? const SizedBox.shrink() : Text(storedName),
        actions: [
          // Moderation button (if user is host/moderator)
          if (_room?.hostId == ref.read(userProvider)?.id.toString())
            Semantics(
              label: 'Room moderation',
              button: true,
              child: IconButton(
                icon: const Icon(Icons.admin_panel_settings, semanticLabel: 'Moderation'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ModerationScreen(roomId: widget.roomId),
                    ),
                  );
                },
                tooltip: 'Moderation',
              ),
            ),
          Semantics(
            label: 'Share room',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.share, semanticLabel: 'Share'),
              onPressed: () {
                final shareText =
                    'Join my LingAfriq practice room! https://lingafriq.com/rooms/${widget.roomId}';
                Clipboard.setData(ClipboardData(text: shareText));
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Room link copied to clipboard!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              tooltip: 'Share Room',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image or placeholder
            if (_room!.coverImageUrl != null)
              CachedNetworkImage(
                imageUrl: _room!.coverImageUrl!,
                width: double.infinity,
                height: 200.h,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 180),
                placeholder: (_, __) => _buildPlaceholderCover(isDark),
                errorWidget: (_, __, ___) => _buildPlaceholderCover(isDark),
              )
            else
              _buildPlaceholderCover(isDark),

            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Room status and info
                  Row(
                    children: [
                      if (room.hasStoredStatus) ...[
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                          decoration: BoxDecoration(
                            color: room.isLive
                                ? Colors.green
                                : (room.isScheduled ? ModernGriotColors.primary : Colors.grey),
                            borderRadius: BorderRadius.circular(PanAfricanRadius.sm),
                          ),
                          child: Text(
                            room.isLive
                                ? 'LIVE'
                                : (room.isScheduled
                                    ? 'SCHEDULED'
                                    : (room.isEnded ? 'ENDED' : room.status.name.toUpperCase())),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                      ],
                      if (countLabel != null)
                        Chip(
                          label: Text(countLabel),
                          avatar: const Icon(Icons.people, size: 16),
                        ),
                      const Spacer(),
                      if (storedLanguage.isNotEmpty)
                        Chip(
                          label: Text(storedLanguage),
                          backgroundColor: ModernGriotColors.primary.withValues(alpha: 0.1),
                        ),
                    ],
                  ),
                  SizedBox(height: 2.h),

                  // Room name
                  if (storedName.isNotEmpty)
                    Text(
                      storedName,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (storedName.isNotEmpty) SizedBox(height: 1.h),

                  // Host info
                  if (_room!.hostName != null)
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16.r,
                          backgroundColor: ModernGriotColors.primary,
                          backgroundImage: _room!.hostAvatar != null
                              ? NetworkImage(_room!.hostAvatar!)
                              : null,
                          child: _room!.hostAvatar == null
                              ? Text(
                                  _room!.hostName![0].toUpperCase(),
                                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 14.sp),
                                )
                              : null,
                        ),
                        SizedBox(width: 2.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hosted by',
                              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                            ),
                            Text(
                              _room!.hostName!,
                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  SizedBox(height: 2.h),

                  // Description
                  Text(
                    _room!.description,
                    style: TextStyle(fontSize: 16.sp),
                  ),
                  if (_room!.isPracticeRoom) ...[
                    SizedBox(height: 2.h),
                    Card(
                      elevation: 0,
                      color: ModernGriotColors.primary.withValues(alpha: 0.08),
                      child: Padding(
                        padding: EdgeInsets.all(PanAfricanSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Practice room',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: ModernGriotColors.primary,
                              ),
                            ),
                            if (_room!.practiceTopic != null)
                              Text('Topic: ${_room!.practiceTopic}', style: TextStyle(fontSize: 15.sp)),
                            if (_room!.cefrLevel != null)
                              Text('Level: ${_room!.cefrLevel}', style: TextStyle(fontSize: 15.sp)),
                            SizedBox(height: 1.h),
                            Text(
                              'Speaking follows host turn order. Raise hand to get the mic.',
                              style: TextStyle(fontSize: 13.sp, color: PanAfricanColors.textSecondary),
                            ),
                            if (_room!.aiFacilitatorEnabled) ...[
                              SizedBox(height: 1.h),
                              Row(
                                children: [
                                  Icon(Icons.record_voice_over_outlined, size: 18.sp, color: PanAfricanColors.textSecondary),
                                  SizedBox(width: 1.w),
                                  Expanded(
                                    child: Text(
                                      _room!.aiFacilitatorMuted
                                          ? 'AI facilitator muted by host'
                                          : 'AI facilitator may suggest prompts (labelled AI)',
                                      style: TextStyle(fontSize: 13.sp),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 2.h),

                  // Scheduled time
                  if (_room!.isScheduled && _room!.scheduledStartTime != null)
                    Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: ModernGriotColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.schedule, color: ModernGriotColors.primary, size: 20.sp),
                          SizedBox(width: 2.w),
                          Text(
                            'Starts: ${DateFormat('MMM d, y • h:mm a').format(_room!.scheduledStartTime!)}',
                            style: TextStyle(fontSize: 14.sp, color: ModernGriotColors.primary),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: 2.h),

                  // Tags
                  if (_room!.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 2.h,
                      children: _room!.tags.map((tag) => Chip(
                            label: Text(tag),
                            labelStyle: TextStyle(fontSize: 12.sp),
                          )).toList(),
                    ),
                    SizedBox(height: 2.h),
                  ],

                  // Room type
                  if (room.hasStoredType)
                    Chip(
                      label: Text(_getRoomTypeLabel(room.type)),
                      backgroundColor: PanAfricanColors.kenteRed.withValues(alpha: 0.1),
                    ),
                  if (room.hasStoredType) SizedBox(height: 4.h),

                  // Join button
                  if (room.hasStoredStatus)
                    Semantics(
                      label: room.isLive ? 'Join room' : (room.isScheduled ? 'Set reminder' : 'Room ended'),
                      button: true,
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: room.isLive || room.isScheduled ? _joinRoom : null,
                          icon: Icon(room.isLive ? Icons.radio : Icons.schedule, semanticLabel: room.isLive ? 'Join' : 'Schedule'),
                          label: Text(
                            room.isLive
                                ? 'Join Room'
                                : (room.isScheduled ? 'Set Reminder' : 'Room Ended'),
                          ),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 3.h),
                          backgroundColor: room.isLive
                              ? Colors.green
                              : (room.isScheduled ? ModernGriotColors.primary : Colors.grey),
                        ),
                      ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderCover(bool isDark) {
    return Container(
      width: double.infinity,
      height: 200.h,
      color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      child: Center(
        child: Icon(
          Icons.radio,
          size: 64.sp,
          color: PanAfricanColors.neutralMedium,
        ),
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
}


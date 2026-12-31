import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/performance_utils.dart';
import 'package:lingafriq/utils/error_handler.dart';
import 'package:lingafriq/widgets/loading/loading_overlay.dart';
import 'package:lingafriq/avatars/avatars.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/providers/chat_socket_provider.dart';
import 'package:lingafriq/services/polie_social_chat_helper.dart';
import 'package:lingafriq/screens/feed/x_profile_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/screens/chat/space_host_controls.dart';
import 'package:lingafriq/screens/chat/report_block_sheet.dart';
import 'package:lingafriq/utils/api.dart';

int? _numericSenderIdFromCommunityMessage(Map<String, dynamic> message) {
  final s = message['sender_id'];
  if (s is Map) {
    final id = s['id'];
    if (id is int) return id;
    if (id is String) return int.tryParse(id);
  }
  return int.tryParse(message['userId']?.toString() ?? '');
}

/// Stored community sender name. Missing, null, or blank stays unlabeled.
String? storedCommunityChatPersonName(Map<String, dynamic>? person) {
  if (person == null) return null;
  return storedAvatarUsername(person['username']) ??
      storedAvatarUsername(person['first_name']);
}

/// Community Chat (Language Villages) with Material 3 Design
class CommunityChatScreen extends HookConsumerWidget {
  final String villageId;
  final String villageName;

  const CommunityChatScreen({
    super.key,
    required this.villageId,
    required this.villageName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messageController = useTextEditingController();
    final messages = useState<List<Map<String, dynamic>>>([]);
    final isLoading = useState(false);
    final scrollController = useScrollController();
    final page = useState(1);
    final isHost = useState(false);
    final canPost = useState(true);
    final loadError = useState<String?>(null);
    final villageBase = '/chat/community/$villageId';
    final socketNotifier = ref.read(chatSocketProvider.notifier);
    final socketState = ref.watch(chatSocketProvider);
    final currentUser = ref.watch(userProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final roomId = 'community_$villageId';

    Future<void> loadMessages() async {
      try {
        final response = await ApiService.get(
          '/chat/community/$villageId',
          queryParameters: {
            'page': page.value,
            'limit': 50,
          },
          // Keep the server's explanation, such as the adults-only safety message.
          // ApiService otherwise replaces HTTP errors with a generic exception.
          options: Options(
            validateStatus: (status) =>
                status != null && status >= 200 && status < 500,
          ),
        );

        if (response.statusCode != 200) {
          final data = response.data;
          loadError.value = data is Map && data['message'] is String
              ? data['message'] as String
              : 'Unable to load village chat.';
        } else if (response.data['data'] != null) {
          messages.value = List<Map<String, dynamic>>.from(response.data['data']);
          final space = response.data is Map ? response.data['space'] : null;
          isHost.value = spaceRoleIsHost(space);
          canPost.value = !(space is Map && space['can_post'] == false);
          loadError.value = null;
        }
      } catch (e) {
        Object? data = e is DioException ? e.response?.data : null;
        if (data is String) {
          try {
            data = jsonDecode(data);
          } catch (_) {}
        }
        loadError.value = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load village chat.';
      }
    }

    Future<void> messageActions(Map<String, dynamic> message) async {
      final messageId = (message['_id'] ?? message['id'])?.toString() ?? '';
      if (messageId.isEmpty) return;
      final senderNumeric = _numericSenderIdFromCommunityMessage(message);
      final choice = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report or block'),
                onTap: () => Navigator.of(ctx).pop('report'),
              ),
              if (isHost.value)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Delete message'),
                  onTap: () => Navigator.of(ctx).pop('delete'),
                ),
              if (isHost.value && senderNumeric != null)
                ListTile(
                  leading: const Icon(Icons.volume_off_outlined),
                  title: const Text('Mute member'),
                  onTap: () => Navigator.of(ctx).pop('mute'),
                ),
            ],
          ),
        ),
      );
      if (!context.mounted || choice == null) return;
      try {
        if (choice == 'report') {
          await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (ctx) => ReportBlockSheet(
              onReport: (reason) async {
                final response = await ApiService.post(
                  '/chat/messages/$messageId/report',
                  data: {'reason': reason},
                );
                final body = response.data;
                final referenceId =
                    body is Map ? body['referenceId']?.toString() ?? '' : '';
                if (referenceId.isEmpty) throw StateError('missing reference');
                return referenceId;
              },
              onBlock: () async {
                if (senderNumeric == null) return;
                await ApiService.post(
                  Api.connectionBlock(),
                  data: {'targetUserId': senderNumeric.toString()},
                );
                await loadMessages();
              },
            ),
          );
        } else if (choice == 'delete') {
          if (!await confirmSpaceDelete(context)) return;
          await hostDeleteSpaceMessage(villageBase, messageId);
          await loadMessages();
        } else if (choice == 'mute' && senderNumeric != null) {
          final minutes = await showSpaceMuteDurationSheet(context, '');
          if (minutes == null) return;
          await hostMuteSpaceMember(villageBase, senderNumeric.toString(), minutes);
        }
      } catch (e) {
        if (context.mounted) ErrorHandler.showError(context, e);
      }
    }

    Future<void> sendMessage() async {
      final text = messageController.text.trim();
      if (text.isEmpty) return;

      var ok = false;
      isLoading.value = true;
      try {
        final response = await ApiService.post(
          '/chat/community/$villageId',
          data: {
            'message': text,
            'client_message_id':
                '${DateTime.now().microsecondsSinceEpoch}-${text.hashCode}',
          },
        );

        ok = response.statusCode == 200;
        if (ok) {
          messageController.clear();
        }
      } catch (e) {
        if (context.mounted) {
          ErrorHandler.showError(context, e);
        }
      } finally {
        isLoading.value = false;
      }

      if (ok && context.mounted) {
        try {
          final outcome = await deliverPolieAfterSend(
            ref: ref,
            userMessage: text,
            socketRoom: roomId,
            rateLimitScope: 'v_$villageId',
            chatContext: 'Language village: $villageName',
          );
          if (outcome != null) {
            if (outcome.rateLimited && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Too many @Polie requests. Try again in about a minute.'),
                ),
              );
            } else if (outcome.localAppend != null && outcome.localAppend!.isNotEmpty) {
              messages.value = [...messages.value, ...outcome.localAppend!];
            }
          }
        } catch (_) {}
      }
    }

    useEffect(() {
      // Load initial messages
      loadMessages();

      // Connect socket and join room
      if (currentUser != null) {
        socketNotifier.connect(
          currentUser.id.toString(),
          currentUser.username,
          globalId: currentUser.global_id,
        );
        socketNotifier.joinRoom(roomId);
      }

      // Listen for socket events
      final socketMessages = socketState.messages.where((msg) {
        final msgRoom = msg['room']?.toString() ?? '';
        return msgRoom == roomId || msgRoom == 'community_$villageId';
      }).toList();

      // Merge socket messages with loaded messages
      final allMessages = <Map<String, dynamic>>[];
      final messageIds = <String>{};

      // Add loaded messages first
      for (final msg in messages.value) {
        final id = msg['_id']?.toString() ?? msg['id']?.toString() ?? '';
        if (id.isNotEmpty && !messageIds.contains(id)) {
          allMessages.add(msg);
          messageIds.add(id);
        }
      }

      // Add socket messages
      for (final msg in socketMessages) {
        final id = msg['_id']?.toString() ?? msg['id']?.toString() ?? msg['messageId']?.toString() ?? '';
        if (id.isNotEmpty && !messageIds.contains(id)) {
          allMessages.add(msg);
          messageIds.add(id);
        }
      }

      // Sort by timestamp
      allMessages.sort((a, b) {
        final aTime = DateTime.tryParse(a['createdAt']?.toString() ?? a['timestamp']?.toString() ?? '') ?? DateTime(1970);
        final bTime = DateTime.tryParse(b['createdAt']?.toString() ?? b['timestamp']?.toString() ?? '') ?? DateTime(1970);
        return aTime.compareTo(bTime);
      });

      messages.value = allMessages;

      return () {
        // Leave room on dispose
        socketNotifier.leaveRoom(roomId);
      };
    }, [socketState.messages, currentUser]);

    return LoadingOverlay(
      isLoading: isLoading.value,
      message: 'Sending message...',
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(villageName),
              Text(
                'Language Village',
                style: PanAfricanTypography.bodySmall(context),
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      body: Container(
        color: isDark
            ? PanAfricanColors.surfaceDark
            : PanAfricanColors.surfaceLight,
        child: Column(
          children: [
            // Messages List
            Expanded(
              child: loadError.value != null && messages.value.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(PanAfricanSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 40,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            SizedBox(height: PanAfricanSpacing.sm),
                            Text(
                              loadError.value!,
                              key: const Key('village-chat-error'),
                              textAlign: TextAlign.center,
                              style: PanAfricanTypography.bodyMedium(context),
                            ),
                            SizedBox(height: PanAfricanSpacing.md),
                            OutlinedButton(
                              onPressed: () => loadMessages(),
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : messages.value.isEmpty
                  ? Semantics(
                      label: 'No messages yet. Be the first to start the conversation.',
                      child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 64.sp,
                            color: PanAfricanColors.neutralMedium,
                            semanticLabel: 'Empty chat',
                          ),
                          SizedBox(height: PanAfricanSpacing.md),
                          Text(
                            'No messages yet',
                            style: PanAfricanTypography.bodyLarge(context),
                          ),
                          SizedBox(height: PanAfricanSpacing.xs),
                          Text(
                            'Be the first to start the conversation!',
                            style: PanAfricanTypography.bodySmall(context),
                          ),
                        ],
                      ),
                    ),
                  )
                  : Semantics(
                      label: 'Messages list, ${messages.value.length} messages',
                      child: OptimizedListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.all(PanAfricanSpacing.md),
                      itemCount: messages.value.length,
                      itemBuilder: (context, index) {
                        final message = messages.value[index];
                        final currentUser = ref.read(userProvider);
                        final senderId = message['sender_id'] is Map
                            ? (message['sender_id'] as Map)['id']
                            : message['sender_id'];
                        final isFromCurrentUser = currentUser != null &&
                            senderId != null &&
                            senderId.toString() == currentUser.id.toString();
                        return GestureDetector(
                          onLongPress: () => messageActions(message),
                          child: _CommunityMessageBubble(
                          message: message,
                          isDark: isDark,
                          isFromCurrentUser: isFromCurrentUser,
                          onOpenSenderProfile: isFromCurrentUser
                              ? null
                              : () {
                                  final uid = _numericSenderIdFromCommunityMessage(message);
                                  if (uid == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Profile unavailable for this message.'),
                                      ),
                                    );
                                    return;
                                  }
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => XProfileScreen(
                                        appBarTitle: 'Profile',
                                        viewUserId: uid.toString(),
                                      ),
                                    ),
                                  );
                                },
                        ),
                        )
                            .animate(delay: (index * 30).ms)
                            .fadeIn(duration: 200.ms);
                      },
                    ),
                  ),
            ),

            // Input Area
            Container(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              decoration: BoxDecoration(
                color: isDark
                    ? PanAfricanColors.surfaceContainerDark
                    : PanAfricanColors.surfaceContainerLight,
                boxShadow: PanAfricanShadows.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      label: 'Message input field',
                      hint: 'Type a message to send',
                      textField: true,
                      child: TextField(
                        controller: messageController,
                        decoration: InputDecoration(
                          hintText: 'Message… (@Polie for help)',
                        border: OutlineInputBorder(
                          borderRadius: PanAfricanRadius.lgBR,
                          borderSide: BorderSide(
                            color: isDark
                                ? PanAfricanColors.borderDark
                                : PanAfricanColors.borderLight,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: PanAfricanRadius.lgBR,
                          borderSide: BorderSide(
                            color: isDark
                                ? PanAfricanColors.borderDark
                                : PanAfricanColors.borderLight,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: PanAfricanRadius.lgBR,
                          borderSide: const BorderSide(
                            color: ModernGriotColors.primary,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: isDark
                            ? PanAfricanColors.surfaceDark
                            : PanAfricanColors.surfaceLight,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: PanAfricanSpacing.md,
                          vertical: PanAfricanSpacing.sm,
                        ),
                      ),
                      onSubmitted: (_) {
                        HapticFeedback.lightImpact();
                        sendMessage();
                      },
                    ),
                    ),
                  ),
                  SizedBox(width: PanAfricanSpacing.sm),
                  Semantics(
                    label: isLoading.value ? 'Sending message' : 'Send message',
                    button: true,
                    enabled: !isLoading.value,
                    child: IconButton(
                      icon: isLoading.value
                          ? SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: const CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                      onPressed: isLoading.value || !canPost.value
                          ? null
                          : () {
                              HapticFeedback.lightImpact();
                              sendMessage();
                            },
                      color: ModernGriotColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ), // closes Scaffold body Container
    ), // closes Scaffold
  ); // closes LoadingOverlay
  }
}

class _CommunityMessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isDark;
  final bool isFromCurrentUser;
  final VoidCallback? onOpenSenderProfile;

  const _CommunityMessageBubble({
    required this.message,
    required this.isDark,
    this.isFromCurrentUser = false,
    this.onOpenSenderProfile,
  });

  @override
  Widget build(BuildContext context) {
    final sender = message['sender_id'] as Map<String, dynamic>?;
    final senderName = storedCommunityChatPersonName(sender);
    final timestamp = message['createdAt'] ?? message['timestamp'];
    final bubbleColor = isFromCurrentUser
        ? ModernGriotColors.primary
        : (isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight);

    return Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isFromCurrentUser)
            Semantics(
              label: senderName == null ? 'Avatar' : 'Avatar for $senderName',
              button: onOpenSenderProfile != null,
              child: InkWell(
                onTap: onOpenSenderProfile,
                borderRadius: BorderRadius.circular(20.w),
                child: LingAfriqAvatar.fromInitials(
                  username: senderName,
                  size: 40.w,
                ),
              ),
            ),
          if (!isFromCurrentUser) SizedBox(width: PanAfricanSpacing.sm),
          Expanded(
            child: Semantics(
              label: senderName == null
                  ? 'Message: ${message['message'] ?? ''}'
                  : 'Message from $senderName: ${message['message'] ?? ''}',
              child: Column(
                crossAxisAlignment:
                    isFromCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        isFromCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: isFromCurrentUser ? null : onOpenSenderProfile,
                        borderRadius: BorderRadius.circular(6),
                        child: Text(
                          senderName ?? '',
                          style: PanAfricanTypography.labelMedium(context)
                              .copyWith(color: ModernGriotColors.primary),
                        ),
                      ),
                    if (timestamp != null) ...[
                      SizedBox(width: PanAfricanSpacing.xs),
                      Text(
                        _formatTimestamp(timestamp.toString()),
                        style: PanAfricanTypography.labelSmall(context)
                            .copyWith(color: PanAfricanColors.neutralMedium),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.xxs),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: PanAfricanSpacing.md,
                    vertical: PanAfricanSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: PanAfricanRadius.lgBR,
                  ),
                  child: Text(
                    message['message'] ?? '',
                    style: PanAfricanTypography.bodyMedium(context).copyWith(
                      color: isFromCurrentUser
                          ? Theme.of(context).colorScheme.onPrimary
                          : (isDark ? null : PanAfricanColors.textPrimary),
                    ),
                  ),
                ),
              ],
            ),
            ),
          ),
          if (isFromCurrentUser) SizedBox(width: PanAfricanSpacing.sm),
          if (isFromCurrentUser)
            Semantics(
              label: 'Your avatar',
              excludeSemantics: true,
              child: LingAfriqAvatar.fromInitials(
                username: senderName,
                size: 40.w,
              ),
            ),
        ],
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      final date = DateTime.parse(timestamp);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inMinutes < 1) return 'now';
      if (diff.inHours < 1) return '${diff.inMinutes}m';
      if (diff.inDays < 1) return '${diff.inHours}h';
      return '${date.day}/${date.month}';
    } catch (_) {
      return '';
    }
  }
}


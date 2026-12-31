import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:dio/dio.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/widgets/loading/loading_overlay.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/error_handler.dart';
import 'package:lingafriq/services/polie_social_chat_helper.dart';
import 'package:lingafriq/screens/feed/x_profile_screen.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/providers/chat_socket_provider.dart';
import 'package:lingafriq/utils/transport_error_policy.dart';
import 'package:lingafriq/widgets/lingafriq_ui_helpers.dart';
import 'package:lingafriq/widgets/performance/optimized_list_view.dart';
import 'package:lingafriq/avatars/avatars.dart';
import 'package:lingafriq/screens/chat/report_block_sheet.dart';
import 'package:lingafriq/screens/chat/space_host_controls.dart';
import 'package:lingafriq/utils/api.dart';

int? _numericSenderIdFromTribeMessage(Map<String, dynamic> message) {
  final s = message['sender_id'];
  if (s is Map) {
    final id = s['id'];
    if (id is int) return id;
    if (id is String) return int.tryParse(id);
  }
  return int.tryParse(message['userId']?.toString() ?? '');
}

/// Stored tribe sender or member name. Missing, null, or blank stays unlabeled.
String? storedTribeChatPersonName(Map<String, dynamic>? person) {
  if (person == null) return null;
  return storedAvatarUsername(person['username']) ??
      storedAvatarUsername(person['first_name']);
}

/// Tribe Chat Screen with Material 3 Design
class TribeChatScreen extends HookConsumerWidget {
  final String tribeId;
  final String tribeName;
  final bool circleMode;

  const TribeChatScreen({
    super.key,
    required this.tribeId,
    required this.tribeName,
    this.circleMode = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messageController = useTextEditingController();
    final messages = useState<List<Map<String, dynamic>>>([]);
    final members = useState<List<Map<String, dynamic>>>([]);
    final isLoading = useState(false);
    final loadError = useState<String?>(null);
    final canPost = useState(true);
    final spaceKind = useState<String?>(null);
    final isHost = useState(false);
    final spaceBase = '/chat/tribe/$tribeId';
    final scrollController = useScrollController();
    final showMembers = useState(false);

    final currentUser = ref.watch(userProvider);
    final socketNotifier = ref.read(chatSocketProvider.notifier);
    final socketState = ref.watch(chatSocketProvider);
    final tribeRoom = circleMode ? 'circle:$tribeId' : 'tribe_$tribeId';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    List<Map<String, dynamic>> parseList(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) {
        return raw.map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{'body': e.toString()}).toList();
      }
      return [];
    }

    String connectionMessage(dynamic e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('socket') || msg.contains('connection') || msg.contains('unavailable') || msg.contains('failed host')) {
        return 'Server unavailable. Check your connection and try again.';
      }
      if (msg.contains('timeout')) return 'Request timed out.';
      return 'Unable to load messages.';
    }

    Future<void> loadMessages() async {
      loadError.value = null;
      try {
        final response = await ApiService.get(
          '/chat/tribe/$tribeId',
        );

        if (response.statusCode == 200 && response.data != null) {
          final data = response.data as Map<String, dynamic>?;
          final space = data?['space'];
          if (space is Map) {
            canPost.value = space['can_post'] != false;
            spaceKind.value = space['kind']?.toString();
            isHost.value = spaceRoleIsHost(space);
          }
          final list = data?['data'] != null
              ? parseList(data!['data'])
              : data?['messages'] != null
                  ? parseList(data!['messages'])
                  : <Map<String, dynamic>>[];
          messages.value = list;
        }
      } catch (e) {
        loadError.value = e is DioException
            ? TransportErrorPolicy.toUserMessage(e)
            : connectionMessage(e);
        if (context.mounted) ErrorHandler.showError(context, e);
      }
    }

    Future<void> loadMembers() async {
      try {
        final response = await ApiService.get(
          '/chat/tribe/$tribeId/members',
        );

        if (response.statusCode == 200 && response.data != null) {
          final data = response.data as Map<String, dynamic>?;
          final raw = data?['data'] ?? data?['members'];
          members.value = parseList(raw);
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
          '/chat/tribe/$tribeId',
          data: {
            'message': text,
            'client_message_id':
                '${DateTime.now().microsecondsSinceEpoch}-${text.hashCode}',
          },
        );

        ok = response.statusCode == 200 || response.statusCode == 201;
        if (ok) {
          messageController.clear();
          await loadMessages();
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
            socketRoom: tribeRoom,
            rateLimitScope: 't_$tribeId',
            chatContext: 'Tribe: $tribeName',
            useSocket: true,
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

    Future<void> reportMessage(Map<String, dynamic> message) async {
      final messageId = (message['_id'] ?? message['id'])?.toString() ?? '';
      final senderNumeric = _numericSenderIdFromTribeMessage(message);
      if (messageId.isEmpty) return;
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
            if (referenceId.isEmpty) {
              throw StateError('missing reference');
            }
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
    }

    Future<void> hostMessageActions(Map<String, dynamic> message) async {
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
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete message'),
                onTap: () => Navigator.of(ctx).pop('delete'),
              ),
            ],
          ),
        ),
      );
      if (!context.mounted) return;
      if (choice == 'report') {
        await reportMessage(message);
      } else if (choice == 'delete') {
        final messageId = (message['_id'] ?? message['id'])?.toString() ?? '';
        if (messageId.isEmpty || !await confirmSpaceDelete(context)) return;
        try {
          await hostDeleteSpaceMessage(spaceBase, messageId);
          await loadMessages();
        } catch (e) {
          if (context.mounted) ErrorHandler.showError(context, e);
        }
      }
    }

    Future<void> hostMuteMember(Map<String, dynamic> member) async {
      final target = (member['_id'] ?? member['id'])?.toString() ?? '';
      if (target.isEmpty) return;
      final minutes = await showSpaceMuteDurationSheet(
        context,
        storedTribeChatPersonName(member) ?? '',
      );
      if (minutes == null || !context.mounted) return;
      try {
        await hostMuteSpaceMember(spaceBase, target, minutes);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Member muted.')),
          );
        }
      } catch (e) {
        if (context.mounted) ErrorHandler.showError(context, e);
      }
    }

    useEffect(() {
      loadMessages();
      loadMembers();
      return null;
    }, []);

    useEffect(() {
      if (currentUser != null) {
        socketNotifier.connect(
          currentUser.id.toString(),
          currentUser.username,
          globalId: currentUser.global_id,
        );
      }
      socketNotifier.joinRoom(tribeRoom);
      return () {
        socketNotifier.leaveRoom(tribeRoom);
      };
    }, [tribeId, currentUser?.id]);

    useEffect(() {
      if (!socketState.isConnected) return null;
      final socketMessages = socketNotifier.messagesForRoom(tribeRoom);
      if (socketMessages.isEmpty) return null;

      final existingIds = <String>{};
      for (final m in messages.value) {
        final id = m['_id']?.toString() ?? m['id']?.toString() ?? '';
        if (id.isNotEmpty) existingIds.add(id);
        final clientId = m['clientMessageId']?.toString() ?? '';
        if (clientId.isNotEmpty) existingIds.add(clientId);
      }

      final newMessages = <Map<String, dynamic>>[];
      for (final m in socketMessages) {
        final id = m['_id']?.toString() ?? m['id']?.toString() ?? '';
        final clientId = m['clientMessageId']?.toString() ?? '';
        if ((id.isNotEmpty && existingIds.contains(id)) ||
            (clientId.isNotEmpty && existingIds.contains(clientId))) {
          continue;
        }
        newMessages.add(m);
      }
      if (newMessages.isNotEmpty) {
        messages.value = [...messages.value, ...newMessages];
      }
      return null;
    }, [socketState.messages.length, tribeId]);

    return LoadingOverlay(
      isLoading: isLoading.value,
      message: 'Sending message...',
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tribeName),
              Text(
                '${members.value.length} members',
                style: PanAfricanTypography.bodySmall(context),
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            if (isHost.value)
              IconButton(
                key: const Key('space-invite-button'),
                tooltip: 'Invite link',
                icon: const Icon(Icons.person_add_alt_1_outlined),
                onPressed: () => showSpaceInviteSheet(
                  context,
                  kind: spaceKind.value == 'classroom'
                      ? 'classroom'
                      : circleMode
                          ? 'circle'
                          : 'tribe',
                  spaceId: tribeId,
                ),
              ),
            Semantics(
              label: showMembers.value ? 'Hide ${circleMode ? 'circle' : 'tribe'} members' : 'Show ${circleMode ? 'circle' : 'tribe'} members',
              button: true,
              child: IconButton(
                icon: const Icon(Icons.people),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  showMembers.value = !showMembers.value;
                },
                tooltip: circleMode ? 'Circle members' : 'Tribe Members',
              ),
            ),
          ],
        ),
      body: ResponsiveSafeArea(
        child: loadError.value != null && messages.value.isEmpty
            ? LingAfriqRetryBlock(
                message: loadError.value!,
                onRetry: () => loadMessages(),
              )
            : Row(
        children: [
          // Messages Area
          Expanded(
            child: Container(
              color: isDark
                  ? Theme.of(context).colorScheme.surface
                  : Colors.white,
              child: Column(
                children: [
                  // Messages List
                  Expanded(
                    child: messages.value.isEmpty
                        ? Center(
                            child: PanAfricanCard(
                              padding: EdgeInsets.all(PanAfricanSpacing.lg),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.forum_outlined,
                                    size: 56.sp,
                                    color: context.panSecondary,
                                  ),
                                  SizedBox(height: PanAfricanSpacing.md),
                                  Text(
                                    'No messages yet',
                                    style: PanAfricanTypography.titleMedium(context),
                                  ),
                                  SizedBox(height: PanAfricanSpacing.xs),
                                  Text(
                                    'Say hello and start the conversation.',
                                    style: PanAfricanTypography.bodySmall(context).copyWith(
                                      color: PanAfricanColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: PanAfricanSpacing.md),
                                  PanAfricanButton(
                                    label: 'Introduce yourself',
                                    icon: Icons.waving_hand_rounded,
                                    backgroundColor: context.panSecondary,
                                    foregroundColor: PanAfricanColors.neutralDarkest,
                                    onPressed: () {
                                      messageController.text =
                                          'Hello tribe! Excited to learn together.';
                                      sendMessage();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          )
                        : OptimizedListView.builder(
                            controller: scrollController,
                            padding: EdgeInsets.all(PanAfricanSpacing.md),
                            itemCount: messages.value.length,
                            itemBuilder: (context, index) {
                              final message = messages.value[index];
                              return _TribeMessageBubble(
                                message: message,
                                isDark: isDark,
                                onReport: () => isHost.value
                                    ? hostMessageActions(message)
                                    : reportMessage(message),
                                onOpenSenderProfile: () {
                                  final uid = _numericSenderIdFromTribeMessage(message);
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
                              )
                                  .animate(delay: (index * 30).ms)
                                  .fadeIn(duration: 200.ms);
                            },
                          ),
                  ),

                  // Input Area
                  if (!canPost.value)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        PanAfricanSpacing.md,
                        PanAfricanSpacing.sm,
                        PanAfricanSpacing.md,
                        0,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 18,
                            color: PanAfricanColors.warning,
                          ),
                          SizedBox(width: PanAfricanSpacing.xs),
                          Expanded(
                            child: Text(
                              'Your teacher has turned off student messages in this classroom.',
                              style: PanAfricanTypography.bodySmall(context),
                            ),
                          ),
                        ],
                      ),
                    ),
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
                            child: PanAfricanTextField(
                              controller: messageController,
                              hint: 'Message… (@Polie for help)',
                              maxLines: 3,
                              onChanged: (_) {},
                            ),
                          ),
                        ),
                        SizedBox(width: PanAfricanSpacing.sm),
                        Semantics(
                          label: isLoading.value ? 'Sending message' : 'Send message',
                          button: true,
                          enabled: !isLoading.value,
                          child: PanAfricanButton(
                            label: 'Send',
                            icon: Icons.send_rounded,
                            isLoading: isLoading.value,
                            onPressed: isLoading.value || !canPost.value
                                ? null
                                : () {
                                    HapticFeedback.lightImpact();
                                    sendMessage();
                                  },
                            backgroundColor: context.panSecondary,
                            foregroundColor: PanAfricanColors.neutralDarkest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Members Sidebar
          if (showMembers.value)
            Container(
              width: 200.w,
              decoration: BoxDecoration(
                color: isDark
                    ? PanAfricanColors.surfaceContainerDark
                    : PanAfricanColors.surfaceContainerLight,
                border: Border(
                  left: BorderSide(
                    color: isDark
                        ? PanAfricanColors.borderDark
                        : PanAfricanColors.borderLight,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    child: Text(
                      circleMode ? 'Circle members' : 'Tribe Members',
                      style: PanAfricanTypography.titleMedium(context),
                    ),
                  ),
                  Expanded(
                    child: OptimizedListView.builder(
                      itemCount: members.value.length,
                      itemBuilder: (context, index) {
                        final member = members.value[index];
                        final name = storedTribeChatPersonName(member);
                        final globalId = member['global_id'] ?? member['globalId'];
                        final memberLabel = name == null
                            ? (circleMode ? 'Circle member' : 'Tribe member')
                            : '${circleMode ? 'Circle' : 'Tribe'} member $name';
                        return Semantics(
                          label: '$memberLabel${globalId != null ? ', @${globalId.toString()}' : ''}',
                          button: true,
                          child: PanAfricanListTile(
                            title: name ?? '',
                            subtitle: globalId != null ? '@${globalId.toString()}' : null,
                            trailing: isHost.value && member['role'] != 'host'
                                ? IconButton(
                                    key: Key('space-mute-$index'),
                                    tooltip: 'Mute member',
                                    icon: const Icon(Icons.volume_off_outlined),
                                    onPressed: () => hostMuteMember(member),
                                  )
                                : null,
                            leading: Semantics(
                              label: name == null ? 'Avatar' : 'Avatar for $name',
                              excludeSemantics: true,
                              child: LingAfriqAvatar.fromInitials(
                                username: name,
                                size: 36.w,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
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
}

class _TribeMessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isDark;
  final VoidCallback? onOpenSenderProfile;
  final VoidCallback? onReport;

  const _TribeMessageBubble({
    required this.message,
    required this.isDark,
    this.onOpenSenderProfile,
    this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final sender = message['sender_id'] as Map<String, dynamic>?;
    final senderName = storedTribeChatPersonName(sender);
    final timestamp = message['createdAt'] ?? message['timestamp'];
    final globalId = sender?['global_id'] ?? message['global_id'];
    final messageText = message['message'] ?? message['body'] ?? message['text'] ?? '';
    final bubbleColor = isDark
        ? PanAfricanColors.surfaceContainerDark
        : PanAfricanColors.surfaceContainerLight;

    return Semantics(
      label: senderName == null
          ? 'Message: $messageText'
          : 'Message from $senderName: $messageText',
      hint: onReport == null ? null : 'Long press to report or block',
      onLongPress: onReport,
      child: GestureDetector(
        onLongPress: onReport,
        child: Container(
        margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: senderName == null ? 'Avatar' : 'Avatar for $senderName',
              button: onOpenSenderProfile != null,
              child: InkWell(
                onTap: onOpenSenderProfile,
                borderRadius: BorderRadius.circular(20.w),
                child: ExcludeSemantics(
                  child: LingAfriqAvatar.fromInitials(
                    username: senderName,
                    size: 40.w,
                  ),
                ),
              ),
            ),
            SizedBox(width: PanAfricanSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: InkWell(
                              onTap: onOpenSenderProfile,
                              borderRadius: BorderRadius.circular(6),
                              child: Text(
                                senderName ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PanAfricanTypography.labelMedium(context)
                                    .copyWith(color: context.panSecondary),
                              ),
                            ),
                            ),
                            if (globalId != null) ...[
                              SizedBox(width: PanAfricanSpacing.xxs),
                              Semantics(
                                label: 'Global ID ${globalId.toString()}',
                                excludeSemantics: true,
                                child: Text(
                                  '@${globalId.toString()}',
                                  style: PanAfricanTypography.labelSmall(context)
                                      .copyWith(color: PanAfricanColors.neutralMedium),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (timestamp != null)
                        Semantics(
                          label: 'Sent ${_formatTimestamp(timestamp.toString())}',
                          excludeSemantics: true,
                          child: Text(
                            _formatTimestamp(timestamp.toString()),
                            style: PanAfricanTypography.labelSmall(context)
                                .copyWith(color: PanAfricanColors.neutralMedium),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: PanAfricanSpacing.xxs),
                  PanAfricanCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: PanAfricanSpacing.md,
                      vertical: PanAfricanSpacing.sm,
                    ),
                    backgroundColor: bubbleColor,
                    child: Text(
                      messageText,
                      style: PanAfricanTypography.bodyMedium(context),
                    ),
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


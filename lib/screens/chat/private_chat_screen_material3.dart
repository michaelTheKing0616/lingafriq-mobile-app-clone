import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lingafriq/utils/performance_utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/error_handler.dart';
import 'package:lingafriq/utils/transport_error_policy.dart';
import 'package:lingafriq/widgets/loading/loading_overlay.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/widgets/lingafriq_ui_helpers.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Redesigned Private Chat with Material 3
class PrivateChatScreenMaterial3 extends HookConsumerWidget {
  final String otherUserId;
  final String otherUserName;

  const PrivateChatScreenMaterial3({
    super.key,
    required this.otherUserId,
    required this.otherUserName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messageController = useTextEditingController();
    final messages = useState<List<Map<String, dynamic>>>([]);
    final isLoading = useState(false);
    final loadError = useState<String?>(null);
    final scrollController = useScrollController();
    final currentUser = ref.watch(userProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    Future<void> loadMessages() async {
      loadError.value = null;
      try {
        final paths = <String>[
          '/chat/private/$otherUserId',
          '/api/chat/private/$otherUserId',
          '/api/v1/chat/private/$otherUserId',
          '/chat/conversations/$otherUserId',
        ];

        Response<dynamic>? response;
        for (final path in paths) {
          try {
            final res = await ApiService.get(path);
            if ((res.statusCode ?? 0) < 500) {
              response = res;
              break;
            }
          } catch (_) {}
        }
        if (response != null && response.statusCode == 200 && response.data != null) {
          final dynamic payload = response.data;
          List<dynamic> list = const [];
          if (payload is List) {
            list = payload;
          } else if (payload is Map<String, dynamic>) {
            final data = payload;
            final raw = data['data'] ?? data['messages'] ?? data['results'] ?? data['items'];
            if (raw is List) {
              list = raw;
            } else if (raw is Map && raw['docs'] is List) {
              list = raw['docs'] as List;
            }
          }
          messages.value = list
              .map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{'body': e.toString()})
              .toList();
        }
      } catch (e) {
        loadError.value = e is DioException
            ? TransportErrorPolicy.toUserMessage(e)
            : 'Unable to load messages. Tap Retry to try again.';
        if (context.mounted) ErrorHandler.showError(context, e);
      }
    }

    Future<void> sendMessage() async {
      if (messageController.text.isEmpty) return;

      isLoading.value = true;
      try {
        final response = await ApiService.post(
          '/chat/private',
          data: {
            'recipientId': otherUserId,
            'message': messageController.text,
          },
        );

        if (response.statusCode == 200) {
          messageController.clear();
          loadMessages();
        }
      } catch (e) {
        if (context.mounted) {
          ErrorHandler.showError(context, e);
        }
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      loadMessages();
      return null;
    }, []);

    return LoadingOverlay(
      isLoading: isLoading.value,
      message: 'Sending message...',
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Semantics(
                label: 'Avatar for $otherUserName',
                excludeSemantics: true,
                child: CircleAvatar(
                  radius: 18.r,
                  backgroundColor: ModernGriotColors.primary,
                  child: Text(
                    otherUserName[0].toUpperCase(),
                    style: PanAfricanTypography.labelSmall(context)
                        .copyWith(color: colorScheme.onPrimary),
                  ),
                ),
              ),
              SizedBox(width: PanAfricanSpacing.sm),
              Semantics(
                label: 'Chat with $otherUserName',
                child: Text(otherUserName),
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      body: ResponsiveSafeArea(
        child: loadError.value != null && messages.value.isEmpty
            ? LingAfriqRetryBlock(
                message: loadError.value!,
                onRetry: () => loadMessages(),
              )
            : Container(
              decoration: BoxDecoration(
                gradient: isDark
                    ? PanAfricanGradients.darkSurface
                    : const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          PanAfricanColors.surfaceLight,
                          PanAfricanColors.surfaceContainerLight,
                        ],
                      ),
              ),
              child: Column(
                children: [
                  // Messages List
                  Expanded(
              child: messages.value.isEmpty
                  ? Semantics(
                      label: 'No messages yet. Start a conversation with $otherUserName',
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: 64.sp,
                              color: PanAfricanColors.neutralMedium,
                              semanticLabel: 'Empty chat icon',
                            ),
                            SizedBox(height: PanAfricanSpacing.md),
                            Text(
                              'No messages yet',
                              style: PanAfricanTypography.bodyLarge(context),
                            ),
                            SizedBox(height: PanAfricanSpacing.xs),
                            Text(
                              'Start a conversation with $otherUserName',
                              style: PanAfricanTypography.bodySmall(context),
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
                        final senderId = message['sender_id'] is Map
                            ? (message['sender_id'] as Map)['id']
                            : message['sender_id'] ?? message['userId'] ?? message['senderId'];
                        final isMe = currentUser != null &&
                            senderId != null &&
                            senderId.toString() == currentUser.id.toString();

                        return _PrivateMessageBubble(
                          message: message,
                          isMe: isMe,
                          isDark: isDark,
                        )
                            .animate(delay: (index * 30).ms)
                            .fadeIn(duration: 200.ms)
                            .slideX(begin: isMe ? 0.2 : -0.2);
                      },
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
                          hintText: 'Type a message...',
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
                      onPressed: isLoading.value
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
      ),
      ),
      ),
    );
  }
}

class _PrivateMessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isMe;
  final bool isDark;

  const _PrivateMessageBubble({
    required this.message,
    required this.isMe,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final timestamp = message['createdAt'] ?? message['timestamp'];
    final colorScheme = Theme.of(context).colorScheme;
    final messageText = message['message'] ?? '';

    return Semantics(
      label: '${isMe ? 'Your message' : 'Received message'}: $messageText',
      child: Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
        constraints: BoxConstraints(maxWidth: 0.7.sw),
        padding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.md,
          vertical: PanAfricanSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? ModernGriotColors.primary
              : (isDark
                  ? PanAfricanColors.cardDark
                  : PanAfricanColors.cardLight),
          borderRadius: PanAfricanRadius.lgBR.copyWith(
            bottomLeft: isMe ? null : const Radius.circular(4),
            bottomRight: isMe ? const Radius.circular(4) : null,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              messageText,
              style: PanAfricanTypography.bodyMedium(context).copyWith(
                color: isMe ? colorScheme.onPrimary : null,
              ),
            ),
            if (timestamp != null) ...[
              SizedBox(height: PanAfricanSpacing.xxs),
              Text(
                _formatTimestamp(timestamp.toString()),
                style: PanAfricanTypography.labelSmall(context).copyWith(
                  color: isMe
                      ? colorScheme.onPrimary.withValues(alpha: 0.7)
                      : PanAfricanColors.neutralMedium,
                ),
              ),
            ],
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


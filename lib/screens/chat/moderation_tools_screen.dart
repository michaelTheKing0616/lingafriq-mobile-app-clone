import 'package:flutter/material.dart';
import 'package:lingafriq/utils/performance_utils.dart';
import 'package:lingafriq/utils/error_handler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/widgets/safety/safety_actions_sheet.dart';

/// Moderation Tools for Global and Community Chat
class ModerationToolsScreen extends HookConsumerWidget {
  final String chatType; // 'global' or 'community'
  final String? chatId; // villageId for community, null for global

  const ModerationToolsScreen({
    super.key,
    required this.chatType,
    this.chatId,
  });

  static const Key deniedKey = ValueKey<String>('moderation-tools-denied');
  static const Key errorKey = ValueKey<String>('moderation-tools-error');
  static const Key emptyKey = ValueKey<String>('moderation-tools-empty');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flaggedMessages = useState<List<Map<String, dynamic>>>([]);
    final isLoading = useState(true);
    final loadFailed = useState(false);
    final denied = useState(false);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final AppLocalizations l10n = l10nOf(context);

    Future<void> loadFlaggedMessages() async {
      isLoading.value = true;
      loadFailed.value = false;
      denied.value = false;
      try {
        final access = await ApiService.get('/chat/moderation/access');
        final int? accessStatus = access.statusCode;
        if (accessStatus == null || accessStatus < 200 || accessStatus >= 300) {
          throw StateError('moderation access failed');
        }
        final Object? accessData = access.data;
        if (accessData is! Map) {
          throw StateError('moderation access malformed');
        }
        final Map<dynamic, dynamic> accessMap = accessData;
        final bool isModerator =
            accessMap['ok'] == true && accessMap['moderator'] == true;
        if (!isModerator) {
          flaggedMessages.value = <Map<String, dynamic>>[];
          denied.value = true;
          return;
        }

        final endpoint = chatType == 'global'
            ? '/chat/global/flagged'
            : '/chat/community/$chatId/flagged';

        final response = await ApiService.get(endpoint);
        final int? statusCode = response.statusCode;
        if (statusCode == null || statusCode < 200 || statusCode >= 300) {
          throw StateError('flagged load failed');
        }
        final Object? body = response.data;
        if (body is! Map || body['data'] is! List) {
          throw StateError('flagged load malformed');
        }
        flaggedMessages.value = _storedFlaggedRows(body['data'] as List);
      } catch (e) {
        flaggedMessages.value = <Map<String, dynamic>>[];
        loadFailed.value = true;
        if (context.mounted) {
          ErrorHandler.showError(context, e);
        }
      } finally {
        isLoading.value = false;
      }
    }

    Future<void> moderateMessage(
      String messageId,
      String action, // 'approve', 'delete', 'warn'
    ) async {
      try {
        await ApiService.post(
          '/chat/messages/$messageId/moderate',
          data: {
            'action': action,
            'chatType': chatType,
            'chatId': chatId,
          },
        );

        loadFlaggedMessages();
        if (context.mounted) {
          ErrorHandler.showSuccess(context, 'Message ${action}d successfully');
        }
      } catch (e) {
        if (context.mounted) {
          ErrorHandler.showError(context, e);
        }
      }
    }

    useEffect(() {
      loadFlaggedMessages();
      return null;
    }, []);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Moderation Tools'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: SafetyCopy.report,
            icon: const Icon(Icons.shield_outlined),
            onPressed: () {
              showSafetyActionsSheet(
                context,
                target: SafetyActionTarget(
                  kind: SafetyTargetKind.profile,
                  targetId: chatId ?? 'global',
                  peerUserId: chatId,
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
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
        child: isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : loadFailed.value
                ? LingErrorState(
                    key: ModerationToolsScreen.errorKey,
                    whatHappened: l10n.revChatErrorWhat,
                    why: l10n.revChatErrorWhy,
                    whatToDo: l10n.revChatErrorDo,
                    actionLabel: l10n.revChatErrorAction,
                    onAction: loadFlaggedMessages,
                  )
                : denied.value
                    ? Center(
                        child: Text(
                          l10n.revChatNotModerator,
                          key: ModerationToolsScreen.deniedKey,
                        ),
                      )
                    : flaggedMessages.value.isEmpty
                        ? Center(
                            key: ModerationToolsScreen.emptyKey,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 64.sp,
                                  color: context.panSuccess,
                                ),
                                SizedBox(height: PanAfricanSpacing.md),
                                Text(
                                  'No flagged messages',
                                  style: PanAfricanTypography.bodyLarge(context),
                                ),
                              ],
                            ),
                          )
                        : OptimizedListView.builder(
                            padding: EdgeInsets.all(PanAfricanSpacing.lg),
                            itemCount: flaggedMessages.value.length,
                            itemBuilder: (context, index) {
                              final message = flaggedMessages.value[index];
                              return _FlaggedMessageCard(
                                message: message,
                                onModerate: moderateMessage,
                                isDark: isDark,
                                onSafety: () {
                                  final sender = message['sender_id'];
                                  final senderId = sender is Map
                                      ? sender['_id']?.toString()
                                      : sender?.toString();
                                  final String? storedName =
                                      _storedSenderLabel(message);
                                  showSafetyActionsSheet(
                                    context,
                                    target: SafetyActionTarget(
                                      kind: SafetyTargetKind.message,
                                      targetId:
                                          message['_id']?.toString() ?? '',
                                      peerUserId: senderId,
                                      peerDisplayName: storedName,
                                      previewText:
                                          message['message']?.toString(),
                                    ),
                                  );
                                },
                              )
                                  .animate(delay: (index * 50).ms)
                                  .fadeIn(duration: 300.ms)
                                  .slideY(begin: 0.2);
                            },
                          ),
      ),
    );
  }
}

List<Map<String, dynamic>> _storedFlaggedRows(List<dynamic> raw) {
  final List<Map<String, dynamic>> rows = <Map<String, dynamic>>[];
  for (final Object? entry in raw) {
    if (entry is! Map) continue;
    final Map<String, dynamic> row = Map<String, dynamic>.from(entry);
    final String id = (row['_id'] ?? row['id'] ?? '').toString().trim();
    final String text =
        (row['message'] ?? row['text'] ?? '').toString().trim();
    if (id.isEmpty || text.isEmpty) continue;
    rows.add(row);
  }
  return rows;
}

String? _storedSenderLabel(Map<String, dynamic> message) {
  final Object? sender = message['sender'];
  if (sender is Map) {
    final String name =
        (sender['username'] ?? sender['name'] ?? '').toString().trim();
    if (name.isNotEmpty) return name;
  }
  final String direct =
      (message['sender_name'] ?? message['username'] ?? '').toString().trim();
  if (direct.isNotEmpty) return direct;
  return null;
}

class _FlaggedMessageCard extends StatelessWidget {
  final Map<String, dynamic> message;
  final Function(String, String) onModerate;
  final VoidCallback onSafety;
  final bool isDark;

  const _FlaggedMessageCard({
    required this.message,
    required this.onModerate,
    required this.onSafety,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final Object? storedReason = message['flag_reason'];
    final String? reason = storedReason?.toString().trim();
    final Object? storedSeverity = message['severity'];
    final String? severity = storedSeverity?.toString().trim();
    final colorScheme = Theme.of(context).colorScheme;
    final String? senderName = _storedSenderLabel(message);

    return Card(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.md),
      color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      child: ExpansionTile(
        leading: Icon(
          Icons.flag,
          color: severity == null || severity.isEmpty
              ? PanAfricanColors.neutralMedium
              : _getSeverityColor(context, severity),
        ),
        title: senderName == null
            ? const SizedBox.shrink()
            : Text(
                senderName,
                style: PanAfricanTypography.titleMedium(context),
              ),
        subtitle: reason == null || reason.isEmpty
            ? null
            : Text(
                'Reason: $reason',
                style: PanAfricanTypography.bodySmall(context),
              ),
        children: [
          Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Message:',
                  style: PanAfricanTypography.labelMedium(context),
                ),
                SizedBox(height: PanAfricanSpacing.xs),
                Container(
                  padding: EdgeInsets.all(PanAfricanSpacing.sm),
                  decoration: BoxDecoration(
                    color: isDark
                        ? PanAfricanColors.surfaceContainerDark
                        : PanAfricanColors.surfaceContainerLight,
                    borderRadius: BorderRadius.circular(PanAfricanRadius.sm),
                  ),
                  child: Text(
                    message['message']?.toString() ??
                        message['text']?.toString() ??
                        '',
                    style: PanAfricanTypography.bodyMedium(context),
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: onSafety,
                      icon: const Icon(Icons.shield_outlined),
                      label: const Text('Safety'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () =>
                          onModerate(message['_id']?.toString() ?? '', 'approve'),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.panSuccess,
                        foregroundColor: colorScheme.onPrimary,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () =>
                          onModerate(message['_id']?.toString() ?? '', 'warn'),
                      icon: const Icon(Icons.warning),
                      label: const Text('Warn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.panWarning,
                        foregroundColor: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () =>
                          onModerate(message['_id']?.toString() ?? '', 'delete'),
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.panError,
                        foregroundColor: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(BuildContext context, String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return context.panError;
      case 'medium':
        return context.panWarning;
      case 'low':
        return context.panInfo;
      default:
        return PanAfricanColors.neutralMedium;
    }
  }
}

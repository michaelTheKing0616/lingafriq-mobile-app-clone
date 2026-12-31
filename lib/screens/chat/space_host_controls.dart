import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';

/// Host role from a space chat payload (space.role). Anything else is a member.
bool spaceRoleIsHost(Object? space) =>
    space is Map && space['role']?.toString() == 'host';

/// Path prefix for a space chat: villages use /chat/community, others /chat/tribe.
String spaceChatBase(String spaceId, {required bool village}) =>
    village ? '/chat/community/$spaceId' : '/chat/tribe/$spaceId';

const List<(int, String)> kSpaceMuteDurations = <(int, String)>[
  (10, '10 minutes'),
  (60, '1 hour'),
  (24 * 60, '1 day'),
  (7 * 24 * 60, '7 days'),
];

/// Host picks how long to mute a member. Returns minutes, or null if cancelled.
Future<int?> showSpaceMuteDurationSheet(BuildContext context, String memberName) {
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              memberName.isEmpty ? 'Mute member' : 'Mute $memberName',
              style: PanAfricanTypography.titleMedium(ctx),
            ),
          ),
          for (final (minutes, label) in kSpaceMuteDurations)
            ListTile(
              leading: const Icon(Icons.volume_off_outlined),
              title: Text('For $label'),
              onTap: () => Navigator.of(ctx).pop(minutes),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Host confirms deleting a message.
Future<bool> confirmSpaceDelete(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete this message?'),
      content: const Text('It will be removed for everyone in this chat.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return ok == true;
}

Future<bool> hostDeleteSpaceMessage(String base, String messageId) async {
  final r = await ApiService.delete('$base/messages/$messageId');
  return r.statusCode == 200;
}

Future<bool> hostMuteSpaceMember(String base, String userId, int minutes) async {
  final r = await ApiService.post(
    '$base/members/$userId/mute',
    data: {'minutes': minutes},
  );
  return r.statusCode == 200;
}

/// Host creates an expiring, limited-use invite link and shows it to copy.
Future<void> showSpaceInviteSheet(
  BuildContext context, {
  required String kind,
  required String spaceId,
}) async {
  String? link;
  String? error;
  try {
    final r = await ApiService.post(
      '/chat/spaces/$kind/$spaceId/invites',
      data: {'expires_in_hours': 72, 'max_uses': 10},
    );
    final invite = r.data is Map ? (r.data as Map)['invite'] : null;
    link = invite is Map ? invite['token']?.toString() : null;
  } catch (_) {
    error = 'Could not create an invite link. Try again.';
  }
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Invite link', style: PanAfricanTypography.titleMedium(ctx)),
            const SizedBox(height: 8),
            if (link == null)
              Text(error ?? 'Could not create an invite link. Try again.')
            else ...[
              const Text('Works for 3 days and up to 10 joins. Age and guardian rules still apply.'),
              const SizedBox(height: 12),
              SelectableText(link, key: const Key('space-invite-token')),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: link!));
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy link'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Join a tribe, classroom or circle with an invite token.
class SpaceInviteJoinSheet extends StatefulWidget {
  const SpaceInviteJoinSheet({super.key, this.onJoined});
  final VoidCallback? onJoined;

  static Future<void> show(BuildContext context, {VoidCallback? onJoined}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => SpaceInviteJoinSheet(onJoined: onJoined),
      );

  @override
  State<SpaceInviteJoinSheet> createState() => _SpaceInviteJoinSheetState();
}

class _SpaceInviteJoinSheetState extends State<SpaceInviteJoinSheet> {
  final TextEditingController _controller = TextEditingController();
  String? _status;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    var token = _controller.text.trim();
    final slash = token.lastIndexOf('/');
    if (slash >= 0) token = token.substring(slash + 1);
    if (token.isEmpty) {
      setState(() => _status = 'Paste an invite link first.');
      return;
    }
    setState(() {
      _busy = true;
      _status = null;
    });
    String status;
    var joined = false;
    try {
      final r = await ApiService.post('/chat/spaces/invites/join', data: {'token': token});
      final body = r.data;
      if (r.statusCode == 202) {
        status = 'Waiting for guardian approval.';
      } else if (r.statusCode == 200) {
        joined = true;
        status = 'You joined.';
      } else {
        status = body is Map && body['message'] is String
            ? body['message'] as String
            : 'Could not join with this invite.';
      }
    } catch (e) {
      status = _messageFromError(e);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = status;
    });
    if (joined) widget.onJoined?.call();
  }

  String _messageFromError(Object e) {
    try {
      final data = (e as dynamic).response?.data;
      if (data is Map && data['message'] is String) return data['message'] as String;
      if (data is Map && data['error'] is String) return data['error'] as String;
    } catch (_) {}
    return 'Could not join with this invite.';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Join with an invite', style: PanAfricanTypography.titleMedium(context)),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Invite link or code',
                border: OutlineInputBorder(),
              ),
            ),
            if (_status != null) ...[
              const SizedBox(height: 8),
              Text(_status!, key: const Key('space-invite-status')),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy ? null : _join,
              child: const Text('Join'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/screens/village/circles_screen.dart';
import 'package:lingafriq/utils/api_service.dart';

/// Loads the circles list payload (`GET /api/v2/circles`).
typedef StoryShareCirclesLoader = Future<Object?> Function();

/// Posts [story] as a message to the circle chat. Throws when the post fails.
typedef StorySharePoster = Future<void> Function(String circleId, String story);

/// Adult learners may share; child, teen, unknown, missing, and server-blocked
/// minors may not. Unknown stays blocked (same rule as social surfaces).
bool storyShareBlockedForAge({
  required String? ageBand,
  required bool socialSurfacesBlocked,
}) {
  if (socialSurfacesBlocked) return true;
  return ageBand?.trim().toLowerCase() != 'adult';
}

/// Joined circles only. A legacy circles-only list is the learner's own list.
/// Suggested circles are never offered. Circles without a stored id are dropped.
List<({String id, String? name})> storyShareJoinedCircles(Object? data) {
  final payload = parseCirclesListPayload(data);
  if (payload == null) return const [];
  final source = payload.sectioned ? payload.joined : payload.legacy;
  final out = <({String id, String? name})>[];
  final seen = <String>{};
  for (final circle in source) {
    final id = storedCircleText(circle['id']) ??
        storedCircleText(circle['_id']) ??
        '';
    if (id.isEmpty || !seen.add(id)) continue;
    out.add((id: id, name: storedCircleText(circle['name'])));
  }
  return out;
}

Future<Object?> _defaultCirclesLoader() async =>
    (await ApiService.get('/api/v2/circles')).data;

/// Same route the circle chat uses to send a message.
Future<void> _defaultPoster(String circleId, String story) async {
  final response = await ApiService.post(
    '/chat/tribe/$circleId',
    data: {'message': story},
  );
  if (response.statusCode != 200) {
    throw StateError('circle share failed');
  }
}

/// F-064 AC2/AC3: share a finished Story Builder story to a joined circle,
/// gated by the under-18 policy before anything is sent.
class StoryBuilderCircleShareButton extends ConsumerWidget {
  const StoryBuilderCircleShareButton({
    super.key,
    required this.storyText,
    this.circlesLoader,
    this.poster,
  });

  final String storyText;
  final StoryShareCirclesLoader? circlesLoader;
  final StorySharePoster? poster;

  static const Key buttonKey = ValueKey<String>('story-builder-share-circle');
  static const Key blockedKey = ValueKey<String>('story-builder-share-blocked');
  static const Key policyCheckingKey =
      ValueKey<String>('story-builder-share-policy-checking');
  static const Key policyUnavailableKey =
      ValueKey<String>('story-builder-share-policy-unavailable');
  static const Key circlesLoadingKey =
      ValueKey<String>('story-builder-share-circles-loading');
  static const Key circlesFailedKey =
      ValueKey<String>('story-builder-share-circles-failed');
  static const Key noCirclesKey =
      ValueKey<String>('story-builder-share-no-circles');
  static const Key sentKey = ValueKey<String>('story-builder-share-sent');
  static const Key sendFailedKey =
      ValueKey<String>('story-builder-share-send-failed');
  static Key circleKey(String id) =>
      ValueKey<String>('story-builder-share-circle-$id');

  Future<AgePolicyState?> _policy(WidgetRef ref) async {
    try {
      return await ref.read(agePolicyProvider.future);
    } catch (_) {
      return null;
    }
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final policyFuture = _policy(ref);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _StoryShareSheet(
        storyText: storyText,
        policyFuture: policyFuture,
        circlesLoader: circlesLoader ?? _defaultCirclesLoader,
        poster: poster ?? _defaultPoster,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nOf(context);
    return LingButton(
      key: buttonKey,
      label: l10n.storyBuilder064ShareToCircle,
      unavailableLabel: l10n.commonStateUnavailable,
      role: LingButtonRole.quiet,
      onPressed: () => _open(context, ref),
    );
  }
}

enum _ShareStage {
  checkingPolicy,
  policyUnavailable,
  blocked,
  loadingCircles,
  circlesFailed,
  pickCircle,
  sending,
  sent,
  sendFailed,
}

class _StoryShareSheet extends StatefulWidget {
  const _StoryShareSheet({
    required this.storyText,
    required this.policyFuture,
    required this.circlesLoader,
    required this.poster,
  });

  final String storyText;
  final Future<AgePolicyState?> policyFuture;
  final StoryShareCirclesLoader circlesLoader;
  final StorySharePoster poster;

  @override
  State<_StoryShareSheet> createState() => _StoryShareSheetState();
}

class _StoryShareSheetState extends State<_StoryShareSheet> {
  _ShareStage _stage = _ShareStage.checkingPolicy;
  List<({String id, String? name})> _circles = const [];
  String? _lastCircleId;

  @override
  void initState() {
    super.initState();
    _checkPolicy();
  }

  Future<void> _checkPolicy() async {
    final policy = await widget.policyFuture;
    if (!mounted) return;
    if (policy == null) {
      setState(() => _stage = _ShareStage.policyUnavailable);
      return;
    }
    final blocked = storyShareBlockedForAge(
      ageBand: policy.ageBand,
      socialSurfacesBlocked: policy.socialSurfacesBlocked,
    );
    if (blocked) {
      setState(() => _stage = _ShareStage.blocked);
      return;
    }
    await _loadCircles();
  }

  Future<void> _loadCircles() async {
    setState(() => _stage = _ShareStage.loadingCircles);
    try {
      final data = await widget.circlesLoader();
      if (parseCirclesListPayload(data) == null) {
        throw StateError('circles payload unavailable');
      }
      final circles = storyShareJoinedCircles(data);
      if (!mounted) return;
      setState(() {
        _circles = circles;
        _stage = _ShareStage.pickCircle;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _stage = _ShareStage.circlesFailed);
    }
  }

  Future<void> _send(String circleId) async {
    _lastCircleId = circleId;
    setState(() => _stage = _ShareStage.sending);
    try {
      await widget.poster(circleId, widget.storyText);
      if (!mounted) return;
      setState(() => _stage = _ShareStage.sent);
    } catch (_) {
      if (!mounted) return;
      setState(() => _stage = _ShareStage.sendFailed);
    }
  }

  Widget _retry(AppLocalizations l10n, Key key, String message, VoidCallback onRetry) {
    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(message),
        const SizedBox(height: 12),
        LingButton(
          label: l10n.gcirRetry,
          unavailableLabel: l10n.commonStateUnavailable,
          onPressed: onRetry,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final Widget body;
    switch (_stage) {
      case _ShareStage.checkingPolicy:
        body = const Center(
          key: StoryBuilderCircleShareButton.policyCheckingKey,
          child: CircularProgressIndicator(),
        );
      case _ShareStage.policyUnavailable:
        body = _retry(
          l10n,
          StoryBuilderCircleShareButton.policyUnavailableKey,
          l10n.storyBuilder064SharePolicyUnavailable,
          () {
            setState(() => _stage = _ShareStage.checkingPolicy);
            _checkPolicy();
          },
        );
      case _ShareStage.blocked:
        body = Text(
          l10n.storyBuilder064ShareBlockedUnder18,
          key: StoryBuilderCircleShareButton.blockedKey,
        );
      case _ShareStage.loadingCircles:
        body = const Center(
          key: StoryBuilderCircleShareButton.circlesLoadingKey,
          child: CircularProgressIndicator(),
        );
      case _ShareStage.circlesFailed:
        body = _retry(
          l10n,
          StoryBuilderCircleShareButton.circlesFailedKey,
          l10n.storyBuilder064ShareCirclesFailed,
          _loadCircles,
        );
      case _ShareStage.pickCircle:
        if (_circles.isEmpty) {
          body = Text(
            l10n.storyBuilder064ShareNoCircles,
            key: StoryBuilderCircleShareButton.noCirclesKey,
          );
        } else {
          body = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.storyBuilder064SharePickCircle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final circle in _circles)
                ListTile(
                  key: StoryBuilderCircleShareButton.circleKey(circle.id),
                  leading: const Icon(Icons.groups_rounded),
                  // Missing stored circle names stay unlabeled.
                  title: circle.name == null ? null : Text(circle.name!),
                  onTap: () => _send(circle.id),
                ),
            ],
          );
        }
      case _ShareStage.sending:
        body = const Center(child: CircularProgressIndicator());
      case _ShareStage.sent:
        body = Text(
          l10n.storyBuilder064ShareSent,
          key: StoryBuilderCircleShareButton.sentKey,
        );
      case _ShareStage.sendFailed:
        body = _retry(
          l10n,
          StoryBuilderCircleShareButton.sendFailedKey,
          l10n.storyBuilder064ShareSendFailed,
          () {
            final id = _lastCircleId;
            if (id != null) _send(id);
          },
        );
    }
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 8,
          bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
        ),
          child: body,
        ),
      ),
    );
  }
}

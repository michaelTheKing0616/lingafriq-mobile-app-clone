import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/navigation/hub_village.dart';
import 'package:lingafriq/navigation/minor_gates.dart';

/// Village place list. Unbuilt places stay on a typed not-available page.
class VillagesHubScreen extends ConsumerWidget {
  const VillagesHubScreen({
    super.key,
    this.status = VillageHubStatus.ready,
    this.audience,
    this.initialRoute = VillageRoutes.root,
    this.onRetry,
  });

  final VillageHubStatus status;

  /// Optional limit. The audience comes from the learner's age policy and
  /// this value can only narrow it.
  final VillageAudience? audience;
  final String initialRoute;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final NavigatorState? navigator = Navigator.maybeOf(context);
    final bool canClose = navigator?.canPop() ?? false;
    MinorGateAudience resolved = ref.watch(minorGateAudienceProvider);
    final VillageAudience? limit = audience;
    if (limit != null) {
      resolved = MinorGates.narrower(resolved, limit.gateAudience);
    }
    return VillageHub(
      status: status,
      audience: VillageAudience.fromGate(resolved),
      initialRoute: initialRoute,
      onRetry: onRetry,
      onClose: canClose ? () => navigator?.pop() : null,
    );
  }
}

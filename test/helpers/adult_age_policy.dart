import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:riverpod/misc.dart' show Override;

/// Age policy fixed to [band], so a test does not depend on stored prefs.
class FixedAgePolicy extends AgePolicyNotifier {
  FixedAgePolicy(this.band, {bool? blocked})
    : blocked = blocked ?? AgePolicyState.bandBlocksSocialSurfaces(band);

  final String? band;
  final bool blocked;

  @override
  Future<AgePolicyState> build() async =>
      AgePolicyState(ageBand: band, socialSurfacesBlocked: blocked);
}

/// Override for tests that open adult-only social surfaces.
Override adultAgePolicy() =>
    agePolicyProvider.overrideWith(() => FixedAgePolicy('adult'));

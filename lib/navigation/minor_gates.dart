import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/icons/lingafriq_icons.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/design/typography.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';

/// Who is asking to open a surface, widest access first.
enum MinorGateAudience { adult, teen, child, unknown }

/// What the gate does for one surface and one audience.
enum MinorGateDecision {
  open,

  /// The surface stays closed and the locked state explains why.
  locked,

  /// Under-13 School: the caller shows the guardian consent path.
  guardianConsent,
}

/// Kinds of surface the gate knows about.
enum MinorGateSurface {
  publicFeed,
  chat,
  contacts,
  circles,
  circleCompetition,
  friendChallenge,
  gifting,
  corrections,
  ancestralTree,
  mentors,
  teacherTools,
  cafe,
  practiceRoom,
  liveAudio,
  status,
  savedMessages,
  clips,
  discovery,
  userContent,
  school(isSocial: false),
  soloGame(isSocial: false);

  const MinorGateSurface({this.isSocial = true});

  /// True when the learner meets, messages or shares with other people.
  final bool isSocial;
}

/// P3-052: the one client rule set for what minors may open.
///
/// This hides surfaces in the app. The server still has to reject the same
/// requests, because a client can be modified.
abstract final class MinorGates {
  static const String familyHubRoute = '/family-hub';

  /// Reads the audience from a loaded policy. Anything that is not a
  /// recognised band is [MinorGateAudience.unknown].
  static MinorGateAudience audienceFor(AgePolicyState? policy) {
    if (policy == null) return MinorGateAudience.unknown;
    final String band =
        policy.ageBand?.trim().toLowerCase().replaceAll('-', '_') ?? '';
    switch (band) {
      case 'child' || 'under_13' || 'u13':
        return MinorGateAudience.child;
      case 'teen':
        return MinorGateAudience.teen;
      case 'adult':
        // The server calls this account a minor without naming a tier.
        return policy.socialSurfacesBlocked
            ? MinorGateAudience.unknown
            : MinorGateAudience.adult;
      default:
        return MinorGateAudience.unknown;
    }
  }

  /// Reads the audience from [agePolicyProvider]. A load, a reload or an
  /// error is unknown, even when an earlier value is still attached.
  static MinorGateAudience audienceOf(AsyncValue<AgePolicyState> policy) {
    if (policy.isLoading || policy.hasError || !policy.hasValue) {
      return MinorGateAudience.unknown;
    }
    return audienceFor(policy.value);
  }

  /// The more restrictive of two audiences.
  static MinorGateAudience narrower(MinorGateAudience a, MinorGateAudience b) =>
      a.index >= b.index ? a : b;

  static MinorGateDecision decide(
    MinorGateSurface surface,
    MinorGateAudience audience,
  ) {
    if (surface.isSocial) {
      return audience == MinorGateAudience.adult
          ? MinorGateDecision.open
          : MinorGateDecision.locked;
    }
    if (surface == MinorGateSurface.school) {
      return switch (audience) {
        MinorGateAudience.adult ||
        MinorGateAudience.teen => MinorGateDecision.open,
        MinorGateAudience.child => MinorGateDecision.guardianConsent,
        MinorGateAudience.unknown => MinorGateDecision.locked,
      };
    }
    return MinorGateDecision.open;
  }

  /// Surface behind an app route, a Village path or a Play game key.
  /// Null when the gate has no rule for it.
  static MinorGateSurface? surfaceForRoute(String? route) {
    final String name = route?.trim() ?? '';
    return routes[name.startsWith('/') ? name.substring(1) : name];
  }

  /// Wraps [child] in [MinorGate] when [route] leads to a social surface.
  static Widget guardRoute(String? route, Widget child) {
    final MinorGateSurface? surface = surfaceForRoute(route);
    if (surface == null || !surface.isSocial) return child;
    return MinorGate(surface: surface, child: child);
  }

  /// Route names without the leading slash.
  static const Map<String, MinorGateSurface> routes =
      <String, MinorGateSurface>{
        'village/square': MinorGateSurface.publicFeed,
        'x-compose': MinorGateSurface.publicFeed,
        'x-post-detail': MinorGateSurface.publicFeed,
        'x-notifications': MinorGateSurface.publicFeed,
        'x-lists': MinorGateSurface.publicFeed,
        'village/chats': MinorGateSurface.chat,
        'village/chat-search': MinorGateSurface.chat,
        'village/contact-info': MinorGateSurface.chat,
        'village/moderation': MinorGateSurface.chat,
        'village/chat-welcome': MinorGateSurface.chat,
        'connections': MinorGateSurface.contacts,
        'social-hub': MinorGateSurface.contacts,
        // CirclesScreen has no guardian-approval filter, so it stays closed.
        'village/circles': MinorGateSurface.circles,
        'village-circles': MinorGateSurface.circles,
        'tribe-hub': MinorGateSurface.circles,
        'tribe-discovery': MinorGateSurface.circles,
        'my-tribe': MinorGateSurface.circles,
        'tribe-selection': MinorGateSurface.circles,
        'tribe_selection': MinorGateSurface.circles,
        'tribe': MinorGateSurface.circleCompetition,
        'tribe_vs_tribe': MinorGateSurface.circleCompetition,
        'tribal-duel': MinorGateSurface.circleCompetition,
        'inter-tribe-leaderboard': MinorGateSurface.circleCompetition,
        'challenge-friend': MinorGateSurface.friendChallenge,
        'friend-quests': MinorGateSurface.friendChallenge,
        'create-friend-quest': MinorGateSurface.friendChallenge,
        'friend-profile': MinorGateSurface.gifting,
        'village/corrections': MinorGateSurface.corrections,
        'ancestral_tree': MinorGateSurface.ancestralTree,
        'micro-mentor-hub': MinorGateSurface.mentors,
        'village/school/teacher': MinorGateSurface.teacherTools,
        'classroom-student-requests-v2': MinorGateSurface.teacherTools,
        'classroom-roster-v2': MinorGateSurface.teacherTools,
        'classroom-assignments-v2': MinorGateSurface.teacherTools,
        'classroom-privacy-v2': MinorGateSurface.teacherTools,
        'village-cafe': MinorGateSurface.cafe,
        'practice-room-setup': MinorGateSurface.practiceRoom,
        'practice-session': MinorGateSurface.practiceRoom,
        'practice-room-collaborative': MinorGateSurface.practiceRoom,
        'session-summary': MinorGateSurface.practiceRoom,
        'village/radio': MinorGateSurface.liveAudio,
        'village/radio/following': MinorGateSurface.liveAudio,
        'village/radio/scheduled': MinorGateSurface.liveAudio,
        'village/status': MinorGateSurface.status,
        'wa-status': MinorGateSurface.status,
        'wa-status-create': MinorGateSurface.status,
        'wa-status-view': MinorGateSurface.status,
        'wa-starred': MinorGateSurface.savedMessages,
        'wa-media-gallery': MinorGateSurface.savedMessages,
        'village/clips': MinorGateSurface.clips,
        'x-explore': MinorGateSurface.discovery,
        'x-profile': MinorGateSurface.discovery,
        'explore-community': MinorGateSurface.discovery,
        'search-community': MinorGateSurface.discovery,
        'community-profile': MinorGateSurface.discovery,
        'ugc': MinorGateSurface.userContent,
        'village/create': MinorGateSurface.userContent,
        'village/verify': MinorGateSurface.userContent,
        'village/contribute': MinorGateSurface.userContent,
        'village/school': MinorGateSurface.school,
        // These games have no online play, chat, invites or user content.
        'matching-pairs': MinorGateSurface.soloGame,
        'conversation_relay': MinorGateSurface.soloGame,
        'liar_liar': MinorGateSurface.soloGame,
        'multilingual_relay_race': MinorGateSurface.soloGame,
        'snakes_and_ladders_cultural': MinorGateSurface.soloGame,
        'ludo_language': MinorGateSurface.soloGame,
        'whot_card_game': MinorGateSurface.soloGame,
      };
}

/// Audience of the signed-in learner. Unknown while the policy loads.
final minorGateAudienceProvider = Provider<MinorGateAudience>(
  (Ref ref) => MinorGates.audienceOf(ref.watch(agePolicyProvider)),
);

/// True when entry points to social surfaces may be shown.
final minorGateSocialOpenProvider = Provider<bool>(
  (Ref ref) => ref.watch(minorGateAudienceProvider) == MinorGateAudience.adult,
);

/// Shows [child] only when [MinorGates] opens [surface] for this learner.
/// [child] is not mounted otherwise, so it makes no requests.
class MinorGate extends ConsumerWidget {
  const MinorGate({
    required this.surface,
    required this.child,
    this.onBack,
    super.key,
  });

  static const Key checkingKey = ValueKey<String>('minor-gate-checking');

  final MinorGateSurface surface;
  final Widget child;

  /// Leaves the locked state. Defaults to popping the current route.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (surface == MinorGateSurface.soloGame) return child;
    final AsyncValue<AgePolicyState> policy = ref.watch(agePolicyProvider);
    if (policy.isLoading && !policy.hasError) return const _Checking();
    final MinorGateAudience audience = MinorGates.audienceOf(policy);
    if (MinorGates.decide(surface, audience) == MinorGateDecision.open) {
      return child;
    }
    return MinorGateLockedPage(audience: audience, onBack: onBack);
  }
}

class _Checking extends StatelessWidget {
  const _Checking();

  @override
  Widget build(BuildContext context) {
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    final String label = l10nOf(context).p3052GateChecking;
    return Scaffold(
      key: MinorGate.checkingKey,
      backgroundColor: palette.surface,
      body: Center(
        child: Semantics(
          liveRegion: true,
          label: label,
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              LingBusyMark(
                color: palette.onSurface,
                reducedMotion: MediaQuery.disableAnimationsOf(context),
              ),
              const SizedBox(height: LingAfriqTokens.spacing12),
              Text(
                label,
                style: lingBody(palette.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Locked state for a surface this learner may not open.
class MinorGateLockedPage extends StatelessWidget {
  const MinorGateLockedPage({required this.audience, this.onBack, super.key});

  static const Key pageKey = ValueKey<String>('minor-gate-locked');
  static const Key backKey = ValueKey<String>('minor-gate-back');
  static const Key familyKey = ValueKey<String>('minor-gate-family');

  final MinorGateAudience audience;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    final String body = audience == MinorGateAudience.unknown
        ? l10n.p3052GateUnknownBody
        : l10n.p3052GateMinorBody;
    return Scaffold(
      key: pageKey,
      backgroundColor: palette.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LingAfriqTokens.spacing24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    container: true,
                    header: true,
                    label: '${l10n.p3052GateTitle}. $body',
                    excludeSemantics: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: LingAfriqTokens.spacing56,
                          height: LingAfriqTokens.spacing56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.surfaceContainer,
                            shape: BoxShape.circle,
                          ),
                          child: LingIcon(
                            name: LingIconName.lock,
                            color: palette.onSurface,
                            accent: palette.accent,
                          ),
                        ),
                        const SizedBox(height: LingAfriqTokens.spacing16),
                        Text(
                          l10n.p3052GateTitle,
                          style: lingBody(palette.onSurface).copyWith(
                            fontFamily: LingAfriqType.displayFamily,
                            fontSize: LingAfriqTokens.spacing24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: LingAfriqTokens.spacing8),
                        Text(body, style: lingBody(palette.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  const SizedBox(height: LingAfriqTokens.spacing24),
                  LingButton(
                    key: backKey,
                    label: l10n.p3052GateBack,
                    unavailableLabel: l10n.commonStateUnavailable,
                    role: LingButtonRole.brand,
                    onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: LingAfriqTokens.spacing12),
                  LingButton(
                    key: familyKey,
                    label: l10n.p3052GateFamily,
                    unavailableLabel: l10n.commonStateUnavailable,
                    role: LingButtonRole.quiet,
                    // Family hub lives on the app navigator, not in a hub.
                    onPressed: () => Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pushNamed(MinorGates.familyHubRoute),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const double _maxContentWidth = 480;

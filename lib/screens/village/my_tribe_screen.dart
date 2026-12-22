import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/gamification_services_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/village/tribe_hub_screen.dart';
import 'package:lingafriq/services/gamification/tribes_service.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Loads live my-tribe data from route args or an injected payload.
typedef MyTribeLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

/// Reads a real tribe, optional tribe feed, and optional leaderboard.
/// Village feed posts are not treated as tribe activity.
Map<String, dynamic>? myTribePayloadFromMap(Map<String, dynamic> raw) {
  if (tribeCirclesLooksLikeVillageFeed(raw)) return null;
  final source = tribeCirclesSourceMap(raw);
  final name = tribeCirclesNonEmpty(
    source['name'] ??
        source['tribeName'] ??
        source['tribe_name'] ??
        raw['name'] ??
        raw['tribeName'] ??
        raw['tribe_name'],
  );
  if (name == null) return null;

  final feed = tribeCirclesFeedRows(source).isNotEmpty
      ? tribeCirclesFeedRows(source)
      : tribeCirclesFeedRows(raw);
  final leaderboard = tribeCirclesLeaderboardRows(
    source['leaderboard'] ??
        source['rankings'] ??
        raw['leaderboard'] ??
        raw['rankings'],
  );
  final members = tribeCirclesNamedMembers(
    source['members'] ?? source['roster'] ?? raw['members'] ?? raw['roster'],
  );
  final subtitle = tribeCirclesNonEmpty(
    source['subtitle'] ??
        source['language'] ??
        raw['subtitle'] ??
        raw['language'],
  );
  final rank = tribeCirclesOptionalCount(source['rank'] ?? raw['rank']);
  final xp = tribeCirclesOptionalCount(
    source['xp'] ?? source['tribeXp'] ?? raw['xp'],
  );
  final xpGoal = tribeCirclesOptionalCount(
    source['xpGoal'] ?? source['xp_goal'] ?? raw['xpGoal'],
  );

  return <String, dynamic>{
    'name': name,
    if (subtitle != null) 'subtitle': subtitle,
    if (rank != null) 'rank': rank,
    if (xp != null) 'xp': xp,
    if (xpGoal != null) 'xpGoal': xpGoal,
    'feed': feed,
    'leaderboard': leaderboard,
    'members': members,
  };
}

/// Route-arg parser used by tests. The live screen default path calls the
/// authenticated tribes API when route args are missing.
Future<Map<String, dynamic>?> defaultMyTribeLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs == null) return null;
  return myTribePayloadFromMap(routeArgs);
}

String? _membershipTribeId(Map<String, dynamic> membership) {
  final nested = membership['tribe'];
  if (nested is Map) {
    final nestedId = tribeCirclesNonEmpty(
      nested['id'] ?? nested['tribe_id'] ?? nested['tribeId'],
    );
    if (nestedId != null) return nestedId;
  }
  return tribeCirclesNonEmpty(
    membership['tribe_id'] ?? membership['tribeId'] ?? membership['id'],
  );
}

Map<String, dynamic> _membershipTribeMap(Map<String, dynamic> membership) {
  final nested = membership['tribe'];
  if (nested is Map) return Map<String, dynamic>.from(nested);
  return Map<String, dynamic>.from(membership);
}

/// Loads the signed-in learner's tribe from GET /api/tribes/me, then details
/// and activity for that tribe id. Does not call village feed or voice-message
/// routes. Returns null when the learner has no tribe or the API fails.
Future<Map<String, dynamic>?> loadMyTribeFromAuthenticatedApi({
  required TribesService tribesService,
  String userId = '',
}) async {
  final memberships = await tribesService.getUserTribes(userId);
  if (memberships.isEmpty) return null;

  final membership = memberships.first;
  final tribeId = _membershipTribeId(membership);
  var details = _membershipTribeMap(membership);

  if (tribeId != null) {
    try {
      final raw = tribePayload(await tribesService.getTribe(tribeId));
      if (raw.isNotEmpty) {
        details = <String, dynamic>{...details, ...raw};
      }
    } catch (_) {
      // Keep membership fields when details fail; name is still required below.
    }
  }

  List<dynamic> activities = const [];
  if (tribeId != null) {
    try {
      activities = await tribesService.getTribeActivity(tribeId);
    } catch (_) {
      activities = const [];
    }
  }

  final merged = <String, dynamic>{
    ...details,
    if (tribeId != null) 'id': tribeId,
    'activity': activities,
  };
  return myTribePayloadFromMap(merged);
}

class MyTribeScreen extends ConsumerStatefulWidget {
  const MyTribeScreen({
    super.key,
    this.tribeLoader,
  });

  /// When null, route args are tried first, then the authenticated tribes API.
  final MyTribeLoader? tribeLoader;

  @override
  ConsumerState<MyTribeScreen> createState() => _MyTribeScreenState();
}

class _MyTribeScreenState extends ConsumerState<MyTribeScreen> {
  bool _loading = true;
  Map<String, dynamic>? _payload;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTribe());
  }

  Future<void> _loadTribe() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _payload = null;
    });

    final route = ModalRoute.of(context)?.settings.arguments;
    Map<String, dynamic>? routeArgs;
    if (route is Map) {
      routeArgs = Map<String, dynamic>.from(route);
    }

    Map<String, dynamic>? payload;
    try {
      if (widget.tribeLoader != null) {
        payload = await widget.tribeLoader!(routeArgs: routeArgs);
      } else {
        payload = await defaultMyTribeLoader(routeArgs: routeArgs);
        payload ??= await loadMyTribeFromAuthenticatedApi(
          tribesService: ref.read(tribesServiceProvider),
          userId: ref.read(userProvider)?.id.toString() ?? '',
        );
      }
    } catch (_) {
      payload = null;
    }

    if (!mounted) return;
    final parsed = payload == null ? null : myTribePayloadFromMap(payload);
    setState(() {
      _loading = false;
      _payload = parsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GriotScaffold(
      appBar: AppBar(title: const Text('My Tribe')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _payload == null
                ? TribeCirclesUnavailable(
                    l10n: l10n,
                    onRetry: _loadTribe,
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 16.h),
                        _buildTotemHeader(context, _payload!),
                        if (_payload!['xp'] != null &&
                            _payload!['xpGoal'] != null) ...[
                          SizedBox(height: 20.h),
                          _buildXpProgress(context, _payload!),
                        ],
                        if (((_payload!['members'] as List?) ?? const [])
                            .isNotEmpty) ...[
                          SizedBox(height: 24.h),
                          _buildMembers(_payload!),
                        ],
                        SizedBox(height: 24.h),
                        _buildFeedAndLeaderboard(context, _payload!),
                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildTotemHeader(BuildContext context, Map<String, dynamic> payload) {
    final rank = payload['rank'] as int?;
    return Row(
      children: [
        Container(
          width: 56.r,
          height: 56.r,
          decoration: BoxDecoration(
            gradient: ModernGriotGradients.signatureGradient,
            shape: BoxShape.circle,
            boxShadow: ModernGriotShadows.md,
          ),
          child: Icon(Icons.nights_stay_rounded,
              size: 28.sp, color: ModernGriotColors.onPrimary),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(payload['name'] as String,
                  style: ModernGriotTypography.titleLarge()),
              if (payload['subtitle'] != null) ...[
                SizedBox(height: 2.h),
                Text(payload['subtitle'] as String,
                    style: ModernGriotTypography.bodySmall()),
              ],
            ],
          ),
        ),
        if (rank != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              gradient: ModernGriotGradients.signatureGradient,
              borderRadius: ModernGriotRadius.borderPill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.emoji_events_rounded,
                    size: 14.sp, color: Colors.white),
                SizedBox(width: 4.w),
                Text('Rank $rank',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    )),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildXpProgress(BuildContext context, Map<String, dynamic> payload) {
    final xp = payload['xp'] as int;
    final goal = payload['xpGoal'] as int;
    final remaining = goal > xp ? goal - xp : 0;
    final ratio = goal <= 0 ? 0.0 : (xp / goal).clamp(0.0, 1.0);
    return GriotCard(
      surfaceLevel: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tribe XP', style: ModernGriotTypography.titleSmall()),
              Text('$xp / $goal',
                  style: ModernGriotTypography.labelMedium(
                      color: ModernGriotColors.primaryContainer)),
            ],
          ),
          SizedBox(height: 10.h),
          GriotProgressBar(value: ratio, showGlowTip: true),
          SizedBox(height: 8.h),
          Text('$remaining XP to next milestone',
              style: ModernGriotTypography.bodySmall()),
        ],
      ),
    );
  }

  Widget _buildMembers(Map<String, dynamic> payload) {
    final members = (payload['members'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .where((item) => (item['name']?.toString().trim().isNotEmpty ?? false))
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Members', style: ModernGriotTypography.titleSmall()),
        SizedBox(height: 10.h),
        ...members.map(
          (member) => Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Text(
              member['name']?.toString() ?? '',
              style: ModernGriotTypography.bodySmall(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedAndLeaderboard(
    BuildContext context,
    Map<String, dynamic> payload,
  ) {
    final feed = (payload['feed'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
    final leaderboard = (payload['leaderboard'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tribe Feed', style: ModernGriotTypography.titleSmall()),
              SizedBox(height: 10.h),
              if (feed.isEmpty)
                Text(
                  AppLocalizations.of(context)?.content_not_available_yet ?? '',
                  style: ModernGriotTypography.bodySmall(),
                )
              else
                ...feed.map((post) => _buildFeedItem(context, post)),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Top 5', style: ModernGriotTypography.titleSmall()),
              SizedBox(height: 10.h),
              if (leaderboard.isEmpty)
                Text(
                  AppLocalizations.of(context)?.commonStateUnavailable ?? '',
                  style: ModernGriotTypography.bodySmall(),
                )
              else
                ...leaderboard.asMap().entries.map(
                      (e) => _buildLeaderRow(context, e.key + 1, e.value),
                    ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeedItem(BuildContext context, Map<String, dynamic> post) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: ModernGriotColors.surfaceContainerLow,
          borderRadius: ModernGriotRadius.borderLg,
        ),
        child: Row(
          children: [
            Container(
              width: 28.r,
              height: 28.r,
              decoration: BoxDecoration(
                color: ModernGriotColors.primary.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.forum_rounded,
                  size: 14.sp, color: ModernGriotColors.primary),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post['text']?.toString() ?? '',
                      style: ModernGriotTypography.bodySmall(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  if (post['time'] != null)
                    Text(post['time'].toString(),
                        style: TextStyle(
                          fontSize: 9.sp,
                          color: ModernGriotColors.onSurfaceVariant,
                        )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderRow(
    BuildContext context,
    int rank,
    Map<String, dynamic> entry,
  ) {
    final name = entry['name']?.toString() ?? '';
    final initials = name.isEmpty
        ? ''
        : name
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: ModernGriotColors.surfaceContainerLow,
          borderRadius: ModernGriotRadius.borderMd,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 18.w,
              child: Text('$rank',
                  style: ModernGriotTypography.labelSmall(
                      color: rank <= 3
                          ? ModernGriotColors.primaryContainer
                          : ModernGriotColors.onSurfaceVariant)),
            ),
            Container(
              width: 22.r,
              height: 22.r,
              decoration: const BoxDecoration(
                color: ModernGriotColors.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(initials,
                    style: TextStyle(
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w700,
                      color: ModernGriotColors.onSurface,
                    )),
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(name,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w500,
                    color: ModernGriotColors.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

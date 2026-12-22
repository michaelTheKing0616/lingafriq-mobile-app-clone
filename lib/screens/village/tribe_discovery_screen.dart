import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/village_navigation.dart';
import 'package:lingafriq/screens/village/tribe_hub_screen.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Loads live tribe discovery data from route args or an injected payload.
typedef TribeDiscoveryLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

/// Reads named tribes and an optional real leaderboard. Returns null when
/// the payload has no real tribe rows.
Map<String, dynamic>? tribeDiscoveryPayloadFromMap(Map<String, dynamic> raw) {
  if (tribeCirclesLooksLikeVillageFeed(raw)) return null;
  final nested = raw['discovery'] ?? raw['tribesPayload'] ?? raw['payload'];
  final source = nested is Map
      ? Map<String, dynamic>.from(nested)
      : Map<String, dynamic>.from(raw);

  final tribes = _namedDiscoverTribes(
    source['tribes'] ?? raw['tribes'] ?? source['circles'] ?? raw['circles'],
  );
  final leaderboard = tribeCirclesLeaderboardRows(
    source['leaderboard'] ??
        source['rankings'] ??
        raw['leaderboard'] ??
        raw['rankings'],
  );

  if (tribes.isEmpty && leaderboard.isEmpty) return null;

  return <String, dynamic>{
    'tribes': tribes,
    'leaderboard': leaderboard,
  };
}

List<Map<String, dynamic>> _namedDiscoverTribes(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = tribeCirclesNonEmpty(
      map['name'] ?? map['tribeName'] ?? map['tribe_name'] ?? map['title'],
    );
    if (name == null) continue;
    out.add(<String, dynamic>{
      'name': name,
      if (tribeCirclesNonEmpty(map['motto'] ?? map['description']) != null)
        'motto': tribeCirclesNonEmpty(map['motto'] ?? map['description']),
      if (tribeCirclesNonEmpty(map['emoji']) != null)
        'emoji': tribeCirclesNonEmpty(map['emoji']),
      if (tribeCirclesOptionalCount(
            map['members'] ?? map['members_count'] ?? map['membersCount'],
          ) !=
          null)
        'members': tribeCirclesOptionalCount(
          map['members'] ?? map['members_count'] ?? map['membersCount'],
        ),
      if (tribeCirclesOptionalCount(map['xp'] ?? map['points']) != null)
        'xp': tribeCirclesOptionalCount(map['xp'] ?? map['points']),
    });
  }
  return out;
}

/// Default loader: discovery data from route args only. No village feed or
/// voice-message list calls.
Future<Map<String, dynamic>?> defaultTribeDiscoveryLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs == null) return null;
  return tribeDiscoveryPayloadFromMap(routeArgs);
}

class TribeDiscoveryScreen extends ConsumerStatefulWidget {
  const TribeDiscoveryScreen({
    super.key,
    this.discoveryLoader = defaultTribeDiscoveryLoader,
  });

  final TribeDiscoveryLoader discoveryLoader;

  @override
  ConsumerState<TribeDiscoveryScreen> createState() =>
      _TribeDiscoveryScreenState();
}

class _TribeDiscoveryScreenState extends ConsumerState<TribeDiscoveryScreen> {
  bool _loading = true;
  Map<String, dynamic>? _payload;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDiscovery());
  }

  Future<void> _loadDiscovery() async {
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
      payload = await widget.discoveryLoader(routeArgs: routeArgs);
    } catch (_) {
      payload = null;
    }

    if (!mounted) return;
    final parsed =
        payload == null ? null : tribeDiscoveryPayloadFromMap(payload);
    setState(() {
      _loading = false;
      _payload = parsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GriotScaffold(
      floatingActionButton: _payload == null
          ? null
          : GriotFab(
              icon: Icons.add_rounded,
              onPressed: () {
                HapticFeedback.mediumImpact();
                VillageNavigation.pushTribeHub(context);
              },
              heroTag: 'create_tribe',
            ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _payload == null
                ? TribeCirclesUnavailable(
                    l10n: l10n,
                    onRetry: _loadDiscovery,
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 16.h),
                        _buildHeader(context),
                        SizedBox(height: 28.h),
                        if ((_payload!['leaderboard'] as List).isNotEmpty) ...[
                          _buildLeaderboard(context, _payload!),
                          SizedBox(height: 32.h),
                        ],
                        if ((_payload!['tribes'] as List).isNotEmpty)
                          _buildFindTribeSection(context, _payload!),
                        SizedBox(height: 80.h),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: ModernGriotColors.surfaceContainerLow,
                  shape: BoxShape.circle,
                  boxShadow: ModernGriotShadows.sm,
                ),
                child: Icon(Icons.arrow_back_rounded, size: 20.sp),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text('Tribe Discovery',
                  style: ModernGriotTypography.titleLarge()),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Padding(
          padding: EdgeInsets.only(left: 52.w),
          child: Text('Find your people. Compete. Rise together.',
              style: ModernGriotTypography.bodySmall()),
        ),
      ],
    );
  }

  Widget _buildLeaderboard(BuildContext context, Map<String, dynamic> payload) {
    final rows = (payload['leaderboard'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Global Leaderboard',
            style: ModernGriotTypography.titleMedium()),
        SizedBox(height: 16.h),
        ...rows.asMap().entries.map((entry) {
          final row = entry.value;
          final xp = row['xp'] as int?;
          return Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: GriotCard(
              surfaceLevel: 1,
              padding: EdgeInsets.all(12.r),
              child: Row(
                children: [
                  Text('${entry.key + 1}',
                      style: ModernGriotTypography.labelMedium()),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(row['name']?.toString() ?? '',
                        style: ModernGriotTypography.titleSmall()),
                  ),
                  if (xp != null)
                    Text('$xp XP',
                        style: ModernGriotTypography.bodySmall(
                            color: ModernGriotColors.primary)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFindTribeSection(
    BuildContext context,
    Map<String, dynamic> payload,
  ) {
    final tribes = (payload['tribes'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Find your Tribe', style: ModernGriotTypography.titleMedium()),
        SizedBox(height: 14.h),
        ...tribes.map((tribe) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _buildTribeCard(context, tribe),
          );
        }),
      ],
    );
  }

  Widget _buildTribeCard(BuildContext context, Map<String, dynamic> tribe) {
    final members = tribe['members'] as int?;
    final emoji = tribe['emoji'] as String? ?? '🏛️';
    final motto = tribe['motto'] as String?;
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        VillageNavigation.pushTribeHub(context);
      },
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: ModernGriotColors.surfaceContainerLow,
          borderRadius: ModernGriotRadius.borderXl,
          boxShadow: ModernGriotShadows.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44.r,
              height: 44.r,
              decoration: BoxDecoration(
                color: LingAfriqTokens.hexFF7B5733.withAlpha(20),
                borderRadius: ModernGriotRadius.borderLg,
              ),
              child: Center(
                  child: Text(emoji, style: TextStyle(fontSize: 22.sp))),
            ),
            SizedBox(height: 12.h),
            Text(tribe['name']?.toString() ?? '',
                style: ModernGriotTypography.titleSmall()),
            if (motto != null) ...[
              SizedBox(height: 2.h),
              Text(motto,
                  style: ModernGriotTypography.bodySmall(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
            SizedBox(height: 12.h),
            Row(
              children: [
                if (members != null) ...[
                  Icon(Icons.group_rounded,
                      size: 14.sp, color: ModernGriotColors.onSurfaceVariant),
                  SizedBox(width: 4.w),
                  Text('$members', style: ModernGriotTypography.labelSmall()),
                ],
                const Spacer(),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: LingAfriqTokens.hexFF7B5733.withAlpha(20),
                    borderRadius: ModernGriotRadius.borderPill,
                  ),
                  child: Text('Join',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: LingAfriqTokens.hexFF7B5733,
                      )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/village_navigation.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Loads live tribe hub data from route args or an injected payload.
typedef TribeHubLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

String? tribeCirclesNonEmpty(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

int? tribeCirclesOptionalCount(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String? tribeCirclesPersonName(Map<String, dynamic> map) {
  return tribeCirclesNonEmpty(
    map['name'] ??
        map['user_name'] ??
        map['userName'] ??
        map['display_name'] ??
        map['displayName'] ??
        map['username'] ??
        map['author'],
  );
}

Map<String, dynamic> tribeCirclesSourceMap(Map<String, dynamic> raw) {
  final nested = raw['tribe'] ?? raw['hub'] ?? raw['circle'] ?? raw['payload'];
  if (nested is Map) return Map<String, dynamic>.from(nested);
  return Map<String, dynamic>.from(raw);
}

bool tribeCirclesLooksLikeVillageFeed(Map<String, dynamic> raw) {
  final hasTribeIdentity = tribeCirclesNonEmpty(
        raw['name'] ??
            raw['tribeName'] ??
            raw['tribe_name'] ??
            raw['id'] ??
            raw['tribeId'] ??
            raw['tribe_id'],
      ) !=
      null;
  if (hasTribeIdentity) return false;
  return raw.containsKey('posts') ||
      raw.containsKey('feed') ||
      raw.containsKey('voiceMessages') ||
      raw.containsKey('voice_messages');
}

List<Map<String, dynamic>> tribeCirclesNamedMembers(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is String) {
      final name = item.trim();
      if (name.isEmpty) continue;
      out.add(<String, dynamic>{'name': name});
      continue;
    }
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = tribeCirclesPersonName(map);
    if (name == null) continue;
    out.add(<String, dynamic>{
      'name': name,
      if (tribeCirclesOptionalCount(map['xp'] ?? map['points']) != null)
        'xp': tribeCirclesOptionalCount(map['xp'] ?? map['points']),
    });
  }
  return out;
}

/// Tribe feed rows only. Village café/feed posts are ignored.
List<Map<String, dynamic>> tribeCirclesFeedRows(Map<String, dynamic> source) {
  final raw = source['tribeFeed'] ??
      source['tribe_feed'] ??
      source['activity'] ??
      source['tribeActivity'] ??
      source['tribe_activity'] ??
      source['feed'];
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final text = tribeCirclesNonEmpty(
      map['text'] ??
          map['body'] ??
          map['message'] ??
          map['content'] ??
          map['action'] ??
          map['description'],
    );
    final name = tribeCirclesPersonName(map);
    if (text == null || name == null) continue;
    out.add(<String, dynamic>{
      'text': text,
      'name': name,
      if (tribeCirclesNonEmpty(map['time'] ?? map['created_at'] ?? map['when']) !=
          null)
        'time': tribeCirclesNonEmpty(
          map['time'] ?? map['created_at'] ?? map['when'],
        ),
    });
  }
  return out;
}

List<Map<String, dynamic>> tribeCirclesLeaderboardRows(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = tribeCirclesPersonName(map) ??
        tribeCirclesNonEmpty(map['tribe'] ?? map['tribeName'] ?? map['title']);
    if (name == null) continue;
    out.add(<String, dynamic>{
      'name': name,
      if (tribeCirclesOptionalCount(map['xp'] ?? map['points'] ?? map['score']) !=
          null)
        'xp': tribeCirclesOptionalCount(
          map['xp'] ?? map['points'] ?? map['score'],
        ),
      if (tribeCirclesOptionalCount(map['members'] ?? map['members_count']) !=
          null)
        'members': tribeCirclesOptionalCount(
          map['members'] ?? map['members_count'],
        ),
    });
  }
  return out;
}

/// Reads a real tribe identity from a payload. Returns null when missing.
Map<String, dynamic>? tribeHubPayloadFromMap(Map<String, dynamic> raw) {
  if (tribeCirclesLooksLikeVillageFeed(raw)) return null;
  final source = tribeCirclesSourceMap(raw);
  if (tribeCirclesLooksLikeVillageFeed(source) &&
      tribeCirclesNonEmpty(source['name'] ?? raw['name']) == null) {
    return null;
  }

  final name = tribeCirclesNonEmpty(
    source['name'] ??
        source['tribeName'] ??
        source['tribe_name'] ??
        raw['name'] ??
        raw['tribeName'] ??
        raw['tribe_name'],
  );
  if (name == null) return null;

  final members = tribeCirclesNamedMembers(
    source['members'] ??
        source['roster'] ??
        source['seekers'] ??
        raw['members'] ??
        raw['roster'],
  );
  final membersCount = tribeCirclesOptionalCount(
    source['members_count'] ??
        source['membersCount'] ??
        source['member_count'] ??
        raw['members_count'] ??
        raw['membersCount'],
  );
  final activeSeekers = tribeCirclesOptionalCount(
    source['activeSeekers'] ??
        source['active_seekers'] ??
        raw['activeSeekers'] ??
        raw['active_seekers'],
  );
  final rank = tribeCirclesOptionalCount(
    source['rank'] ?? raw['rank'],
  );
  final villageLevel = tribeCirclesNonEmpty(
    source['villageLevel'] ??
        source['village_level'] ??
        source['level'] ??
        raw['villageLevel'] ??
        raw['level'],
  );
  final nextTier = tribeCirclesNonEmpty(
    source['nextTier'] ?? source['next_tier'] ?? raw['nextTier'],
  );
  final subtitle = tribeCirclesNonEmpty(
    source['subtitle'] ??
        source['language'] ??
        source['language_tag'] ??
        raw['subtitle'] ??
        raw['language'],
  );

  return <String, dynamic>{
    'name': name,
    if (subtitle != null) 'subtitle': subtitle,
    if (membersCount != null) 'membersCount': membersCount,
    if (activeSeekers != null) 'activeSeekers': activeSeekers,
    if (rank != null) 'rank': rank,
    if (villageLevel != null) 'villageLevel': villageLevel,
    if (nextTier != null) 'nextTier': nextTier,
    'members': members,
  };
}

/// Default loader: tribe hub data from route args only. No village feed or
/// voice-message list calls.
Future<Map<String, dynamic>?> defaultTribeHubLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs == null) return null;
  return tribeHubPayloadFromMap(routeArgs);
}

class TribeHubScreen extends ConsumerStatefulWidget {
  const TribeHubScreen({
    super.key,
    this.hubLoader = defaultTribeHubLoader,
  });

  final TribeHubLoader hubLoader;

  @override
  ConsumerState<TribeHubScreen> createState() => _TribeHubScreenState();
}

class _TribeHubScreenState extends ConsumerState<TribeHubScreen> {
  bool _loading = true;
  Map<String, dynamic>? _payload;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadHub());
  }

  Future<void> _loadHub() async {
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
      payload = await widget.hubLoader(routeArgs: routeArgs);
    } catch (_) {
      payload = null;
    }

    if (!mounted) return;
    final parsed = payload == null ? null : tribeHubPayloadFromMap(payload);
    setState(() {
      _loading = false;
      _payload = parsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GriotScaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _payload == null
                ? TribeCirclesUnavailable(
                    l10n: l10n,
                    onRetry: _loadHub,
                  )
                : _buildHub(context, _payload!),
      ),
    );
  }

  Widget _buildHub(BuildContext context, Map<String, dynamic> payload) {
    final members = (payload['members'] as List?)
            ?.whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false) ??
        const <Map<String, dynamic>>[];
    final membersCount = payload['membersCount'] as int?;
    final rank = payload['rank'] as int?;
    final villageLevel = payload['villageLevel'] as String?;
    final nextTier = payload['nextTier'] as String?;
    final activeSeekers = payload['activeSeekers'] as int?;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroBanner(
            context,
            name: payload['name'] as String,
            subtitle: payload['subtitle'] as String?,
            membersCount: membersCount,
            rank: rank,
          ),
          SizedBox(height: 20.h),
          if (villageLevel != null || nextTier != null || activeSeekers != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: _buildStatsBento(
                context,
                villageLevel: villageLevel,
                nextTier: nextTier,
                activeSeekers: activeSeekers,
              ),
            ),
          if (members.isNotEmpty) ...[
            SizedBox(height: 24.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: _buildRoster(members),
            ),
          ],
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(
    BuildContext context, {
    required String name,
    String? subtitle,
    int? membersCount,
    int? rank,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
      decoration: const BoxDecoration(
        gradient: ModernGriotGradients.signatureGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(ModernGriotRadius.xxl),
          bottomRight: Radius.circular(ModernGriotRadius.xxl),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: Icon(Icons.arrow_back_rounded,
                    size: 24.sp, color: Colors.white),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pushNamed('/settings');
                },
                child: Icon(Icons.settings_rounded,
                    size: 22.sp, color: Colors.white.withAlpha(180)),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(name,
              style: ModernGriotTypography.headlineLarge(color: Colors.white)),
          if (subtitle != null) ...[
            SizedBox(height: 4.h),
            Text(subtitle,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withAlpha(200),
                )),
          ],
          if (membersCount != null || rank != null) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                if (membersCount != null)
                  _buildStatPill(
                    context,
                    '$membersCount Members',
                    Icons.group_rounded,
                    onTap: () => Navigator.of(context).pushNamed('/my-tribe'),
                  ),
                if (membersCount != null && rank != null) SizedBox(width: 8.w),
                if (rank != null)
                  _buildStatPill(
                    context,
                    'Rank #$rank',
                    Icons.leaderboard_rounded,
                    onTap: () => Navigator.of(context).pushNamed(
                        '/${VillageRouteNames.interTribeLeaderboard}'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatPill(
    BuildContext context,
    String label,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    final child = Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(30),
        borderRadius: ModernGriotRadius.borderPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: Colors.white),
          SizedBox(width: 4.w),
          Text(label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              )),
        ],
      ),
    );
    if (onTap == null) return child;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: child,
    );
  }

  Widget _buildStatsBento(
    BuildContext context, {
    String? villageLevel,
    String? nextTier,
    int? activeSeekers,
  }) {
    final cards = <Widget>[];
    if (villageLevel != null) {
      cards.add(
        Expanded(
          child: GriotStatCard(
            icon: Icons.auto_stories_rounded,
            value: villageLevel,
            label: 'Village Level',
            iconColor: ModernGriotColors.primary,
            onTap: () => Navigator.of(context).pushNamed('/elder-hut'),
          ),
        ),
      );
    }
    if (nextTier != null) {
      if (cards.isNotEmpty) cards.add(SizedBox(width: 12.w));
      cards.add(
        Expanded(
          child: GriotStatCard(
            icon: Icons.trending_up_rounded,
            value: nextTier,
            label: 'Next Tier',
            iconColor: ModernGriotColors.secondary,
            onTap: () => Navigator.of(context)
                .pushNamed('/${VillageRouteNames.tonalLesson}'),
          ),
        ),
      );
    }
    if (activeSeekers != null) {
      if (cards.isNotEmpty) cards.add(SizedBox(width: 12.w));
      cards.add(
        Expanded(
          child: GriotStatCard(
            icon: Icons.person_search_rounded,
            value: '$activeSeekers',
            label: 'Active Seekers',
            iconColor: ModernGriotColors.primaryContainer,
            onTap: () => Navigator.of(context).pushNamed('/tribe-discovery'),
          ),
        ),
      );
    }
    return Row(children: cards);
  }

  Widget _buildRoster(List<Map<String, dynamic>> members) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Members', style: ModernGriotTypography.titleSmall()),
        SizedBox(height: 10.h),
        ...members.map((member) {
          return Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: GriotCard(
              surfaceLevel: 1,
              padding: EdgeInsets.all(12.r),
              child: Text(
                member['name']?.toString() ?? '',
                style: ModernGriotTypography.bodySmall(),
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Shared unavailable + Retry surface for tribe circle screens.
class TribeCirclesUnavailable extends StatelessWidget {
  const TribeCirclesUnavailable({
    super.key,
    required this.l10n,
    required this.onRetry,
  });

  final AppLocalizations? l10n;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => Navigator.maybePop(context),
              child: Icon(Icons.arrow_back_rounded, size: 24.sp),
            ),
          ),
          const Spacer(),
          Icon(Icons.groups_outlined,
              size: 48.sp, color: ModernGriotColors.onSurfaceVariant),
          SizedBox(height: 16.h),
          Text(
            l10n?.commonStateUnavailable ?? '',
            style: ModernGriotTypography.titleMedium(),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            l10n?.content_not_available_yet ??
                l10n?.liarLiar089UnderReview ??
                '',
            style: ModernGriotTypography.bodySmall(
              color: ModernGriotColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n?.lessonRetry ?? l10n?.liarLiar089Retry ?? ''),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_services_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/village/tribe_hub_screen.dart';
import 'package:lingafriq/services/gamification/competitions_service.dart';
import 'package:lingafriq/services/gamification/tribes_service.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Loads live inter-tribe ranking data from route args or an injected payload.
typedef InterTribeLeaderboardLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

String? _nonEmpty(dynamic value) => tribeCirclesNonEmpty(value);

int? _optionalCount(dynamic value) => tribeCirclesOptionalCount(value);

bool _looksLikeVillageFeed(Map<String, dynamic> raw) {
  return tribeCirclesLooksLikeVillageFeed(raw);
}

Map<String, dynamic> _sourceMap(Map<String, dynamic> raw) {
  final nested = raw['leaderboardPayload'] ??
      raw['ranking'] ??
      raw['payload'] ??
      raw['data'];
  if (nested is Map) return Map<String, dynamic>.from(nested);
  return Map<String, dynamic>.from(raw);
}

String? _tribeName(Map<String, dynamic> map) {
  return _nonEmpty(
    map['name'] ??
        map['tribeName'] ??
        map['tribe_name'] ??
        map['tribe'] ??
        map['title'] ??
        map['subject_name'] ??
        map['subjectName'],
  );
}

String? _tribeId(Map<String, dynamic> map) {
  return _nonEmpty(
    map['id'] ??
        map['tribe_id'] ??
        map['tribeId'] ??
        map['subject_id'] ??
        map['subjectId'],
  );
}

int? _tribeXp(Map<String, dynamic> map) {
  return _optionalCount(
    map['xp'] ??
        map['points'] ??
        map['score'] ??
        map['total_xp'] ??
        map['totalXp'] ??
        map['tribe_xp'] ??
        map['tribeXp'],
  );
}

String? _trend(dynamic value) {
  final text = _nonEmpty(value)?.toLowerCase();
  if (text == 'up' || text == 'down' || text == 'stable') return text;
  return null;
}

/// Ranked tribe rows from a list payload. Rows without a real name are dropped.
/// Missing XP stays absent.
List<Map<String, dynamic>> interTribeLeaderboardRows(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = _tribeName(map);
    if (name == null) continue;
    final xp = _tribeXp(map);
    final rank = _optionalCount(map['rank'] ?? map['position']);
    final emoji = _nonEmpty(map['emoji'] ?? map['emblem']);
    final trend = _trend(map['trend'] ?? map['movement']);
    out.add(<String, dynamic>{
      'name': name,
      if (_tribeId(map) != null) 'id': _tribeId(map),
      if (xp != null) 'xp': xp,
      if (rank != null) 'rank': rank,
      if (emoji != null) 'emoji': emoji,
      if (trend != null) 'trend': trend,
    });
  }
  return out;
}

List<Map<String, dynamic>> _rowsFromScoresMap(dynamic raw) {
  if (raw is! Map) return const [];
  final scored = <Map<String, dynamic>>[];
  raw.forEach((key, value) {
    final name = _nonEmpty(key);
    final xp = _optionalCount(value);
    if (name == null || xp == null) return;
    scored.add(<String, dynamic>{'name': name, 'xp': xp});
  });
  scored.sort((a, b) => (b['xp'] as int).compareTo(a['xp'] as int));
  return scored;
}

List<Map<String, dynamic>> _rankedTribesWithXp(dynamic raw) {
  if (raw is! List) return const [];
  final scored = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = _tribeName(map);
    final xp = _tribeXp(map);
    if (name == null || xp == null) continue;
    scored.add(<String, dynamic>{
      'name': name,
      'xp': xp,
      if (_tribeId(map) != null) 'id': _tribeId(map),
      if (_nonEmpty(map['emoji'] ?? map['emblem']) != null)
        'emoji': _nonEmpty(map['emoji'] ?? map['emblem']),
    });
  }
  scored.sort((a, b) => (b['xp'] as int).compareTo(a['xp'] as int));
  return scored;
}

Map<String, dynamic>? _yourTribeFrom(dynamic raw) {
  if (raw is String) {
    final name = _nonEmpty(raw);
    if (name == null) return null;
    return <String, dynamic>{'name': name};
  }
  if (raw is! Map) return null;
  final map = Map<String, dynamic>.from(raw);
  final nested = map['tribe'];
  final source = nested is Map ? Map<String, dynamic>.from(nested) : map;
  final name = _tribeName(source) ?? _tribeName(map);
  if (name == null) return null;
  final xp = _tribeXp(source) ?? _tribeXp(map);
  final rank = _optionalCount(
    source['rank'] ?? source['position'] ?? map['rank'] ?? map['position'],
  );
  final emoji = _nonEmpty(source['emoji'] ?? map['emoji']);
  return <String, dynamic>{
    'name': name,
    if (_tribeId(source) != null || _tribeId(map) != null)
      'id': _tribeId(source) ?? _tribeId(map),
    if (xp != null) 'xp': xp,
    if (rank != null) 'rank': rank,
    if (emoji != null) 'emoji': emoji,
  };
}

Map<String, dynamic>? _yourTribeMatchingRows(
  Map<String, dynamic>? yourTribe,
  List<Map<String, dynamic>> rows,
) {
  if (yourTribe == null) return null;
  final yourName = yourTribe['name'] as String;
  final yourId = yourTribe['id'] as String?;
  for (final row in rows) {
    final sameId = yourId != null && row['id'] == yourId;
    final sameName = row['name'] == yourName;
    if (!sameId && !sameName) continue;
    return <String, dynamic>{
      ...yourTribe,
      if (yourTribe['xp'] == null && row['xp'] != null) 'xp': row['xp'],
      if (yourTribe['rank'] == null && row['rank'] != null) 'rank': row['rank'],
      if (yourTribe['emoji'] == null && row['emoji'] != null)
        'emoji': row['emoji'],
    };
  }
  return yourTribe;
}

/// Reads ranked tribes, optional XP, and optional learner tribe.
/// Village feed posts and voice messages are ignored.
Map<String, dynamic>? interTribeLeaderboardPayloadFromMap(
  Map<String, dynamic> raw,
) {
  if (_looksLikeVillageFeed(raw)) return null;
  final source = _sourceMap(raw);
  if (_looksLikeVillageFeed(source) &&
      source['leaderboard'] == null &&
      source['rankings'] == null &&
      source['results'] == null) {
    return null;
  }

  var rows = interTribeLeaderboardRows(
    source['leaderboard'] ??
        source['rankings'] ??
        source['results'] ??
        source['entries'] ??
        source['rows'] ??
        raw['leaderboard'] ??
        raw['rankings'] ??
        raw['results'] ??
        raw['entries'] ??
        raw['rows'],
  );
  if (rows.isEmpty) {
    rows = _rowsFromScoresMap(source['scores'] ?? raw['scores']);
  }
  if (rows.isEmpty) {
    rows = _rankedTribesWithXp(source['tribes'] ?? raw['tribes']);
  }
  if (rows.isEmpty) return null;

  final yourTribe = _yourTribeMatchingRows(
    _yourTribeFrom(
      source['yourTribe'] ??
          source['your_tribe'] ??
          source['me'] ??
          raw['yourTribe'] ??
          raw['your_tribe'] ??
          raw['me'],
    ),
    rows,
  );

  return <String, dynamic>{
    'rows': rows,
    if (yourTribe != null) 'yourTribe': yourTribe,
  };
}

/// Route-arg parser used by tests. The live screen default path calls the
/// authenticated tribes and competitions APIs when route args are missing.
Future<Map<String, dynamic>?> defaultInterTribeLeaderboardLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs == null) return null;
  return interTribeLeaderboardPayloadFromMap(routeArgs);
}

List<dynamic> _asList(dynamic raw) {
  if (raw is List) return raw;
  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    final nested = map['data'] ??
        map['results'] ??
        map['competitions'] ??
        map['items'] ??
        map['entries'];
    if (nested is List) return nested;
  }
  return const [];
}

Map<String, dynamic>? _asMap(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return null;
}

Future<Map<String, dynamic>?> _payloadFromEventsCurrent(Dio dio) async {
  final response = await dio.get(
    ApiContract.url(ApiContract.tribes.eventsCurrent),
  );
  final data = _asMap(response.data);
  if (data == null) return null;
  return interTribeLeaderboardPayloadFromMap(data);
}

Future<Map<String, dynamic>?> _payloadFromCompetitions(
  CompetitionsService competitionsService,
) async {
  final competitions = _asList(
    await competitionsService.getCompetitions(
      status: 'active',
      type: 'tribe_vs_tribe',
    ),
  );
  if (competitions.isEmpty) return null;
  final first = _asMap(competitions.first);
  if (first == null) return null;
  final competitionId = _nonEmpty(first['_id'] ?? first['id']);
  if (competitionId == null) {
    return interTribeLeaderboardPayloadFromMap(first);
  }
  final results = await competitionsService.getCompetitionResults(competitionId);
  return interTribeLeaderboardPayloadFromMap(<String, dynamic>{
    ...first,
    ...results,
  });
}

Future<Map<String, dynamic>?> _yourTribeFromMemberships(
  TribesService tribesService,
  String userId,
) async {
  final memberships = await tribesService.getUserTribes(userId);
  if (memberships.isEmpty) return null;
  return _yourTribeFrom(memberships.first);
}

/// Loads ranked tribes from existing authenticated APIs. Does not call village
/// feed or voice-message routes. Returns null when no real ranking exists.
Future<Map<String, dynamic>?> loadInterTribeLeaderboardFromAuthenticatedApi({
  required Dio dio,
  required TribesService tribesService,
  required CompetitionsService competitionsService,
  String userId = '',
}) async {
  Map<String, dynamic>? payload;

  try {
    payload = await _payloadFromEventsCurrent(dio);
  } catch (_) {
    payload = null;
  }

  if (payload == null) {
    try {
      payload = await _payloadFromCompetitions(competitionsService);
    } catch (_) {
      payload = null;
    }
  }

  if (payload == null) {
    try {
      final tribes = await tribesService.getAllTribes();
      payload = interTribeLeaderboardPayloadFromMap(<String, dynamic>{
        'tribes': tribes,
      });
    } catch (_) {
      payload = null;
    }
  }

  if (payload == null) return null;

  if (payload['yourTribe'] == null) {
    try {
      final yourTribe = await _yourTribeFromMemberships(tribesService, userId);
      if (yourTribe != null) {
        final rows = (payload['rows'] as List)
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false);
        payload = <String, dynamic>{
          ...payload,
          'yourTribe': _yourTribeMatchingRows(yourTribe, rows),
        };
      }
    } catch (_) {
      // Keep ranking rows when the learner tribe cannot be loaded.
    }
  }

  return payload;
}

class InterTribeLeaderboardScreen extends ConsumerStatefulWidget {
  const InterTribeLeaderboardScreen({
    super.key,
    this.leaderboardLoader,
  });

  /// When null, route args are tried first, then authenticated ranking APIs.
  final InterTribeLeaderboardLoader? leaderboardLoader;

  @override
  ConsumerState<InterTribeLeaderboardScreen> createState() =>
      _InterTribeLeaderboardScreenState();
}

class _InterTribeLeaderboardScreenState
    extends ConsumerState<InterTribeLeaderboardScreen> {
  int _selectedFilter = 0;
  bool _loading = true;
  Map<String, dynamic>? _payload;

  static const _filterLabels = ['Weekly', 'Monthly', 'All-Time'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLeaderboard());
  }

  Future<void> _loadLeaderboard() async {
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
      if (widget.leaderboardLoader != null) {
        payload = await widget.leaderboardLoader!(routeArgs: routeArgs);
      } else {
        payload = await defaultInterTribeLeaderboardLoader(routeArgs: routeArgs);
        payload ??= await loadInterTribeLeaderboardFromAuthenticatedApi(
          dio: ref.read(client),
          tribesService: ref.read(tribesServiceProvider),
          competitionsService: ref.read(competitionsServiceProvider),
          userId: ref.read(userProvider)?.id.toString() ?? '',
        );
      }
    } catch (_) {
      payload = null;
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _payload =
          payload == null ? null : interTribeLeaderboardPayloadFromMap(payload);
    });
  }

  List<Map<String, dynamic>> get _rows {
    final raw = _payload?['rows'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  bool get _showPodium {
    final rows = _rows;
    if (rows.length < 3) return false;
    return rows.take(3).every((row) => row['rank'] is int);
  }

  Map<String, dynamic>? get _yourTribe {
    final raw = _payload?['yourTribe'];
    if (raw is! Map) return null;
    return Map<String, dynamic>.from(raw);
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
                    onRetry: _loadLeaderboard,
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 16.h),
                        _buildHeader(context),
                        SizedBox(height: 20.h),
                        _buildFilterPills(context),
                        SizedBox(height: 24.h),
                        if (_showPodium) ...[
                          _buildPodium(context),
                          SizedBox(height: 24.h),
                        ],
                        if (_yourTribe != null) ...[
                          _buildYourTribeCard(context, _yourTribe!),
                          SizedBox(height: 20.h),
                        ],
                        _buildRankList(context),
                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Inter-Tribe Leaderboard',
                  style: ModernGriotTypography.titleLarge()),
              Text('Compete for continental glory',
                  style: ModernGriotTypography.bodySmall()),
            ],
          ),
        ),
        Icon(Icons.share_rounded,
            size: 22.sp, color: ModernGriotColors.onSurfaceVariant),
      ],
    );
  }

  Widget _buildFilterPills(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filterLabels.asMap().entries.map((e) {
          final isSelected = _selectedFilter == e.key;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: GriotChip(
              label: e.value,
              selected: isSelected,
              onTap: () {
                setState(() => _selectedFilter = e.key);
                _loadLeaderboard();
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPodium(BuildContext context) {
    final top3 = _rows.take(3).toList();
    final medals = [
      LingAfriqTokens.hexFFFFD700,
      LingAfriqTokens.hexFFC0C0C0,
      LingAfriqTokens.hexFFCD7F32,
    ];
    final heights = [180.h, 130.h, 100.h];

    return SizedBox(
      height: 240.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _buildPodiumColumn(top3[1], 2, medals[1], heights[1]),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: _buildPodiumColumn(top3[0], 1, medals[0], heights[0]),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: _buildPodiumColumn(top3[2], 3, medals[2], heights[2]),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumColumn(
      Map<String, dynamic> tribe, int rank, Color medal, double height) {
    const medalIcons = [
      Icons.workspace_premium_rounded,
      Icons.workspace_premium_rounded,
      Icons.workspace_premium_rounded,
    ];
    final emoji = tribe['emoji'] as String?;
    final xp = tribe['xp'] as int?;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 40.r,
          height: 40.r,
          decoration: BoxDecoration(
            color: medal.withAlpha(30),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: emoji != null
                ? Text(emoji, style: TextStyle(fontSize: 22.sp))
                : Icon(Icons.groups_rounded, size: 20.sp),
          ),
        ),
        SizedBox(height: 4.h),
        Text(tribe['name']?.toString() ?? '',
            style: ModernGriotTypography.labelMedium(),
            textAlign: TextAlign.center),
        if (xp != null)
          Text('$xp XP',
              style: ModernGriotTypography.bodySmall(
                  color: ModernGriotColors.primary)),
        SizedBox(height: 8.h),
        Expanded(
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(maxHeight: height),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [medal.withAlpha(180), medal.withAlpha(50)],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(ModernGriotRadius.lg),
              ),
            ),
            child: Center(
              child: Icon(medalIcons[rank - 1],
                  size: 28.sp, color: Colors.white.withAlpha(200)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildYourTribeCard(BuildContext context, Map<String, dynamic> tribe) {
    final emoji = tribe['emoji'] as String?;
    final xp = tribe['xp'] as int?;
    final rank = tribe['rank'] as int?;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LingAfriqTokens.hexFF9E3D00, LingAfriqTokens.hexFFFF7A35],
        ),
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.lg,
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: emoji != null
                  ? Text(emoji, style: TextStyle(fontSize: 22.sp))
                  : Icon(Icons.groups_rounded, size: 22.sp, color: Colors.white),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your Tribe — ${tribe['name']}',
                    style: ModernGriotTypography.titleSmall(color: Colors.white)),
                if (xp != null) ...[
                  SizedBox(height: 2.h),
                  Text('$xp XP',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withAlpha(200),
                      )),
                ],
              ],
            ),
          ),
          if (rank != null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(30),
                borderRadius: ModernGriotRadius.borderPill,
              ),
              child: Text('#$rank',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  )),
            ),
        ],
      ),
    );
  }

  Widget _buildRankList(BuildContext context) {
    final rows = _rows;
    final remaining = _showPodium ? rows.skip(3).toList() : rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rankings', style: ModernGriotTypography.titleSmall()),
        SizedBox(height: 10.h),
        ...remaining.map((row) {
          return _buildRankRow(context, row['rank'] as int?, row);
        }),
      ],
    );
  }

  Widget _buildRankRow(
      BuildContext context, int? rank, Map<String, dynamic> tribe) {
    final trend = tribe['trend'] as String?;
    final trendIcon = switch (trend) {
      'up' => Icons.trending_up_rounded,
      'down' => Icons.trending_down_rounded,
      'stable' => Icons.trending_flat_rounded,
      _ => null,
    };
    final trendColor = switch (trend) {
      'up' => LingAfriqTokens.hexFF16A34A,
      'down' => LingAfriqTokens.hexFFEF4444,
      _ => ModernGriotColors.onSurfaceVariant,
    };
    final emoji = tribe['emoji'] as String?;
    final xp = tribe['xp'] as int?;

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: ModernGriotColors.surfaceContainerLow,
          borderRadius: ModernGriotRadius.borderXl,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 28.w,
              child: rank == null
                  ? const SizedBox.shrink()
                  : Text('#$rank',
                      style: ModernGriotTypography.labelMedium(
                          color: ModernGriotColors.onSurfaceVariant)),
            ),
            Container(
              width: 36.r,
              height: 36.r,
              decoration: const BoxDecoration(
                color: ModernGriotColors.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: emoji != null
                    ? Text(emoji, style: TextStyle(fontSize: 18.sp))
                    : Icon(Icons.groups_rounded, size: 18.sp),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tribe['name']?.toString() ?? '',
                      style: ModernGriotTypography.titleSmall()),
                  if (xp != null)
                    Text('$xp XP',
                        style: ModernGriotTypography.bodySmall(
                            color: ModernGriotColors.onSurfaceVariant)),
                ],
              ),
            ),
            if (trendIcon != null)
              Icon(trendIcon, size: 20.sp, color: trendColor),
          ],
        ),
      ),
    );
  }
}

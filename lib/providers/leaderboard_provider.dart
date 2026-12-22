import 'dart:convert';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/leaderboard_entry_model.dart';
import 'base_provider.dart';
import 'gamification_services_provider.dart';
import '../services/gamification/leaderboards_service.dart';
import '../utils/structured_logger.dart';
import '../config/api_contract.dart';
import 'dio_provider.dart' show client;

int? leaderboardOptionalInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed) ?? double.tryParse(trimmed)?.toInt();
  }
  return null;
}

String? leaderboardOptionalText(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// Extract entries list from various backend response shapes.
/// A body with no rankings list is malformed, not an empty board.
List<dynamic> extractLeaderboardEntriesList(Map<String, dynamic> data) {
  if (data['entries'] is List) return data['entries'] as List;
  if (data['data'] is List) return data['data'] as List;
  if (data['leaderboard'] is List) return data['leaderboard'] as List;
  if (data['results'] is List) return data['results'] as List;
  if (data['data'] is Map && (data['data'] as Map)['entries'] is List) {
    return ((data['data'] as Map)['entries']) as List;
  }
  throw const FormatException('Leaderboard payload is missing a rankings list');
}

/// Parse API or cache rows. Missing XP, rank, username, streak, or level stay
/// null. Stored 0 is kept. Level is never calculated from XP.
List<LeaderboardEntry> parseLeaderboardEntries(List<dynamic> entries) {
  final parsed = <LeaderboardEntry>[];
  for (final raw in entries) {
    if (raw is! Map) continue;
    final entry = Map<String, dynamic>.from(raw);
    final userData = entry['user'] ?? entry['user_id'] ?? entry;
    final userDataMap = userData is Map
        ? Map<String, dynamic>.from(userData)
        : <String, dynamic>{};

    final xp = leaderboardOptionalInt(
      entry['xp'] ??
          entry['score'] ??
          userDataMap['xp'] ??
          userDataMap['total_xp'],
    );

    final userId = leaderboardOptionalText(
          entry['user_id'] ?? userDataMap['id'] ?? userDataMap['user_id'],
        ) ??
        '';
    final username = leaderboardOptionalText(
      entry['username'] ?? userDataMap['username'] ?? userDataMap['global_id'],
    );

    final gamificationData =
        entry['gamification'] ?? userDataMap['gamification'];
    final gamificationMap = gamificationData is Map
        ? Map<String, dynamic>.from(gamificationData)
        : <String, dynamic>{};

    final level = leaderboardOptionalInt(
      entry['level'] ?? userDataMap['level'] ?? gamificationMap['level'],
    );
    final levelTitle = leaderboardOptionalText(
      gamificationMap['level_title'] ??
          userDataMap['level_title'] ??
          entry['level_title'] ??
          entry['levelTitle'],
    );
    final dailyStreak = leaderboardOptionalInt(
      gamificationMap['daily_streak'] ??
          userDataMap['daily_streak'] ??
          entry['daily_streak'] ??
          entry['dailyStreak'],
    );

    final tribe = leaderboardOptionalText(
      gamificationMap['tribe'] ?? userDataMap['tribe'] ?? entry['tribe'],
    );
    final avatar = leaderboardOptionalText(
      entry['avatar'] ?? userDataMap['avatar'] ?? userDataMap['avater'],
    );
    final country = leaderboardOptionalText(
      entry['nationality'] ??
          userDataMap['nationality'] ??
          entry['country'] ??
          userDataMap['country'],
    );

    parsed.add(
      LeaderboardEntry(
        userId: userId,
        username: username,
        avatar: avatar,
        xp: xp,
        level: level,
        levelTitle: levelTitle,
        dailyStreak: dailyStreak,
        tribe: tribe,
        country: country,
        rank: leaderboardOptionalInt(entry['rank'] ?? entry['position']),
        previousRank: leaderboardOptionalInt(
          entry['previous_rank'] ?? entry['previousRank'],
        ),
      ),
    );
  }
  return parsed;
}

final leaderboardProvider =
    NotifierProvider<LeaderboardProvider, BaseProviderState>(() {
      return LeaderboardProvider();
    });

/// Leaderboard provider for real-time rankings
class LeaderboardProvider extends Notifier<BaseProviderState>
    with BaseProviderMixin {
  final Map<String, List<LeaderboardEntry>> _cache = {};
  final Map<String, DateTime> _lastFetchByKey = {};
  final Map<String, bool> _hasMoreByKey = {};
  final Map<String, bool> _isLoadingMoreByKey = {};
  static const Duration _cacheDuration = Duration(minutes: 5);

  bool _leagueEnrolled = false;
  List<String> _leagueAllowedKinds = const ['public', 'circle', 'class'];
  String? _leagueStatusMessage;

  bool get leagueEnrolled => _leagueEnrolled;
  List<String> get leagueAllowedKinds => List.unmodifiable(_leagueAllowedKinds);
  String? get leagueStatusMessage => _leagueStatusMessage;

  bool hasMore({
    LeaderboardType type = LeaderboardType.global,
    String? tribe,
    String? country,
    String? continent,
  }) {
    return _hasMoreByKey[_key(
          type,
          tribe: tribe,
          country: country,
          continent: continent,
        )] ??
        false;
  }

  bool isLoadingMore({
    LeaderboardType type = LeaderboardType.global,
    String? tribe,
    String? country,
    String? continent,
  }) {
    return _isLoadingMoreByKey[_key(
          type,
          tribe: tribe,
          country: country,
          continent: continent,
        )] ??
        false;
  }

  String _key(
    LeaderboardType type, {
    String? tribe,
    String? country,
    String? continent,
  }) {
    return '${type.name}:${tribe ?? ''}:${country ?? ''}:${continent ?? ''}';
  }

  List<LeaderboardEntry> getGlobalLeaderboard() {
    return _cache[_key(LeaderboardType.global)] ?? [];
  }

  List<LeaderboardEntry> getTribeLeaderboard(String tribe) {
    return _cache[_key(LeaderboardType.tribe, tribe: tribe)] ?? [];
  }

  List<LeaderboardEntry> getCountryLeaderboard(String country) {
    return _cache[_key(LeaderboardType.country, country: country)] ?? [];
  }

  @override
  BaseProviderState build() {
    _loadLeaderboards();
    return BaseProviderState();
  }

  Future<({List<LeaderboardEntry> entries, bool hasMore})> _fetchPage({
    required LeaderboardsService leaderboardsService,
    required LeaderboardType type,
    String? tribe,
    String? country,
    required int offset,
    int limit = kLeaderboardPageSize,
  }) async {
    Map<String, dynamic> data;
    switch (type) {
      case LeaderboardType.global:
        data = await leaderboardsService.getGlobalLeaderboard(
          period: 'weekly',
          limit: limit,
          offset: offset,
        );
        break;
      case LeaderboardType.tribe:
        if (tribe == null || tribe.trim().isEmpty) {
          return (entries: <LeaderboardEntry>[], hasMore: false);
        }
        data = await leaderboardsService.getTribeLeaderboard(
          tribe,
          period: 'season',
          limit: limit,
          offset: offset,
        );
        break;
      case LeaderboardType.country:
        if (country == null || country.trim().isEmpty) {
          return (entries: <LeaderboardEntry>[], hasMore: false);
        }
        data = await leaderboardsService.getVillageLeaderboard(
          country,
          period: 'monthly',
          limit: limit,
          offset: offset,
        );
        break;
      case LeaderboardType.continental:
        data = await leaderboardsService.getGlobalLeaderboard(
          period: 'monthly',
          limit: limit,
          offset: offset,
        );
        break;
      case LeaderboardType.weekly:
      case LeaderboardType.monthly:
      case LeaderboardType.allTime:
        final period = type == LeaderboardType.weekly
            ? 'weekly'
            : type == LeaderboardType.monthly
            ? 'monthly'
            : 'alltime';
        data = await leaderboardsService.getGlobalLeaderboard(
          period: period,
          limit: limit,
          offset: offset,
        );
        break;
    }

    final entries = parseLeaderboardEntries(extractLeaderboardEntriesList(data));
    final hasMoreFlag = data['has_more'] == true ||
        (entries.length >= limit && entries.isNotEmpty);
    return (entries: entries, hasMore: hasMoreFlag);
  }

  /// Fetch leaderboards from backend (first page).
  Future<void> fetchLeaderboards({
    LeaderboardType type = LeaderboardType.global,
    String? tribe,
    String? country,
    String? continent,
  }) async {
    final cacheKey = _key(
      type,
      tribe: tribe,
      country: country,
      continent: continent,
    );

    // Check cache
    final lastFetch = _lastFetchByKey[cacheKey];
    if (lastFetch != null &&
        DateTime.now().difference(lastFetch) < _cacheDuration &&
        _cache.containsKey(cacheKey)) {
      return; // Use cached data
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final leaderboardsService = ref.read(leaderboardsServiceProvider);

      final page = await _fetchPage(
        leaderboardsService: leaderboardsService,
        type: type,
        tribe: tribe,
        country: country,
        offset: 0,
      );

      _cache[cacheKey] = page.entries;
      _hasMoreByKey[cacheKey] = page.hasMore;
      _lastFetchByKey[cacheKey] = DateTime.now();

      // Cache leaderboard data locally for offline access
      await _cacheLeaderboards();
    } catch (e) {
      logger.error('Error fetching leaderboards', tag: 'leaderboard', error: e);
      // Keep in-memory cache if present; otherwise try local storage fallback (up to 24h old)
      if (!_cache.containsKey(cacheKey) ||
          (_cache[cacheKey]?.isEmpty ?? true)) {
        await _loadLeaderboards(maxAge: const Duration(hours: 24));
      }
      _cache.putIfAbsent(cacheKey, () => []);
      state = state.copyWith(
        errorMessage: 'Unable to load leaderboard right now. Pull to retry.',
        errorTimestamp: DateTime.now(),
      );
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Load the next page and append to the in-memory cache.
  Future<void> loadMoreLeaderboard({
    LeaderboardType type = LeaderboardType.global,
    String? tribe,
    String? country,
    String? continent,
  }) async {
    final cacheKey = _key(
      type,
      tribe: tribe,
      country: country,
      continent: continent,
    );

    if (!(_hasMoreByKey[cacheKey] ?? false)) return;
    if (_isLoadingMoreByKey[cacheKey] == true) return;

    _isLoadingMoreByKey[cacheKey] = true;
    state = state.copyWith();

    try {
      final leaderboardsService = ref.read(leaderboardsServiceProvider);
      final current = _cache[cacheKey] ?? [];
      final page = await _fetchPage(
        leaderboardsService: leaderboardsService,
        type: type,
        tribe: tribe,
        country: country,
        offset: current.length,
      );

      if (page.entries.isEmpty) {
        _hasMoreByKey[cacheKey] = false;
        return;
      }

      final existingIds = current.map((e) => e.userId).toSet();
      final merged = List<LeaderboardEntry>.from(current);
      for (final entry in page.entries) {
        if (entry.userId.isEmpty || existingIds.contains(entry.userId)) {
          continue;
        }
        merged.add(entry);
        existingIds.add(entry.userId);
      }

      _cache[cacheKey] = merged;
      _hasMoreByKey[cacheKey] = page.hasMore;
      _lastFetchByKey[cacheKey] = DateTime.now();
      await _cacheLeaderboards();
    } catch (e) {
      logger.error(
        'Error loading more leaderboard entries',
        tag: 'leaderboard',
        error: e,
      );
    } finally {
      _isLoadingMoreByKey[cacheKey] = false;
      state = state.copyWith(isLoading: false);
    }
  }

  Map<String, dynamic>? _userRanks;
  Map<String, dynamic>? get userRanks => _userRanks;

  /// Fetch user's ranks across all global leaderboard periods
  Future<void> fetchUserRanks(String userId) async {
    try {
      final leaderboardsService = ref.read(leaderboardsServiceProvider);
      final data = await leaderboardsService.getUserRanks(userId);
      final ranks = data['ranks'];
      if (ranks is List) {
        final result = <String, dynamic>{};
        for (final r in ranks) {
          if (r is Map) {
            result[r['leaderboard_id']?.toString() ?? ''] = {
              'rank': r['rank'],
              'score': r['score'],
            };
          }
        }
        _userRanks = result;
      }
    } catch (e) {
      logger.error('Error fetching user ranks', tag: 'leaderboard', error: e);
    }
  }

  /// Get user's rank for the same scope as [fetchLeaderboards] (global/tribe/country/continent).
  Future<int?> getUserRank(
    String userId, {
    LeaderboardType type = LeaderboardType.global,
    String? tribe,
    String? country,
    String? continent,
  }) async {
    final cacheKey = _key(
      type,
      tribe: tribe,
      country: country,
      continent: continent,
    );
    await fetchLeaderboards(
      type: type,
      tribe: tribe,
      country: country,
      continent: continent,
    );
    final leaderboard = _cache[cacheKey] ?? [];
    for (final entry in leaderboard) {
      if (entry.userId == userId) return entry.rank;
    }
    return null;
  }

  /// Cache leaderboards locally for offline access
  Future<void> _cacheLeaderboards() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = <String, dynamic>{
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'data': <String, dynamic>{},
      };

      for (var entry in _cache.entries) {
        cacheData['data'][entry.key] = entry.value
            .map(
              (e) => {
                'user_id': e.userId,
                'username': e.username,
                'xp': e.xp,
                'level': e.level,
                'level_title': e.levelTitle,
                'daily_streak': e.dailyStreak,
                'tribe': e.tribe,
                'rank': e.rank,
              },
            )
            .toList();
      }

      await prefs.setString('leaderboard_cache', jsonEncode(cacheData));
    } catch (e) {
      logger.error('Error caching leaderboards', tag: 'leaderboard', error: e);
      // Continue without caching - not critical
    }
  }

  /// Load leaderboards from local cache.
  /// [maxAge] controls how old stored data can be before it's ignored.
  Future<void> _loadLeaderboards({
    Duration maxAge = const Duration(hours: 1),
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString('leaderboard_cache');
      if (cachedData != null) {
        final decoded = jsonDecode(cachedData) as Map<String, dynamic>;
        final cacheTimestamp = decoded['timestamp'] as int?;
        final cacheAge = cacheTimestamp != null
            ? DateTime.now().difference(
                DateTime.fromMillisecondsSinceEpoch(cacheTimestamp),
              )
            : const Duration(days: 365);

        if (cacheAge < maxAge && decoded['data'] is Map) {
          final data = decoded['data'] as Map<String, dynamic>;
          for (var entry in data.entries) {
            if (entry.value is List) {
              _cache[entry.key] = parseLeaderboardEntries(entry.value as List);
            }
          }
        }
      }
    } catch (e) {
      logger.error(
        'Error loading cached leaderboards',
        tag: 'leaderboard',
        error: e,
      );
    }
  }

  /// Refresh leaderboards for one scope (invalidates only that cache key).
  Future<void> refresh({
    LeaderboardType type = LeaderboardType.global,
    String? tribe,
    String? country,
    String? continent,
  }) async {
    final cacheKey = _key(
      type,
      tribe: tribe,
      country: country,
      continent: continent,
    );
    _lastFetchByKey.remove(cacheKey);
    _hasMoreByKey.remove(cacheKey);
    await fetchLeaderboards(
      type: type,
      tribe: tribe,
      country: country,
      continent: continent,
    );
  }

  /// P10-908 — server-backed league opt-in state.
  Future<void> refreshLeagueMembership() async {
    try {
      final dio = ref.read(client);
      final res = await dio.get(ApiContract.url(ApiContract.gamification.leagueMembership));
      if (res.statusCode == 200 && res.data is Map) {
        final data = res.data as Map<String, dynamic>;
        _leagueEnrolled = data['enrolled'] == true;
        final kinds = data['allowedKinds'];
        if (kinds is List) {
          _leagueAllowedKinds = kinds.map((e) => e.toString()).toList();
        }
        _leagueStatusMessage = null;
        state = state.copyWith();
      }
    } catch (e) {
      logger.error('League membership fetch failed', tag: 'leaderboard', error: e);
      _leagueStatusMessage = 'We could not load leagues right now. Try again shortly.';
      state = state.copyWith();
    }
  }

  Future<bool> optInToLeagues({
    required String timezone,
    String leagueKind = 'public',
    String? groupId,
  }) async {
    try {
      final dio = ref.read(client);
      final res = await dio.post(
        ApiContract.url(ApiContract.gamification.leagueOptIn),
        data: {
          'timezone': timezone,
          'leagueKind': leagueKind,
          if (groupId != null) 'groupId': groupId,
        },
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        _leagueEnrolled = true;
        _leagueStatusMessage = null;
        state = state.copyWith();
        return true;
      }
      if (res.data is Map && res.data['code'] == 'PUBLIC_LEAGUE_FORBIDDEN') {
        _leagueStatusMessage =
            'For learners under 18, only circle or class leagues are available.';
      }
      state = state.copyWith();
      return false;
    } catch (e) {
      logger.error('League opt-in failed', tag: 'leaderboard', error: e);
      _leagueStatusMessage = 'Could not join leagues. Check your connection and try again.';
      state = state.copyWith();
      return false;
    }
  }

  Future<bool> optOutOfLeagues() async {
    try {
      final dio = ref.read(client);
      final res = await dio.post(ApiContract.url(ApiContract.gamification.leagueOptOut));
      if (res.statusCode == 200 || res.statusCode == 201) {
        _leagueEnrolled = false;
        _leagueStatusMessage = null;
        state = state.copyWith();
        return true;
      }
      return false;
    } catch (e) {
      logger.error('League opt-out failed', tag: 'leaderboard', error: e);
      return false;
    }
  }
}

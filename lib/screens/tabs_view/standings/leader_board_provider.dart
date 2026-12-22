import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/profiles_response.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/utils/api.dart';

int? standingsOptionalInt(dynamic value) {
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

String? standingsOptionalText(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// Honest standings fields. Missing rank, points, or username stay null.
class StandingFacts {
  const StandingFacts({
    required this.id,
    this.username,
    this.rank,
    this.points,
    this.nationality,
  });

  final int id;
  final String? username;
  final int? rank;
  final int? points;
  final String? nationality;
}

class ParsedStandingsPage {
  const ParsedStandingsPage({
    required this.profiles,
    required this.facts,
    required this.result,
  });

  final List<ProfileModel> profiles;
  final Map<int, StandingFacts> facts;
  final MainResult result;
}

/// Pull the profiles list from known payload shapes. A body with no list is
/// malformed, not an empty board.
({List<dynamic> results, String? next, String? previous, int count})
    extractStandingsResults(dynamic payload) {
  if (payload is List) {
    return (
      results: payload,
      next: null,
      previous: null,
      count: payload.length,
    );
  }
  if (payload is Map) {
    final map = Map<String, dynamic>.from(payload);
    if (map['result'] is Map) {
      return extractStandingsResults(map['result']);
    }
    if (map['results'] is List) {
      final results = map['results'] as List;
      return (
        results: results,
        next: standingsOptionalText(map['next']),
        previous: standingsOptionalText(map['previous']),
        count: standingsOptionalInt(map['count']) ?? results.length,
      );
    }
    if (map['data'] is List) {
      final results = map['data'] as List;
      return (
        results: results,
        next: standingsOptionalText(map['next']),
        previous: standingsOptionalText(map['previous']),
        count: standingsOptionalInt(map['count']) ?? results.length,
      );
    }
    if (map['data'] is Map && (map['data'] as Map)['results'] is List) {
      return extractStandingsResults(map['data']);
    }
  }
  throw const FormatException('Standings payload is missing a profiles list');
}

StandingFacts parseStandingFacts(Map<String, dynamic> map) {
  return StandingFacts(
    id: standingsOptionalInt(map['id']) ?? 0,
    username: standingsOptionalText(map['username']),
    rank: standingsOptionalInt(map['rank']),
    points: standingsOptionalInt(
      map['completed_point'] ?? map['xp'] ?? map['score'],
    ),
    nationality: standingsOptionalText(map['nationality']),
  );
}

ParsedStandingsPage parseStandingsPayload(dynamic payload) {
  final extracted = extractStandingsResults(payload);
  final profiles = <ProfileModel>[];
  final facts = <int, StandingFacts>{};
  for (final raw in extracted.results) {
    if (raw is! Map) continue;
    final map = Map<String, dynamic>.from(raw);
    final row = parseStandingFacts(map);
    facts[row.id] = row;
    profiles.add(ProfileModel.fromMap(map));
  }
  return ParsedStandingsPage(
    profiles: profiles,
    facts: facts,
    result: MainResult(
      count: extracted.count,
      next: extracted.next,
      previous: extracted.previous,
      results: profiles,
    ),
  );
}

class LeaderboardState {
  final AsyncValue<List<ProfileModel>> profiles;
  final bool isLoadingMore;
  final Map<int, StandingFacts> facts;

  LeaderboardState({
    required this.profiles,
    this.isLoadingMore = false,
    this.facts = const {},
  });

  LeaderboardState copyWith({
    AsyncValue<List<ProfileModel>>? profiles,
    bool? isLoadingMore,
    Map<int, StandingFacts>? facts,
  }) {
    return LeaderboardState(
      profiles: profiles ?? this.profiles,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      facts: facts ?? this.facts,
    );
  }
}

final leaderboardProvider = NotifierProvider.autoDispose<LeaderBoardProvider, LeaderboardState>(() {
  return LeaderBoardProvider();
});

class LeaderBoardProvider extends Notifier<LeaderboardState> {
  MainResult? lastResult;

  @override
  LeaderboardState build() {
    Future.microtask(getProfiles);
    return LeaderboardState(profiles: const AsyncValue.loading());
  }

  Future<dynamic> _getPayload([String? url]) async {
    final res = await ref.read(client).get(url ?? Api.profiles);
    if (res.statusCode != 200) throw res.data ?? 'Standings request failed';
    return res.data;
  }

  Future<void> getProfiles() async {
    try {
      state = state.copyWith(profiles: const AsyncValue.loading());
      final parsed = parseStandingsPayload(await _getPayload());
      lastResult = parsed.result;
      state = state.copyWith(
        profiles: AsyncValue.data(parsed.profiles),
        facts: parsed.facts,
        isLoadingMore: false,
      );
    } catch (e, s) {
      state = state.copyWith(profiles: AsyncValue.error(e, s));
    }
  }

  Future<void> getNextbatch() async {
    if (state.isLoadingMore) return;
    if (lastResult?.next == null) return;
    try {
      state = state.copyWith(isLoadingMore: true);
      final parsed = parseStandingsPayload(await _getPayload(lastResult!.next));
      lastResult = parsed.result;
      final old = state.profiles.value ?? <ProfileModel>[];
      state = state.copyWith(
        profiles: AsyncValue.data(<ProfileModel>{...old, ...parsed.profiles}.toList()),
        facts: {...state.facts, ...parsed.facts},
        isLoadingMore: false,
      );
    } catch (e, s) {
      state = state.copyWith(
        profiles: AsyncValue.error(e, s),
        isLoadingMore: false,
      );
    }
  }
}

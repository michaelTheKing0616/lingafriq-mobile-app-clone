import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/services/social_learning_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> studyGroupJson() => <String, dynamic>{
        'id': 'g1',
        'name': 'Group',
        'description': 'Desc',
        'language': 'yo',
        'member_ids': <String>[],
        'creator_id': 'u1',
        'created_at': '2026-01-01T00:00:00.000Z',
      };

  Map<String, dynamic> challengeJson() => <String, dynamic>{
        'id': 'c1',
        'group_id': 'g1',
        'name': 'Challenge',
        'description': 'Desc',
        'type': 'xpRace',
        'start_date': '2026-01-01T00:00:00.000Z',
        'end_date': '2026-01-08T00:00:00.000Z',
        'target_score': 10,
      };

  Dio capturingDio(List<String> urls, {required Object? Function(RequestOptions) body}) {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          urls.add('${options.uri.origin}${options.uri.path}');
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: body(options),
            ),
          );
        },
      ),
    );
    return dio;
  }

  test('SocialLearningService calls use ApiContract.url for existing paths', () async {
    final urls = <String>[];
    final dio = capturingDio(
      urls,
      body: (options) {
        final path = options.uri.path;
        if (path.endsWith('/discover') || path.endsWith('/my-groups')) {
          return <String, dynamic>{'groups': <dynamic>[]};
        }
        if (path.endsWith('/challenges/active')) {
          return <String, dynamic>{'challenges': <dynamic>[]};
        }
        if (path.endsWith('/leaderboard')) {
          return <String, dynamic>{'participants': <dynamic>[]};
        }
        if (path == '/api/friends' || path.endsWith('/api/friends')) {
          return <String, dynamic>{'friends': <dynamic>[]};
        }
        if (path.endsWith('/stats')) {
          return <String, dynamic>{};
        }
        if (options.method == 'POST' && path.endsWith('/challenges')) {
          return challengeJson();
        }
        if (options.method == 'POST' && path.endsWith('/api/study-groups')) {
          return studyGroupJson();
        }
        return <String, dynamic>{};
      },
    );
    final service = SocialLearningService(dio: dio);

    await service.discoverGroups();
    await service.createGroup(<String, dynamic>{'name': 'Group'});
    await service.joinGroup('g1');
    await service.getMyGroups();
    await service.createChallenge('g1', <String, dynamic>{'name': 'Challenge'});
    await service.getActiveChallenges('g1');
    await service.getChallengeLeaderboard('c1');
    await service.sendFriendRequest('u2');
    await service.getFriends();
    await service.getFriendStats('u2');

    expect(
      urls,
      <String>[
        ApiContract.url('/api/study-groups/discover'),
        ApiContract.url('/api/study-groups'),
        ApiContract.url('/api/study-groups/g1/join'),
        ApiContract.url('/api/study-groups/my-groups'),
        ApiContract.url('/api/study-groups/g1/challenges'),
        ApiContract.url('/api/study-groups/g1/challenges/active'),
        ApiContract.url('/api/challenges/c1/leaderboard'),
        ApiContract.url('/api/friends/request'),
        ApiContract.url('/api/friends'),
        ApiContract.url('/api/friends/u2/stats'),
      ],
    );
  });

  test('failed SocialLearningService calls keep the existing empty fallback', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
            ),
          );
        },
      ),
    );
    final service = SocialLearningService(dio: dio);

    expect(await service.discoverGroups(), isEmpty);
    expect(await service.createGroup(<String, dynamic>{}), isNull);
    expect(await service.joinGroup('g1'), isFalse);
    expect(await service.getFriends(), isEmpty);
    expect(await service.getFriendStats('u2'), isEmpty);
  });

  test('touched social callers wrap existing paths with ApiContract.url', () {
    final serviceSource =
        File('lib/services/social_learning_service.dart').readAsStringSync();
    expect(serviceSource.contains(r'$_baseUrl'), isFalse);
    expect(serviceSource.contains("ApiContract.url('/api/study-groups"), isTrue);
    expect(serviceSource.contains("ApiContract.url('/api/friends"), isTrue);
    expect(serviceSource.contains("ApiContract.url('/api/challenges"), isTrue);

    final revivedSource =
        File('lib/screens/social/revived_social_screens.dart').readAsStringSync();
    expect(revivedSource.contains('ApiService.get(path)'), isFalse);
    expect(revivedSource.contains('ApiService.post(path, data: body)'), isFalse);
    expect(revivedSource.contains('ApiService.get(ApiContract.url(path))'), isTrue);
    expect(
      revivedSource.contains('ApiService.post(ApiContract.url(path), data: body)'),
      isTrue,
    );

    expect(ApiContract.social.connections, '/connections');
    expect(
      ApiContract.url(ApiContract.social.connections),
      '${ApiContract.baseUrl}/connections',
    );
  });
}

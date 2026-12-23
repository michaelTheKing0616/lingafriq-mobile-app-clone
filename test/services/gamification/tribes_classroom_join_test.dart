import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/services/gamification/tribes_service.dart';

void main() {
  test('classroom join gate uses the stored age band', () {
    expect(classroomTribeJoinGate('adult'), TribeClassroomJoinGate.allowCodePath);
    expect(classroomTribeJoinGate('teen'), TribeClassroomJoinGate.allowCodePath);
    expect(
      classroomTribeJoinGate('child'),
      TribeClassroomJoinGate.guardianConsent,
    );
    expect(classroomTribeJoinGate('unknown'), TribeClassroomJoinGate.denied);
    expect(classroomTribeJoinGate(null), TribeClassroomJoinGate.denied);
  });

  test('joinTribe refuses a classroom and does not post join', () async {
    final _ScriptedAdapter adapter = _ScriptedAdapter(
      details: <String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'id': 'class-1',
          'name': 'Kids Yoruba',
          'is_classroom': true,
        },
      },
    );
    final TribesService service = TribesService(_dio(adapter));

    await expectLater(
      service.joinTribe('class-1', ageBand: 'adult'),
      throwsA(
        isA<ClassroomJoinDenied>().having(
          (ClassroomJoinDenied e) => e.message,
          'message',
          contains('class code'),
        ),
      ),
    );
    expect(adapter.postedJoin, isFalse);
  });

  test('joinTribe refuses under-13 classroom join with guardian copy', () async {
    final _ScriptedAdapter adapter = _ScriptedAdapter(
      details: <String, dynamic>{
        'id': 'class-1',
        'is_classroom': true,
      },
    );
    final TribesService service = TribesService(_dio(adapter));

    await expectLater(
      service.joinTribe('class-1', ageBand: 'child'),
      throwsA(
        isA<ClassroomJoinDenied>().having(
          (ClassroomJoinDenied e) => e.message,
          'message',
          contains('guardian'),
        ),
      ),
    );
    expect(adapter.postedJoin, isFalse);
  });

  test('joinTribe still posts join for a regular tribe', () async {
    final _ScriptedAdapter adapter = _ScriptedAdapter(
      details: <String, dynamic>{
        'id': 'tribe-1',
        'name': 'Yoruba',
        'is_classroom': false,
      },
    );
    final TribesService service = TribesService(_dio(adapter));

    await service.joinTribe('tribe-1', ageBand: 'adult');
    expect(adapter.postedJoin, isTrue);
  });

  test('joinTribe fails closed when tribe details cannot be read', () async {
    final _ScriptedAdapter adapter = _ScriptedAdapter(details: 'not-a-map');
    final TribesService service = TribesService(_dio(adapter));

    await expectLater(
      service.joinTribe('tribe-1', ageBand: 'adult'),
      throwsA(
        isA<ClassroomJoinDenied>().having(
          (ClassroomJoinDenied e) => e.message,
          'message',
          'Could not confirm this tribe is safe to join. Retry.',
        ),
      ),
    );
    expect(adapter.postedJoin, isFalse);
  });

  // Source contract: failed tribe join checks must say Retry, not Try again.
  test('failed tribe join copy uses Retry in service and selection screen', () {
    const tribesServicePath = 'lib/services/gamification/tribes_service.dart';
    const tribeSelectionPath =
        'lib/screens/gamification/tribe_selection_screen.dart';

    final String tribesService =
        File(tribesServicePath).readAsStringSync();
    final String tribeSelection =
        File(tribeSelectionPath).readAsStringSync();

    expect(
      tribesService,
      contains(
        'Could not confirm this tribe is safe to join. Retry.',
      ),
    );
    expect(tribesService, isNot(contains('safe to join. Try again.')));

    expect(
      tribeSelection,
      contains('Could not check classroom join. Retry.'),
    );
    expect(tribeSelection, isNot(contains('classroom join. Try again.')));
  });
}

Dio _dio(_ScriptedAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: ApiContract.baseUrl));
  dio.httpClientAdapter = adapter;
  return dio;
}

class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter({required this.details});

  final Object details;
  bool postedJoin = false;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = options.uri.path;
    if (options.method == 'GET' && path.contains('/api/tribes/')) {
      return ResponseBody.fromString(
        jsonEncode(details),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (options.method == 'POST' && path.endsWith('/join')) {
      postedJoin = true;
      return ResponseBody.fromString(
        '{}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('{"error":"unexpected"}', 500);
  }
}

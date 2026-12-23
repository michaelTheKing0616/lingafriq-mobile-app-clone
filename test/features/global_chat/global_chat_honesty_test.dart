import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/features/global_chat/global_chat_controller.dart';
import 'package:lingafriq/features/global_chat/global_chat_policy.dart';
import 'package:lingafriq/features/global_chat/global_chat_repository.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

class _StatusAdapter implements HttpClientAdapter {
  _StatusAdapter(this.status, this.body);

  final int status;
  final String body;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      body,
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FailingRepo extends FakeRepo {
  _FailingRepo({super.server, super.last});

  @override
  Future<String> report(String messageId, String reason) async {
    reports.add((messageId, reason));
    throw StateError('report failed');
  }

  @override
  Future<void> block(String userId) async {
    throw StateError('block failed');
  }

  @override
  Future<void> unblock(String userId) async {
    throw StateError('unblock failed');
  }
}

Future<(ProviderContainer, FakeRepo, FakeLive)> _start({
  FakeRepo? repo,
  FakeLive? live,
}) async {
  final r = repo ?? FakeRepo(last: 'general');
  final l = live ?? FakeLive();
  final c = ProviderContainer(
    overrides: [
      globalChatRepositoryProvider.overrideWithValue(r),
      globalChatLiveProvider.overrideWithValue(l),
      globalChatMeProvider.overrideWithValue(me),
    ],
  );
  addTearDown(c.dispose);
  c.listen(globalChatControllerProvider, (_, _) {});
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return (c, r, l);
}

void _bind(HttpClientAdapter adapter) {
  SharedPreferences.setMockInitialValues({});
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
  dio.httpClientAdapter = adapter;
  ApiService.bindSharedDio(dio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a payload with empty sender name is not shown', () {
    expect(
      ChatMessage.fromJson({
        '_id': 'm-empty',
        'message': 'hello',
        'sender_id': {'id': 'u1', 'username': ''},
      }),
      isNull,
    );
    expect(
      ChatMessage.fromJson({
        '_id': 'm-blank',
        'message': 'hello',
        'username': '   ',
      }),
      isNull,
    );
    expect(
      ChatMessage.fromJson({
        '_id': 'm-handle-only',
        'message': 'hello',
        'global_id': 'ada',
        'sender_id': {'id': 'u1'},
      }),
      isNull,
    );
  });

  test(
    'stored text and sender name are both required to show a message',
    () async {
      final (c, _, _) = await _start(
        repo: FakeRepo(
          last: 'general',
          server: {
            'general': [
              msg('ok', 'u1', 'Ada', 'hello'),
              const ChatMessage(
                id: 'no-name',
                senderId: 'u2',
                senderName: '',
                text: 'secret',
              ),
              const ChatMessage(
                id: 'no-text',
                senderId: 'u3',
                senderName: 'Bayo',
                text: '   ',
              ),
            ],
          },
        ),
      );
      final visible = c.read(globalChatControllerProvider).visible;
      expect(visible.map((m) => m.id), ['ok']);
      expect(visible.single.senderName, 'Ada');
    },
  );

  test('a failed report does not return a fake reference', () async {
    final adapter = _StatusAdapter(
      400,
      '{"referenceId":"FAKE-REF","ok":false}',
    );
    _bind(adapter);
    final repo = ApiGlobalChatRepository();
    await expectLater(repo.report('m1', 'spam'), throwsA(anything));
    expect(adapter.requests, isNotEmpty);
    expect(
      adapter.requests.single.uri.toString(),
      ApiContract.url('/chat/messages/m1/report'),
    );
  });

  test(
    'a successful report uses ApiContract.url and returns the server reference',
    () async {
      final adapter = _StatusAdapter(200, '{"referenceId":"R-99"}');
      _bind(adapter);
      final repo = ApiGlobalChatRepository();
      expect(await repo.report('m1', 'spam'), 'R-99');
      expect(
        adapter.requests.single.uri.toString(),
        ApiContract.url('/chat/messages/m1/report'),
      );
    },
  );

  test('a failed block does not mark the user blocked', () async {
    final (c, _, live) = await _start(
      repo: _FailingRepo(
        last: 'general',
        server: {
          'general': [msg('1', 'u1', 'Ada', 'hello')],
        },
      ),
    );
    await expectLater(
      c.read(globalChatControllerProvider.notifier).block('u1'),
      throwsA(anything),
    );
    expect(c.read(globalChatControllerProvider).blocked, isEmpty);
    expect(c.read(globalChatControllerProvider).visible, hasLength(1));
    expect(live.marked, isEmpty);
  });

  test(
    'block and unblock call ApiContract paths and throw on non-2xx',
    () async {
      final adapter = _StatusAdapter(400, '{"ok":false}');
      _bind(adapter);
      final repo = ApiGlobalChatRepository();
      await expectLater(repo.block('u1'), throwsA(anything));
      await expectLater(repo.unblock('u1'), throwsA(anything));
      expect(adapter.requests.map((r) => r.uri.toString()), [
        ApiContract.url(ApiContract.social.connectionBlock),
        ApiContract.url(ApiContract.social.connectionUnblock),
      ]);
    },
  );

  test('child, teen, and unknown age stay denied', () {
    expect(kGlobalChatAllowedBands, {ChatAgeBand.adult});
    expect(globalChatAccessFor('child'), GlobalChatAccess.deniedChild);
    expect(globalChatAccessFor('teen'), GlobalChatAccess.deniedTeen);
    expect(globalChatAccessFor(null), GlobalChatAccess.deniedUnknown);
    expect(globalChatAccessFor('unknown'), GlobalChatAccess.deniedUnknown);
    expect(globalChatAccessFor(''), GlobalChatAccess.deniedUnknown);
    expect(globalChatAccessFor('adult'), GlobalChatAccess.allowed);
  });

  test(
    'mute stays a local hide and does not invent a moderation outcome',
    () async {
      final (c, repo, _) = await _start(
        repo: FakeRepo(
          last: 'general',
          server: {
            'general': [msg('1', 'u1', 'Ada', 'hello')],
          },
        ),
      );
      await c.read(globalChatControllerProvider.notifier).mute('u1');
      expect(c.read(globalChatControllerProvider).visible, isEmpty);
      expect(repo.mutedStore, {'u1'});
      expect(repo.blockedIds, isEmpty);
      expect(repo.reports, isEmpty);
    },
  );
}

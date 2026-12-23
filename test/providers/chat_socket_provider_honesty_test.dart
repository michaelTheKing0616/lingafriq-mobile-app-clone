import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/providers/chat_socket_provider.dart';

void main() {
  test('stored username is emitted on user_connected', () {
    final payload = buildUserConnectedPayload(
      userId: 'user-1',
      username: 'ada_okafor',
      globalId: 'ada.handle',
    );

    expect(payload['userId'], 'user-1');
    expect(payload['username'], 'ada_okafor');
    expect(payload['global_id'], 'ada.handle');
    expect(payload.containsValue('Learner'), isFalse);
  });

  test('missing username is omitted and is not emitted as Learner', () {
    final payload = buildUserConnectedPayload(
      userId: 'user-1',
      username: null,
    );

    expect(payload['userId'], 'user-1');
    expect(payload.containsKey('username'), isFalse);
    expect(payload.values, isNot(contains('Learner')));
    expect(payload.values, isNot(contains('User')));
  });

  test('blank username is omitted and is not emitted as Learner', () {
    final payload = buildUserConnectedPayload(
      userId: 'user-1',
      username: '   ',
    );

    expect(payload['userId'], 'user-1');
    expect(payload.containsKey('username'), isFalse);
    expect(payload.values, isNot(contains('Learner')));
    expect(payload.values, isNot(contains('User')));
  });
}

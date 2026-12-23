import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/chat_socket_provider.dart';

class _OfflineChatSocketNotifier extends ChatSocketNotifier {
  @override
  ChatSocketState build() => ChatSocketState.initial();
}

void _expectUnlabeledRoom(String? room) {
  expect(room == null || room.isEmpty, isTrue);
  expect(room, isNot('general'));
  expect(room, isNot('General'));
  expect(room, isNot('yoruba'));
  expect(room, isNot('Learner'));
  expect(room, isNot('User'));
}

ChatSocketNotifier _offlineNotifier() {
  final container = ProviderContainer(
    overrides: [
      chatSocketProvider.overrideWith(_OfflineChatSocketNotifier.new),
    ],
  );
  addTearDown(container.dispose);
  container.read(chatSocketProvider);
  return container.read(chatSocketProvider.notifier);
}

Future<void> _drainSendRetries(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
}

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

  test('missing or blank stored room stays unlabeled and is not General', () {
    _expectUnlabeledRoom(storedChatSocketRoom(null));
    _expectUnlabeledRoom(storedChatSocketRoom(''));
    _expectUnlabeledRoom(storedChatSocketRoom('   '));
    expect(buildJoinRoomPayload(null), isNull);
    expect(buildJoinRoomPayload(''), isNull);
    expect(buildJoinRoomPayload('   '), isNull);
    _expectUnlabeledRoom(
      chatSocketRoomOrActive(storedRoom: null, activeRoom: ''),
    );
    _expectUnlabeledRoom(
      chatSocketRoomOrActive(
        storedRoom: '  ',
        channel: '',
        activeRoom: '   ',
      ),
    );
  });

  test('initial missing room stays empty and is not general', () {
    final notifier = _offlineNotifier();

    _expectUnlabeledRoom(notifier.activeRoom);
    expect(notifier.activeRoom, isEmpty);
  });

  test('leave without a stored room leaves the active room empty', () {
    final notifier = _offlineNotifier();

    notifier.leaveRoom('');
    _expectUnlabeledRoom(notifier.activeRoom);

    notifier.joinRoom('yoruba');
    expect(notifier.activeRoom, 'yoruba');
    notifier.leaveRoom('yoruba');
    _expectUnlabeledRoom(notifier.activeRoom);
    expect(notifier.activeRoom, isEmpty);
    expect(
      activeChatSocketRoomAfterLeave(
        leavingRoom: 'yoruba',
        activeRoom: 'yoruba',
      ),
      isEmpty,
    );
  });

  testWidgets('explicit stored general still joins and sends as general', (
    tester,
  ) async {
    final notifier = _offlineNotifier();

    expect(storedChatSocketRoom('general'), 'general');
    expect(buildJoinRoomPayload('general'), {'room': 'general'});

    notifier.joinRoom('general');
    expect(notifier.activeRoom, 'general');

    notifier.sendMessage('general', 'hello', 'user-1', 'ada_okafor');
    expect(notifier.messagesForRoom('general'), isNotEmpty);
    expect(notifier.messagesForRoom('general').last['room'], 'general');
    expect(notifier.messages.last['room'], isNot(isEmpty));
    await _drainSendRetries(tester);
  });

  testWidgets('stored non-general room still joins and sends as that room', (
    tester,
  ) async {
    final notifier = _offlineNotifier();

    expect(storedChatSocketRoom('yoruba'), 'yoruba');
    expect(buildJoinRoomPayload('yoruba'), {'room': 'yoruba'});
    expect(
      storedChatSocketRoom('community_lagos'),
      'community_lagos',
    );
    expect(
      buildJoinRoomPayload('community_lagos'),
      {'room': 'community_lagos'},
    );

    notifier.joinRoom('yoruba');
    expect(notifier.activeRoom, 'yoruba');
    notifier.sendMessage('yoruba', 'bawo', 'user-1', 'ada_okafor');
    expect(notifier.messagesForRoom('yoruba').last['room'], 'yoruba');

    notifier.joinRoom('community_lagos');
    expect(notifier.activeRoom, 'community_lagos');
    notifier.sendMessage(
      'community_lagos',
      'circle hello',
      'user-1',
      'ada_okafor',
    );
    expect(
      notifier.messagesForRoom('community_lagos').last['room'],
      'community_lagos',
    );
    expect(notifier.activeRoom, isNot('general'));
    await _drainSendRetries(tester);
  });

  test('blank join does not invent general', () {
    final notifier = _offlineNotifier();

    notifier.joinRoom('   ');
    _expectUnlabeledRoom(notifier.activeRoom);
    notifier.setActiveRoom('');
    _expectUnlabeledRoom(notifier.activeRoom);
  });
}

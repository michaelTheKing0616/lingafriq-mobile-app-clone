import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('lib/screens/chat/tribe_chat_screen.dart').readAsStringSync();

  test('tribe and circle chat can report a message and block its sender', () {
    expect(source, contains("'/chat/messages/\$messageId/report'"));
    expect(source, contains('Api.connectionBlock()'));
    expect(source, contains('onLongPress: onReport'));
  });

  test('sends carry a client message id so retries are idempotent', () {
    expect(source, contains("'client_message_id'"));
  });

  test('student posting follows the classroom setting from the server', () {
    expect(source, contains("space['can_post'] != false"));
    expect(source, contains('isLoading.value || !canPost.value'));
  });

  test('chat surface is a plain canvas with no gradient or glow', () {
    expect(source, isNot(contains('LinearGradient')));
    expect(source, isNot(contains('hasGlow: true')));
  });

  test('space chat offers no direct-message entry from the member list', () {
    expect(source, isNot(contains('PrivateChatScreen')));
  });
}

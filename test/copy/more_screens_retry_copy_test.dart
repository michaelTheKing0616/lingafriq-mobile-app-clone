// Failed-load / failed-action copy should say Retry, not try again.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: '$path must exist');
  return file.readAsStringSync();
}

void main() {
  const cases = <({String path, List<String> expectContains, List<String> expectExcludes})>[
  (
    path: 'lib/screens/guardian/guardian_link_screen.dart',
    expectContains: [
      'You are offline. Invite codes need a connection — Retry once you are back online.',
      'We could not create an invite right now. Retry in a moment.',
      'Check the code and your name, then Retry.',
      "gapRetry ?? 'Retry'",
    ],
    expectExcludes: [
      'try again once you are back online',
      'Try again in a moment',
      'then try again',
      "gapRetry ?? 'Try again'",
    ],
  ),
  (
    path: 'lib/screens/games/base_game_screen.dart',
    expectContains: ['Something went wrong. Please Retry.'],
    expectExcludes: ['Something went wrong. Please try again.'],
  ),
  (
    path: 'lib/games/gamekit/universal_game_screen.dart',
    expectContains: [
      'Failed to load content. Please Retry.',
      'Failed to process answer. Please Retry.',
    ],
    expectExcludes: [
      'Failed to load content. Please try again.',
      'Failed to process answer. Please try again.',
    ],
  ),
  (
    path: 'lib/screens/auth/forgot_password_screen.dart',
    expectContains: ['Failed to reset password. Please Retry.'],
    expectExcludes: ['Failed to reset password. Please try again.'],
  ),
  (
    path: 'lib/services/ai_gateway_client.dart',
    expectContains: [
      'Polie is having trouble right now. Please Retry.',
      'Polie could not respond. Please Retry.',
    ],
    expectExcludes: [
      'Polie is having trouble right now. Please try again.',
      'Polie could not respond. Please try again.',
    ],
  ),
  (
    path: 'lib/screens/chat/private_chat_screen_material3.dart',
    expectContains: ['Unable to load messages. Retry.'],
    expectExcludes: [
      'Unable to load messages. Tap Retry to Retry.',
      'Tap Retry to try again.',
    ],
  ),
  (
    path: 'lib/screens/ai_chat/polie_mode_selection_screen.dart',
    expectContains: ['Unable to load mode selection. Please Retry.'],
    expectExcludes: ['Unable to load mode selection. Please try again.'],
  ),
  (
    path: 'lib/providers/curriculum_provider.dart',
    expectContains: ['Failed to load curriculum. Please Retry.'],
    expectExcludes: ['Failed to load curriculum. Please try again.'],
  ),
  (
    path: 'lib/providers/offline_content_provider.dart',
    expectContains: [
      'Failed to download language pack. Please check your connection and Retry.',
      'Failed to download game. Please check your connection and Retry.',
    ],
    expectExcludes: [
      'Failed to download language pack. Please check your connection and try again.',
      'Failed to download game. Please check your connection and try again.',
    ],
  ),
  (
    path: 'lib/providers/dialog_provider.dart',
    expectContains: [
      'Please check your internet connection and Retry.',
    ],
    expectExcludes: [
      'Please check your internet connection and try again.',
    ],
  ),
  (
    path: 'lib/features/ai_chat/providers/groq_chat_stream_helpers.dart',
    expectContains: ['Request timed out. Please Retry.'],
    expectExcludes: ['Request timed out. Please try again.'],
  ),
  (
    path: 'lib/features/ai_chat/providers/groq_chat_provider_mixin_2.dart',
    expectContains: ['No valid messages after validation. Please Retry.'],
    expectExcludes: ['No valid messages after validation. Please try again.'],
  ),
  (
    path: 'lib/content/lingafriq_ux_voice.dart',
    expectContains: [
      r"We couldn\'t connect right now. Your lesson progress is safe — let\'s Retry.",
    ],
    expectExcludes: [r"let\'s try again."],
  ),
  ];

  for (final c in cases) {
    test('${c.path} uses Retry in listed failure copy', () {
      final source = _read(c.path);
      for (final fragment in c.expectContains) {
        expect(source, contains(fragment), reason: fragment);
      }
      for (final fragment in c.expectExcludes) {
        expect(source, isNot(contains(fragment)), reason: fragment);
      }
    });
  }

  test('ai_gateway_client keeps quota and later wait copy unchanged', () {
    final source = _read('lib/services/ai_gateway_client.dart');
    expect(source, contains('Daily AI limit reached. Try again after the reset time.'));
    expect(source, contains('Please try again later.'));
  });

  test('dialog_provider keeps try again in a few moments wait copy', () {
    final source = _read('lib/providers/dialog_provider.dart');
    expect(source, contains('Please try again in a few moments.'));
  });

  test('base_game_screen keeps try again later on non-failed-load path', () {
    final source = _read('lib/screens/games/base_game_screen.dart');
    expect(source, contains('Something went wrong. Please try again later.'));
  });
}
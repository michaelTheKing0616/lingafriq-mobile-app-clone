import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('daily goals screen does not import the client Groq provider', () {
    final source = File(
      'lib/screens/goals/daily_goals_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('ai_chat_provider_groq.dart')));
    expect(source, contains("Key('dg-offline')"));
  });

  test('daily challenges claim posts to the server and does not mint XP', () {
    final source = File(
      'lib/providers/daily_challenges_provider.dart',
    ).readAsStringSync();
    expect(source, contains('/api/gamification/challenges/claim'));
    expect(source, isNot(contains('awardXP')));
    expect(source, isNot(contains('awardCurrency')));
    expect(source, isNot(contains('_generateNewChallenges')));
  });

  test('quest screen does not generate stories with a client Groq key', () {
    final source = File(
      'lib/screens/gamification/quest_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('ai_chat_provider_groq.dart')));
    expect(source, isNot(contains('PolieStoryGenerator')));
    expect(source, isNot(contains('xpReward} XP')));
    expect(source, contains('No reward was added'));
  });

  test('quest completion waits for the server and does not mint XP', () {
    final source = File(
      'lib/providers/quest_provider.dart',
    ).readAsStringSync();
    expect(source, contains('completeNode'));
    expect(source, isNot(contains('onStoryCompleted')));
    expect(source, isNot(contains('unlockBadge')));
  });

  test('snap streaks drop night loss-aversion copy and keep retry', () {
    final source = File(
      'lib/screens/snap/snap_streaks_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('keep your streak alive')));
    expect(source, isNot(contains('Expiring soon')));
    expect(source, contains('Try again'));
    expect(source, contains('You are offline'));
  });
}

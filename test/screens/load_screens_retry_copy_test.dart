import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const Map<String, String> failedLoadRetryMessages = <String, String>{
    'lib/screens/curriculum/curriculum_screen.dart':
        'Unable to load curriculum. Please check your connection and Retry.',
    'lib/screens/curriculum/curriculum_screen_material3.dart':
        'Unable to load curriculum data. Please Retry.',
    'lib/screens/settings/settings_screen.dart':
        'Unable to load settings. Please check your connection and Retry.',
    'lib/screens/profile/user_profile_screen.dart':
        'Unable to load profile. Please check your connection and Retry.',
    'lib/screens/learning/learning_path_screen.dart':
        'Your progress is saved — check your connection and Retry.',
    'lib/screens/classroom/classroom_roster_screen.dart':
        r"We couldn\'t load your class list. Pull to refresh or Retry.",
    'lib/screens/global/global_progress_screen.dart':
        'Unable to load global progress data. Please check your connection and Retry.',
    'lib/screens/social/user_connections_screen.dart':
        'Unable to load user connections. Please check your connection and Retry.',
  };

  group('failed-load screens use Retry in message copy', () {
    for (final MapEntry<String, String> entry in failedLoadRetryMessages.entries) {
      test(entry.key, () {
        final String source = File(entry.key).readAsStringSync();
        expect(source, contains(entry.value));
        expect(source, isNot(contains('try again')));
      });
    }

    test('user profile has both failed-load profile messages', () {
      final String source = File(
        'lib/screens/profile/user_profile_screen.dart',
      ).readAsStringSync();
      expect(
        'Unable to load profile. Please check your connection and Retry.'
                .allMatches(source)
                .length,
        2,
      );
    });
  });
}
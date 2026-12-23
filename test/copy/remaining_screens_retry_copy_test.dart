import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Failed-load / failed-action copy on remaining screens must say Retry, not try again.
void main() {
  const Map<String, List<String>> expectedFragments = <String, List<String>>{
    'lib/features/polie_workspace/build_host/polie_workspace_build_host_impl.dart': <String>[
      'Polie could not generate a reply just now. Tap Retry to Retry.',
    ],
    'lib/features/polie_workspace/build_host/polie_workspace_host_handlers_1.dart': <String>[
      'Polie returned an unreadable response. Please Retry.',
      'Could not play audio. Check your connection or Retry.',
    ],
    'lib/screens/tutor/tutor_assess_mode_screen.dart': <String>[
      'AI request failed. Please Retry.',
    ],
    'lib/screens/tutor/tutor_ai_honesty.dart': <String>[
      'AI returned an empty response. Please Retry.',
      'The tutor reply could not be read. Please Retry.',
    ],
    'lib/screens/tutor/tutor_dialogue_mode_screen.dart': <String>[
      'AI request failed. Please Retry.',
      'AI returned an empty response. Please Retry.',
    ],
    'lib/screens/tutor/tutor_grammar_mode_screen.dart': <String>[
      'AI request failed. Please Retry.',
      'AI returned an empty response. Please Retry.',
    ],
    'lib/screens/content/cultural_hub_screen.dart': <String>[
      'Check your connection and Retry',
    ],
    'lib/widgets/tts_play_button.dart': <String>[
      'Could not play audio. Check your connection and Retry.',
    ],
    'lib/screens/chat/tribe_chat_screen.dart': <String>[
      'Server unavailable. Check your connection and Retry.',
    ],
    'lib/providers/language_village_provider.dart': <String>[
      'Unable to connect to voice room. Please Retry.',
    ],
    'lib/screens/chat/live_classroom_screen_material3.dart': <String>[
      'Could not join the live classroom. Please Retry.',
    ],
    'lib/services/polie_mention_handler.dart': <String>[
      'Polie could not generate a reply right now. Please Retry.',
      'Sorry, I could not process your request. Please Retry.',
      'load a reply. Please Retry.',
      'The reply came back empty. Please Retry.',
    ],
    'lib/games/circles/circle_goal_screen.dart': <String>[
      'Pull to refresh or Retry in a moment.',
    ],
    'lib/screens/social/social_hub_screen.dart': <String>[
      'Tribe data is unavailable. Please refresh and Retry.',
    ],
    'lib/screens/classroom/school_provisioning_screen.dart': <String>[
      'Please check the consent details and Retry.',
    ],
    'lib/screens/village/practice_room_setup_screen.dart': <String>[
      'Check your connection and Retry shortly.',
    ],
  };

  for (final MapEntry<String, List<String>> entry in expectedFragments.entries) {
    test('${entry.key} failed-load copy uses Retry', () {
      final String source = File(entry.key).readAsStringSync();
      for (final String fragment in entry.value) {
        expect(source, contains(fragment));
      }
      expect(source.toLowerCase(), isNot(contains('please try again')));
      expect(source.toLowerCase(), isNot(contains('and try again')));
      expect(source.toLowerCase(), isNot(contains('or try again')));
      expect(source.toLowerCase(), isNot(contains('tap retry to try again')));
    });
  }

  test('tutor dialogue still keeps Try again later rate-limit coaching', () {
    final String source = File(
      'lib/screens/tutor/tutor_dialogue_mode_screen.dart',
    ).readAsStringSync();
    expect(source, contains('Try again later'));
  });

  test('tribe chat still keeps Polie rate-limit Try again in copy', () {
    final String source = File(
      'lib/screens/chat/tribe_chat_screen.dart',
    ).readAsStringSync();
    expect(source, contains('Try again in about a minute'));
  });
}
import 'package:flutter/foundation.dart';

/// Shared preferences holder for LingAI Conversation language & level controls.
class LingAiConversationPrefs {
  LingAiConversationPrefs._();

  static final ValueNotifier<String> replyLanguage =
      ValueNotifier<String>('target'); // 'target' | 'english' | 'bilingual' | 'mix'
  static final ValueNotifier<List<String>> translationLanguages =
      ValueNotifier<List<String>>(<String>['en']);
  static final ValueNotifier<String> learnerLevel =
      ValueNotifier<String>('beginner'); // 'beginner' | 'intermediate' | 'advanced'

  static const List<(String, String)> replyLanguageOptions = <(String, String)>[
    ('target', 'Target language'),
    ('english', 'English'),
    ('bilingual', 'Target + English'),
    ('mix', 'Mix'),
  ];

  static const List<(String, String)> translationLanguageOptions = <(String, String)>[
    ('en', 'English'),
    ('fr', 'French'),
    ('ig', 'Igbo'),
    ('ha', 'Hausa'),
    ('sw', 'Swahili'),
    ('yo', 'Yoruba'),
    ('ar', 'Arabic'),
  ];

  static const List<(String, String)> levelOptions = <(String, String)>[
    ('beginner', 'Beginner'),
    ('intermediate', 'Intermediate'),
    ('advanced', 'Advanced'),
  ];

  static String labelForReplyLanguage(String code) {
    for (final (k, v) in replyLanguageOptions) {
      if (k == code) return v;
    }
    return 'Target language';
  }
}

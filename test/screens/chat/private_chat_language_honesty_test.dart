import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/chat/chat_room_learning_service.dart';
import 'package:lingafriq/services/polie_mention_handler.dart';

void main() {
  test('private chat @Polie does not default a missing language to english', () {
    final String source = File(
      'lib/screens/chat/private_chat_screen.dart',
    ).readAsStringSync();

    expect(source, isNot(contains("?? 'english'")));
    expect(source, isNot(contains('?? "english"')));
    expect(source, contains('storedPolieMentionLanguage'));
    expect(source, contains('_learningLanguageCode(me)'));
    expect(source, contains('userLanguage: storedLanguage'));
  });

  test('missing or blank private chat learner language stays unlabeled', () {
    expect(
      storedPolieMentionLanguage(
        chatStoredLearningLanguage(profileLanguage: null, storedLanguage: null),
      ),
      isNull,
    );
    expect(
      storedPolieMentionLanguage(
        chatStoredLearningLanguage(profileLanguage: '', storedLanguage: '  '),
      ),
      isNull,
    );
    expect(
      storedPolieMentionLanguage(
        chatStoredLearningLanguage(
          profileLanguage: null,
          storedLanguage: null,
        ),
      ),
      isNot('english'),
    );
  });

  test('stored private chat yoruba, yo, hausa, or english is kept', () {
    expect(
      storedPolieMentionLanguage(
        chatStoredLearningLanguage(
          profileLanguage: 'yoruba',
          storedLanguage: null,
        ),
      ),
      'yoruba',
    );
    expect(
      storedPolieMentionLanguage(
        chatStoredLearningLanguage(profileLanguage: null, storedLanguage: 'yo'),
      ),
      'yo',
    );
    expect(
      storedPolieMentionLanguage(
        chatStoredLearningLanguage(
          profileLanguage: 'hausa',
          storedLanguage: 'yoruba',
        ),
      ),
      'hausa',
    );
    expect(
      storedPolieMentionLanguage(
        chatStoredLearningLanguage(
          profileLanguage: null,
          storedLanguage: 'english',
        ),
      ),
      'english',
    );
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _expectUnlabeled(String? language) {
  expect(language, isNotNull);
  expect(language!.trim(), isEmpty);
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('English'));
  expect(language, isNot('english'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Swahili'));
  expect(language, isNot('Hausa'));
  expect(language, isNot('Unknown'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
}

void _expectNoInventedHistoryKeys(SharedPreferences prefs) {
  for (final String key in prefs.getKeys()) {
    final String lower = key.toLowerCase();
    expect(lower, isNot(contains('yoruba')), reason: key);
    expect(lower, isNot(contains('english')), reason: key);
    expect(lower.endsWith('_yo'), isFalse, reason: key);
    expect(lower, isNot(contains('swahili')), reason: key);
  }
}

Future<GroqChatProvider> _readyGroq(ProviderContainer container) async {
  final GroqChatProvider groq = container.read(groqChatProvider.notifier);
  await groq.sessionReady;
  await groq.reloadModeAndLanguage();
  return groq;
}

Future<void> _disposeAfterReady(ProviderContainer container) async {
  final GroqChatProvider groq = container.read(groqChatProvider.notifier);
  await groq.sessionReady;
  container.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing Groq language defaults stay unlabeled', () {
    final GroqChatProvider groq = GroqChatProvider();
    _expectUnlabeled(groq.selectedLanguage);
    _expectUnlabeled(groq.targetLanguage);
    _expectUnlabeled(groq.sourceLanguage);
  });

  test('Groq field defaults do not invent Yoruba or English', () {
    final String fields = File(
      'lib/features/ai_chat/providers/groq_chat_fields.dart',
    ).readAsStringSync();
    final String mixin = File(
      'lib/features/ai_chat/providers/groq_chat_provider_mixin_1.dart',
    ).readAsStringSync();
    expect(fields, isNot(contains("_selectedLanguage = 'Yoruba'")));
    expect(fields, isNot(contains("_targetLanguage = 'Yoruba'")));
    expect(fields, isNot(contains("_sourceLanguage = 'English'")));
    expect(mixin, isNot(contains("sourceLanguage = 'English'")));
  });

  group('GroqChatProvider language honesty', () {
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      container = ProviderContainer();
    });

    tearDown(() async {
      await _disposeAfterReady(container);
    });

    test('missing, null, or blank last language stays unlabeled', () async {
      final GroqChatProvider missing = await _readyGroq(container);
      _expectUnlabeled(missing.selectedLanguage);
      _expectUnlabeled(missing.targetLanguage);
      _expectUnlabeled(missing.sourceLanguage);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'polie_last_language': '',
      });
      final ProviderContainer blankContainer = ProviderContainer();
      final GroqChatProvider blank = await _readyGroq(blankContainer);
      _expectUnlabeled(blank.selectedLanguage);
      _expectUnlabeled(blank.targetLanguage);
      await _disposeAfterReady(blankContainer);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'polie_last_language': '   ',
      });
      final ProviderContainer whitespaceContainer = ProviderContainer();
      final GroqChatProvider whitespace = await _readyGroq(whitespaceContainer);
      _expectUnlabeled(whitespace.selectedLanguage);
      _expectUnlabeled(whitespace.targetLanguage);
      _expectUnlabeled(whitespace.sourceLanguage);
      await _disposeAfterReady(whitespaceContainer);
    });

    test('stored Yoruba, yoruba, yo, Hausa, or hausa still loads', () async {
      Future<void> expectStored(String stored) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'polie_last_language': stored,
        });
        final ProviderContainer storedContainer = ProviderContainer();
        final GroqChatProvider groq = await _readyGroq(storedContainer);
        expect(groq.selectedLanguage, stored);
        expect(groq.targetLanguage, stored);
        _expectUnlabeled(groq.sourceLanguage);
        await _disposeAfterReady(storedContainer);
      }

      await expectStored('Yoruba');
      await expectStored('yoruba');
      await expectStored('yo');
      await expectStored('Hausa');
      await expectStored('hausa');
    });

    test('explicit setLanguage and setLanguageDirection keep stored values',
        () async {
      final GroqChatProvider groq = await _readyGroq(container);

      await groq.setLanguage('Yoruba');
      expect(groq.selectedLanguage, 'Yoruba');
      expect(groq.targetLanguage, 'Yoruba');
      _expectUnlabeled(groq.sourceLanguage);

      await groq.setLanguage('yo');
      expect(groq.selectedLanguage, 'yo');
      expect(groq.targetLanguage, 'yo');

      await groq.setLanguage('hausa');
      expect(groq.selectedLanguage, 'hausa');
      expect(groq.targetLanguage, 'hausa');

      await groq.setLanguageDirection('English', 'Hausa');
      expect(groq.sourceLanguage, 'English');
      expect(groq.targetLanguage, 'Hausa');
      expect(groq.selectedLanguage, 'Hausa');

      await groq.setLanguageDirection('english', 'yo');
      expect(groq.sourceLanguage, 'english');
      expect(groq.targetLanguage, 'yo');

      await groq.setModeAndLanguage(
        mode: PolieMode.tutor,
        targetLanguage: 'yoruba',
        sourceLanguage: 'English',
      );
      expect(groq.sourceLanguage, 'English');
      expect(groq.targetLanguage, 'yoruba');
    });

    test('blank setLanguage or direction stays unlabeled', () async {
      final GroqChatProvider groq = await _readyGroq(container);
      await groq.setLanguage('Yoruba');

      await groq.setLanguage('   ');
      _expectUnlabeled(groq.selectedLanguage);
      _expectUnlabeled(groq.targetLanguage);

      await groq.setLanguageDirection('  ', '');
      _expectUnlabeled(groq.sourceLanguage);
      _expectUnlabeled(groq.targetLanguage);
      _expectUnlabeled(groq.selectedLanguage);

      await groq.setModeAndLanguage(
        mode: PolieMode.conversation,
        targetLanguage: 'Hausa',
      );
      expect(groq.targetLanguage, 'Hausa');
      _expectUnlabeled(groq.sourceLanguage);
    });

    test('missing language is not persisted or keyed as Yoruba or English',
        () async {
      final GroqChatProvider groq = await _readyGroq(container);
      await groq.setModeAndLanguage(
        mode: PolieMode.tutor,
        targetLanguage: '   ',
      );
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('polie_last_language'), isNull);
      await groq.clearChat();
      _expectNoInventedHistoryKeys(prefs);
      expect(
        prefs.getKeys().where(
          (String key) => key.startsWith('ai_chat_history_groq_'),
        ),
        isNot(contains('ai_chat_history_groq_tutor_yoruba')),
      );
      expect(
        prefs.getKeys().where(
          (String key) => key.startsWith('ai_chat_history_groq_'),
        ),
        isNot(contains('ai_chat_history_groq_tutor_english')),
      );
    });

    test('stored Yoruba still uses the yoruba history key', () async {
      final GroqChatProvider groq = await _readyGroq(container);
      await groq.setModeAndLanguage(
        mode: PolieMode.tutor,
        targetLanguage: 'Yoruba',
        sourceLanguage: 'English',
      );
      await groq.clearChat();
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('polie_last_language'), 'Yoruba');
      expect(prefs.getKeys(), contains('ai_chat_history_groq_tutor_yoruba'));
    });

    test('missing language fails honestly and does not ask as Yoruba', () async {
      final GroqChatProvider groq = await _readyGroq(container);
      _expectUnlabeled(groq.targetLanguage);

      await expectLater(
        groq.sendMessage('Bawo ni'),
        throwsA(
          predicate(
            (Object error) =>
                error.toString().contains('Learning language is missing') &&
                !error.toString().toLowerCase().contains('yoruba') &&
                !error.toString().toLowerCase().contains('english'),
          ),
        ),
      );
      expect(groq.messages, isEmpty);

      await expectLater(
        groq.sendMessageForJson('{"ok":true}'),
        throwsA(
          predicate(
            (Object error) =>
                error.toString().contains('Learning language is missing'),
          ),
        ),
      );

      await groq.setLanguage('  ');
      await expectLater(
        groq.sendMessageStream('hello').drain<void>(),
        throwsA(
          predicate(
            (Object error) =>
                error.toString().contains('Learning language is missing'),
          ),
        ),
      );
    });
  });
}

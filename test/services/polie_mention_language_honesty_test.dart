import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/services/polie_mention_handler.dart';

class _RecordingGroqChat extends GroqChatProvider {
  final List<String?> systemPrompts = <String?>[];
  int sendCount = 0;

  @override
  BaseProviderState build() => BaseProviderState();

  @override
  Future<String> sendMessage(
    String userMessage, {
    String? systemPromptOverride,
  }) async {
    sendCount += 1;
    systemPrompts.add(systemPromptOverride);
    return 'Stored Polie reply';
  }
}

late ProviderContainer _container;
late _RecordingGroqChat _groq;

PolieMentionHandler _handler() => _container.read(polieMentionHandlerProvider);

void _expectNoInventedEnglish(String? language) {
  expect(language, isNot('english'));
  expect(language, isNot('English'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    _groq = _RecordingGroqChat();
    _container = ProviderContainer(
      overrides: [
        groqChatProvider.overrideWith(() => _groq),
      ],
    );
  });

  tearDown(() {
    _container.dispose();
  });

  test('missing, null, or blank learner language stays unlabeled', () {
    expect(storedPolieMentionLanguage(null), isNull);
    expect(storedPolieMentionLanguage(''), isNull);
    expect(storedPolieMentionLanguage('   '), isNull);
    _expectNoInventedEnglish(storedPolieMentionLanguage(null));
    _expectNoInventedEnglish(storedPolieMentionLanguage(''));
    _expectNoInventedEnglish(storedPolieMentionLanguage('   '));
  });

  test('stored yoruba, yo, hausa, or english keeps that stored language', () {
    expect(storedPolieMentionLanguage('yoruba'), 'yoruba');
    expect(storedPolieMentionLanguage('yo'), 'yo');
    expect(storedPolieMentionLanguage('hausa'), 'hausa');
    expect(storedPolieMentionLanguage('english'), 'english');
    expect(storedPolieMentionLanguage('  yoruba  '), 'yoruba');
  });

  test('handler and private chat Polie paths do not invent english', () {
    final handlerSource = File(
      'lib/services/polie_mention_handler.dart',
    ).readAsStringSync();
    final helperSource = File(
      'lib/services/polie_social_chat_helper.dart',
    ).readAsStringSync();
    final screenSource = File(
      'lib/screens/chat/private_chat_screen.dart',
    ).readAsStringSync();

    expect(handlerSource, isNot(contains("?? 'english'")));
    expect(handlerSource, isNot(contains('?? "english"')));
    expect(helperSource, isNot(contains("?? 'english'")));
    expect(helperSource, isNot(contains('?? "english"')));
    expect(screenSource, isNot(contains("selectedLanguage ?? 'english'")));
    expect(screenSource, isNot(contains('selectedLanguage ?? "english"')));
    expect(handlerSource, contains('storedPolieMentionLanguage(userLanguage)'));
    expect(helperSource, contains('storedPolieMentionLanguage'));
    expect(screenSource, contains('storedPolieMentionLanguage'));
  });

  test('missing language fails honestly and does not ask the model as english',
      () async {
    final PolieMentionResult missing = await _handler().processMessage(
      message: '@Polie how do I greet someone?',
    );
    expect(missing.hasMention, isTrue);
    expect(missing.isSuccess, isFalse);
    expect(missing.response, isNull);
    expect(missing.error, contains('learning language is missing'));
    expect(missing.error, isNot(contains('english')));
    expect(_groq.sendCount, 0);

    final PolieMentionResult blank = await _handler().processMessage(
      message: '@Polie how do I greet someone?',
      userLanguage: '   ',
    );
    expect(blank.isSuccess, isFalse);
    expect(blank.error, contains('learning language is missing'));
    expect(_groq.sendCount, 0);
  });

  test('stored yoruba, yo, hausa, or english is passed to the model', () async {
    for (final String language in <String>['yoruba', 'yo', 'hausa', 'english']) {
      _groq.sendCount = 0;
      _groq.systemPrompts.clear();

      final PolieMentionResult result = await _handler().processMessage(
        message: '@Polie how do I greet someone?',
        userLanguage: language,
      );

      expect(result.isSuccess, isTrue, reason: language);
      expect(result.response, 'Stored Polie reply');
      expect(_groq.sendCount, 1, reason: language);
      expect(_groq.systemPrompts, hasLength(1), reason: language);
      expect(
        _groq.systemPrompts.single,
        contains('The user is learning $language.'),
        reason: language,
      );
      if (language != 'english') {
        expect(
          _groq.systemPrompts.single,
          isNot(contains('The user is learning english.')),
          reason: language,
        );
      }
    }
  });
}

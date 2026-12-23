// Source contract: failed-load / failed-action copy uses Retry, not try again.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _rateLimitCopy = 'Too many failed attempts. Please wait and try again.';

String _strippedSource(String path) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: '$path must exist');
  return file
      .readAsStringSync()
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'//[^\n]*'), '');
}

void _expectRetryPhrases(String code, List<String> phrases) {
  for (final phrase in phrases) {
    expect(
      code.contains(phrase),
      isTrue,
      reason: 'expected substring: $phrase',
    );
    expect(
      phrase.toLowerCase().contains('try again'),
      isFalse,
      reason: 'phrase must not contain try again: $phrase',
    );
  }
}

void _expectOnlyRateLimitTryAgain(String code) {
  final lower = code.toLowerCase();
  final withoutRateLimit = lower.replaceAll(_rateLimitCopy.toLowerCase(), '');
  expect(
    RegExp(r'\btry again\b').hasMatch(withoutRateLimit),
    isFalse,
    reason: 'unexpected try again outside rate-limit copy in $code',
  );
}

void main() {
  const importMedia = 'lib/screens/media/import_media_screen_enhanced.dart';
  const aiChatSetup = 'lib/screens/ai_chat/ai_chat_language_setup_screen.dart';
  const settingsM3 = 'lib/screens/settings/settings_screen_material3.dart';
  const biometricAuth = 'lib/services/auth/biometric_auth.dart';
  const biometricService = 'lib/services/auth/biometric_auth_service.dart';

  test('import media enhanced failed-load messages say Retry', () {
    final code = _strippedSource(importMedia);
    _expectRetryPhrases(code, [
      'Transcription timed out after',
      'seconds. Please Retry.',
      'Upload or transcription failed. Please check your connection and Retry.',
      'Connection timed out. Please Retry.',
      'Lesson generation failed. You can Retry or use the transcription only.',
      'Failed to save lesson. Please Retry.',
    ]);
    _expectOnlyRateLimitTryAgain(code);
  });

  test('AI chat language setup failed load says Retry', () {
    final code = _strippedSource(aiChatSetup);
    _expectRetryPhrases(code, [
      'Unable to load AI Chat setup. Please check your connection and Retry.',
    ]);
    _expectOnlyRateLimitTryAgain(code);
  });

  test('settings biometric failure says Retry; rate limit unchanged', () {
    final code = _strippedSource(settingsM3);
    _expectRetryPhrases(code, [
      'Biometric authentication failed. Please Retry or check your device settings.',
    ]);
    expect(code.contains(_rateLimitCopy), isTrue);
    _expectOnlyRateLimitTryAgain(code);
  });

  test('biometric auth services say Retry; rate limit unchanged', () {
    for (final path in [biometricAuth, biometricService]) {
      final code = _strippedSource(path);
      _expectRetryPhrases(code, [
        'Authentication failed. Please Retry.',
      ]);
      if (path == biometricService) {
        _expectRetryPhrases(code, [
          'An unexpected error occurred. Please Retry.',
        ]);
      }
      expect(code.contains(_rateLimitCopy), isTrue);
      _expectOnlyRateLimitTryAgain(code);
    }
  });
}
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations_en.dart';
import 'package:lingafriq/l10n/generated/app_localizations_pcm.dart';

const _enArb = 'lib/l10n/app_en.arb';
const _pcmArb = 'lib/l10n/app_pcm.arb';

const _retryActionKeys = <String>[
  'tryAgain',
  'cpRetry',
  'homeTryAgain',
  'profRetry',
  'pgRetry',
  'lsRetry',
  'lbRetry',
  'rmRetry',
  'gdmRetry',
  'gmeRetry',
  'gcirRetry',
  'gapRetry',
  'commonActionTryAgain',
  'onboardingTryAgain',
  'practiceGameRetry',
  'revChatErrorAction',
  'revChatRetry',
  'learnF012Retry',
  'echoKaraoke075TryAgain',
  'folktale078TryAgain',
];

Map<String, dynamic> _loadArb(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  test('English retry action labels are Retry, not Try again or Try Again', () {
    final arb = _loadArb(_enArb);
    final en = AppLocalizationsEn();
    final generated = <String, String>{
      'tryAgain': en.tryAgain,
      'cpRetry': en.cpRetry,
      'homeTryAgain': en.homeTryAgain,
      'profRetry': en.profRetry,
      'pgRetry': en.pgRetry,
      'lsRetry': en.lsRetry,
      'lbRetry': en.lbRetry,
      'rmRetry': en.rmRetry,
      'gdmRetry': en.gdmRetry,
      'gmeRetry': en.gmeRetry,
      'gcirRetry': en.gcirRetry,
      'gapRetry': en.gapRetry,
      'commonActionTryAgain': en.commonActionTryAgain,
      'onboardingTryAgain': en.onboardingTryAgain,
      'practiceGameRetry': en.practiceGameRetry,
      'revChatErrorAction': en.revChatErrorAction,
      'revChatRetry': en.revChatRetry,
      'learnF012Retry': en.learnF012Retry,
      'echoKaraoke075TryAgain': en.echoKaraoke075TryAgain,
      'folktale078TryAgain': en.folktale078TryAgain,
    };

    for (final key in _retryActionKeys) {
      expect(arb[key], 'Retry', reason: 'app_en.arb $key');
      expect(generated[key], 'Retry', reason: 'AppLocalizationsEn.$key');
    }

    for (final entry in arb.entries) {
      if (entry.key.startsWith('@') || entry.value is! String) continue;
      expect(
        entry.value,
        isNot(anyOf('Try again', 'Try Again')),
        reason: '${entry.key} is still a Try again action label',
      );
    }
  });

  test('Pidgin English-copy tryAgain is Retry', () {
    final pcm = _loadArb(_pcmArb);
    expect(pcm['tryAgain'], 'Retry');
    expect(AppLocalizationsPcm().tryAgain, 'Retry');
  });
}

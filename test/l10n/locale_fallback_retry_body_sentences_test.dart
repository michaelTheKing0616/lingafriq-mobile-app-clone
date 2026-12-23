import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations_ar.dart';
import 'package:lingafriq/l10n/generated/app_localizations_fr.dart';
import 'package:lingafriq/l10n/generated/app_localizations_yo.dart';

const _generatedDir = 'lib/l10n/generated';

final _getterLiteral = RegExp(
  r"String get \w+ =>\s*((?:'(?:\\'|[^'])*'\s*)+);",
);

final _quotedChunks = RegExp(r"'((?:\\'|[^'])*)'");

/// Old English failed-load / failed-action bodies that still said Try again.
const _oldEnglishFailedLoadBodies = {
  'Something went wrong on our side. The app lost the last step. Try again or restart the lesson.',
  'We could not load greeting scenarios for this language yet. Try again when you are online.',
  'We could not score that turn. Try again.',
  'We could not score your speech. The scorer is temporarily unavailable. Try again in a moment; no score is shown.',
  'We could not load avatar styles. Try again shortly.',
  'Your progress is safe on this device. Try again in a moment.',
  'Your progress is safe. Try again in a moment.',
  'Your XP is safe. Try again in a moment.',
  'Couldn’t send the report. Try again.',
  'Couldn’t block. Try again.',
  'Could not send that. Try again.',
  'Could not block this person. Try again.',
  'Something went wrong on our side. Nothing you wrote was lost. Try again in a moment.',
  'We could not load messages. Try again.',
  'That did not work. Try again.',
  'Could not join right now. Try again.',
  'We could not load requests. Try again.',
  'We could not save that year. Try again.',
  'Try again.',
  'Try again. This round is not marked saved.',
  'Try again. Nothing was saved.',
  'The server did not accept that. Try again.',
  'History could not open. Try again.',
  'Mannerisms could not open. Try again.',
  'Try again, or skip to start at A1.',
  'Try again to reload your words.',
  'Try again to reload reviewed cloze items.',
  'Try again to reload reviewed illustrations.',
  'Try again to reload reviewed story items.',
  'Try again to reload reviewed grammar cases.',
  'We could not load your mastery map. Finish a scored arcade round and try again.',
  'Could not start live translate. The server sent an invalid session. Tap Reconnect and try again.',
  'Connection lost. Your network cut out. Tap reconnect to try again.',
  'Could not start a live translate session. The server rejected the request. Wait a moment and try again.',
  'Check your connection and try again. Nothing you typed was lost.',
  "That one's on us. Your progress is safe, so try again in a moment.",
  'Check your connection and try again. Your progress is saved.',
  "Check your connection and try again. Nothing you've learned is lost.",
  "We couldn't load store prices. Retry to try again.",
  "We couldn't save. Your changes are still here, so try again.",
  "We couldn't delete your account. Please try again.",
  'Check your connection and try again.',
  'We could not load this guide right now. Pull to refresh or try again when you are online.',
  'That did not go through. Please try again.',
  'Approvals could not load. Check your connection and try again.',
  "You're offline. Your answers are saved on this phone. Connect, then try again.",
  'Failed to load quizzes. Please try again.',
  'Connect, then try again.',
  'Unable to load cultural magazine. Please check your connection and try again.',
  'Connect, then try again. You can also skip to start at A1.',
  'We could not load this market round. Check your connection and try again.',
  'We could not load songs for this language yet. Check your connection and try again.',
};

String _getterValue(String literalBlock) {
  return _quotedChunks
      .allMatches(literalBlock)
      .map((match) => match.group(1)!.replaceAll(r"\'", "'"))
      .join();
}

void main() {
  test(
    'generated non-English failed-load bodies that copied English now say Retry',
    () {
      final files = Directory(_generatedDir)
          .listSync()
          .whereType<File>()
          .where(
            (file) =>
                file.path.endsWith('.dart') &&
                !file.path.endsWith('app_localizations.dart') &&
                !file.path.endsWith('app_localizations_en.dart'),
          )
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

      expect(files, isNotEmpty);

      for (final file in files) {
        final leftovers = _getterLiteral
            .allMatches(file.readAsStringSync())
            .map((match) => _getterValue(match.group(1)!))
            .where(_oldEnglishFailedLoadBodies.contains)
            .toList();
        expect(
          leftovers,
          isEmpty,
          reason: '${file.path} still copies an old English Try again body',
        );
      }

      expect(
        AppLocalizationsYo().gdmError,
        'We could not load messages. Retry.',
      );
      expect(
        AppLocalizationsYo().lsErrorBody,
        'Your progress is safe. Retry in a moment.',
      );
      expect(
        AppLocalizationsYo().gamesMasteryMapError,
        'We could not load your mastery map. Finish a scored arcade round and Retry.',
      );
      expect(
        AppLocalizationsYo().gcErrorBody,
        'Check your connection and Retry.',
      );
      expect(
        AppLocalizationsYo().shellOfflineNext,
        'Connect, then Retry.',
      );
    },
  );

  test('reviewed non-English failed-load translations stay unchanged', () {
    expect(AppLocalizationsYo().errorOccurred, 'Àṣìṣe kan ṣẹlẹ̀');
    expect(
      AppLocalizationsFr().gdmError,
      'Impossible de charger les messages. Réessayez.',
    );
    expect(
      AppLocalizationsFr().gcErrorBody,
      'Vérifiez votre connexion et réessayez.',
    );
    expect(
      AppLocalizationsAr().lsErrorBody,
      'تقدّمك محفوظ. حاول مجددًا بعد قليل.',
    );
  });

  test(
    'practice-wrong, later, rate-limit, and published-content guidance stay unchanged',
    () {
      final yo = AppLocalizationsYo();
      expect(yo.subGateWrong, "That's not right. Try again.");
      expect(yo.writingAnswerNotQuite, 'Not quite right. Try again.');
      expect(yo.hubLearnPathEmptyNext, 'Try again later.');
      expect(
        yo.gcPolieBusy,
        'Too many @Polie requests. Try again in about a minute.',
      );
      expect(
        yo.practiceStatusEmptyNext,
        'Try again after content is published.',
      );
      expect(
        yo.fillBlank059EmptyNext,
        'Try again after reviewed cloze items are available.',
      );
      expect(
        yo.wordMatch057EmptyNext,
        'Review some words, then try again.',
      );
    },
  );
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations_ar.dart';
import 'package:lingafriq/l10n/generated/app_localizations_fr.dart';
import 'package:lingafriq/l10n/generated/app_localizations_pcm.dart';
import 'package:lingafriq/l10n/generated/app_localizations_yo.dart';

const _generatedDir = 'lib/l10n/generated';

final _englishCopiedRetryGetter = RegExp(
  r"String get \w+ => '(Try again|Try Again)';",
);

void main() {
  test(
    'generated non-English retry action labels that copied English now say Retry',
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
        final leftovers = _englishCopiedRetryGetter
            .allMatches(file.readAsStringSync())
            .map((match) => match.group(0))
            .toList();
        expect(
          leftovers,
          isEmpty,
          reason: '${file.path} still returns Try again / Try Again',
        );
      }

      expect(AppLocalizationsYo().pgRetry, 'Retry');
      expect(AppLocalizationsPcm().tryAgain, 'Retry');
    },
  );

  test('reviewed non-English retry translations stay unchanged', () {
    expect(AppLocalizationsYo().tryAgain, 'Gbìyànjú lẹ́ẹ̀kansi');
    expect(AppLocalizationsFr().pgRetry, 'Réessayer');
    expect(AppLocalizationsAr().pgRetry, 'حاول مجددًا');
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
    },
  );
}

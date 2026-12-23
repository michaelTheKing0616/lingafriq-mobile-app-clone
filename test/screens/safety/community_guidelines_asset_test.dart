import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/safety/community_guidelines_screen.dart';

const _forbiddenRetryLabels = {'Try again', 'Try Again'};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('loader', () async {
    final strings = await CommunityGuidelinesLoader.load(const Locale('en'));
    expect(strings['guidelines.title'], isNotNull);
    expect(strings['guidelines.retry'], 'Retry');
    expect(strings['guidelines.retry'], isNot('Try again'));
    final meta = await CommunityGuidelinesLoader.loadMeta();
    expect(meta.version, '1.0.0');
  });

  test('guideline ARBs do not copy English Try again for guidelines.retry', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final path =
          'lib/l10n/guidelines/community_guidelines_${locale.languageCode}.arb';
      final arb =
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      final retry = arb['guidelines.retry'];
      expect(retry, isA<String>(), reason: '$path missing guidelines.retry');
      expect(
        _forbiddenRetryLabels,
        isNot(contains(retry)),
        reason: '$path still uses stale English retry label: $retry',
      );
    }
  });
}

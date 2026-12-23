import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/onboarding_data_model.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/services/localization_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SeededOnboarding extends OnboardingNotifier {
  _SeededOnboarding(this.language);

  final String? language;

  @override
  OnboardingData build() {
    return OnboardingData(selectedLanguage: language);
  }
}

void _expectUnlabeled(String language) {
  expect(language.trim(), isEmpty);
  expect(language, isNot('english'));
  expect(language, isNot('English'));
  expect(language, isNot('en'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Swahili'));
  expect(language, isNot('hausa'));
  expect(language, isNot('Hausa'));
  expect(language, isNot('Unknown'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
}

ProviderContainer _containerFor(String? language) {
  return ProviderContainer(
    overrides: [
      onboardingProvider.overrideWith(() => _SeededOnboarding(language)),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank selected language stays unlabeled', () {
    _expectUnlabeled(storedLocalizationInterfaceLanguage(null));
    _expectUnlabeled(storedLocalizationInterfaceLanguage(''));
    _expectUnlabeled(storedLocalizationInterfaceLanguage('   '));
    _expectUnlabeled(storedLocalizationInterfaceLanguage('\t'));
  });

  test('stored yoruba, yo, hausa, or english still uses that stored language', () {
    expect(storedLocalizationInterfaceLanguage('yoruba'), 'yoruba');
    expect(storedLocalizationInterfaceLanguage('yo'), 'yo');
    expect(storedLocalizationInterfaceLanguage('hausa'), 'hausa');
    expect(storedLocalizationInterfaceLanguage('english'), 'english');
    expect(storedLocalizationInterfaceLanguage('  yoruba  '), 'yoruba');
    expect(storedLocalizationInterfaceLanguage('  yo  '), 'yo');
    expect(storedLocalizationInterfaceLanguage('  hausa  '), 'hausa');
    expect(storedLocalizationInterfaceLanguage('  english  '), 'english');
  });

  test('localization provider does not invent english for a missing language', () {
    final source = File('lib/services/localization_service.dart').readAsStringSync();
    expect(source, isNot(contains("selectedLanguage ?? 'english'")));
    expect(source, isNot(contains('selectedLanguage ?? "english"')));
    expect(source, contains('storedLocalizationInterfaceLanguage'));
  });

  group('localizationProvider interface language honesty', () {
    test('missing, null, or blank onboarding language stays unlabeled', () {
      for (final language in <String?>[null, '', '   ']) {
        final container = _containerFor(language);
        addTearDown(container.dispose);
        final service = container.read(localizationProvider);
        _expectUnlabeled(service.interfaceLanguage);
      }
    });

    test('stored yoruba, yo, hausa, or english still uses that stored language', () {
      const storedLanguages = <String>['yoruba', 'yo', 'hausa', 'english'];
      for (final stored in storedLanguages) {
        final container = _containerFor(stored);
        addTearDown(container.dispose);
        final service = container.read(localizationProvider);
        expect(service.interfaceLanguage, stored);
      }
    });

    test(
      'unlabeled interface language may return source English copy without recording english',
      () async {
        final container = _containerFor(null);
        addTearDown(container.dispose);
        final service = container.read(localizationProvider);

        _expectUnlabeled(service.interfaceLanguage);
        expect(
          service.tSync(key: 'home', english: 'Home'),
          'Home',
        );
        expect(
          await service.t(key: 'retry', english: 'Retry'),
          'Retry',
        );
        _expectUnlabeled(service.interfaceLanguage);
        expect(service.interfaceLanguage, isNot('english'));
      },
    );

    test('pcm pidgin ARB retry is Retry not Try again', () async {
      final container = _containerFor('pcm');
      addTearDown(container.dispose);
      final service = container.read(localizationProvider);

      expect(service.interfaceLanguage, 'pcm');
      expect(
        service.tSync(key: 'retry', english: 'Retry'),
        'Retry',
      );
      expect(
        service.tSync(key: 'retry', english: 'Retry'),
        isNot('Try again'),
      );
      expect(
        await service.t(key: 'retry', english: 'Retry'),
        'Retry',
      );
      expect(
        await service.t(key: 'retry', english: 'Retry'),
        isNot('Try again'),
      );
    });
  });

  test(
    'missing stored onboarding language stays unlabeled on the real provider',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            SharedPreferencesProvider(prefs),
          ),
        ],
      );
      addTearDown(container.dispose);

      final service = container.read(localizationProvider);
      _expectUnlabeled(service.interfaceLanguage);
      expect(container.read(onboardingProvider).selectedLanguage, isNull);

      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      _expectUnlabeled(container.read(localizationProvider).interfaceLanguage);
      expect(container.read(onboardingProvider).selectedLanguage, isNull);
    },
  );
}

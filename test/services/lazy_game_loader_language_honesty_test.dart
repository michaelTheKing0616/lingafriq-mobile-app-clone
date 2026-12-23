import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart';
import 'package:lingafriq/utils/games_prefetch_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _expectUnlabeled(String? language) {
  expect(language == null || language.isEmpty, isTrue);
  expect(language, isNot('yoruba'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('English'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
}

Language _apiLanguage({
  required String name,
  required String levelLanguage,
}) {
  return Language(
    id: 1,
    total_score: 0,
    total_count: 0,
    completed: 0,
    name: name,
    background: '',
    Inrtoduction: '',
    is_published: true,
    is_featured: false,
    level_language: levelLanguage,
  );
}

final _refProvider = Provider<Ref>((ref) => ref);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('missing learning language does not resolve or preload as yoruba', () async {
    final prefs = await SharedPreferences.getInstance();
    _expectUnlabeled(resolveGamesPrefetchLanguageSync(prefs));
    _expectUnlabeled(resolveGamesHubLanguageSync(prefs));
    expect(resolveGamesHubAppLanguageSync(prefs), isNull);
    expect(appLanguageForGamesHubSlug(''), isNull);
    expect(appLanguageForGamesHubSlug('   '), isNull);
    expect(gamesBackendSlugFromAppLanguage(AppLanguage.english), isEmpty);
    expect(
      gamesBackendSlugFromAppLanguage(AppLanguage.english),
      isNot('yoruba'),
    );

    final unlabeledApi = languageNormalizedForGamesHub(
      _apiLanguage(name: '', levelLanguage: ''),
    );
    _expectUnlabeled(unlabeledApi.level_language);
    _expectUnlabeled(unlabeledApi.name);

    final requested = <String>[];
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final loader = LazyGameLoader(
      container.read(_refProvider),
      prefetchCards: (GameType _, {required String language}) async {
        requested.add(language);
      },
    );

    final omitted = await loader.preloadCommonGames();
    expect(omitted, isEmpty);
    expect(requested, isEmpty);

    final blank = await loader.preloadCommonGames(language: '   ');
    expect(blank, isEmpty);
    expect(requested, isEmpty);

    final onDemand = await loader.loadGameOnDemand(GameType.wordMatchAudio);
    expect(onDemand.success, isFalse);
    expect(loader.isGameLoaded(GameType.wordMatchAudio), isFalse);
    expect(requested, isEmpty);

    final retried = await loader.retryGameLoad(GameType.wordMatchAudio);
    expect(retried.success, isFalse);
    expect(requested, isEmpty);
    expect(requested, isNot(contains('yoruba')));
  });

  test('blank stored learning language stays unlabeled', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': '   ',
    });
    final prefs = await SharedPreferences.getInstance();
    _expectUnlabeled(resolveGamesPrefetchLanguageSync(prefs));
    _expectUnlabeled(resolveGamesHubLanguageSync(prefs));
    expect(resolveGamesHubAppLanguageSync(prefs), isNull);
  });

  test('stored yo, yoruba, hausa, or ha still resolves to the matching slug', () async {
    Future<void> expectStored(String stored, String slug, AppLanguage app) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': stored,
      });
      final prefs = await SharedPreferences.getInstance();
      expect(resolveGamesPrefetchLanguageSync(prefs), slug);
      expect(resolveGamesHubLanguageSync(prefs), slug);
      expect(resolveGamesHubAppLanguageSync(prefs), app);
      expect(appLanguageForGamesHubSlug(slug), app);
      expect(gamesBackendSlugFromAppLanguage(app), slug);
    }

    await expectStored('yo', 'yoruba', AppLanguage.yoruba);
    await expectStored('yoruba', 'yoruba', AppLanguage.yoruba);
    await expectStored('ha', 'hausa', AppLanguage.hausa);
    await expectStored('hausa', 'hausa', AppLanguage.hausa);
  });

  test('explicit language still preloads and loads on demand', () async {
    final requested = <String>[];
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final loader = LazyGameLoader(
      container.read(_refProvider),
      prefetchCards: (GameType _, {required String language}) async {
        requested.add(language);
      },
    );

    final results = await loader.preloadCommonGames(language: 'hausa');
    expect(results, isNotEmpty);
    expect(results.every((result) => result.success), isTrue);
    expect(requested, isNotEmpty);
    expect(requested.every((language) => language == 'hausa'), isTrue);

    requested.clear();
    loader.clearLoadedGames();
    final loaded = await loader.loadGameOnDemand(
      GameType.wordMatchAudio,
      language: 'yo',
    );
    expect(loaded.success, isTrue);
    expect(requested, everyElement('yo'));
  });
}

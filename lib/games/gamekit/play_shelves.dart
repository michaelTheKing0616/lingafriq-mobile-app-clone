import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/screens/games/game_catalog.dart';

/// Skill shelves on the Play arcade.
///
/// The seven ids are the sitemap shelves. A route-map game sits on one of
/// them. Tone Forge is a Play route, and it is not a shelf game.
enum PlayShelfId {
  toneAndSound('tone-and-sound'),
  words('words'),
  grammar('grammar'),
  speaking('speaking'),
  culture('culture'),
  traditional('traditional'),
  multiplayer('multiplayer');

  const PlayShelfId(this.segment);

  /// Path segment under `/play`. No spaces, so it is not learner copy.
  final String segment;

  String get path => '/play/$segment';
}

/// One Play feature from the route map, on exactly one shelf.
class PlayShelfGame {
  const PlayShelfGame({required this.key, required this.shelf});

  /// Route-map key. The route row wins when a drawer row shares its label.
  final String key;

  final PlayShelfId shelf;

  String get path => '${shelf.path}/$key';
}

/// Sitemap order. Traditional stays in the list when it has no game.
const List<PlayShelfId> kPlayShelfOrder = <PlayShelfId>[
  PlayShelfId.toneAndSound,
  PlayShelfId.words,
  PlayShelfId.grammar,
  PlayShelfId.speaking,
  PlayShelfId.culture,
  PlayShelfId.traditional,
  PlayShelfId.multiplayer,
];

/// Named routes that open the Play Arcade, not a shelf game.
const Set<String> kPlayCatalogueAliasKeys = <String>{
  'games',
  'games_api_languages',
  'games_enhanced_catalog',
};

/// Route-map Play features, then every built catalogue game.
///
/// Catalogue aliases open the Play Arcade and are not shelf games. Flashcards
/// and matching pairs are word practice. A challenge with a friend is
/// multiplayer. Catalogue games use [GameType.name] as the key so Play can
/// open the matching game screen.
final List<PlayShelfGame> kPlayShelfGames = <PlayShelfGame>[
  const PlayShelfGame(key: 'challenge-friend', shelf: PlayShelfId.multiplayer),
  const PlayShelfGame(key: 'flashcard-focus', shelf: PlayShelfId.words),
  const PlayShelfGame(key: 'matching-pairs', shelf: PlayShelfId.words),
  for (final GameCatalogEntry entry in GameCatalog.entries)
    PlayShelfGame(key: entry.type.name, shelf: shelfForCatalogEntry(entry)),
];

/// How many Play games sit on shelves, including the catalogue.
int get playShelfGameCount => kPlayShelfGames.length;

/// Shelf for a built catalogue game.
PlayShelfId shelfForCatalogEntry(GameCatalogEntry entry) {
  if (entry.category == 'Traditional') return PlayShelfId.traditional;
  if (entry.category == 'Grammar') return PlayShelfId.grammar;
  if (entry.type == GameType.toneTrainer ||
      entry.type == GameType.drumRhythmShadowing ||
      entry.type == GameType.drumToWordMatching) {
    return PlayShelfId.toneAndSound;
  }
  if (entry.category == 'Pronunciation') return PlayShelfId.speaking;
  if (entry.category == 'Vocabulary') return PlayShelfId.words;
  if (entry.category == 'Cultural') return PlayShelfId.culture;
  return PlayShelfId.culture;
}

PlayShelfId shelfForPlayKey(String key) {
  final PlayShelfGame? listed = playGameByKey(key);
  if (listed != null) return listed.shelf;
  final String id = key.toLowerCase();
  if (id.contains('challenge') || id.contains('friend')) {
    return PlayShelfId.multiplayer;
  }
  if (id.contains('tone') || id.contains('sound')) {
    return PlayShelfId.toneAndSound;
  }
  if (id.contains('grammar')) return PlayShelfId.grammar;
  if (id.contains('speak')) return PlayShelfId.speaking;
  if (id.contains('cultur')) return PlayShelfId.culture;
  if (id.contains('traditional')) return PlayShelfId.traditional;
  if (id.contains('flash') || id.contains('match') || id.contains('pair')) {
    return PlayShelfId.words;
  }
  return PlayShelfId.words;
}

List<PlayShelfGame> playGamesOnShelf(PlayShelfId shelf) {
  return <PlayShelfGame>[
    for (final PlayShelfGame game in kPlayShelfGames)
      if (game.shelf == shelf) game,
  ];
}

/// Games a shelf adds each time the learner nears the end of the list.
const int kPlayShelfPageSize = 10;

/// How many of [total] games are listed after one more page.
int nextPlayShelfLoadedCount(int loaded, int total) {
  final int next = loaded + kPlayShelfPageSize;
  return next < total ? next : total;
}

PlayShelfGame? playGameByKey(String key) {
  for (final PlayShelfGame game in kPlayShelfGames) {
    if (game.key == key) return game;
  }
  return null;
}

/// Route-map keys must sit on a shelf. Catalogue games may add extra keys.
List<String> validatePlayShelfCoverage(Set<String> routeMapKeys) {
  final List<String> problems = <String>[];
  final Set<String> seen = <String>{};
  for (final PlayShelfGame game in kPlayShelfGames) {
    if (!seen.add(game.key)) {
      problems.add('duplicate:${game.key}');
    }
    if (game.shelf != shelfForPlayKey(game.key)) {
      problems.add('shelf:${game.key}');
    }
  }
  for (final String key in routeMapKeys) {
    if (kPlayCatalogueAliasKeys.contains(key)) continue;
    if (!seen.contains(key)) problems.add('missing:$key');
  }
  for (final GameCatalogEntry entry in GameCatalog.entries) {
    if (!seen.contains(entry.type.name)) {
      problems.add('missing-catalog:${entry.type.name}');
    }
  }
  return problems;
}

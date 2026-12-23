import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/gamekit/all_games_registry.dart';
import 'package:lingafriq/games/greeting_gauntlet/greeting_gauntlet_screen.dart';
import 'package:lingafriq/screens/games/greeting_diplomacy_screen.dart';

void main() {
  test('registry Greeting Diplomacy launch uses the reviewed-round check', () {
    final screen = AllGamesRegistry.buildHeadlinerScreen(
      gameId: 'greeting_diplomacy_challenge',
      language: 'yoruba',
    );
    expect(screen, isA<GreetingDiplomacyGame>());
    expect(screen, isNot(isA<GreetingGauntletScreen>()));
    expect((screen! as GreetingDiplomacyGame).language, 'yoruba');
  });
}

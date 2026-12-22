import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../games/talking_drum/talking_drum_screen.dart';
import '../../../models/game/game_session_model.dart';
import '../base_game_screen.dart';

/// Drum Word shelf route. Live play opens flagship Talking Drum (P8-920).
///
/// The previous Drum Word body invented WordMatch prompts, Polie drum
/// content, fallback words, rhythm strings, and accuracy percents. That
/// round is not restored.
class DrumWordGame extends BaseGameScreen {
  const DrumWordGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.catalogLoader,
    this.poolLoader,
  });

  final TalkingDrumCatalogLoader? catalogLoader;
  final TalkingDrumPoolLoader? poolLoader;

  @override
  GameType getGameType() => GameType.drumToWordMatching;

  @override
  ConsumerState<DrumWordGame> createState() => _DrumWordGameState();
}

class _DrumWordGameState extends BaseGameScreenState<DrumWordGame> {
  @override
  bool get requiresPhraseCards => false;

  @override
  Future<void> onGameInitialized() async {}

  /// Legacy shelf route → flagship Talking Drum (P8-920 / ADR-036).
  @override
  Widget build(BuildContext context) {
    return TalkingDrumScreen(
      language: widget.language,
      level: widget.level,
      onBack: widget.onBack ?? () => Navigator.of(context).pop(),
      catalogLoader: widget.catalogLoader,
      poolLoader: widget.poolLoader,
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    return TalkingDrumScreen(
      language: widget.language,
      level: widget.level,
      onBack: widget.onBack ?? () => Navigator.of(context).pop(),
      catalogLoader: widget.catalogLoader,
      poolLoader: widget.poolLoader,
    );
  }
}

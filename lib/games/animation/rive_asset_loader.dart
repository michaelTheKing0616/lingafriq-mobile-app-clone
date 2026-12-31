import 'package:flutter/services.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

import 'rive_game_guide.dart';

/// Preloads the shared LingAI mascot art. Compatibility name for game guides.
class RiveAssetLoader {
  static const String _mascotAssetPath = 'assets/images/mascots/mascot_idle.png';

  static Future<void> loadRiveAsset(RiveGameGuideController controller) async {
    await rootBundle.load(_mascotAssetPath);
  }

  static Future<bool> riveFileExists() async {
    try {
      await rootBundle.load(LingAiMascotPose.idle.assetPath);
      return true;
    } catch (_) {
      return false;
    }
  }

  static String get assetPath => _mascotAssetPath;
}

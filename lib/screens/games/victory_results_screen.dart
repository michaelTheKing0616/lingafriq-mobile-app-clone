import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'game_mastery_results_screen.dart';

/// Legacy victory route. Shared mastery results own the post-game screen.
///
/// Numeric constructor fields are ignored so this page cannot invent a score,
/// skill delta, or mastery percent.
class VictoryResultsScreen extends ConsumerWidget {
  const VictoryResultsScreen({
    super.key,
    required this.xpEarned,
    required this.vocabularyLearned,
    required this.finalScore,
    required this.masteryPercent,
    required this.griotRank,
    required this.idiomsLearnt,
    required this.onClaimRewards,
    this.onReplayMission,
  });

  final int xpEarned;
  final int vocabularyLearned;
  final int finalScore;
  final int masteryPercent;
  final String griotRank;
  final int idiomsLearnt;
  final VoidCallback onClaimRewards;
  final VoidCallback? onReplayMission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GameMasteryResultsScreen(
      onDone: onClaimRewards,
    );
  }
}

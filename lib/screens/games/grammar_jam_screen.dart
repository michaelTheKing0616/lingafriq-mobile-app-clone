import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../design/states/empty_state.dart';
import '../../games/word_forge/morphology_slots.dart';
import '../../games/word_forge/word_forge_screen.dart';
import '../../l10n/l10n_of.dart';
import '../../utils/pan_african_design_system.dart';

/// Grammar Jam shelf entry (F-066 / P-136).
///
/// Live play uses expert-reviewed Word Forge morphology items when the
/// language is supported. Licensed beat audio is not in the repo, so this
/// screen states that rhythm audio is unavailable and does not invent a
/// fallback beat, sample grammar rounds, scores, or XP.
class GrammarJamGame extends StatefulWidget {
  const GrammarJamGame({
    super.key,
    required this.language,
    this.level,
    this.onBack,
  });

  static const Key emptyKey = ValueKey<String>('grammar-jam-empty');
  static const Key rhythmUnavailableKey =
      ValueKey<String>('grammar-jam-rhythm-unavailable');
  static const Key retryKey = ValueKey<String>('grammar-jam-retry');

  final String language;
  final String? level;
  final VoidCallback? onBack;

  @override
  State<GrammarJamGame> createState() => _GrammarJamGameState();
}

class _GrammarJamGameState extends State<GrammarJamGame> {
  int _retryEpoch = 0;

  bool get _wordForgeCanStart =>
      wordForgeLanguageSupported(widget.language);

  void _retry() {
    setState(() => _retryEpoch++);
  }

  void _handleBack() {
    (widget.onBack ?? () => Navigator.of(context).maybePop())();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final canStart = _wordForgeCanStart;

    return Scaffold(
      backgroundColor: PanAfricanColors.surface,
      appBar: AppBar(
        backgroundColor: PanAfricanColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _handleBack,
          tooltip: l10n.grammarJam066Back,
        ),
        title: Text(
          l10n.gmNameGrammarJam,
          style: PanAfricanTypography.titleMedium(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                PanAfricanSpacing.md,
                PanAfricanSpacing.sm,
                PanAfricanSpacing.md,
                PanAfricanSpacing.sm,
              ),
              child: Text(
                l10n.grammarJam066RhythmUnavailable,
                key: GrammarJamGame.rhythmUnavailableKey,
                style: PanAfricanTypography.bodySmall(context).copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: canStart
                  ? WordForgeScreen(
                      key: ValueKey<String>(
                        'grammar-jam-word-forge-$_retryEpoch',
                      ),
                      language: widget.language,
                      onBack: _handleBack,
                    )
                  : _UnavailableBody(
                      key: GrammarJamGame.emptyKey,
                      onRetry: _retry,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableBody extends StatelessWidget {
  const _UnavailableBody({
    super.key,
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: LingEmptyState(
          title: l10n.grammarJam066EmptyTitle,
          whatHappened: l10n.grammarJam066EmptyWhat,
          why: l10n.grammarJam066EmptyWhy,
          whatToDo: l10n.grammarJam066EmptyNext,
          actionLabel: l10n.grammarJam066Retry,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: onRetry,
        ),
      ),
    );
  }
}

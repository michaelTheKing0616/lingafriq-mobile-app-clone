import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/brand_fill.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import '../../models/game/game_session_model.dart';
import '../../screens/games/base_game_screen.dart';
import 'proverb_unlocker_catalog.dart';
import 'proverb_unlocker_feedback.dart';

/// GameKit proverb unlocker (F-092 / P-162).
///
/// Live play uses expert-reviewed Proverb Unlocker packs only, each with a
/// stored proverb, stored translation, stored meaning, and stored choices.
/// The harvested catalog is not dealt. Unreviewed bundled rows, invented
/// choices, invented scores, and invented accuracy percents are not shown.
class ProverbUnlockerScreen extends BaseGameScreen {
  const ProverbUnlockerScreen({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.seed,
    this.reviewedItemsResolver,
  });

  /// Optional caller seed. Live play does not deal the harvested catalog.
  final int? seed;

  /// Test seam. Live play loads reviewed packs from the asset bundle.
  final Future<List<ProverbUnlockerReviewedItem>> Function(String language)?
  reviewedItemsResolver;

  static const Key emptyKey = ValueKey<String>('proverb-unlocker-empty');
  static const Key retryKey = ValueKey<String>('proverb-unlocker-retry');
  static const Key nextKey = ValueKey<String>('proverb-unlocker-next');

  @override
  GameType getGameType() => GameType.proverbUnlocker;

  @override
  ConsumerState<ProverbUnlockerScreen> createState() =>
      _ProverbUnlockerScreenState();
}

enum _ProverbUnlockerStatus { loading, empty, ready }

class _ProverbUnlockerScreenState
    extends BaseGameScreenState<ProverbUnlockerScreen> {
  int _round = 0;
  String? _selected;
  _ProverbUnlockerStatus _status = _ProverbUnlockerStatus.loading;
  List<ProverbUnlockerReviewedItem> _items = [];
  Future<bool>? _answerWrite;
  bool _advancing = false;
  bool _finished = false;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => 6;

  @override
  void initState() {
    super.initState();
    unawaited(_loadReviewed());
  }

  Future<void> _loadReviewed() async {
    setState(() {
      _status = _ProverbUnlockerStatus.loading;
      _items = [];
      _round = 0;
      _selected = null;
    });

    try {
      final resolver = widget.reviewedItemsResolver;
      final reviewed = resolver != null
          ? await resolver(widget.language)
          : await loadProverbUnlockerReviewedItems(widget.language);
      if (!mounted) return;
      final playable = reviewed
          .where(proverbUnlockerReviewedItemIsPlayable)
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _ProverbUnlockerStatus.empty;
          _items = [];
        });
        return;
      }
      setState(() {
        _items = playable.take(getCardCount()).toList();
        _status = _ProverbUnlockerStatus.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _ProverbUnlockerStatus.empty;
        _items = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor:
          theme.brightness == Brightness.light ? Colors.white : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed:
                    widget.onBack ?? () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close),
              ),
            ),
            switch (_status) {
              _ProverbUnlockerStatus.loading => const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              _ProverbUnlockerStatus.empty => _UnderReviewPanel(
                title: l10n.liarLiar089UnderReview,
                retryLabel: l10n.liarLiar089Retry,
                onRetry: _loadReviewed,
              ),
              _ProverbUnlockerStatus.ready => _buildReady(theme),
            },
          ],
        ),
      ),
    );
  }

  void _selectAnswer(ProverbUnlockerReviewedItem item, String option) {
    if (_selected != null || _advancing || _finished) return;
    setState(() => _selected = option);
    final correct = option == item.correctAnswer;
    _answerWrite = recordRoundTurn(
      index: _round,
      cardId: item.id,
      result: correct ? GameResult.correct : GameResult.incorrect,
      confidence: correct ? 1.0 : 0.0,
      feedback: turnFeedbackWithWord(
        {'selected': option, 'correct': item.correctAnswer},
        word: item.proverb,
      ),
      userAction: option,
    );
  }

  Future<void> _nextProverb() async {
    if (_selected == null || _advancing || _finished) return;
    setState(() => _advancing = true);
    await _answerWrite;
    if (!mounted) return;
    if (_round + 1 >= _items.length) {
      _finished = true;
      await finishGame();
      return;
    }
    setState(() {
      _round += 1;
      _selected = null;
      _answerWrite = null;
      _advancing = false;
    });
  }

  Widget _buildReady(ThemeData theme) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[_round];
    final selected = _selected;
    final choices = item.choices;
    final correct = selected == item.correctAnswer;
    final dark = theme.brightness == Brightness.dark;
    final feedbackColor = correct
        ? (dark ? const Color(0xFF8FD9A8) : const Color(0xFF1E7A3C))
        : theme.colorScheme.error;
    final isLast = _round + 1 >= _items.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_round + 1}/${_items.length}',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: (_round + (selected == null ? 0 : 1)) / _items.length,
          color: const Color(0xFFC7463A),
        ),
        const SizedBox(height: 16),
        Text(item.proverb, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(item.translation, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        for (final option in choices)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onPressed: selected == null
                  ? () => _selectAnswer(item, option)
                  : null,
              child: Text(option, textAlign: TextAlign.center),
            ),
          ),
        if (selected != null) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  correct
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
                  color: feedbackColor,
                  semanticLabel: correct ? 'Correct' : 'Incorrect',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        correct ? 'Correct' : 'Incorrect',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: feedbackColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        proverbChoiceFeedback(
                          correct: correct,
                          meaning: item.meaning,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              key: ProverbUnlockerScreen.nextKey,
              style: FilledButton.styleFrom(
                backgroundColor: LingBrandFill.fill,
                foregroundColor: LingBrandFill.onFill,
                minimumSize: const Size(48, 48),
              ),
              onPressed: _advancing || _finished ? null : _nextProverb,
              icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
              label: Text(isLast ? 'Finish' : 'Next'),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget buildGameContent(BuildContext context) => const SizedBox.shrink();
}

class _UnderReviewPanel extends StatelessWidget {
  const _UnderReviewPanel({
    required this.title,
    required this.retryLabel,
    required this.onRetry,
  });

  final String title;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ProverbUnlockerScreen.emptyKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            key: ProverbUnlockerScreen.retryKey,
            onPressed: onRetry,
            child: Text(retryLabel),
          ),
        ),
      ],
    );
  }
}

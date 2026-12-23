import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/screens/vocabulary/living_dictionary_screen.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/tone_marked_text.dart';

/// Interactive review session driven strictly by the learner's real Living
/// Dictionary / saved phrases. Never invents placeholder flashcards.
class LingAiSavedPhrasesReviewDeck extends StatefulWidget {
  const LingAiSavedPhrasesReviewDeck({
    super.key,
    required this.args,
    required this.hasInsightsData,
    this.dictionary,
  });

  final PolieModeSurfaceArgs args;
  final bool hasInsightsData;
  final LivingDictionaryService? dictionary;

  @override
  State<LingAiSavedPhrasesReviewDeck> createState() =>
      _LingAiSavedPhrasesReviewDeckState();
}

class _LingAiSavedPhrasesReviewDeckState
    extends State<LingAiSavedPhrasesReviewDeck> {
  late final LivingDictionaryService _svc;
  bool _loading = true;
  bool _loadFailed = false;
  List<Map<String, dynamic>> _queue = <Map<String, dynamic>>[];
  bool _revealed = false;
  int _gotIt = 0;
  int _again = 0;
  int _initialCount = 0;

  @override
  void initState() {
    super.initState();
    _svc = widget.dictionary ?? LivingDictionaryService();
    _loadDeck();
  }

  Future<void> _loadDeck() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadFailed = false;
      });
    }
    try {
      final lang = widget.args.translationTargetLang.value.trim().toLowerCase();
      final res = await _svc.listEntries(
        language: lang.isEmpty ? null : lang,
        limit: 20,
      );
      if (!mounted) return;
      final usable = res.entries
          .where((e) => (e['lemma'] ?? '').toString().trim().isNotEmpty)
          .toList();
      setState(() {
        _queue = usable;
        _initialCount = usable.length;
        _revealed = false;
        _gotIt = 0;
        _again = 0;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _queue = <Map<String, dynamic>>[];
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _rate({required bool recalled}) {
    if (_queue.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      final current = _queue.removeAt(0);
      if (recalled) {
        _gotIt++;
      } else {
        _again++;
        _queue.add(current);
      }
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.args;
    final layout = a.layout();
    final cs = Theme.of(context).colorScheme;

    if (_loading) {
      return layout.card(
        const Padding(
          padding: EdgeInsets.all(28),
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            ),
          ),
        ),
      );
    }

    // Empty or offline: honest prompt to build deck or open Living Dictionary
    if (_initialCount == 0) {
      return layout.card(
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const LingAiMascot(
                pose: LingAiMascotPose.idle,
                size: 80,
                decorative: true,
              ),
              const SizedBox(height: 12),
              Text(
                _loadFailed
                    ? 'Could not load saved phrases'
                    : (widget.hasInsightsData
                        ? 'Ready to practise?'
                        : 'Start building your review deck'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: LingAfriqFonts.display,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _loadFailed
                    ? 'Connect to review saved words from your Living Dictionary, or try again.'
                    : 'Save phrases from Translation, Tutor, or Conversation, or rate Vocabulary words Good or Easy.',
                textAlign: TextAlign.center,
                style: LingAfriqFonts.roleStyle(
                  fontSize: 14,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: _loadFailed
                    ? _loadDeck
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LivingDictionaryScreen(),
                          ),
                        );
                      },
                icon: Icon(
                  _loadFailed ? Icons.refresh_rounded : Icons.menu_book_outlined,
                  size: 18,
                ),
                label: Text(_loadFailed ? 'Try again' : 'Open Living Dictionary'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  side: BorderSide(color: cs.outline),
                  foregroundColor: cs.primary,
                ),
                onPressed: a.isBusy ? null : a.onLoadReview,
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: Text(a.isBusy ? 'Refreshing...' : 'Refresh summary'),
              ),
            ],
          ),
        ),
      );
    }

    // Session complete!
    if (_queue.isEmpty) {
      return layout.card(
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const LingAiMascot(
                pose: LingAiMascotPose.celebrate,
                size: 80,
                decorative: true,
              ),
              const SizedBox(height: 12),
              Text(
                'Session complete',
                style: TextStyle(
                  fontFamily: LingAfriqFonts.display,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Reviewed $_initialCount saved phrase${_initialCount == 1 ? '' : 's'} ($_gotIt recalled, $_again repeated).',
                textAlign: TextAlign.center,
                style: LingAfriqFonts.roleStyle(
                  fontSize: 13.5,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: _loadDeck,
                child: const Text('Review again'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  side: BorderSide(color: cs.outline),
                  foregroundColor: cs.primary,
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const LivingDictionaryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: const Text('Open Living Dictionary'),
              ),
            ],
          ),
        ),
      );
    }

    // Active flashcard review
    final card = _queue.first;
    final lemma = (card['lemma'] ?? '').toString().trim();
    final translation = (card['translation'] ?? '').toString().trim();
    final example = (card['example'] ?? '').toString().trim();
    final source = (card['entrySource'] ?? '').toString().trim();
    final reviewStatus = (card['reviewStatus'] ?? '').toString().trim().toLowerCase();
    final remaining = _queue.length;
    final progress = (_gotIt / _initialCount).clamp(0.0, 1.0);

    return layout.card(
      Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '$_gotIt of $_initialCount recalled',
                  style: LingAfriqFonts.roleStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  '$remaining left',
                  style: LingAfriqFonts.roleStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: cs.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
              ),
            ),
            const SizedBox(height: 20),
            if (reviewStatus == 'unreviewed' && source.isNotEmpty) ...[
              Text(
                'AI draft · not yet reviewed',
                textAlign: TextAlign.center,
                style: LingAfriqFonts.roleStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
            ],
            ToneMarkedText(
              text: lemma,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: LingAfriqFonts.display,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                ),
                onPressed: () => a.onSpeakText(
                  lemma,
                  languageName: a.translationTargetLang.value,
                ),
                icon: const Icon(Icons.volume_up_outlined, size: 18),
                label: const Text('Listen'),
              ),
            ),
            const SizedBox(height: 16),
            if (!_revealed)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: () => setState(() => _revealed = true),
                child: const Text('Show meaning'),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      translation.isEmpty ? 'No translation saved yet.' : translation,
                      textAlign: TextAlign.center,
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    if (example.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ToneMarkedText(
                        text: example,
                        textAlign: TextAlign.center,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        foregroundColor: cs.onSurface,
                        side: BorderSide(color: cs.outline),
                      ),
                      onPressed: () => _rate(recalled: false),
                      child: const Text('Again'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: () => _rate(recalled: true),
                      child: const Text('Got it'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

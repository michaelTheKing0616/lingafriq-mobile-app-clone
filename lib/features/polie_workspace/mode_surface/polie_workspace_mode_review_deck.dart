import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/screens/vocabulary/living_dictionary_screen.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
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
    final cs = Theme.of(context).colorScheme;

    if (_loading) {
      return Container(
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(color: LingAiPalette.cardBg(context), borderRadius: BorderRadius.circular(20), border: Border.all(color: LingAiPalette.hairline(context))),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
        ),
      );
    }

    // Empty or offline: honest prompt to build deck or open Living Dictionary
    if (_initialCount == 0) {
      return Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: LingAiPalette.cardBg(context), borderRadius: BorderRadius.circular(20), border: Border.all(color: LingAiPalette.hairline(context))),
        child: Column(
          children: [
            LingAiMascot(
              pose: _loadFailed ? LingAiMascotPose.sad : LingAiMascotPose.idle,
              size: 92,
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
                fontSize: 20,
                fontWeight: FontWeight.w800,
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
                color: LingAiPalette.secondaryInk(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
              label: Text(
                _loadFailed ? 'Try again' : 'Open Living Dictionary',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                side: BorderSide(color: LingAiPalette.hairline(context)),
                foregroundColor: cs.onSurface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              ),
              onPressed: a.isBusy ? null : a.onLoadReview,
              icon: Icon(Icons.replay_rounded, size: 18, color: cs.primary),
              label: Text(a.isBusy ? 'Refreshing…' : 'Refresh summary'),
            ),
          ],
        ),
      );
    }

    // Session complete!
    if (_queue.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: LingAiPalette.cardBg(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LingAiPalette.gold),
        ),
        child: Column(
          children: [
            const LingAiMascot(
              pose: LingAiMascotPose.celebrate,
              size: 92,
              decorative: true,
            ),
            const SizedBox(height: 12),
            Text(
              'Session complete',
              style: TextStyle(
                fontFamily: LingAfriqFonts.display,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LingAiScorecardMetric(
                    label: 'Reviewed',
                    value: '$_initialCount',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LingAiScorecardMetric(
                    label: 'Recalled',
                    value: '$_gotIt',
                    highlight: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LingAiScorecardMetric(
                    label: 'Repeated',
                    value: '$_again',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: _loadDeck,
              child: const Text(
                'Review again',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                side: BorderSide(color: LingAiPalette.hairline(context)),
                foregroundColor: cs.onSurface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const LivingDictionaryScreen(),
                  ),
                );
              },
              icon: Icon(Icons.menu_book_outlined, size: 18, color: cs.primary),
              label: const Text('Open Living Dictionary'),
            ),
          ],
        ),
      );
    }

    // Active tactile Living Dictionary flashcard
    final card = _queue.first;
    final lemma = (card['lemma'] ?? '').toString().trim();
    final translation = (card['translation'] ?? '').toString().trim();
    final example = (card['example'] ?? '').toString().trim();
    final source = (card['entrySource'] ?? '').toString().trim();
    final reviewStatus = (card['reviewStatus'] ?? '').toString().trim().toLowerCase();
    final remaining = _queue.length;
    final progress = (_gotIt / _initialCount).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: LingAiPalette.cardBg(context), borderRadius: BorderRadius.circular(22), border: Border.all(color: LingAiPalette.hairline(context))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              LingAiMicroLabel(
                '$_gotIt of $_initialCount recalled',
                icon: Icons.bookmark_rounded,
              ),
              const Spacer(),
              LingAiPillBadge(
                label: '$remaining left',
                backgroundColor: LingAiPalette.tintWarm(context),
                foregroundColor: cs.onSurface,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: LingAiPalette.tintWarm(context),
              valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Wrap(
              spacing: 6,
              alignment: WrapAlignment.center,
              children: [
                LingAiPillBadge(
                  label: 'Living Dictionary',
                  backgroundColor: LingAiPalette.tintRed(context),
                  foregroundColor: cs.primary,
                ),
                if (reviewStatus == 'unreviewed' && source.isNotEmpty)
                  const LingAiPillBadge(
                    label: 'AI draft · unreviewed',
                    icon: Icons.info_outline_rounded,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ToneMarkedText(
            text: lemma,
            textAlign: TextAlign.center,
            style: lingAiTargetStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: LingAiPalette.tintWarm(context),
                foregroundColor: cs.primary,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: LingAiPalette.warmBorder),
                ),
              ),
              onPressed: () => a.onSpeakText(
                lemma,
                languageName: a.translationTargetLang.value,
              ),
              icon: const Icon(Icons.volume_up_outlined, size: 19),
              label: const Text(
                'Listen',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 22),
          if (!_revealed)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: () => setState(() => _revealed = true),
              child: const Text(
                'Show meaning',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LingAiPalette.tintWarm(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LingAiPalette.warmBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: LingAiMicroLabel('Meaning')),
                  const SizedBox(height: 6),
                  Text(
                    translation.isEmpty ? 'No translation saved yet.' : translation,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: LingAfriqFonts.display,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                  if (example.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: LingAiPalette.warmBorder),
                    const SizedBox(height: 10),
                    ToneMarkedText(
                      text: example,
                      textAlign: TextAlign.center,
                      style: lingAiTargetStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurface,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: LingAiPalette.orange,
                      foregroundColor: LingAiPalette.ink,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: () => _rate(recalled: false),
                    child: const Text(
                      'Again',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: () => _rate(recalled: true),
                    child: const Text(
                      'Got it',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

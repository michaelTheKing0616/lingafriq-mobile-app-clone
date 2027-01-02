import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lingafriq/design/brand_fill.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/design/typography.dart';
import 'package:lingafriq/features/polie_workspace/lingai_phrase_details.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/verified_lexeme.dart';
import 'package:lingafriq/services/learning/lingai_saved_phrase_outbox.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/widgets/lingai/lingai_theme.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
import 'package:lingafriq/widgets/lingai/tone_marked_text.dart';
import 'package:lingafriq/widgets/tone_lens.dart';

typedef LingAiPhraseSaver =
    Future<SavedPhraseResult> Function(LingAiPhrase phrase);

/// Saves [phrase] with its first translation, as the bubble always did.
Future<SavedPhraseResult> saveLingAiPhrase(LingAiPhrase phrase) async {
  final result = await const LingAiSavedPhraseOutbox().save(
    language: phrase.language,
    phrase: phrase.text,
    translation: phrase.translations.firstOrNull?.text,
  );
  if (result == SavedPhraseResult.synced) {
    LingAiSavedWords.mark(phrase.language, phrase.text);
  }
  return result;
}

/// Opens the meaning, Tone Lens and save action for one reply.
Future<void> showLingAiPhraseSheet(BuildContext context, LingAiPhrase phrase) {
  final motion = lingSettle(MediaQuery.disableAnimationsOf(context));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: LingAiPalette.cardBg(context),
    sheetAnimationStyle: AnimationStyle(
      duration: motion,
      reverseDuration: motion,
      curve: lingProductCurve,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(LingAfriqTokens.radiuscard),
      ),
    ),
    builder: (_) => LingAiTheme(child: LingAiPhraseSheet(phrase: phrase)),
  );
}

enum _SaveState { idle, saving, saved, queued, failed, rejected }

/// The whole reply keeps its own meaning. A dictionary meaning or tone is
/// always shown under the one word it belongs to.
class LingAiPhraseSheet extends StatefulWidget {
  const LingAiPhraseSheet({
    required this.phrase,
    this.lookUp,
    this.loadTones,
    this.save = saveLingAiPhrase,
    super.key,
  });

  static const Key saveKey = ValueKey<String>('lingai-phrase-save');
  static const Key saveStatusKey = ValueKey<String>('lingai-phrase-status');
  static Key wordKey(String word) => ValueKey<String>('lingai-word-$word');

  final LingAiPhrase phrase;
  final LingAiWordLookup? lookUp;
  final Future<Set<String>?> Function()? loadTones;
  final LingAiPhraseSaver save;

  @override
  State<LingAiPhraseSheet> createState() => _LingAiPhraseSheetState();
}

class _LingAiPhraseSheetState extends State<LingAiPhraseSheet> {
  final Map<String, LingAiWordDetails> _known = {};
  late final Future<Set<String>?> _allowedTones = _loadTones();
  String? _word;
  late _SaveState _saveState =
      LingAiSavedWords.isSaved(widget.phrase.language, widget.phrase.text)
      ? _SaveState.saved
      : _SaveState.idle;

  @override
  void initState() {
    super.initState();
    final first = widget.phrase.firstWord;
    if (first != null) _pick(first);
  }

  Future<Set<String>?> _loadTones() async {
    try {
      final load = widget.loadTones;
      return await (load != null
          ? load()
          : lingAiAllowedTones(widget.phrase.languageCode));
    } catch (error) {
      logger.warn('Tone register did not load', tag: 'lingai', error: error);
      return null;
    }
  }

  void _pick(String word) {
    _word = word;
    if (_known[word]?.lookupFailed ?? false) _known.remove(word);
    if (!_known.containsKey(word)) unawaited(_load(word));
  }

  Future<void> _load(String word) async {
    VerifiedLexeme? lexeme;
    var failed = false;
    try {
      final lookUp = widget.lookUp;
      lexeme = await (lookUp != null
          ? lookUp(word)
          : lingAiLookUpWord(widget.phrase.languageCode, word));
    } catch (error) {
      logger.warn('Word lookup failed', tag: 'lingai', error: error);
      failed = true;
    }
    final allowed = await _allowedTones;
    if (!mounted) return;
    setState(() {
      _known[word] = lingAiWordDetails(
        word: word,
        lexeme: lexeme,
        replyMeaning: widget.phrase.replyMeaningOf(word),
        allowedTones: allowed,
        lookupFailed: failed,
      );
    });
  }

  Future<void> _save() async {
    setState(() => _saveState = _SaveState.saving);
    _SaveState next;
    try {
      next = switch (await widget.save(widget.phrase)) {
        SavedPhraseResult.synced => _SaveState.saved,
        SavedPhraseResult.queued => _SaveState.queued,
        SavedPhraseResult.rejected => _SaveState.rejected,
      };
    } catch (error) {
      logger.warn('Phrase was not saved', tag: 'lingai', error: error);
      next = _SaveState.failed;
    }
    if (mounted) setState(() => _saveState = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final cs = Theme.of(context).colorScheme;
    final phrase = widget.phrase;
    final word = _word;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          LingAfriqTokens.spacing20,
          0,
          LingAfriqTokens.spacing20,
          LingAfriqTokens.spacing20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToneMarkedText(
              text: phrase.text,
              selectable: true,
              style: lingAiTargetStyle(
                fontSize: LingAfriqTokens.spacing20,
                height: LingAfriqType.targetHeight,
                color: cs.onSurface,
              ),
            ),
            _Heading(l10n.f035MeaningTitle),
            if (phrase.translations.isEmpty)
              _Note(l10n.f035NoMeaning)
            else ...[
              for (final t in phrase.translations)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: LingAfriqTokens.spacing8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (phrase.translations.length > 1) _Note(t.label),
                      Text(t.text, style: lingBody(cs.onSurface)),
                    ],
                  ),
                ),
              _Note(l10n.f035FromLingAi),
            ],
            const SizedBox(height: LingAfriqTokens.spacing16),
            _saveArea(l10n),
            if (word != null) ...[
              _Heading(l10n.f035WordsTitle),
              Wrap(
                spacing: LingAfriqTokens.spacing8,
                runSpacing: LingAfriqTokens.spacing8,
                children: [
                  for (final w in phrase.words)
                    _WordChip(
                      key: LingAiPhraseSheet.wordKey(w),
                      word: w,
                      isPicked: w == word,
                      onTap: () => setState(() => _pick(w)),
                    ),
                ],
              ),
              const SizedBox(height: LingAfriqTokens.spacing12),
              Semantics(
                liveRegion: true,
                child: _WordPanel(details: _known[word]),
              ),
            ],
            const SizedBox(height: LingAfriqTokens.spacing16),
            LingButton(
              label: l10n.f035Close,
              unavailableLabel: l10n.commonStateUnavailable,
              role: LingButtonRole.quiet,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _saveArea(AppLocalizations l10n) {
    final status = switch (_saveState) {
      _SaveState.saved => (Icons.check_circle_outline, l10n.f035Saved),
      _SaveState.queued => (Icons.cloud_upload_outlined, l10n.f035Queued),
      _SaveState.failed => (Icons.error_outline, l10n.f035SaveFailed),
      _SaveState.rejected => (Icons.error_outline, l10n.f035Rejected),
      _SaveState.idle || _SaveState.saving => null,
    };
    final canSave = switch (_saveState) {
      _SaveState.idle || _SaveState.failed => true,
      _ => false,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status != null)
          Semantics(
            key: LingAiPhraseSheet.saveStatusKey,
            liveRegion: true,
            child: _StatusLine(
              icon: status.$1,
              text: status.$2,
              isError:
                  _saveState == _SaveState.failed ||
                  _saveState == _SaveState.rejected,
            ),
          ),
        if (canSave || _saveState == _SaveState.saving) ...[
          if (status != null) const SizedBox(height: LingAfriqTokens.spacing8),
          LingButton(
            key: LingAiPhraseSheet.saveKey,
            label: _saveState == _SaveState.saving
                ? l10n.f035Saving
                : l10n.f035Save,
            unavailableLabel: l10n.f035Saving,
            role: LingButtonRole.brand,
            onPressed: canSave ? _save : null,
          ),
        ],
      ],
    );
  }
}

class _WordPanel extends StatelessWidget {
  const _WordPanel({required this.details});

  final LingAiWordDetails? details;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final cs = Theme.of(context).colorScheme;
    final d = details;
    if (d == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_Note(l10n.f035LookingUp), _Heading(l10n.f035ToneTitle)],
      );
    }
    final meaning = d.meaning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (d.lookupFailed)
          _StatusLine(
            icon: Icons.error_outline,
            text: l10n.f035LookupFailed,
            isError: true,
          ),
        if (meaning != null) ...[
          Text(meaning, style: lingBody(cs.onSurface)),
          _Note(
            d.isMeaningReviewed ? l10n.f035FromDictionary : l10n.f035FromLingAi,
          ),
        ] else if (!d.lookupFailed)
          _Note(l10n.f035NoWordMeaning),
        if (d.showsTones) ...[
          _Heading(l10n.f035ToneTitle),
          if (d.tones.isEmpty)
            _Note(l10n.f035NoTones)
          else ...[
            Wrap(
              spacing: LingAfriqTokens.spacing16,
              runSpacing: LingAfriqTokens.spacing8,
              children: [
                for (final (syllable, kind) in d.tones)
                  MergeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (syllable.isNotEmpty)
                          Text(
                            syllable,
                            style: lingAiTargetStyle(
                              fontSize: LingAfriqType.targetSize,
                              color: cs.onSurface,
                            ),
                          ),
                        ExcludeSemantics(
                          child: ToneLens(
                            kind: kind,
                            size: const Size(
                              LingAfriqTokens.spacing40,
                              LingAfriqTokens.spacing20,
                            ),
                          ),
                        ),
                        _Note(_toneName(l10n, kind)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: LingAfriqTokens.spacing4),
            _Note(
              d.areTonesReviewed
                  ? l10n.f035FromDictionary
                  : l10n.f035WrittenTones,
            ),
          ],
        ],
      ],
    );
  }

  String _toneName(AppLocalizations l10n, ToneContourKind kind) =>
      switch (kind) {
        ToneContourKind.high => l10n.f035ToneHigh,
        ToneContourKind.mid => l10n.f035ToneMid,
        ToneContourKind.low => l10n.f035ToneLow,
        ToneContourKind.rising => l10n.f035ToneRising,
        ToneContourKind.falling => l10n.f035ToneFalling,
        ToneContourKind.downstep => l10n.f035ToneDownstep,
        ToneContourKind.unknown => l10n.f035ToneUnknown,
      };
}

class _WordChip extends StatelessWidget {
  const _WordChip({
    required this.word,
    required this.isPicked,
    required this.onTap,
    super.key,
  });

  final String word;
  final bool isPicked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const radius = BorderRadius.all(Radius.circular(LingAfriqTokens.radiusmd));
    return Semantics(
      button: true,
      selected: isPicked,
      child: Material(
        color: isPicked ? LingBrandFill.fill : LingAiPalette.tintWarm(context),
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: LingAfriqTokens.spacing48,
              minHeight: LingAfriqTokens.spacing48,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: LingAfriqTokens.spacing12,
                vertical: LingAfriqTokens.spacing8,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  word,
                  style: lingAiTargetStyle(
                    fontSize: LingAfriqType.targetSize,
                    color: isPicked ? LingBrandFill.onFill : cs.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: LingAfriqTokens.spacing16,
      bottom: LingAfriqTokens.spacing4,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: lingBody(
          Theme.of(context).colorScheme.onSurface,
        ).copyWith(fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: lingBody(LingAiPalette.secondaryInk(context)));
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.text,
    required this.isError,
  });

  final IconData icon;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final danger = theme.brightness == Brightness.dark
        ? LingAfriqTokens.roleDarkDanger
        : LingAfriqTokens.roleLightDanger;
    final color = isError ? danger : theme.colorScheme.onSurface;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: LingAfriqTokens.spacing24, color: color),
        const SizedBox(width: LingAfriqTokens.spacing8),
        Expanded(child: Text(text, style: lingBody(color))),
      ],
    );
  }
}

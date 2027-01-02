import 'package:flutter/material.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/features/polie_workspace/lingai_conversation_prefs.dart';
import 'package:lingafriq/features/polie_workspace/lingai_phrase_details.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_phrase_sheet.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/services/learning/lingai_saved_phrase_outbox.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

/// Builds part of a reply bubble with the phrase to study, or null when the
/// reply is not in the target language.
class LingAiPhraseScope extends StatelessWidget {
  const LingAiPhraseScope({
    required this.reply,
    required this.language,
    required this.translations,
    required this.builder,
    super.key,
  });

  final ConversationPayload reply;
  final String language;
  final List<ConversationTranslation> translations;
  final Widget Function(BuildContext context, LingAiPhrase? phrase) builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: LingAiConversationPrefs.replyLanguage,
    builder: (context, replyLanguage, _) {
      final isAvailable =
          !reply.isError &&
          lingAiPhraseDetailsAvailable(
            reply: reply.messageTarget,
            language: language,
            replyLanguage: replyLanguage,
          );
      return builder(
        context,
        isAvailable
            ? LingAiPhrase(
                reply: reply.messageTarget,
                language: language,
                translations: translations,
                vocab: reply.newVocab,
              )
            : null,
      );
    },
  );
}

/// Opens the phrase sheet when the reply text is tapped.
class LingAiPhraseTapTarget extends StatelessWidget {
  const LingAiPhraseTapTarget({
    required this.phrase,
    required this.child,
    super.key,
  });

  final LingAiPhrase? phrase;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final target = phrase;
    if (target == null) return child;
    // Screen readers use the labelled study button under the reply.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => showLingAiPhraseSheet(context, target),
      child: child,
    );
  }
}

/// Labelled way into the phrase sheet.
class LingAiStudyPhraseButton extends StatelessWidget {
  const LingAiStudyPhraseButton({required this.phrase, super.key});

  final LingAiPhrase phrase;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    const radius = BorderRadius.all(Radius.circular(LingAfriqTokens.radiusmd));
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: radius,
        onTap: () => showLingAiPhraseSheet(context, phrase),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LingAfriqTokens.spacing48,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              end: LingAfriqTokens.spacing8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: LingAfriqTokens.spacing20,
                  color: ink,
                ),
                const SizedBox(width: LingAfriqTokens.spacing8),
                Flexible(
                  child: Text(
                    l10nOf(context).f035OpenDetails,
                    style: lingBody(ink).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One-tap save under a reply. Says whether the phrase was saved, queued or
/// not saved.
class LingAiSavePhraseButton extends StatefulWidget {
  const LingAiSavePhraseButton({
    required this.phrase,
    this.save = saveLingAiPhrase,
    super.key,
  });

  final LingAiPhrase phrase;
  final LingAiPhraseSaver save;

  @override
  State<LingAiSavePhraseButton> createState() => _LingAiSavePhraseButtonState();
}

class _LingAiSavePhraseButtonState extends State<LingAiSavePhraseButton> {
  bool _isSaving = false;

  Future<void> _save() async {
    if (_isSaving) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = l10nOf(context);
    setState(() => _isSaving = true);
    String message;
    try {
      message = switch (await widget.save(widget.phrase)) {
        SavedPhraseResult.synced => l10n.f035Saved,
        SavedPhraseResult.queued => l10n.f035Queued,
        SavedPhraseResult.rejected => l10n.f035Rejected,
      };
    } catch (error) {
      logger.warn('Phrase was not saved', tag: 'lingai', error: error);
      message = l10n.f035SaveFailed;
    }
    if (mounted) setState(() => _isSaving = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final phrase = widget.phrase;
    return ValueListenableBuilder<Set<String>>(
      valueListenable: LingAiSavedWords.saved,
      builder: (context, _, _) {
        final isSaved = LingAiSavedWords.isSaved(phrase.language, phrase.text);
        return IconButton(
          tooltip: isSaved
              ? l10n.f035Saved
              : (_isSaving ? l10n.f035Saving : l10n.f035Save),
          constraints: const BoxConstraints(
            minWidth: LingAfriqTokens.spacing48,
            minHeight: LingAfriqTokens.spacing48,
          ),
          padding: EdgeInsets.zero,
          onPressed: isSaved || _isSaving ? null : _save,
          icon: Icon(
            isSaved ? Icons.bookmark : Icons.bookmark_add_outlined,
            size: LingAfriqTokens.spacing20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        );
      },
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lingafriq/design/states/ai_unavailable_state.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_ui_helpers.dart';
import 'package:lingafriq/models/verified_lexeme.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_shared.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_layout.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/services/lexicon_lookup_service.dart';
import 'package:lingafriq/services/offline/persisted_outbox_service.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:lingafriq/widgets/tone_contour_line.dart';
import 'package:lingafriq/widgets/tone_lens.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget buildPolieConversationComposer(
  PolieModeSurfaceArgs a,
  PolieModeSurfaceLayout layout,
) {
  final l10n = AppLocalizations.of(a.context)!;
  final PolieHarvestController? harvest = PolieHarvestScope.maybeOf(a.context);
  return Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (harvest != null)
          PolieEnhancedConversationBar(
            controller: harvest,
            input: a.conversationInput,
            enabled: !a.isBusy,
            topicPrompt: l10n.polieLetsTalkAbout,
            correctionOnLabel: l10n.polieAutoCorrectionOn,
            correctionOffLabel: l10n.polieAutoCorrectionOff,
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Style:',
                style: layout.bodyStyle.copyWith(
                  color: LingAfriqTokens.hexFF2D1B0E,
                  fontWeight: FontWeight.w800,
                ),
              ),
              ...const ['formal', 'humorous', 'witty', 'terse', 'lengthy'].map(
                (s) => ChoiceChip(
                  label: Text(s[0].toUpperCase() + s.substring(1)),
                  selected: a.conversationResponseStyle.value == s,
                  selectedColor: a.theme.accent.withValues(alpha: 0.2),
                  onSelected: a.isBusy
                      ? null
                      : (_) => a.conversationResponseStyle.value = s,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Switch(
              value: a.conversationIncludeEnglishTranslations.value,
              onChanged: a.isBusy
                  ? null
                  : (v) => a.conversationIncludeEnglishTranslations.value = v,
              activeThumbColor: a.theme.accent,
            ),
            Expanded(
              child: Text(
                l10n.polieConversationIncludeEnglishTranslations,
                style: layout.bodyStyle.copyWith(
                  color: LingAfriqTokens.hexFF2D1B0E,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            IconButton(
              tooltip: 'Insert a smile',
              onPressed: () {
                final TextEditingController input = a.conversationInput;
                input.text = '${input.text} 🙂';
                input.selection = TextSelection.collapsed(
                  offset: input.text.length,
                );
              },
              icon: const Icon(Icons.sentiment_satisfied_alt_rounded),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: a.conversationInput,
                decoration: polieInputDecoration(a.theme, 'Type a message...')
                    .copyWith(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide(color: a.theme.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide(color: a.theme.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide(
                          color: a.theme.accent,
                          width: 1.3,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: a.conversationVoiceListening
                  ? 'Release to send speech'
                  : 'Hold to talk in ${a.translationTargetLang.value}',
              onTap: a.isBusy
                  ? null
                  : () {
                      unawaited(a.onToggleConversationVoiceInput());
                    },
              child: Listener(
                onPointerDown: a.isBusy
                    ? null
                    : (_) {
                        unawaited(a.onStartConversationVoiceInput());
                      },
                onPointerUp: a.isBusy
                    ? null
                    : (_) {
                        unawaited(a.onStopConversationVoiceInput());
                      },
                onPointerCancel: a.isBusy
                    ? null
                    : (_) {
                        unawaited(a.onStopConversationVoiceInput());
                      },
                child: IconButton(
                  onPressed: null,
                  style: IconButton.styleFrom(
                    backgroundColor: a.conversationVoiceListening
                        ? LingAfriqTokens.hexFFD4822A
                        : Colors.white,
                    foregroundColor: a.conversationVoiceListening
                        ? Colors.white
                        : null,
                  ),
                  tooltip: a.conversationVoiceListening
                      ? 'Release to send'
                      : 'Hold to talk in ${a.translationTargetLang.value}',
                  icon: Icon(
                    a.conversationVoiceListening
                        ? Icons.stop_rounded
                        : Icons.mic_none_rounded,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            FilledButton(
              onPressed: a.isBusy ? null : a.onSendConversation,
              style: FilledButton.styleFrom(
                backgroundColor: a.theme.accent,
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(12),
              ),
              child: Text(a.isBusy ? '...' : '➤'),
            ),
          ],
        ),
      ],
    ),
  );
}

String polieGlossFromLexeme(VerifiedLexeme? lexeme) {
  if (lexeme == null) return '';
  final Object? senses = lexeme.raw['senses'];
  if (senses is List && senses.isNotEmpty && senses.first is Map) {
    final String gloss =
        (senses.first as Map)['gloss_en']?.toString().trim() ?? '';
    if (gloss.isNotEmpty) return gloss;
  }
  return (lexeme.exampleSentence ?? '').trim();
}

String polieFirstLookupWord(String line) {
  final List<String> parts = line
      .split(RegExp(r'\s+'))
      .map((String part) => part.replaceAll(RegExp(r'[^\wÀ-ÿẸỌṢẹọṣʼ’-]'), ''))
      .where((String part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return line.trim();
  return parts.first;
}

Future<void> showPoliePhraseSheet({
  required BuildContext context,
  required String line,
  required String languageName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return _PoliePhraseSheet(
        line: line,
        languageName: languageName,
      );
    },
  );
}

class _PoliePhraseSheet extends StatefulWidget {
  const _PoliePhraseSheet({
    required this.line,
    required this.languageName,
  });

  final String line;
  final String languageName;

  @override
  State<_PoliePhraseSheet> createState() => _PoliePhraseSheetState();
}

class _PoliePhraseSheetState extends State<_PoliePhraseSheet> {
  bool _loading = true;
  String? _error;
  String _gloss = '';
  LensLemmaToneData _tone = const LensLemmaToneData();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final String languageCode =
          SupportedLanguages.getLanguageCode(widget.languageName);
      final LexiconLookupResult lookup = await LexiconLookupService(
        languageCode: languageCode,
      ).lookupSurface(polieFirstLookupWord(widget.line));
      if (!mounted) return;
      setState(() {
        _gloss = polieGlossFromLexeme(lookup.lexeme);
        if (lookup.lexeme != null) {
          _tone = lensLemmaToneFromEntry(lookup.lexeme!.raw);
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _savePhrase() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String> saved =
          prefs.getStringList('polie_saved_phrases') ?? <String>[];
      final String row = '${widget.languageName}\t${widget.line}';
      if (!saved.contains(row)) {
        saved.add(row);
        await prefs.setStringList('polie_saved_phrases', saved);
      }
      await PersistedOutboxService.instance.enqueue(
        type: 'ai_chat_srs_sync',
        data: <String, dynamic>{
          'kind': 'saved_phrase',
          'phrase': widget.line,
          'language': widget.languageName,
          if (_gloss.isNotEmpty) 'gloss': _gloss,
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        },
      );
      if (!mounted) return;
      setState(() => _saved = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Tone Lens',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(widget.line, style: const TextStyle(fontSize: 18, height: 1.5)),
          const SizedBox(height: 12),
          if (_loading) const Text('Looking up this line.'),
          if (_error != null) Text(_error!),
          if (!_loading && _error == null) ...<Widget>[
            Text(
              _gloss.isEmpty ? 'No verified gloss for this line yet.' : _gloss,
            ),
            const SizedBox(height: 8),
            if (_tone.hasContour)
              ToneContourLine(
                syllables: _tone.syllables,
                tonePattern: _tone.tonePattern,
              )
            else
              const Text(
                'We are not sure about the tone pattern for this word yet.',
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: _tone.tonePattern
                  .map(
                    (String code) => ToneLens(kind: ToneContourKind.parse(code)),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saved ? null : _savePhrase,
            child: Text(_saved ? 'Saved for review' : 'Save phrase'),
          ),
        ],
      ),
    );
  }
}

/// Honest AI-unavailable block used when the gateway returns no reply.
Widget polieAiUnavailableTurn({
  required VoidCallback onRetry,
}) {
  return LingAiUnavailableState(
    whatHappened: LingAiUnavailableStateCopy.whatHappened,
    why: LingAiUnavailableStateCopy.why,
    whatToDo: LingAiUnavailableStateCopy.whatToDo,
    actionLabel: LingAiUnavailableStateCopy.actionLabel,
    onAction: onRetry,
  );
}

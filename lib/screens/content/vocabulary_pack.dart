import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/text/target_text.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/design/tone_lens/tone_contour.dart';
import 'package:lingafriq/design/tone_lens/tone_lens.dart';
import 'package:lingafriq/design/typography.dart';
import 'package:lingafriq/design/word_card/word_card.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/models/verified_lexeme.dart';
import 'package:lingafriq/screens/learn/words_tab.dart';
import 'package:lingafriq/services/lexicon_lookup_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/services/quiz/diacritic_grader.dart' show nfc;
import 'package:lingafriq/services/word_card_service.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// Finds a checked tone for a word whose card carries none.
typedef PackToneLookup =
    Future<WordCardTone> Function(String language, String word);

/// Plays a resolved clip URL. Throws when the clip cannot play.
typedef PackAudioPlayer = Future<void> Function(String url);

const Duration _toneLookupLimit = Duration(seconds: 6);

const Set<String> _checkedStatuses = <String>{
  'expert_reviewed',
  'native_verified',
  'verified',
};

/// One word in a pack, as the content API sent it.
class PackWord {
  const PackWord({
    required this.id,
    required this.word,
    required this.meaning,
    required this.language,
    this.pronunciation = '',
    this.audioUrl,
    this.category,
    this.tone,
  });

  final String id;
  final String word;
  final String meaning;
  final String language;
  final String pronunciation;
  final String? audioUrl;
  final String? category;

  /// Tone sent with the card. Null means the card said nothing about tone.
  final WordCardTone? tone;

  /// Row for FSRS review. A null review date makes it due now.
  LocalVocabulary toReviewRow() => LocalVocabulary(
    id: VocabularyStore.stableId('pack', language, word),
    word: word.trim(),
    translation: meaning.trim(),
    language: language.trim(),
    pronunciation: pronunciation.trim().isEmpty ? null : pronunciation.trim(),
    audioPath: (audioUrl ?? '').trim().isEmpty ? null : audioUrl!.trim(),
    category: category,
  );
}

/// Reads `tone_pattern` from a card. Returns null when the card has none.
WordCardTone? packToneFromCard(Map<String, dynamic> card) {
  final Object? raw = card['tone_pattern'];
  if (raw == null || (raw is List && raw.isEmpty)) return null;
  if (card['label'] == 'beta') return const WordCardTone.unverified();
  return wordCardToneFromEntry(card);
}

/// Tone of a lexicon row. Only a checked row with the same spelling counts,
/// because an unmarked match can be a different word.
WordCardTone packToneFromLexeme(VerifiedLexeme? lexeme, String word) {
  if (lexeme == null) return const WordCardTone.unverified();
  final String status = lexeme.verificationStatus.trim().toLowerCase();
  if (!_checkedStatuses.contains(status)) {
    return const WordCardTone.unverified();
  }
  String fold(String value) => nfc(value.trim().toLowerCase());
  final String wanted = fold(word);
  if (fold(lexeme.lemma) != wanted &&
      fold(lexeme.standardOrthography) != wanted) {
    return const WordCardTone.unverified();
  }
  return wordCardToneFromEntry(lexeme.raw);
}

/// Looks the word up in the verified lexicon.
Future<WordCardTone> lookupPackTone(String language, String word) async {
  final LexiconLookupResult result = await LexiconLookupService(
    languageCode: language,
  ).lookupSurface(word).timeout(_toneLookupLimit);
  return packToneFromLexeme(result.lexeme, word);
}

String _toneName(AppLocalizations l10n, ToneContourKind kind) => switch (kind) {
  ToneContourKind.high => l10n.learnF014ToneHigh,
  ToneContourKind.mid => l10n.learnF014ToneMid,
  ToneContourKind.low => l10n.learnF014ToneLow,
  ToneContourKind.rising => l10n.learnF014ToneRising,
  ToneContourKind.falling => l10n.learnF014ToneFalling,
  ToneContourKind.downstep => l10n.learnF014ToneDownstep,
};

enum _AddState { idle, saving, added, failed }

/// Words of one pack. Tap plays native audio and shows the tone. Long press
/// opens the word card. Add all queues the pack for review after confirming.
class VocabularyPackView extends StatefulWidget {
  const VocabularyPackView({
    required this.words,
    required this.playAudio,
    this.lookupTone = lookupPackTone,
    this.store,
    super.key,
  });

  final List<PackWord> words;
  final PackAudioPlayer playAudio;
  final PackToneLookup lookupTone;

  /// Defaults to the on-device [VocabularyStore].
  final VocabularyStore? store;

  @override
  State<VocabularyPackView> createState() => _VocabularyPackViewState();
}

class _VocabularyPackViewState extends State<VocabularyPackView> {
  final Map<String, WordCardTone> _tones = <String, WordCardTone>{};
  final Map<String, WordCardTone> _shownTones = <String, WordCardTone>{};
  late final VocabularyStore _store = widget.store ?? VocabularyStore();
  String? _activeId;
  bool _audioMissing = false;
  _AddState _addState = _AddState.idle;
  int _added = 0;

  Future<WordCardTone> _toneFor(PackWord word) async {
    final WordCardTone? known = word.tone ?? _tones[word.id];
    if (known != null) return known;
    try {
      final WordCardTone tone = await widget.lookupTone(
        word.language,
        word.word,
      );
      _tones[word.id] = tone;
      return tone;
    } on Object catch (error) {
      logger.warn('Tone lookup failed for pack word ${word.id}: $error');
      return const WordCardTone.unverified();
    }
  }

  Future<void> _hear(PackWord word) async {
    setState(() {
      _activeId = word.id;
      _audioMissing = false;
    });
    unawaited(
      _toneFor(word).then((WordCardTone tone) {
        if (!mounted) return;
        setState(() => _shownTones[word.id] = tone);
      }),
    );
    final String? url = resolveMediaUrl(word.audioUrl);
    var played = false;
    if (url != null && url.isNotEmpty) {
      try {
        await widget.playAudio(url);
        played = true;
      } on Object catch (error) {
        logger.warn('Audio failed for pack word ${word.id}: $error');
      }
    }
    if (!mounted || played || _activeId != word.id) return;
    setState(() => _audioMissing = true);
  }

  void _openCard(PackWord word) {
    final WordCardService service = WordCardService(
      lookup: (WordCardQuery query) async => WordCardRecord(
        word: word.word,
        host: query.host,
        meaning: word.meaning,
        audio: WordCardAudio.playable(
          uri: resolveMediaUrl(word.audioUrl) ?? '',
        ),
        tone: await _toneFor(word),
        languageCode: word.language,
      ),
      playUri: widget.playAudio,
      saveReview: (WordCardRecord _) =>
          _store.addNewWords(<LocalVocabulary>[word.toReviewRow()]),
      // My Words reads the same local store, so one row serves both.
      saveMyWords: (WordCardRecord _) async {},
      removeReview: (WordCardRecord _) async {},
    );
    unawaited(
      WordCard.show(
        context,
        query: WordCardQuery(
          word: word.word,
          host: WordCardHost.lesson,
          languageCode: word.language,
        ),
        service: service,
      ),
    );
  }

  Future<void> _addAll() async {
    if (_addState == _AddState.saving) return;
    final List<PackWord> words = widget.words;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => _ConfirmAddAll(count: words.length),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _addState = _AddState.saving);
    try {
      final int added = await _store.addNewWords(
        words.map((PackWord w) => w.toReviewRow()),
      );
      if (!mounted) return;
      setState(() {
        _added = added;
        _addState = _AddState.added;
      });
    } on Object catch (error, stack) {
      logger.error(
        'Could not add pack words to review',
        error: error,
        stackTrace: stack,
      );
      if (!mounted) return;
      setState(() => _addState = _AddState.failed);
    }
  }

  void _openReview() {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => WordsTab(
            languageCode: widget.words.first.language,
            vocabularyStore: _store,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    return Material(
      color: palette.surface,
      child: ListView.builder(
        padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
        itemCount: widget.words.length + 1,
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) return _header(l10n, palette);
          return _row(widget.words[index - 1], l10n, palette);
        },
      ),
    );
  }

  Widget _header(AppLocalizations l10n, LingPalette palette) {
    final bool failed = _addState == _AddState.failed;
    return Padding(
      padding: const EdgeInsets.only(bottom: LingAfriqTokens.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.learnF014Hint, style: lingBody(palette.onSurfaceVariant)),
          const SizedBox(height: LingAfriqTokens.spacing12),
          LingButton(
            key: const Key('vocab-add-all'),
            label: l10n.learnF014AddAll,
            unavailableLabel: l10n.commonStateUnavailable,
            role: LingButtonRole.brand,
            forcedState: _addState == _AddState.saving
                ? LingForcedState.loading
                : null,
            onPressed: _addAll,
          ),
          if (_addState == _AddState.added || failed) ...<Widget>[
            const SizedBox(height: LingAfriqTokens.spacing12),
            Semantics(
              liveRegion: true,
              child: Row(
                key: const Key('vocab-add-all-result'),
                children: <Widget>[
                  Icon(
                    failed ? Icons.error_outline : Icons.check_circle_outline,
                    color: failed ? _danger(context) : palette.onSurfaceVariant,
                  ),
                  const SizedBox(width: LingAfriqTokens.spacing8),
                  Expanded(
                    child: Text(
                      failed
                          ? l10n.learnF014AddFailed
                          : _added == 0
                          ? l10n.learnF014AlreadyAdded
                          : l10n.learnF014Added(_added),
                      style: lingBody(palette.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_addState == _AddState.added) ...<Widget>[
            const SizedBox(height: LingAfriqTokens.spacing12),
            LingButton(
              key: const Key('vocab-open-review'),
              label: l10n.learnF014OpenReview,
              unavailableLabel: l10n.commonStateUnavailable,
              role: LingButtonRole.quiet,
              onPressed: _openReview,
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(PackWord word, AppLocalizations l10n, LingPalette palette) {
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(LingAfriqTokens.radiusmd),
    );
    final bool active = _activeId == word.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: LingAfriqTokens.spacing12),
      child: Material(
        color: palette.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: active
              ? BorderSide(
                  color: palette.onSurface,
                  width: LingAfriqTokens.strokeregular,
                )
              : BorderSide.none,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    button: true,
                    label: l10n.learnF014HearWord(word.word, word.meaning),
                    onTap: () => _hear(word),
                    onLongPress: () => _openCard(word),
                    excludeSemantics: true,
                    child: InkWell(
                      key: Key('vocab-word-${word.id}'),
                      borderRadius: radius,
                      onTap: () => _hear(word),
                      onLongPress: () => _openCard(word),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: LingAfriqTokens.spacing48,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(
                            LingAfriqTokens.spacing12,
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.volume_up_outlined,
                                color: palette.onSurface,
                              ),
                              const SizedBox(width: LingAfriqTokens.spacing12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      word.word,
                                      style: LingAfriqType.target.copyWith(
                                        color: palette.onSurface,
                                      ),
                                    ),
                                    Text(
                                      word.meaning,
                                      style: lingBody(palette.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.learnF014OpenWord(word.word),
                  constraints: const BoxConstraints(
                    minWidth: LingAfriqTokens.spacing48,
                    minHeight: LingAfriqTokens.spacing48,
                  ),
                  icon: Icon(Icons.info_outline, color: palette.onSurface),
                  onPressed: () => _openCard(word),
                ),
              ],
            ),
            if (active) _activeDetails(word, l10n, palette),
          ],
        ),
      ),
    );
  }

  Widget _activeDetails(
    PackWord word,
    AppLocalizations l10n,
    LingPalette palette,
  ) {
    final WordCardTone? tone = word.tone ?? _shownTones[word.id];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        LingAfriqTokens.spacing12,
        0,
        LingAfriqTokens.spacing12,
        LingAfriqTokens.spacing12,
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (tone == null)
              Text(l10n.loading, style: lingBody(palette.onSurfaceVariant))
            else ...<Widget>[
              TargetWordCardGate(
                child: ToneLens(
                  word: word.word,
                  contours: tone.contours,
                  source: tone.validatedAudio
                      ? ToneSource.validatedAudio
                      : ToneSource.orthography,
                  unverified: tone.unverified,
                ),
              ),
              Text(
                tone.unverified
                    ? l10n.learnF014ToneUnchecked
                    : l10n.learnF014ToneLabel(
                        tone.contours
                            .map((ToneContourKind k) => _toneName(l10n, k))
                            .join(', '),
                      ),
                style: lingBody(palette.onSurface),
              ),
            ],
            if (_audioMissing) ...<Widget>[
              const SizedBox(height: LingAfriqTokens.spacing8),
              Text(
                l10n.practiceNativeAudioUnavailableWord,
                style: lingBody(palette.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Color _danger(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? LingAfriqTokens.roleDarkDanger
    : LingAfriqTokens.roleLightDanger;

class _ConfirmAddAll extends StatelessWidget {
  const _ConfirmAddAll({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    return Dialog(
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(LingAfriqTokens.radiusmd),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(LingAfriqTokens.spacing20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                l10n.learnF014ConfirmTitle,
                style: lingBody(
                  palette.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: LingAfriqTokens.spacing8),
            Text(
              l10n.learnF014ConfirmBody(count),
              style: lingBody(palette.onSurfaceVariant),
            ),
            const SizedBox(height: LingAfriqTokens.spacing16),
            LingButton(
              key: const Key('vocab-add-all-confirm'),
              label: l10n.learnF014Confirm,
              unavailableLabel: l10n.commonStateUnavailable,
              role: LingButtonRole.brand,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: LingAfriqTokens.spacing8),
            LingButton(
              key: const Key('vocab-add-all-cancel'),
              label: l10n.cancel,
              unavailableLabel: l10n.commonStateUnavailable,
              role: LingButtonRole.quiet,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

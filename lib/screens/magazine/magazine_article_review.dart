import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/design/typography.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/vocabulary/my_words_screen.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// Review state of an article that AI helped write.
enum MagazineAiReview { none, draft, inReview, reviewed }

const List<String> _aiFlags = <String>[
  'ai_assisted',
  'aiAssisted',
  'ai_generated',
  'aiGenerated',
  'is_ai_generated',
  'isAiGenerated',
  'isAIGenerated',
  'generated_by_ai',
  'generatedByAi',
];

const Set<String> _aiMarkers = <String>{
  'ai',
  'ai_assisted',
  'ai_generated',
  'generated_by_ai',
};

const Set<String> _reviewedMarkers = <String>{
  'reviewed',
  'approved',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
  'native_verified',
};

const Set<String> _inReviewMarkers = <String>{
  'in_review',
  'under_review',
  'reviewing',
  'pending_review',
};

const BorderRadius _radius = BorderRadius.all(
  Radius.circular(LingAfriqTokens.radiusmd),
);

String? _text(Map<dynamic, dynamic> map, List<String> keys) {
  for (final String key in keys) {
    final Object? value = map[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

String _marker(Object? value) => value is String
    ? value.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_')
    : '';

Map<dynamic, dynamic> _map(Object? value) =>
    value is Map ? value : const <dynamic, dynamic>{};

bool _isAiAssisted(Map<String, dynamic> article) {
  final Map<dynamic, dynamic> provenance = _map(article['provenance']);
  for (final Map<dynamic, dynamic> source in <Map<dynamic, dynamic>>[
    article,
    provenance,
  ]) {
    if (_aiFlags.any((String key) => source[key] == true)) return true;
    for (final String key in <String>[
      'source_type',
      'sourceType',
      'generated_by',
      'generatedBy',
      'origin',
    ]) {
      if (_aiMarkers.contains(_marker(source[key]))) return true;
    }
  }
  final Object? tags = article['tags'];
  return tags is List &&
      tags.any(
        (Object? tag) =>
            _marker(tag) != 'ai' && _aiMarkers.contains(_marker(tag)),
      );
}

/// Reads the review state. An AI-assisted article with no clear approval
/// stays a draft.
MagazineAiReview magazineAiReview(Map<String, dynamic> article) {
  if (!_isAiAssisted(article)) return MagazineAiReview.none;
  final Object? review = article['review'];
  final List<String> markers = <Object?>[
    article['review_status'],
    article['reviewStatus'],
    article['verification_status'],
    article['label'],
    review is Map ? (review['status'] ?? review['label']) : review,
  ].map(_marker).where((String m) => m.isNotEmpty).toList();

  final Object? reviewers = _map(review)['reviewers'];
  final List<Map<dynamic, dynamic>> votes = reviewers is List
      ? reviewers.whereType<Map<dynamic, dynamic>>().toList()
      : const <Map<dynamic, dynamic>>[];
  if (votes.any((Map<dynamic, dynamic> v) => v['approved'] == false)) {
    return MagazineAiReview.draft;
  }
  if (markers.any(_inReviewMarkers.contains)) return MagazineAiReview.inReview;
  if (markers.isNotEmpty) {
    return markers.every(_reviewedMarkers.contains)
        ? MagazineAiReview.reviewed
        : MagazineAiReview.draft;
  }
  final bool approved =
      votes.any((Map<dynamic, dynamic> v) => v['approved'] == true) ||
      article['native_reviewed'] == true ||
      article['expert_reviewed'] == true ||
      article['human_reviewed'] == true;
  return approved ? MagazineAiReview.reviewed : MagazineAiReview.draft;
}

/// Label shown above the body of an AI-assisted article.
class MagazineReviewLabel extends StatelessWidget {
  const MagazineReviewLabel({required this.review, super.key});

  final MagazineAiReview review;

  @override
  Widget build(BuildContext context) {
    if (review == MagazineAiReview.none) return const SizedBox.shrink();
    final AppLocalizations l10n = l10nOf(context);
    final Brightness brightness = Theme.of(context).brightness;
    final LingPalette palette = LingPalette.of(brightness);
    final bool checked = review == MagazineAiReview.reviewed;
    final bool dark = brightness == Brightness.dark;
    final Color fill = checked
        ? palette.surfaceContainer
        : dark
        ? LingAfriqTokens.roleDarkWarning
        : LingAfriqTokens.roleLightWarning;
    final Color ink = checked
        ? palette.onSurface
        : dark
        ? LingAfriqTokens.roleDarkOnWarning
        : LingAfriqTokens.roleLightOnWarning;
    final (String title, String? body) = switch (review) {
      MagazineAiReview.reviewed => (l10n.learnF026AiReviewed, null),
      MagazineAiReview.inReview => (
        l10n.learnF026AiInReview,
        l10n.learnF026AiInReviewBody,
      ),
      _ => (l10n.learnF026AiDraft, l10n.learnF026AiDraftBody),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: LingAfriqTokens.spacing16),
      child: MergeSemantics(
        child: Container(
          key: const Key('magazine-review-label'),
          width: double.infinity,
          padding: const EdgeInsets.all(LingAfriqTokens.spacing12),
          decoration: BoxDecoration(color: fill, borderRadius: _radius),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                checked ? Icons.fact_check_outlined : Icons.edit_note,
                color: ink,
              ),
              const SizedBox(width: LingAfriqTokens.spacing8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: lingBody(
                        ink,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (body != null) Text(body, style: lingBody(ink)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One word the article lists.
class MagazineWord {
  const MagazineWord({
    required this.word,
    required this.meaning,
    this.language,
    this.usage,
  });

  final String word;
  final String? meaning;
  final String? language;
  final String? usage;
}

/// Words stored on the article. Nothing is extracted or invented.
List<MagazineWord> magazineWords(
  Map<String, dynamic> article, {
  String usageKey = 'usage',
}) {
  final Object? raw = article['vocabulary'];
  if (raw is! List) return const <MagazineWord>[];
  final List<MagazineWord> words = <MagazineWord>[];
  for (final Map<dynamic, dynamic> row in raw.whereType<Map>()) {
    final String? word = _text(row, const <String>['word', 'term', 'lemma']);
    if (word == null) continue;
    words.add(
      MagazineWord(
        word: word,
        meaning: _text(row, const <String>[
          'meaning',
          'translation',
          'gloss',
          'definition',
        ]),
        language: _text(row, const <String>['language', 'language_code']),
        usage: _text(row, <String>[usageKey, 'usage']),
      ),
    );
  }
  return words;
}

/// Language a saved word is filed under. An article written in English or
/// French usually teaches words of the reader's own study language.
String? magazineWordLanguage({
  required MagazineWord word,
  required String? articleLanguage,
  required String? learnerLanguage,
}) {
  final String? own = honestLearnerLanguage(word.language);
  if (own != null) return own;
  final String? written = honestLearnerLanguage(articleLanguage);
  final String? learner = honestLearnerLanguage(learnerLanguage);
  if (written == null) return learner;
  const Set<String> bridge = <String>{'en', 'english', 'fr', 'french'};
  if (learner != null && bridge.contains(written.toLowerCase())) {
    return learner;
  }
  return written;
}

/// Article words with a save action that writes to the local My Words store.
class MagazineWordsPanel extends StatefulWidget {
  const MagazineWordsPanel({
    required this.article,
    this.learnerLanguage,
    this.store,
    this.usageKey = 'usage',
    super.key,
  });

  final Map<String, dynamic> article;
  final String? learnerLanguage;

  /// Defaults to the on-device [VocabularyStore].
  final VocabularyStore? store;

  /// Field that holds a sentence using the word.
  final String usageKey;

  @override
  State<MagazineWordsPanel> createState() => _MagazineWordsPanelState();
}

class _MagazineWordsPanelState extends State<MagazineWordsPanel> {
  late final VocabularyStore _store = widget.store ?? VocabularyStore();
  late final List<MagazineWord> _words = magazineWords(
    widget.article,
    usageKey: widget.usageKey,
  );
  late final String? _articleLanguage = _text(widget.article, const <String>[
    'language',
  ]);
  late String? _learner = honestLearnerLanguage(widget.learnerLanguage);
  final Set<String> _saved = <String>{};
  final Set<String> _saving = <String>{};
  String? _failed;
  String? _lastLanguage;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSaved());
  }

  String? _languageOf(MagazineWord word) => magazineWordLanguage(
    word: word,
    articleLanguage: _articleLanguage,
    learnerLanguage: _learner,
  );

  Future<void> _ensureStore() async {
    if (widget.store == null) await LocalDatabaseService().init();
  }

  Future<void> _loadSaved() async {
    if (_words.isEmpty) return;
    try {
      _learner ??= await resolveNamedRouteStoredLearnerLanguage();
      await _ensureStore();
      if (!mounted) return;
      setState(() {
        for (final MagazineWord word in _words) {
          final String? language = _languageOf(word);
          if (language != null &&
              _store.findWord(language, word.word) != null) {
            _saved.add(word.word);
            _lastLanguage = language;
          }
        }
      });
    } on Object catch (error) {
      // Saving still works as a retry and reports its own failure.
      logger.warn('Could not read saved magazine words: $error');
      if (mounted) setState(() {});
    }
  }

  Future<void> _save(MagazineWord word) async {
    final String? language = _languageOf(word);
    final String? meaning = word.meaning;
    if (language == null || meaning == null || _saving.contains(word.word)) {
      return;
    }
    setState(() {
      _saving.add(word.word);
      _failed = null;
    });
    try {
      await _store.addNewWords(<LocalVocabulary>[
        LocalVocabulary(
          id: VocabularyStore.stableId('magazine', language, word.word),
          word: word.word,
          translation: meaning,
          language: language,
        ),
      ]);
      if (!mounted) return;
      setState(() {
        _saved.add(word.word);
        _lastLanguage = language;
      });
    } on Object catch (error, stack) {
      logger.error(
        'Could not save a magazine word',
        error: error,
        stackTrace: stack,
      );
      if (!mounted) return;
      setState(() => _failed = word.word);
    } finally {
      if (mounted) setState(() => _saving.remove(word.word));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    final bool noLanguage = _words.any(
      (MagazineWord w) => w.meaning != null && _languageOf(w) == null,
    );
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: LingAfriqTokens.spacing16),
      padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: _radius,
        border: Border.all(
          color: palette.onSurfaceVariant,
          width: LingAfriqTokens.strokehairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              l10n.learnF026WordsTitle,
              style: lingBody(
                palette.onSurface,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (_words.isEmpty)
            Text(
              l10n.learnF026NoWords,
              style: lingBody(palette.onSurfaceVariant),
            ),
          if (noLanguage)
            Text(
              l10n.learnF026NoLanguage,
              style: lingBody(palette.onSurfaceVariant),
            ),
          for (final MagazineWord word in _words) _row(word, l10n, palette),
          if (_lastLanguage != null) ...<Widget>[
            const SizedBox(height: LingAfriqTokens.spacing16),
            LingButton(
              key: const Key('magazine-open-my-words'),
              label: l10n.learnF026OpenMyWords,
              unavailableLabel: l10n.commonStateUnavailable,
              role: LingButtonRole.brand,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MyWordsScreen(
                    languageCode: _lastLanguage,
                    vocabularyStore: _store,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(MagazineWord word, AppLocalizations l10n, LingPalette palette) {
    final bool canSave = word.meaning != null && _languageOf(word) != null;
    return Padding(
      padding: const EdgeInsets.only(top: LingAfriqTokens.spacing12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            word.word,
            style: LingAfriqType.target.copyWith(color: palette.onSurface),
          ),
          if (word.meaning != null)
            Text(word.meaning!, style: lingBody(palette.onSurface)),
          if (word.usage != null)
            Text(word.usage!, style: lingBody(palette.onSurfaceVariant)),
          const SizedBox(height: LingAfriqTokens.spacing8),
          if (_saved.contains(word.word))
            _status(
              Icons.check_circle_outline,
              l10n.learnF026Saved,
              palette.onSurfaceVariant,
              palette,
            )
          else if (canSave)
            LingButton(
              key: Key('magazine-save-${word.word}'),
              label: l10n.learnF026SaveWord,
              unavailableLabel: l10n.commonStateUnavailable,
              role: LingButtonRole.quiet,
              forcedState: _saving.contains(word.word)
                  ? LingForcedState.loading
                  : null,
              onPressed: () => _save(word),
            ),
          if (_failed == word.word)
            _status(
              Icons.error_outline,
              l10n.learnF026SaveFailed,
              Theme.of(context).brightness == Brightness.dark
                  ? LingAfriqTokens.roleDarkDanger
                  : LingAfriqTokens.roleLightDanger,
              palette,
            ),
        ],
      ),
    );
  }

  Widget _status(IconData icon, String text, Color tint, LingPalette palette) {
    return Semantics(
      liveRegion: true,
      child: Row(
        children: <Widget>[
          Icon(icon, color: tint),
          const SizedBox(width: LingAfriqTokens.spacing8),
          Expanded(child: Text(text, style: lingBody(palette.onSurface))),
        ],
      ),
    );
  }
}

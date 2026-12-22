import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/screens/review/gamified_review_screen.dart';
import 'package:lingafriq/screens/vocabulary/flashcard_review_screen.dart';
import 'package:lingafriq/screens/vocabulary/my_words_screen.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// copy_key: learn.words (P7-929).
const String kLearnWordsCopyKey = 'learn.words';
const String kLearnWordsTitle = 'Words';
const String kLearnWordsMyWordsLabel = 'My Words';
const String kLearnWordsReviewLabel = 'Review';
const String kLearnWordsReviewEmpty =
    'No words are due for review yet. Save words from lessons or Lens first.';
const String kLearnWordsLanguageMissing =
    'Choose a learning language to open Words review.';
const String kLearnWordsLanguageLoadFailed =
    'The learning language could not be loaded.';
const String kLearnWordsLanguageRetry = 'Retry';

const double kLearnWordsMinTouch = 48;

/// Test hook: due-word count without opening [VocabularyStore].
typedef WordsDueCountResolver = int Function(String languageCode);

/// Test hook: stored learner language without reading device prefs.
typedef WordsStoredLanguageLoader = Future<String?> Function();

/// Reads the stored learner language for Learn → Words.
///
/// Order: [SharedPreferences] `learning_language`, then onboarding
/// `learning_language` / `selectedLanguage`. Returns null when none is stored.
/// Does not invent Yoruba.
Future<String?> resolveLearnWordsStoredLanguage({
  SharedPreferences? prefs,
}) async {
  final SharedPreferences store =
      prefs ?? await SharedPreferences.getInstance();
  final String? fromPrefs = _normalizedLanguage(
    store.getString('learning_language'),
  );
  if (fromPrefs != null) return fromPrefs;
  return _languageFromOnboardingJson(store.getString('onboarding_data'));
}

String? _normalizedLanguage(String? raw) {
  final String trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  return trimmed.toLowerCase();
}

String? _languageFromOnboardingJson(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final Map<String, dynamic> map = Map<String, dynamic>.from(decoded);
    return _normalizedLanguage(
      map['learning_language']?.toString() ??
          map['selectedLanguage']?.toString(),
    );
  } catch (_) {
    return null;
  }
}

/// Learn → Words hub: My Words and SRS review entry points (P7-929 AC1).
class WordsTab extends ConsumerStatefulWidget {
  const WordsTab({
    super.key,
    this.languageCode,
    this.vocabularyStore,
    this.dueWordsCount,
    this.dueWordsForReview,
    this.loadStoredLanguage,
    this.onMyWordsTap,
    this.onReviewTap,
    this.onRushTap,
  });

  /// Explicit language. When omitted, the stored learner language is used.
  final String? languageCode;
  final VocabularyStore? vocabularyStore;
  final WordsDueCountResolver? dueWordsCount;
  final List<LocalVocabulary> Function(String languageCode)? dueWordsForReview;
  final WordsStoredLanguageLoader? loadStoredLanguage;
  final VoidCallback? onMyWordsTap;
  final VoidCallback? onReviewTap;
  final VoidCallback? onRushTap;

  @override
  ConsumerState<WordsTab> createState() => _WordsTabState();
}

class _WordsTabState extends ConsumerState<WordsTab> {
  late final VocabularyStore _store;
  int _dueCount = 0;
  String? _languageCode;
  bool _languageLoading = true;
  bool _languageLoadFailed = false;

  @override
  void initState() {
    super.initState();
    _store = widget.vocabularyStore ?? VocabularyStore();
    unawaited(_resolveLanguage(notify: false));
  }

  @override
  void didUpdateWidget(covariant WordsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.languageCode != widget.languageCode) {
      unawaited(_resolveLanguage());
    }
  }

  Future<void> _resolveLanguage({bool notify = true}) async {
    final String? override = _normalizedLanguage(widget.languageCode);
    if (override != null) {
      _applyLanguage(override, notify: notify);
      return;
    }

    if (notify) {
      setState(() {
        _languageLoading = true;
        _languageLoadFailed = false;
        _languageCode = null;
        _dueCount = 0;
      });
    } else {
      _languageLoading = true;
      _languageLoadFailed = false;
      _languageCode = null;
      _dueCount = 0;
    }

    late final String? resolved;
    try {
      final WordsStoredLanguageLoader loader =
          widget.loadStoredLanguage ?? resolveLearnWordsStoredLanguage;
      final String? stored = _normalizedLanguage(await loader());
      resolved =
          stored ??
          _normalizedLanguage(ref.read(onboardingProvider).selectedLanguage);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _languageCode = null;
        _languageLoading = false;
        _languageLoadFailed = true;
        _dueCount = 0;
      });
      return;
    }
    if (!mounted) return;
    _applyLanguage(resolved, notify: true);
  }

  void _applyLanguage(String? language, {required bool notify}) {
    final int count = language == null
        ? 0
        : widget.dueWordsCount?.call(language) ??
              _store.getWordsDueForReview(language).length;
    if (notify) {
      setState(() {
        _languageCode = language;
        _languageLoading = false;
        _languageLoadFailed = false;
        _dueCount = count;
      });
      return;
    }
    _languageCode = language;
    _languageLoading = false;
    _languageLoadFailed = false;
    _dueCount = count;
  }

  void _refreshDueCount() {
    final String? language = _languageCode;
    if (language == null) {
      setState(() => _dueCount = 0);
      return;
    }
    final int count =
        widget.dueWordsCount?.call(language) ??
        _store.getWordsDueForReview(language).length;
    setState(() => _dueCount = count);
  }

  List<LocalVocabulary> _dueWords(String language) {
    if (widget.dueWordsForReview != null) {
      return widget.dueWordsForReview!(language);
    }
    return _store.getWordsDueForReview(language);
  }

  void _openMyWords() {
    final String? language = _languageCode;
    if (language == null) return;
    HapticFeedback.selectionClick();
    if (widget.onMyWordsTap != null) {
      widget.onMyWordsTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MyWordsScreen(
          languageCode: language,
          vocabularyStore: widget.vocabularyStore,
        ),
      ),
    );
  }

  void _openRush() {
    final String? language = _languageCode;
    if (language == null) return;
    HapticFeedback.selectionClick();
    if (widget.onRushTap != null) {
      widget.onRushTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GamifiedReviewScreen(
          languageCode: language,
          wordReview: true,
        ),
      ),
    );
  }

  void _openReview() {
    final String? language = _languageCode;
    if (language == null) return;
    HapticFeedback.selectionClick();
    if (widget.onReviewTap != null) {
      widget.onReviewTap!();
      return;
    }
    final List<LocalVocabulary> due = _dueWords(language);
    if (widget.dueWordsForReview != null && due.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(kLearnWordsReviewEmpty)));
      return;
    }
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => FlashcardReviewScreen(
              words: due,
              language: language,
              vocabularyStore: widget.vocabularyStore,
              loadDueFromStore: widget.dueWordsForReview == null,
            ),
          ),
        )
        .then((_) => _refreshDueCount());
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = l10nOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          label: '$kLearnWordsCopyKey: $kLearnWordsTitle',
          child: const Text(kLearnWordsTitle),
        ),
      ),
      body: _buildBody(theme, l10n),
    );
  }

  Widget _buildBody(ThemeData theme, AppLocalizations l10n) {
    if (_languageLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('learn_words_language_loading'),
        ),
      );
    }
    if (_languageLoadFailed) {
      return _WordsLanguageStatus(
        key: const Key('learn_words_language_error'),
        message: kLearnWordsLanguageLoadFailed,
        actionLabel: kLearnWordsLanguageRetry,
        onAction: _resolveLanguage,
      );
    }
    if (_languageCode == null) {
      return const _WordsLanguageStatus(
        key: Key('learn_words_language_missing'),
        message: kLearnWordsLanguageMissing,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _WordsEntryTile(
          key: const Key('learn_words_my_words'),
          icon: Icons.bookmark_outline,
          title: kLearnWordsMyWordsLabel,
          subtitle: 'Personal word list with verified links when available',
          onTap: _openMyWords,
        ),
        const SizedBox(height: 12),
        _WordsEntryTile(
          key: const Key('learn_words_review'),
          icon: Icons.style_outlined,
          title: kLearnWordsReviewLabel,
          subtitle: _dueCount > 0
              ? '$_dueCount due for spaced repetition'
              : 'Spaced repetition when words are due',
          onTap: _openReview,
        ),
        const SizedBox(height: 12),
        _WordsEntryTile(
          key: const Key('learn_words_review_rush'),
          icon: Icons.bolt_outlined,
          title: l10n.hubLearnReviewRush,
          subtitle: l10n.learnWordsReviewRushSubtitle,
          onTap: _openRush,
        ),
        if (_dueCount == 0)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(
              kLearnWordsReviewEmpty,
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _WordsLanguageStatus extends StatelessWidget {
  const _WordsLanguageStatus({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? label = actionLabel;
    final VoidCallback? action = onAction;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: theme.textTheme.bodyLarge),
          if (label != null && action != null) ...[
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kLearnWordsMinTouch),
              child: TextButton(
                key: const Key('learn_words_language_retry'),
                onPressed: action,
                child: Text(label),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WordsEntryTile extends StatelessWidget {
  const _WordsEntryTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kLearnWordsMinTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(subtitle, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

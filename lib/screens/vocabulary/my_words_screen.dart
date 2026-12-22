import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/states/offline_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';

/// One saved word shown on My Words. [lemma] is the stored surface, never a guess.
class MyWordsRow {
  const MyWordsRow({
    required this.lemma,
    required this.translation,
    required this.language,
    required this.source,
  });

  final String lemma;
  final String translation;
  final String language;
  final String source;
}

/// Loads local saved words for [language]. Tests inject a list; production reads [VocabularyStore].
typedef MyWordsLocalLoader = List<LocalVocabulary> Function(String language);

/// P7-919 / F-015 — My Words lists living-dictionary rows and local saves.
class MyWordsScreen extends ConsumerStatefulWidget {
  const MyWordsScreen({
    super.key,
    this.dictionary,
    this.vocabularyStore,
    this.ensureLocalStore,
    this.localWords,
    this.languageCode,
  });

  final LivingDictionaryService? dictionary;
  final VocabularyStore? vocabularyStore;
  final Future<void> Function()? ensureLocalStore;
  final MyWordsLocalLoader? localWords;
  final String? languageCode;

  @override
  ConsumerState<MyWordsScreen> createState() => _MyWordsScreenState();
}

class _MyWordsScreenState extends ConsumerState<MyWordsScreen> {
  late final LivingDictionaryService _dictionary;
  late final VocabularyStore _store;

  bool _loading = true;
  bool _offline = false;
  String? _error;
  List<MyWordsRow> _rows = const [];

  @override
  void initState() {
    super.initState();
    _dictionary = widget.dictionary ?? LivingDictionaryService();
    _store = widget.vocabularyStore ?? VocabularyStore();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  String _languageCode() {
    final override = widget.languageCode?.trim();
    if (override != null && override.isNotEmpty) return override.toLowerCase();
    final selected = ref.read(onboardingProvider).selectedLanguage?.trim();
    if (selected == null || selected.isEmpty) return 'yo';
    return selected.toLowerCase();
  }

  Future<void> _ensureStore() async {
    final custom = widget.ensureLocalStore;
    if (custom != null) {
      await custom();
      return;
    }
    await LocalDatabaseService().init();
  }

  List<MyWordsRow> _localRows(String language) {
    final MyWordsLocalLoader? injected = widget.localWords;
    final List<LocalVocabulary> local = injected != null
        ? injected(language)
        : _store.getVocabularyByLanguage(language);
    return local
        .where((LocalVocabulary item) => item.word.trim().isNotEmpty)
        .map(
          (LocalVocabulary item) => MyWordsRow(
            lemma: item.word,
            translation: item.translation,
            language: item.language,
            source: 'local',
          ),
        )
        .toList();
  }

  List<MyWordsRow> _merge({
    required List<Map<String, dynamic>> remote,
    required List<MyWordsRow> local,
  }) {
    final Map<String, MyWordsRow> byKey = <String, MyWordsRow>{};
    for (final Map<String, dynamic> entry in remote) {
      final String lemma = (entry['lemma'] ?? '').toString().trim();
      if (lemma.isEmpty) continue;
      final String language = (entry['language'] ?? '').toString().trim();
      final String key = '${language.toLowerCase()}::${lemma.toLowerCase()}';
      byKey[key] = MyWordsRow(
        lemma: lemma,
        translation: (entry['translation'] ?? '').toString(),
        language: language,
        source: 'dictionary',
      );
    }
    for (final MyWordsRow row in local) {
      final String key =
          '${row.language.toLowerCase()}::${row.lemma.toLowerCase()}';
      byKey.putIfAbsent(key, () => row);
    }
    final List<MyWordsRow> merged = byKey.values.toList()
      ..sort((MyWordsRow a, MyWordsRow b) => a.lemma.compareTo(b.lemma));
    return merged;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _offline = false;
    });
    final String language = _languageCode();
    List<MyWordsRow> local = const [];
    try {
      if (widget.localWords == null) {
        await _ensureStore();
      }
      local = _localRows(language);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
      return;
    }

    try {
      final result = await _dictionary.listEntries(language: language);
      if (!mounted) return;
      setState(() {
        _rows = _merge(remote: result.entries, local: local);
        _offline = result.source == 'cache';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (local.isNotEmpty) {
        setState(() {
          _rows = local;
          _offline = true;
          _loading = false;
        });
        return;
      }
      final String message = e.toString().toLowerCase();
      final bool looksOffline = message.contains('socket') ||
          message.contains('network') ||
          message.contains('failed host') ||
          message.contains('connection');
      setState(() {
        _rows = const [];
        _offline = looksOffline;
        _error = looksOffline ? null : e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Words'),
      ),
      body: _loading
          ? Center(
              child: Semantics(
                label: l10n.loading,
                child: const CircularProgressIndicator(),
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: LingErrorState(
                      whatHappened: l10n.revRvLearnVocabFailWhat,
                      why: l10n.revRvLearnVocabFailWhy,
                      whatToDo: l10n.revRvLearnVocabFailNext,
                      actionLabel: l10n.tryAgain,
                      onAction: _load,
                    ),
                  ),
                )
              : _offline && _rows.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: LingOfflineState(
                          whatHappened: l10n.homeOfflineTitle,
                          why: l10n.revRvLearnVocabOfflineWhy,
                          whatToDo: l10n.hubLearnOfflineNext,
                          queuedActions: 0,
                          actionLabel: l10n.tryAgain,
                          onAction: _load,
                        ),
                      ),
                    )
                  : _rows.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: LingEmptyState(
                              title: l10n.revRvLearnVocabEmptyWhat,
                              whatHappened: l10n.revRvLearnVocabEmptyWhat,
                              why: l10n.revRvLearnVocabEmptyWhy,
                              whatToDo: l10n.revRvLearnVocabEmptyNext,
                              actionLabel: l10n.tryAgain,
                              onAction: _load,
                            ),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_offline)
                              Material(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Text(l10n.revRvLearnVocabOfflineWhy),
                                ),
                              ),
                            Expanded(
                              child: RefreshIndicator(
                                onRefresh: _load,
                                child: ListView.separated(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(12),
                                  itemCount: _rows.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    final MyWordsRow row = _rows[index];
                                    return ListTile(
                                      title: Text(row.lemma),
                                      subtitle: row.translation.trim().isEmpty
                                          ? Text(row.language)
                                          : Text(
                                              '${row.translation} · ${row.language}',
                                            ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
    );
  }
}

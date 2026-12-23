import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/screens/vocabulary/my_words_screen.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/widgets/lingai/tone_marked_text.dart';

/// Honest copy when Living Dictionary has no stored learner language.
const String kLivingDictionaryLanguageMissing =
    'Choose a learning language to open Living Dictionary.';
const String kLivingDictionaryLanguageLoadFailed =
    'The learning language could not be loaded.';
const String kLivingDictionaryLanguageRetry = 'Retry';

/// Test hook: stored learner language without reading device prefs.
typedef LivingDictionaryStoredLanguageLoader = Future<String?> Function();

/// P7-919 branding for the shared personal word list endpoint.
enum LivingDictionaryUiVariant { livingDictionary, myWords }

class LivingDictionaryScreen extends ConsumerStatefulWidget {
  const LivingDictionaryScreen({
    super.key,
    this.variant = LivingDictionaryUiVariant.livingDictionary,
    this.dictionary,
    this.languageCode,
    this.loadStoredLanguage,
  });

  final LivingDictionaryUiVariant variant;
  final LivingDictionaryService? dictionary;
  final String? languageCode;
  final LivingDictionaryStoredLanguageLoader? loadStoredLanguage;

  @override
  ConsumerState<LivingDictionaryScreen> createState() =>
      _LivingDictionaryScreenState();
}

class _LivingDictionaryScreenState
    extends ConsumerState<LivingDictionaryScreen> {
  late final LivingDictionaryService _svc;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  List<Map<String, dynamic>> _entries = const [];
  String? _nextBefore;
  final _searchController = TextEditingController();
  String _query = '';
  String? _languageCode;
  bool _languageLoading = true;
  bool _languageLoadFailed = false;

  /// `cache` when [LivingDictionaryService] served last successful snapshot (offline).
  String? _listDataSource;
  static const int _pageSize = 200;
  AudioPlayer? _audioPlayer;
  String? _playingAudioUrl;

  Future<void> _toggleAudio(String rawUrl) async {
    final url = rawUrl.trim();
    if (url.isEmpty) return;
    try {
      if (_playingAudioUrl == url && (_audioPlayer?.playing ?? false)) {
        await _audioPlayer?.stop();
        if (mounted) setState(() => _playingAudioUrl = null);
        return;
      }
      final player = _audioPlayer ??= AudioPlayer();
      if (mounted) setState(() => _playingAudioUrl = url);
      await player.setUrl(url);
      await player.play();
      player.playerStateStream.listen((state) {
        if (!mounted) return;
        if (state.processingState == ProcessingState.completed &&
            _playingAudioUrl == url) {
          setState(() => _playingAudioUrl = null);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _playingAudioUrl = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not play audio clip.')),
        );
      }
    }
  }

  static String? _formatEntrySource(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'vocabulary' => 'Vocabulary',
      'translation' => 'Translation',
      'tutor' => 'Tutor',
      'conversation' => 'Conversation',
      'media_transcription' => 'Media transcription',
      'manual_api' => 'Manual',
      _ => null,
    };
  }

  static bool _isAiDraftSource(String raw) {
    final s = raw.trim().toLowerCase();
    return s == 'vocabulary' ||
        s == 'translation' ||
        s == 'tutor' ||
        s == 'conversation';
  }

  bool get _isMyWords =>
      widget.variant == LivingDictionaryUiVariant.myWords;

  String get _screenTitle =>
      _isMyWords ? 'My Words' : 'Living Dictionary';

  /// Copy key: mywords.offline
  String get _offlineBannerText => _isMyWords
      ? 'Offline: showing your cached My Words list.'
      : 'Offline: showing your last saved word list for this search.';

  String get _unverifiedBadgeLabel =>
      'Personal · unverified'; // copy key: mywords.unverified

  String? _normalizedLanguage(String? raw) {
    final String trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed.toLowerCase();
  }

  /// Stored learner language only. Missing stays missing. Does not invent Yoruba.
  String? _storedLanguageCode() => _languageCode;

  @override
  void initState() {
    super.initState();
    _svc = widget.dictionary ?? LivingDictionaryService();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    await _resolveLanguage();
    if (!mounted) return;
    if (_languageLoadFailed || _languageCode == null) return;
    await _load(reset: true);
  }

  Future<void> _resolveLanguage() async {
    final String? override = _normalizedLanguage(widget.languageCode);
    if (override != null) {
      if (!mounted) return;
      setState(() {
        _languageCode = override;
        _languageLoading = false;
        _languageLoadFailed = false;
      });
      return;
    }

    if (mounted) {
      setState(() {
        _languageLoading = true;
        _languageLoadFailed = false;
        _languageCode = null;
        _loading = true;
        _error = null;
        _entries = const [];
        _nextBefore = null;
        _listDataSource = null;
      });
    }

    late final String? resolved;
    try {
      final LivingDictionaryStoredLanguageLoader loader =
          widget.loadStoredLanguage ?? resolveMyWordsStoredLanguage;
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
        _loading = false;
        _entries = const [];
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _languageCode = resolved;
      _languageLoading = false;
      _languageLoadFailed = false;
      _loading = resolved != null;
    });
  }

  Future<void> _retryLanguage() async {
    await _resolveLanguage();
    if (!mounted) return;
    if (_languageLoadFailed || _languageCode == null) return;
    await _load(reset: true);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _audioPlayer?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final next = _searchController.text.trim();
    if (next == _query) return;
    setState(() => _query = next);
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      if (_searchController.text.trim() != _query) return;
      _load(reset: true);
    });
  }

  Future<void> _load({required bool reset}) async {
    final String? language = _storedLanguageCode();
    if (language == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = null;
        _entries = const [];
        _nextBefore = null;
        _listDataSource = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      if (reset) {
        _entries = const [];
        _nextBefore = null;
        _listDataSource = null;
      }
    });
    try {
      final result = await _svc.listEntries(
        query: _query.isEmpty ? null : _query,
        language: language,
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _entries = result.entries;
        _loading = false;
        _nextBefore = result.nextBefore;
        _listDataSource = result.source == 'cache' ? 'cache' : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _confirmAndDeleteEntry(Map<String, dynamic> entry) async {
    final id = (entry['_id'] ?? entry['id']).toString();
    if (id.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove entry?'),
        content: const Text(
          'This permanently removes this word from your personal dictionary on the server.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await _svc.deleteEntry(id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Entry removed')));
      await _load(reset: true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    final before = _nextBefore;
    if (before == null || before.isEmpty) return;
    setState(() {
      _loadingMore = true;
      _error = null;
    });
    try {
      final String? language = _storedLanguageCode();
      if (language == null) {
        if (!mounted) return;
        setState(() => _loadingMore = false);
        return;
      }
      final result = await _svc.listEntries(
        query: _query.isEmpty ? null : _query,
        language: language,
        before: before,
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _entries = [..._entries, ...result.entries];
        _nextBefore = result.nextBefore;
        if (result.source == 'cache') _listDataSource = 'cache';
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingMore = false;
      });
    }
  }

  Future<void> _openAddEntrySheet() async {
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    final lemmaCtrl = TextEditingController();
    final translationCtrl = TextEditingController();
    final languageCtrl = TextEditingController(
      text: _storedLanguageCode() ?? '',
    );
    var idiom = false;
    var consentStorage = true;
    var saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 8,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
          ),
          child: StatefulBuilder(
            builder: (modalContext, setModal) {
              Future<void> submit() async {
                final lemma = lemmaCtrl.text.trim();
                final lang = languageCtrl.text.trim();
                if (lemma.isEmpty || lang.isEmpty) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Language and word / phrase are required'),
                    ),
                  );
                  return;
                }
                if (!consentStorage) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Confirm storage consent to save this entry',
                      ),
                    ),
                  );
                  return;
                }
                setModal(() => saving = true);
                try {
                  await _svc.addEntry(
                    language: lang,
                    lemma: lemma,
                    translation: translationCtrl.text.trim().isEmpty
                        ? null
                        : translationCtrl.text.trim(),
                    idiom: idiom,
                    consentAcknowledged: consentStorage,
                  );
                  if (!mounted) return;
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Entry saved')),
                  );
                  await _load(reset: true);
                } catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text(e.toString())));
                } finally {
                  if (modalContext.mounted) {
                    setModal(() => saving = false);
                  }
                }
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Add to living dictionary',
                      style: ModernGriotTypography.titleSmall(),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: languageCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Language code',
                        hintText: 'e.g. yo, ig, ha',
                        border: OutlineInputBorder(),
                      ),
                      autocorrect: false,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: lemmaCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Word or phrase',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: translationCtrl,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Translation (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mark as idiom'),
                      value: idiom,
                      onChanged: saving
                          ? null
                          : (v) => setModal(() => idiom = v),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'Save to my personal dictionary on this device account',
                      ),
                      subtitle: const Text(
                        'Required for storage and sync with the server.',
                      ),
                      value: consentStorage,
                      onChanged: saving
                          ? null
                          : (v) => setModal(() => consentStorage = v ?? false),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: saving ? null : submit,
                      child: saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      lemmaCtrl.dispose();
      translationCtrl.dispose();
      languageCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showEmpty = !_loading && _error == null && _entries.isEmpty;
    final itemCount = showEmpty ? 3 : _entries.length + 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitle),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _languageCode == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    _load(reset: true);
                  },
          ),
        ],
      ),
      floatingActionButton: _loading ||
              _languageLoading ||
              _languageLoadFailed ||
              _languageCode == null
          ? null
          : FloatingActionButton(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              elevation: 2,
              onPressed: _openAddEntrySheet,
              tooltip: 'Add entry',
              child: const Icon(Icons.add_rounded),
            ),
      body: _languageLoading
          ? const Center(
              child: CircularProgressIndicator(
                key: Key('living_dictionary_language_loading'),
              ),
            )
          : _languageLoadFailed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      kLivingDictionaryLanguageLoadFailed,
                      key: Key('living_dictionary_language_error'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('living_dictionary_language_retry'),
                      onPressed: _retryLanguage,
                      child: const Text(kLivingDictionaryLanguageRetry),
                    ),
                  ],
                ),
              ),
            )
          : _languageCode == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  kLivingDictionaryLanguageMissing,
                  key: Key('living_dictionary_language_missing'),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Could not load entries.',
                      style: ModernGriotTypography.titleSmall(),
                    ),
                    const SizedBox(height: 8),
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => _load(reset: true),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Text(
                    l10nOf(context).personaChipNoSource,
                    style: ModernGriotTypography.bodySmall(),
                  ),
                ),
                if (_listDataSource == 'cache')
                  Material(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Text(
                        _offlineBannerText,
                        style: ModernGriotTypography.bodySmall(),
                      ),
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _load(reset: true),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(12),
                      itemCount: itemCount,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.surfaceContainerLow
                                  : Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest
                                        .withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).dividerColor.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search_rounded),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    decoration: const InputDecoration(
                                      hintText: 'Search words / phrases',
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                if (_query.isNotEmpty)
                                  IconButton(
                                    tooltip: 'Clear',
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      _searchController.clear();
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                              ],
                            ),
                          );
                        }

                        if (showEmpty) {
                          if (i == 1) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.menu_book_outlined,
                                    size: 56,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No entries yet',
                                    style: ModernGriotTypography.titleSmall(),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Save words you hear in media import, or add them manually with +.',
                                    style: ModernGriotTypography.bodySmall(),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }

                        if (i == _entries.length + 1) {
                          final canLoadMore =
                              _nextBefore != null &&
                              _nextBefore!.isNotEmpty &&
                              _entries.isNotEmpty;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: canLoadMore
                                  ? OutlinedButton(
                                      onPressed: _loadingMore
                                          ? null
                                          : _loadMore,
                                      child: _loadingMore
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text('Load more'),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          );
                        }

                        final entryIndex = i - 1;
                        final e = _entries[entryIndex];
                        final lemma = (e['lemma'] ?? '').toString();
                        final translation = (e['translation'] ?? '').toString();
                        final language = (e['language'] ?? '').toString();
                        final idiom = e['idiom'] == true;
                        final contextText = (e['context'] ?? '').toString();
                        final entrySourceRaw = (e['entrySource'] ?? '').toString();
                        final entrySourceLabel = _formatEntrySource(entrySourceRaw);
                        final reviewStatus = (e['reviewStatus'] ?? '').toString().trim().toLowerCase();
                        final pronunciation = (e['pronunciation'] ?? '').toString().trim();
                        final example = (e['example'] ?? '').toString().trim();
                        final toneMarks = (e['toneMarks'] ?? '').toString().trim();
                        final audioUrl = (e['audioUrl'] ?? '').toString().trim();
                        final isPlaying = audioUrl.isNotEmpty && _playingAudioUrl == audioUrl;
                        final showAiDraftLabel =
                            reviewStatus == 'unreviewed' && _isAiDraftSource(entrySourceRaw);
                        final verifiedId =
                            LivingDictionaryEntryLink.verifiedLexemeIdFromEntry(e);
                        final linkStatus =
                            LivingDictionaryEntryLink.linkStatusForEntry(e);
                        final cs = Theme.of(context).colorScheme;
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cs.outlineVariant.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: ToneMarkedText(
                                      text: lemma.isEmpty ? '(untitled)' : lemma,
                                      style: ModernGriotTypography.titleSmall().copyWith(
                                        color: cs.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (audioUrl.isNotEmpty)
                                    IconButton(
                                      key: Key('ld_audio_$entryIndex'),
                                      tooltip: isPlaying ? 'Stop audio' : 'Play pronunciation',
                                      constraints: const BoxConstraints(
                                        minWidth: 44,
                                        minHeight: 44,
                                      ),
                                      icon: Icon(
                                        isPlaying
                                            ? Icons.stop_circle_outlined
                                            : Icons.volume_up_outlined,
                                        color: cs.primary,
                                      ),
                                      onPressed: () => _toggleAudio(audioUrl),
                                    ),
                                  if (linkStatus ==
                                      LivingDictionaryVerifiedLink.linked)
                                    Semantics(
                                      label:
                                          'Linked to verified lexicon $verifiedId',
                                      child: _EntryLinkBadge(
                                        label: 'Verified',
                                        tooltip: verifiedId ?? '',
                                        background: cs.primaryContainer,
                                        foreground: cs.onPrimaryContainer,
                                      ),
                                    )
                                  else if (!showAiDraftLabel)
                                    Semantics(
                                      label: _unverifiedBadgeLabel,
                                      child: _EntryLinkBadge(
                                        label: _unverifiedBadgeLabel,
                                        background: cs.tertiaryContainer,
                                        foreground: cs.onTertiaryContainer,
                                      ),
                                    ),
                                  if (idiom)
                                    Container(
                                      margin: const EdgeInsets.only(right: 4),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: cs.secondaryContainer,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        'Idiom',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: cs.onSecondaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  IconButton(
                                    tooltip: 'Remove from dictionary',
                                    constraints: const BoxConstraints(
                                      minWidth: 40,
                                      minHeight: 40,
                                    ),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: cs.outline,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      _confirmAndDeleteEntry(e);
                                    },
                                  ),
                                ],
                              ),
                              if (pronunciation.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  pronunciation,
                                  style: ModernGriotTypography.bodySmall().copyWith(
                                    color: cs.onSurfaceVariant,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                              if (toneMarks.isNotEmpty && toneMarks != lemma) ...[
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Tones: ',
                                      style: ModernGriotTypography.bodySmall().copyWith(
                                        color: cs.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Flexible(
                                      child: ToneMarkedText(
                                        text: toneMarks,
                                        style: ModernGriotTypography.bodySmall().copyWith(
                                          color: cs.onSurface,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.public_rounded,
                                        size: 13,
                                        color: cs.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        language,
                                        style: ModernGriotTypography.bodySmall().copyWith(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (entrySourceLabel != null)
                                    Text(
                                      '· $entrySourceLabel',
                                      style: ModernGriotTypography.bodySmall().copyWith(
                                        color: cs.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                  if (showAiDraftLabel)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.info_outline_rounded,
                                          size: 12,
                                          color: cs.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          'AI draft · not yet reviewed',
                                          style: ModernGriotTypography.bodySmall().copyWith(
                                            color: cs.onSurfaceVariant,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                              if (translation.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  translation,
                                  style: ModernGriotTypography.bodyMedium().copyWith(
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                              if (example.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.only(left: 10),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      left: BorderSide(
                                        color: ModernGriotColors.brandOrange,
                                        width: 2.5,
                                      ),
                                    ),
                                  ),
                                  child: ToneMarkedText(
                                    text: example,
                                    style: ModernGriotTypography.bodySmall().copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                              if (contextText.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  contextText,
                                  style: ModernGriotTypography.bodySmall().copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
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

class _EntryLinkBadge extends StatelessWidget {
  const _EntryLinkBadge({
    required this.label,
    required this.background,
    required this.foreground,
    this.tooltip,
  });

  final String label;
  final Color background;
  final Color foreground;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: child);
    }
    return child;
  }
}

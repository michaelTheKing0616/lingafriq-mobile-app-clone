import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/content/content_language.dart';
import 'package:lingafriq/screens/content/practice_status_panel.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

/// Stored vocabulary category or tag, or null when missing or blank.
///
/// Does not invent general or General.
String? storedVocabularyFamily(Object? raw) {
  if (raw == null) return null;
  final String value = raw.toString().trim();
  if (value.isEmpty) return null;
  return value;
}

/// First stored non-blank tag, or null when tags are missing or blank.
///
/// Does not invent general or General.
String? storedVocabularyFamilyFromTags(Object? tags) {
  if (tags is! List) return null;
  for (final Object? tag in tags) {
    final String? family = storedVocabularyFamily(tag);
    if (family != null) return family;
  }
  return null;
}

/// Stored mastered or in-review count, or null when missing.
///
/// A stored 0 is kept. Does not invent 0.
int? storedVocabularyStatCount(Object? raw) {
  if (raw is int) return raw;
  return null;
}

/// Enhanced Vocabulary Builder Screen
/// Visual vocabulary cards, word families, picture matching, daily word
class VocabularyBuilderScreen extends StatelessWidget {
  final String? language;

  /// Test seam. Production uses [resolveNamedRouteStoredLearnerLanguage].
  final Future<String?> Function()? loadStoredLanguage;

  const VocabularyBuilderScreen({
    super.key,
    this.language,
    this.loadStoredLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final String? explicit = storedContentLanguage(language);
    if (explicit == null) {
      return NamedRouteStoredLanguageGate(
        loadLanguage: loadStoredLanguage,
        builder: (String storedLanguage) =>
            _VocabularyBuilderScreenBody(language: storedLanguage),
      );
    }
    return _VocabularyBuilderScreenBody(language: explicit);
  }
}

class _VocabularyBuilderScreenBody extends ConsumerStatefulWidget {
  final String? language;

  const _VocabularyBuilderScreenBody({
    this.language,
  });

  @override
  ConsumerState<_VocabularyBuilderScreenBody> createState() =>
      _VocabularyBuilderScreenBodyState();
}

class _VocabularyBuilderScreenBodyState
    extends ConsumerState<_VocabularyBuilderScreenBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<VocabularyWord> _allWords = [];
  Map<String, WordFamily> _wordFamilies = {};
  VocabularyWord? _wordOfTheDay;
  VocabularyStats _stats = VocabularyStats();
  bool _isLoading = true;
  bool _languageMissing = false;
  PracticeLoadKind _loadKind = PracticeLoadKind.loading;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String _selectedFamily = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadVocabulary();
    _loadWordOfTheDay();
    _loadStats();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadVocabulary() async {
    setState(() {
      _isLoading = true;
      _languageMissing = false;
      _loadKind = PracticeLoadKind.loading;
    });

    final String? language = storedContentLanguage(widget.language);
    if (language == null) {
      if (!mounted) return;
      setState(() {
        _allWords = [];
        _wordFamilies = {};
        _isLoading = false;
        _languageMissing = true;
        _loadKind = PracticeLoadKind.empty;
      });
      return;
    }

    try {
      final online = await practiceIsOnline();
      if (!online) {
        if (!mounted) return;
        setState(() {
          _allWords = [];
          _wordFamilies = {};
          _isLoading = false;
          _loadKind = PracticeLoadKind.offline;
        });
        return;
      }
      final fromApi = await _fetchVocabularyFromApi(language);
      if (!mounted) return;
      setState(() {
        _allWords = fromApi;
        _wordFamilies = _organizeIntoFamilies(_allWords);
        _isLoading = false;
        _loadKind =
            fromApi.isEmpty ? PracticeLoadKind.empty : PracticeLoadKind.ready;
      });
    } catch (e) {
      debugPrint('Error loading vocabulary: $e');
      if (!mounted) return;
      setState(() {
        _allWords = [];
        _wordFamilies = {};
        _isLoading = false;
        _loadKind = PracticeLoadKind.error;
      });
    }
  }

  Future<void> _loadWordOfTheDay() async {
    if (storedContentLanguage(widget.language) == null) {
      return;
    }
    final fromApi = await _fetchWordOfTheDay();
    if (fromApi != null) {
      _wordOfTheDay = fromApi;
      setState(() {});
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final savedDate = prefs.getString('word_of_day_date');
    
    if (savedDate == today && _allWords.isNotEmpty) {
      final wordId = prefs.getString('word_of_day_id');
      _wordOfTheDay = _allWords.firstWhere(
        (w) => w.id == wordId,
        orElse: () => _allWords.first,
      );
    } else {
      // Select new word of the day
      if (_allWords.isNotEmpty) {
        _wordOfTheDay = _allWords[DateTime.now().day % _allWords.length];
        await prefs.setString('word_of_day_id', _wordOfTheDay!.id);
        await prefs.setString('word_of_day_date', today);
      }
    }
    
    setState(() {});
  }

  Future<List<VocabularyWord>> _fetchVocabularyFromApi(String language) async {
    final response = await Dio().get(
      '${ApiContract.baseUrl}/api/content/phrase-cards',
      queryParameters: {
        'language': language,
        'limit': 200,
      },
      options: Options(receiveTimeout: const Duration(seconds: 20)),
    );

    final payload = response.data;
    if (payload is! Map || payload['cards'] is! List) return const [];
    final cards = (payload['cards'] as List)
        .whereType<Map>()
        .map((raw) => Map<String, dynamic>.from(raw))
        .toList();

    return cards
        .map((card) {
          final id = card['card_id']?.toString();
          final word = card['text']?.toString();
          final gloss = card['gloss']?.toString();
          if (id == null || word == null || gloss == null) return null;
          return VocabularyWord(
            id: id,
            word: word,
            translation: gloss,
            pronunciation: card['ipa']?.toString() ?? '',
            imageUrl: null,
            audioUrl: card['audio_native_url']?.toString(),
            family: storedVocabularyFamilyFromTags(card['tags']) ??
                storedVocabularyFamily(card['category']),
            language: language,
          );
        })
        .whereType<VocabularyWord>()
        .toList();
  }

  Future<VocabularyWord?> _fetchWordOfTheDay() async {
    final String? language = storedContentLanguage(widget.language);
    if (language == null) return null;
    try {
      final response = await Dio().get(
        '${ApiContract.baseUrl}/api/content/vocabulary/word-of-day',
        queryParameters: {'language': language},
        options: Options(receiveTimeout: const Duration(seconds: 20)),
      );
      if (response.data is! Map) return null;
      final data = Map<String, dynamic>.from(response.data as Map);
      final id = data['id']?.toString();
      final word = data['word']?.toString();
      final translation = data['translation']?.toString();
      if (id == null || word == null || translation == null) return null;
      return VocabularyWord(
        id: id,
        word: word,
        translation: translation,
        pronunciation: data['pronunciation']?.toString() ?? '',
        imageUrl: null,
        audioUrl: data['audioUrl']?.toString(),
        family: storedVocabularyFamily(data['category']) ??
            storedVocabularyFamilyFromTags(data['tags']),
        language: language,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    _stats = VocabularyStats(
      totalLearned: prefs.getInt('vocab_total_learned') ?? _allWords.length,
      mastered: storedVocabularyStatCount(prefs.getInt('vocab_mastered')),
      inReview: storedVocabularyStatCount(prefs.getInt('vocab_in_review')),
    );
    setState(() {});
  }

  Map<String, WordFamily> _organizeIntoFamilies(List<VocabularyWord> words) {
    final families = <String, WordFamily>{};
    
    for (final word in words) {
      final String? familyId = storedVocabularyFamily(word.family);
      if (familyId == null) {
        continue;
      }
      if (!families.containsKey(familyId)) {
        families[familyId] = WordFamily(
          id: familyId,
          name: _getFamilyName(familyId),
          icon: _getFamilyIcon(familyId),
          words: [],
        );
      }
      families[familyId]!.words.add(word);
    }
    
    return families;
  }

  String _getFamilyName(String familyId) {
    switch (familyId) {
      case 'colors':
        return 'Colors';
      case 'animals':
        return 'Animals';
      case 'food':
        return 'Food';
      case 'family':
        return 'Family';
      case 'numbers':
        return 'Numbers';
      case 'body':
        return 'Body Parts';
      case 'emotions':
        return 'Emotions';
      default:
        return familyId;
    }
  }

  IconData _getFamilyIcon(String familyId) {
    switch (familyId) {
      case 'colors':
        return Icons.palette_rounded;
      case 'animals':
        return Icons.pets_rounded;
      case 'food':
        return Icons.restaurant_rounded;
      case 'family':
        return Icons.family_restroom_rounded;
      case 'numbers':
        return Icons.numbers_rounded;
      case 'body':
        return Icons.accessibility_rounded;
      case 'emotions':
        return Icons.sentiment_satisfied_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Future<void> _playAudio(String? audioUrl, String word) async {
    final resolvedUrl = resolveMediaUrl(audioUrl);
    if (resolvedUrl != null && resolvedUrl.isNotEmpty) {
      try {
        await _audioPlayer.setUrl(resolvedUrl);
        await _audioPlayer.play();
        return;
      } catch (e) {
        debugPrint('Error playing audio: $e');
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10nOf(context).practiceNativeAudioUnavailableWord)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? PolieColors.obsidian : PolieColors.surfaceLight,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              PolieColors.primary,
              PolieColors.primaryDark,
              PolieColors.obsidian,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildStatsBar(context),
              _buildTabBar(context),
              Expanded(
                child: _languageMissing
                    ? Center(
                        child: Text(l10nOf(context).commonStateUnavailable),
                      )
                    : _isLoading || _loadKind != PracticeLoadKind.ready
                    ? PracticeStatusPanel(
                        kind: _isLoading ? PracticeLoadKind.loading : _loadKind,
                        onRetry: _loadVocabulary,
                        retryLabel: l10nOf(context).lessonRetry,
                        emptyTitle: l10nOf(context).practiceVocabEmptyTitle,
                        emptyWhat: l10nOf(context).practiceVocabEmptyWhat,
                        emptyWhy: l10nOf(context).practiceVocabEmptyWhy,
                        emptyNext: l10nOf(context).practiceVocabEmptyNext,
                      )
                    : _buildTabContent(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(PolieSpacing.md),
      child: Row(
        children: [
          Semantics(
            label: 'Go back',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: PolieColors.textPrimary, semanticLabel: 'Back'),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pop();
              },
            ),
          ),
          SizedBox(width: PolieSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vocabulary Builder',
                  style: PolieTypography.h2(context).copyWith(
                    color: PolieColors.textPrimary,
                  ),
                ),
                Text(
                  'Build your word bank',
                  style: PolieTypography.bodySmall(context).copyWith(
                    color: PolieColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1);
  }

  Widget _buildStatsBar(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: PolieSpacing.md),
      padding: EdgeInsets.all(PolieSpacing.md),
      decoration: BoxDecoration(
        color: PolieColors.surfaceContainerLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(PolieRadius.md),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            key: const Key('vocab-stat-total'),
            label: 'Total',
            value: '${_stats.totalLearned}',
            icon: Icons.library_books_rounded,
            color: PolieColors.electricTeal,
          ),
          _StatItem(
            key: const Key('vocab-stat-mastered'),
            label: 'Mastered',
            value: _stats.mastered?.toString(),
            icon: Icons.check_circle_rounded,
            color: PolieColors.success,
          ),
          _StatItem(
            key: const Key('vocab-stat-in-review'),
            label: 'In Review',
            value: _stats.inReview?.toString(),
            icon: Icons.refresh_rounded,
            color: PolieColors.goldEmber,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      color: PolieColors.surfaceContainerLight.withValues(alpha: 0.1),
      child: TabBar(
        controller: _tabController,
        indicatorColor: PolieColors.electricTeal,
        labelColor: PolieColors.textPrimary,
        unselectedLabelColor: PolieColors.textSecondary,
        tabs: [
          Tab(text: 'Word Families', icon: Icon(Icons.category_rounded, size: 20.sp, semanticLabel: 'Word Families')),
          Tab(text: 'Picture Match', icon: Icon(Icons.image_search_rounded, size: 20.sp, semanticLabel: 'Picture Match')),
          Tab(text: 'Visual Cards', icon: Icon(Icons.style_rounded, size: 20.sp, semanticLabel: 'Visual Cards')),
        ],
      ),
    );
  }

  Widget _buildTabContent(BuildContext context) {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildWordFamiliesTab(),
        _buildPictureMatchTab(),
        _buildVisualCardsTab(),
      ],
    );
  }

  Widget _buildWordFamiliesTab() {
    final families = _wordFamilies.values.toList();
    
    return Column(
      children: [
        if (_wordOfTheDay != null) _buildWordOfTheDay(),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(PolieSpacing.md),
            itemCount: families.length,
            itemBuilder: (context, index) {
              final family = families[index];
              return _FamilyCard(
                family: family,
                onTap: () {
                  setState(() {
                    _selectedFamily = family.id;
                  });
                  _tabController.animateTo(2);
                },
              )
                  .animate(delay: (index * 50).ms)
                  .fadeIn(duration: 200.ms)
                  .slideX(begin: 0.1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWordOfTheDay() {
    if (_wordOfTheDay == null) return const SizedBox.shrink();
    
    return Container(
      margin: EdgeInsets.all(PolieSpacing.md),
      padding: EdgeInsets.all(PolieSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [PolieColors.goldEmber, PolieColors.goldEmberLight],
        ),
        borderRadius: BorderRadius.circular(PolieRadius.lg),
        boxShadow: [
          BoxShadow(
            color: PolieColors.goldEmber.withValues(alpha: 0.3),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wb_sunny_rounded, color: Colors.white, size: 24.sp),
              SizedBox(width: PolieSpacing.sm),
              Text(
                'Word of the Day',
                style: PolieTypography.titleLarge(context).copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: PolieSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _wordOfTheDay!.word,
                      style: PolieTypography.h1(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _wordOfTheDay!.pronunciation,
                      style: PolieTypography.body(context).copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    SizedBox(height: PolieSpacing.xs),
                    Text(
                      _wordOfTheDay!.translation,
                      style: PolieTypography.titleMedium(context).copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: 'Play pronunciation of ${_wordOfTheDay!.word}',
                button: true,
                child: IconButton(
                  icon: const Icon(Icons.volume_up_rounded, color: Colors.white, semanticLabel: 'Play audio'),
                  onPressed: () => _playAudio(_wordOfTheDay!.audioUrl, _wordOfTheDay!.word),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPictureMatchTab() {
    final words = _allWords.length >= 4 ? _allWords.take(4).toList() : _allWords;
    if (words.length < 2) {
      return Center(
        child: Text(
          'Add more vocabulary to unlock picture matching.',
          style: PolieTypography.body(context).copyWith(color: PolieColors.textSecondary),
        ),
      );
    }
    final target = words.first;
    final options = [...words]..shuffle();

    return Padding(
      padding: EdgeInsets.all(PolieSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tap the image for "${target.word}"',
            style: PolieTypography.titleMedium(context).copyWith(color: PolieColors.textPrimary),
          ),
          SizedBox(height: PolieSpacing.md),
          Expanded(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: PolieSpacing.md,
                mainAxisSpacing: PolieSpacing.md,
                childAspectRatio: 1,
              ),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PolieRadius.lg),
                    onTap: () {
                      final isCorrect = option.id == target.id;
                      HapticFeedback.mediumImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isCorrect
                                ? 'Correct! "${target.word}" means ${target.translation}.'
                                : 'Not quite. Correct answer: ${target.word}.',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: PolieColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(PolieRadius.lg),
                        border: Border.all(
                          color: PolieColors.textSecondary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (option.imageUrl != null &&
                              option.imageUrl!.startsWith('http'))
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(PolieRadius.lg)),
                                child: CachedNetworkImage(
                                  imageUrl: option.imageUrl!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                  errorWidget: (context, url, error) => Icon(Icons.image_not_supported_outlined, size: 36.sp),
                                ),
                              ),
                            )
                          else
                            Expanded(
                              child: Icon(Icons.image_outlined, size: 48.sp, color: PolieColors.textSecondary),
                            ),
                          Padding(
                            padding: EdgeInsets.all(PolieSpacing.sm),
                            child: Text(
                              option.translation,
                              style: PolieTypography.bodySmall(context),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualCardsTab() {
    final words = _selectedFamily == 'all'
        ? _allWords
        : _wordFamilies[_selectedFamily]?.words ?? _allWords;
    
    return GridView.builder(
      padding: EdgeInsets.all(PolieSpacing.md),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: PolieSpacing.md,
        mainAxisSpacing: PolieSpacing.md,
        childAspectRatio: 0.75,
      ),
      itemCount: words.length,
      itemBuilder: (context, index) {
        final word = words[index];
        return _VocabularyCard(
          word: word,
          onTap: () => _showWordDetail(word),
          onPlayAudio: () => _playAudio(word.audioUrl, word.word),
        )
            .animate(delay: (index * 30).ms)
            .fadeIn(duration: 200.ms)
            .scale(begin: const Offset(0.9, 0.9));
      },
    );
  }

  void _showWordDetail(VocabularyWord word) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _WordDetailSheet(
        word: word,
        onPlayAudio: () => _playAudio(word.audioUrl, word.word),
      ),
    );
  }
}

class VocabularyWord {
  final String id;
  final String word;
  final String translation;
  final String pronunciation;
  final String? imageUrl;
  final String? audioUrl;
  final String? family;
  final String language;

  VocabularyWord({
    required this.id,
    required this.word,
    required this.translation,
    required this.pronunciation,
    this.imageUrl,
    this.audioUrl,
    this.family,
    required this.language,
  });
}

class WordFamily {
  final String id;
  final String name;
  final IconData icon;
  final List<VocabularyWord> words;

  WordFamily({
    required this.id,
    required this.name,
    required this.icon,
    required this.words,
  });
}

class VocabularyStats {
  final int totalLearned;
  final int? mastered;
  final int? inReview;

  VocabularyStats({
    this.totalLearned = 0,
    this.mastered,
    this.inReview,
  });
}

class _StatItem extends StatelessWidget {
  final String label;
  final String? value;
  final IconData icon;
  final Color color;

  const _StatItem({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final String? storedValue = value;
    return Semantics(
      label: storedValue == null ? label : '$label: $storedValue',
      excludeSemantics: true,
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.sp, semanticLabel: label),
          SizedBox(height: PolieSpacing.xs),
          if (storedValue != null)
            Text(
              storedValue,
              style: PolieTypography.h3(context).copyWith(
                color: PolieColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          Text(
            label,
            style: PolieTypography.bodySmall(context).copyWith(
              color: PolieColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilyCard extends StatelessWidget {
  final WordFamily family;
  final VoidCallback onTap;

  const _FamilyCard({
    required this.family,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      margin: EdgeInsets.only(bottom: PolieSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? PolieColors.surfaceContainer : PolieColors.surfaceContainerLight,
        borderRadius: BorderRadius.circular(PolieRadius.lg),
        boxShadow: [
          BoxShadow(
            color: PolieColors.royalAmethyst.withValues(alpha: 0.15),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          label: '${family.name} word family with ${family.words.length} words',
          button: true,
          child: InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              onTap();
            },
            borderRadius: BorderRadius.circular(PolieRadius.lg),
            child: Padding(
            padding: EdgeInsets.all(PolieSpacing.lg),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(PolieSpacing.md),
                  decoration: BoxDecoration(
                    color: PolieColors.royalAmethyst.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(PolieRadius.md),
                  ),
                  child: Icon(
                    family.icon,
                    color: PolieColors.royalAmethyst,
                    size: 32.sp,
                  ),
                ),
                SizedBox(width: PolieSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        family.name,
                        style: PolieTypography.h3(context).copyWith(
                          color: PolieColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: PolieSpacing.xs),
                      Text(
                        '${family.words.length} words',
                        style: PolieTypography.bodySmall(context).copyWith(
                          color: PolieColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  excludeSemantics: true,
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16.sp,
                    color: PolieColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _VocabularyCard extends StatelessWidget {
  final VocabularyWord word;
  final VoidCallback onTap;
  final VoidCallback onPlayAudio;

  const _VocabularyCard({
    required this.word,
    required this.onTap,
    required this.onPlayAudio,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? PolieColors.surfaceContainer : PolieColors.surfaceContainerLight,
        borderRadius: BorderRadius.circular(PolieRadius.lg),
        boxShadow: [
          BoxShadow(
            color: PolieColors.royalAmethyst.withValues(alpha: 0.15),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          label: 'Vocabulary card: ${word.word} means ${word.translation}',
          button: true,
          child: InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              onTap();
            },
            borderRadius: BorderRadius.circular(PolieRadius.lg),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: PolieColors.royalAmethyst.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(PolieRadius.lg)),
                  ),
                  child: word.imageUrl != null && word.imageUrl!.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: word.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.image_outlined,
                            size: 48.sp,
                            color: PolieColors.textSecondary,
                          ),
                        )
                      : Icon(
                          Icons.image_outlined,
                          size: 48.sp,
                          color: PolieColors.textSecondary,
                        ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(PolieSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            word.word,
                            style: PolieTypography.h3(context).copyWith(
                              color: PolieColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Semantics(
                          label: 'Play pronunciation',
                          button: true,
                          child: IconButton(
                            icon: Icon(Icons.volume_up_rounded, size: 18.sp, semanticLabel: 'Play audio'),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              onPlayAudio();
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      word.translation,
                      style: PolieTypography.body(context).copyWith(
                        color: PolieColors.textSecondary,
                      ),
                    ),
                  ],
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

class _WordDetailSheet extends StatelessWidget {
  final VocabularyWord word;
  final VoidCallback onPlayAudio;

  const _WordDetailSheet({
    required this.word,
    required this.onPlayAudio,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(PolieSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? PolieColors.surfaceContainer : PolieColors.surfaceContainerLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(PolieRadius.xl)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: PolieSpacing.md),
              decoration: BoxDecoration(
                color: PolieColors.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          if (word.imageUrl != null && word.imageUrl!.startsWith('http'))
            Container(
              height: 200.h,
              width: double.infinity,
              margin: EdgeInsets.only(bottom: PolieSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PolieRadius.md),
              ),
              child: CachedNetworkImage(
                imageUrl: word.imageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorWidget: (context, url, error) => Icon(
                  Icons.image_not_supported_outlined,
                  size: 48.sp,
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.word,
                      style: PolieTypography.h1(context).copyWith(
                        color: PolieColors.textPrimary,
                      ),
                    ),
                    Text(
                      word.pronunciation,
                      style: PolieTypography.body(context).copyWith(
                        color: PolieColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: 'Play pronunciation of ${word.word}',
                button: true,
                child: IconButton(
                  icon: Icon(Icons.volume_up_rounded, size: 32.sp, semanticLabel: 'Play audio'),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    onPlayAudio();
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: PolieSpacing.md),
          Text(
            'Translation',
            style: PolieTypography.titleMedium(context),
          ),
          SizedBox(height: PolieSpacing.xs),
          Text(
            word.translation,
            style: PolieTypography.bodyLarge(context),
          ),
        ],
      ),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/widgets/portrait_video_player.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Enhanced Features for Cultural Magazine
/// Polie Translation, Cultural Context, Vocabulary Extraction, Share/Favorite, Progress Tracking, Related Articles

class MagazineEnhancedFeatures {
  /// Returns a reviewed translation already stored on the article, if any.
  static Future<Map<String, dynamic>?> getPolieTranslation(
    String articleId,
    String language, {
    String? articleContent,
  }) async {
    return null;
  }

  /// Cultural context comes from reviewed article fields only.
  static Future<Map<String, dynamic>?> getCulturalContext(
    String articleId,
    String topic, {
    required WidgetRef ref,
    String? language,
    String userLevel = 'A1',
  }) async {
    return null;
  }

  /// Vocabulary comes from reviewed article fields only. No client AI extraction.
  static Future<List<Map<String, dynamic>>> extractVocabulary(
    String articleId,
    String content, {
    required WidgetRef ref,
    String? language,
  }) async {
    return const [];
  }

  /// Toggle favorite article
  static Future<bool> toggleFavorite(String articleId, bool isFavorite) async {
    try {
      final response = await ApiService.post(
        '/culture-magazine/$articleId/favorite',
        data: {'isFavorite': !isFavorite},
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Share article
  static Future<void> shareArticle(String articleId, String title) async {
    // Use share_plus package in production
    // await Share.share('Check out this article: $title\n$url');
  }

  /// Track reading progress
  static Future<void> trackProgress(
    String articleId,
    double progress,
  ) async {
    try {
      await ApiService.post(
        '/culture-magazine/$articleId/progress',
        data: {'progress': progress},
      );
    } catch (e) {
      // Silent fail
    }
  }

  /// Get related articles
  static Future<List<Map<String, dynamic>>> getRelatedArticles(
    String articleId,
    String category,
  ) async {
    try {
      final response = await ApiService.get(
        '/culture-magazine',
        queryParameters: {
          'category': category,
          'limit': 5,
          'exclude': articleId,
        },
      );

      if (response.statusCode == 200 && response.data['data'] != null) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
    } catch (e) {
      return [];
    }
    return [];
  }
}

List<String> _readMagazineStringList(Map<String, dynamic> article, List<String> keys) {
  for (final k in keys) {
    final v = article[k];
    if (v is List) {
      return v.map((e) => e.toString()).where((s) => s.trim().isNotEmpty).toList();
    }
  }
  return const [];
}

int? _readMagazineReadingMinutes(Map<String, dynamic> article) {
  final v = article['reading_time_minutes'] ?? article['readingTimeMinutes'];
  if (v is num) return v.round();
  return int.tryParse(v?.toString() ?? '');
}

String? _readMagazineSingleField(Map<String, dynamic> article, List<String> keys) {
  for (final k in keys) {
    final v = article[k];
    if (v != null && v.toString().trim().isNotEmpty) return v.toString().trim();
  }
  return null;
}

/// Reading time, highlights, related topics, and license/attribution from scraper fields.
class _MagazineArticleStructuredSections extends StatelessWidget {
  const _MagazineArticleStructuredSections({required this.article});

  final Map<String, dynamic> article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();

    final minutes = _readMagazineReadingMinutes(article);
    final highlights = _readMagazineStringList(
      article,
      const ['highlights', 'key_takeaways', 'keyTakeaways'],
    );
    final topics = _readMagazineStringList(
      article,
      const ['related_topics', 'relatedTopics'],
    );
    final attribution = _readMagazineSingleField(
      article,
      const ['attribution', 'source', 'credit'],
    );
    final license = _readMagazineSingleField(
      article,
      const ['license', 'licence'],
    );

    final hasReading = minutes != null && minutes > 0;
    if (!hasReading &&
        highlights.isEmpty &&
        topics.isEmpty &&
        attribution == null &&
        license == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasReading) ...[
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 18.sp, color: ModernGriotColors.primary),
              SizedBox(width: PanAfricanSpacing.xs),
              Text(
                l10n.magazineReadingTime(minutes),
                style: PanAfricanTypography.labelLarge(context).copyWith(
                  color: ModernGriotColors.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: PanAfricanSpacing.md),
        ],
        if (highlights.isNotEmpty) ...[
          Text(
            l10n.magazineKeyTakeaways,
            style: PanAfricanTypography.titleMedium(context),
          ),
          SizedBox(height: PanAfricanSpacing.sm),
          ...highlights.map(
            (h) => Padding(
              padding: EdgeInsets.only(bottom: PanAfricanSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${String.fromCharCode(0x2022)} ',
                    style: PanAfricanTypography.bodyLarge(context),
                  ),
                  Expanded(
                    child: Text(h, style: PanAfricanTypography.bodyMedium(context)),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: PanAfricanSpacing.md),
        ],
        if (topics.isNotEmpty) ...[
          Text(
            l10n.magazineRelatedTopics,
            style: PanAfricanTypography.titleMedium(context),
          ),
          SizedBox(height: PanAfricanSpacing.sm),
          Wrap(
            spacing: PanAfricanSpacing.xs,
            runSpacing: PanAfricanSpacing.xs,
            children: topics
                .map(
                  (t) => Chip(
                    label: Text(t, style: PanAfricanTypography.labelMedium(context)),
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
          SizedBox(height: PanAfricanSpacing.md),
        ],
        if (attribution != null || license != null)
          Card(
            color: Theme.of(context).brightness == Brightness.dark
                ? PanAfricanColors.cardDark
                : PanAfricanColors.cardLight,
            child: Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.magazineSourceAndLicense,
                    style: PanAfricanTypography.titleSmall(context),
                  ),
                  if (attribution != null) ...[
                    SizedBox(height: PanAfricanSpacing.sm),
                    Text(attribution, style: PanAfricanTypography.bodySmall(context)),
                  ],
                  if (license != null) ...[
                    SizedBox(height: PanAfricanSpacing.sm),
                    Text(license, style: PanAfricanTypography.bodySmall(context)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Returns a stored magazine language, or an empty string when it is missing or blank.
String storedMagazineUserLanguage(String? value) {
  if (value == null) return '';
  return value.trim();
}

/// Widget for Article Detail with Enhanced Features
class ArticleDetailEnhanced extends HookConsumerWidget {
  final Map<String, dynamic> article;
  final String? translatedTitle;
  final String? translatedExcerpt;
  final bool showTranslation;
  final String? userLanguage;

  const ArticleDetailEnhanced({
    super.key,
    required this.article,
    this.translatedTitle,
    this.translatedExcerpt,
    this.showTranslation = false,
    this.userLanguage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showTranslationState = useState(showTranslation);
    final showVocabulary = useState(false);
    final showCulturalContext = useState(false);
    final isFavorite = useState(article['isFavorite'] ?? false);
    final readingProgress = useState(0.0);
    final relatedArticles = useState<List<Map<String, dynamic>>>([]);
    final vocabulary = useState<List<Map<String, dynamic>>>([]);
    final culturalContext = useState<Map<String, dynamic>?>(null);
    final isTranslating = useState(false);
    final contentTranslation = useState<String?>(null);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final storedTitle =
        _readMagazineSingleField(article, const ['title']) ?? '';
    final storedUserLanguage = storedMagazineUserLanguage(userLanguage);

    useEffect(() {
      // Load related articles
      MagazineEnhancedFeatures.getRelatedArticles(
        article['_id'] ?? '',
        article['category'] ?? '',
      ).then((articles) {
        relatedArticles.value = articles;
      });

      // Extract vocabulary using Groq provider
      final rawVocab = article['vocabulary'];
      if (rawVocab is List) {
        vocabulary.value = rawVocab
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
      final reviewedContext = article['cultural_context'] ?? article['culturalContext'];
      if (reviewedContext is Map) {
        culturalContext.value = Map<String, dynamic>.from(reviewedContext);
      } else if (reviewedContext is String && reviewedContext.trim().isNotEmpty) {
        culturalContext.value = {'explanation': reviewedContext};
      }

      return null;
    }, []);

    return Scaffold(
      appBar: AppBar(
        title: Text(storedTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              isFavorite.value ? Icons.favorite : Icons.favorite_border,
              color: isFavorite.value ? context.panError : null,
            ),
            onPressed: () async {
              final success = await MagazineEnhancedFeatures.toggleFavorite(
                article['_id'] ?? '',
                isFavorite.value,
              );
              if (success) {
                isFavorite.value = !isFavorite.value;
                HapticFeedback.mediumImpact();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              MagazineEnhancedFeatures.shareArticle(
                article['_id'] ?? '',
                storedTitle,
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? PanAfricanGradients.darkSurface
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    PanAfricanColors.surfaceLight,
                    PanAfricanColors.surfaceContainerLight,
                  ],
                ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(PanAfricanSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MagazineArticleRichMedia(article: article),
              _MagazineArticleStructuredSections(article: article),
              SizedBox(height: PanAfricanSpacing.md),
              // Article Content
              Text(
                showTranslationState.value && contentTranslation.value != null
                    ? contentTranslation.value!
                    : article['content'] ?? article['excerpt'] ?? '',
                style: PanAfricanTypography.bodyLarge(context),
              ),
              SizedBox(height: PanAfricanSpacing.lg),

              // Translation Toggle
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isTranslating.value ? null : () async {
                        if (!showTranslationState.value && contentTranslation.value == null) {
                          final reviewed = article['content_translated']?.toString() ??
                              article['translation']?.toString();
                          if (reviewed == null || reviewed.trim().isEmpty) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10nOf(context).magazineNoReviewedTranslation,
                                  ),
                                ),
                              );
                            }
                            return;
                          }
                          contentTranslation.value = reviewed;
                        }
                        showTranslationState.value = !showTranslationState.value;
                      },
                      icon: isTranslating.value 
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.onPrimary),
                            )
                          : const Icon(Icons.translate),
                      label: Text(
                        showTranslationState.value
                            ? 'Show Original'
                            : (storedUserLanguage.isEmpty
                                ? 'Translate'
                                : 'Translate to $storedUserLanguage'),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ModernGriotColors.primary,
                        foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: PanAfricanSpacing.sm),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => showVocabulary.value = !showVocabulary.value,
                      icon: const Icon(Icons.book),
                      label: const Text('Vocabulary'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.panSecondary,
                        foregroundColor: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: PanAfricanSpacing.lg),

              // Vocabulary Drawer
              if (showVocabulary.value && vocabulary.value.isNotEmpty)
                _buildVocabularySection(context, vocabulary.value, isDark),

              // Cultural Context
              if (showCulturalContext.value && culturalContext.value != null)
                _buildCulturalContextSection(context, culturalContext.value!, isDark),

              // Reading Progress
              _buildProgressSection(context, readingProgress.value, isDark),

              // Related Articles
              if (relatedArticles.value.isNotEmpty)
                _buildRelatedArticlesSection(
                  context,
                  relatedArticles.value,
                  isDark,
                  storedUserLanguage,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVocabularySection(
    BuildContext context,
    List<Map<String, dynamic>> vocab,
    bool isDark,
  ) {
    return Card(
      color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      child: ExpansionTile(
        title: Text('Vocabulary (${vocab.length})'),
        children: [
          Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Column(
              children: vocab.map((v) {
                return ListTile(
                  title: Text(v['word'] ?? ''),
                  subtitle: Text(v['meaning'] ?? ''),
                  trailing: v['example'] != null
                      ? IconButton(
                          icon: const Icon(Icons.info_outline),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Example'),
                                content: Text(v['example']),
                              ),
                            );
                          },
                        )
                      : null,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCulturalContextSection(
    BuildContext context,
    Map<String, dynamic> contextData,
    bool isDark,
  ) {
    return Card(
      color: ModernGriotColors.primaryContainer.withValues(alpha: 0.3),
      child: ListTile(
        leading: const Icon(Icons.public, color: ModernGriotColors.primary),
        title: const Text('Cultural Context'),
        subtitle: Text(contextData['explanation'] ?? ''),
        trailing: Icon(Icons.arrow_forward_ios, size: 16.sp),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Cultural Context'),
              content: SingleChildScrollView(
                child: Text(contextData['explanation'] ?? ''),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressSection(
    BuildContext context,
    double progress,
    bool isDark,
  ) {
    return Card(
      color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reading Progress',
              style: PanAfricanTypography.titleMedium(context),
            ),
            SizedBox(height: PanAfricanSpacing.sm),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: PanAfricanColors.neutralLight,
              valueColor: const AlwaysStoppedAnimation<Color>(ModernGriotColors.primary),
            ),
            SizedBox(height: PanAfricanSpacing.xs),
            Text(
              '${(progress * 100).toInt()}% complete',
              style: PanAfricanTypography.bodySmall(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedArticlesSection(
    BuildContext context,
    List<Map<String, dynamic>> articles,
    bool isDark,
    String storedUserLanguage,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Related Articles',
          style: PanAfricanTypography.titleLarge(context),
        ),
        SizedBox(height: PanAfricanSpacing.md),
        ...articles.map((article) {
          return Card(
            margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
            color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
            child: ListTile(
              leading: const Icon(Icons.article),
              title: Text(article['title'] ?? ''),
              subtitle: Text(article['excerpt'] ?? ''),
              trailing: Icon(Icons.arrow_forward_ios, size: 16.sp),
              onTap: () {
                Navigator.push(
                  context,
                  SmoothPageRoute(
                    child: ArticleDetailEnhanced(
                      article: article,
                      userLanguage: storedUserLanguage,
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }
}

/// Featured image, gallery, Wikimedia video, and audio for rich magazine articles.
class _MagazineArticleRichMedia extends StatelessWidget {
  const _MagazineArticleRichMedia({required this.article});

  final Map<String, dynamic> article;

  @override
  Widget build(BuildContext context) {
    final featured = article['featured_image'] as String?;
    final rawImages = article['images'];
    final images = <String>[];
    if (rawImages is List) {
      for (final e in rawImages) {
        final s = e.toString();
        if (s.startsWith('http')) images.add(s);
      }
    }
    if (featured != null && featured.startsWith('http')) {
      images.removeWhere((u) => u == featured);
    }
    final videoUrl = article['video_url'] ?? article['videoUrl'];
    final audioUrl = article['audio_url'] ?? article['audioUrl'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (featured != null && featured.startsWith('http')) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: featured,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              errorWidget: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          SizedBox(height: PanAfricanSpacing.md),
        ],
        if (images.isNotEmpty) ...[
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, __) => SizedBox(width: PanAfricanSpacing.sm),
              itemBuilder: (ctx, i) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: images[i],
                  width: 140,
                  height: 110,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          SizedBox(height: PanAfricanSpacing.md),
        ],
        if (videoUrl is String && videoUrl.startsWith('http')) ...[
          PortraitPlayerPage(videoUrl: videoUrl),
          SizedBox(height: PanAfricanSpacing.md),
        ],
        if (audioUrl is String && audioUrl.startsWith('http')) _ArticleInlineAudio(url: audioUrl),
      ],
    );
  }
}

class _ArticleInlineAudio extends StatefulWidget {
  const _ArticleInlineAudio({required this.url});

  final String url;

  @override
  State<_ArticleInlineAudio> createState() => _ArticleInlineAudioState();
}

class _ArticleInlineAudioState extends State<_ArticleInlineAudio> {
  late final AudioPlayer _player = AudioPlayer();
  bool _loading = false;
  bool _playing = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      if (_playing) {
        await _player.stop();
        setState(() => _playing = false);
      } else {
        await _player.setUrl(widget.url);
        await _player.play();
        setState(() => _playing = true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not play this audio clip.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.audiotrack_rounded, color: ModernGriotColors.primary),
          SizedBox(width: PanAfricanSpacing.sm),
          Expanded(
            child: Text(
              'Related audio (open license)',
              style: PanAfricanTypography.labelLarge(context),
            ),
          ),
          IconButton(
            tooltip: _playing ? 'Stop' : 'Play',
            onPressed: _toggle,
            icon: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(_playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
          ),
        ],
      ),
    );
  }
}


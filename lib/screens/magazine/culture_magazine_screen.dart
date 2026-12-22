import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/culture_content_model.dart';
import 'package:lingafriq/services/culture_magazine_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/error_boundary.dart';
import 'package:lingafriq/screens/loading/dynamic_loading_screen.dart';
import 'package:lingafriq/design/tokens.g.dart';

class CultureMagazineScreen extends ConsumerStatefulWidget {
  const CultureMagazineScreen({super.key});

  @override
  ConsumerState<CultureMagazineScreen> createState() => _CultureMagazineScreenState();
}

class _CultureMagazineScreenState extends ConsumerState<CultureMagazineScreen> {
  // ignore: unused_field
  String _selectedCategory = 'All';

  static const int _articlesPageSize = 40;

  List<CultureContent> _allArticles = [];
  bool _isLoading = true;
  String? _errorMessage;
  late CultureMagazineService _cultureService;

  @override
  void initState() {
    super.initState();
    _cultureService = CultureMagazineService(ref);
    _loadArticles();
  }

  /// Loads published articles from the API. Missing content stays empty.
  Future<void> _loadArticles() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final merged = await _fetchPublishedPagesFromApi();
      if (!mounted) return;
      setState(() {
        _allArticles = merged;
        _isLoading = false;
      });
    } catch (e, st) {
      logError(
        'Culture magazine API load failed',
        tag: 'culture_magazine',
        error: e,
        stackTrace: st,
      );
      if (!mounted) return;
      setState(() {
        _allArticles = [];
        _isLoading = false;
        _errorMessage = l10nOf(context).magazineLoadFailed;
      });
    }
  }

  Future<List<CultureContent>> _fetchPublishedPagesFromApi() async {
    final merged = <CultureContent>[];
    final seenIds = <String>{};
    var page = 1;
    for (;;) {
      final batch = await _cultureService.getArticles(
        page: page,
        limit: _articlesPageSize,
      );
      if (batch.isEmpty) break;
      for (final a in batch) {
        if (seenIds.add(a.id)) merged.add(a);
      }
      if (batch.length < _articlesPageSize) break;
      page++;
    }
    return merged;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ErrorBoundary(
      errorMessage: l10nOf(context).magazineLoadFailed,
      onRetry: _loadArticles,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final isDark = context.isDarkMode;
    
    // Show loading indicator
    if (_isLoading) {
      return const DynamicLoadingScreen();
    }
    
    if (!_isLoading && _errorMessage == null && _allArticles.isEmpty) {
      return Scaffold(
        backgroundColor: isDark ? LingAfriqTokens.hexFF102216 : LingAfriqTokens.hexFFF6F8F6,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l10nOf(context).magazineNoReviewedArticles),
              SizedBox(height: 16.h),
              FilledButton(
                onPressed: _loadArticles,
                child: Text(l10nOf(context).shellRetry),
              ),
            ],
          ),
        ),
      );
    }

    // Show error message
    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: isDark ? LingAfriqTokens.hexFF102216 : LingAfriqTokens.hexFFF6F8F6,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 16.sp,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              FilledButton(
                onPressed: _loadArticles,
                child: Text(l10nOf(context).shellRetry),
              ),
            ],
          ),
        ),
      );
    }
    
    // Use API data
    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
      body: Stack(
        children: [
          // Gradient Header
          Container(
            height: 25.h,
            decoration: BoxDecoration(
              gradient: PanAfricanGradients.sunset,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              boxShadow: PanAfricanShadows.lg,
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(PanAfricanSpacing.md),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(PanAfricanIcons.back, color: Theme.of(context).colorScheme.onPrimary),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            Navigator.of(context).pop();
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.2),
                            shape: const CircleBorder(),
                          ),
                        ),
                        IconButton(
                          icon: Icon(PanAfricanIcons.menu, color: Theme.of(context).colorScheme.onPrimary),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            Scaffold.of(context).openDrawer();
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.2),
                            shape: const CircleBorder(),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: PanAfricanSpacing.sm),
                    Icon(
                      PanAfricanIcons.magazine,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: 64.sp,
                    ),
                    SizedBox(height: PanAfricanSpacing.xs),
                    Text(
                      'Cultural Magazines',
                      style: PanAfricanTypography.headlineMedium(context, color: Theme.of(context).colorScheme.onPrimary),
                    ),
                    SizedBox(height: PanAfricanSpacing.xxs),
                    Text(
                      'Explore African culture & heritage',
                      style: PanAfricanTypography.bodyMedium(context, color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.9)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content
          Positioned(
            top: 22.h,
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              children: [
                // Category Cards
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(4.w),
                    child: Column(
                      children: [
                        _CategoryCard(
                          id: 'music',
                          name: 'Music',
                          icon: Icons.music_note_rounded,
                          gradient: const LinearGradient(
                            colors: [LingAfriqTokens.hexFFCE1126, LingAfriqTokens.hexFFFF6B35],
                          ),
                          articles: _allArticles.where((a) => a.type == ContentType.music).length,
                          onTap: () {
                            setState(() => _selectedCategory = 'Music');
                          },
                          isDark: isDark,
                        ),
                        SizedBox(height: 2.h),
                        _CategoryCard(
                          id: 'stories',
                          name: 'Stories',
                          icon: Icons.menu_book_rounded,
                          gradient: const LinearGradient(
                            colors: [LingAfriqTokens.hexFF007A3D, LingAfriqTokens.hexFF00A8E8],
                          ),
                          articles: _allArticles.where((a) => a.type == ContentType.story || a.type == ContentType.lore).length,
                          onTap: () {
                            setState(() => _selectedCategory = 'Stories');
                          },
                          isDark: isDark,
                        ),
                        SizedBox(height: 2.h),
                        _CategoryCard(
                          id: 'articles',
                          name: 'Articles',
                          icon: Icons.newspaper_rounded,
                          gradient: const LinearGradient(
                            colors: [LingAfriqTokens.hexFFFCD116, LingAfriqTokens.hexFFFF6B35],
                          ),
                          articles: _allArticles.where((a) => a.type == ContentType.article).length,
                          onTap: () {
                            setState(() => _selectedCategory = 'Articles');
                          },
                          isDark: isDark,
                        ),
                        SizedBox(height: 2.h),
                        _CategoryCard(
                          id: 'history',
                          name: 'History',
                          icon: Icons.public_rounded,
                          gradient: const LinearGradient(
                            colors: [LingAfriqTokens.hexFF7B2CBF, LingAfriqTokens.hexFFCE1126],
                          ),
                          articles: _allArticles.where((a) => a.type == ContentType.lore).length,
                          onTap: () {
                            setState(() => _selectedCategory = 'History');
                          },
                          isDark: isDark,
                        ),
                        SizedBox(height: 2.h),
                        _CategoryCard(
                          id: 'festivals',
                          name: 'Festivals',
                          icon: Icons.celebration_rounded,
                          gradient: const LinearGradient(
                            colors: [LingAfriqTokens.hexFFFF6B35, LingAfriqTokens.hexFF7B2CBF],
                          ),
                          articles: _allArticles.where((a) => a.type == ContentType.festival).length,
                          onTap: () {
                            setState(() => _selectedCategory = 'Festivals');
                          },
                          isDark: isDark,
                        ),
                        SizedBox(height: 2.h),
                        _CategoryCard(
                          id: 'recipes',
                          name: 'Recipes',
                          icon: Icons.restaurant_rounded,
                          gradient: const LinearGradient(
                            colors: [LingAfriqTokens.hexFF00A8E8, LingAfriqTokens.hexFF007A3D],
                          ),
                          articles: _allArticles.where((a) => a.type == ContentType.recipe).length,
                          onTap: () {
                            setState(() => _selectedCategory = 'Recipes');
                          },
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

class _CategoryCard extends StatelessWidget {
  final String id;
  final String name;
  final IconData icon;
  final Gradient gradient;
  final int articles;
  final VoidCallback onTap;
  final bool isDark;
  
  const _CategoryCard({
    required this.id,
    required this.name,
    required this.icon,
    required this.gradient,
    required this.articles,
    required this.onTap,
    required this.isDark,
  });
  
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: PanAfricanRadius.xlBR,
        child: Container(
          padding: EdgeInsets.all(PanAfricanSpacing.lg),
          decoration: BoxDecoration(
            color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
            borderRadius: PanAfricanRadius.xlBR,
            boxShadow: PanAfricanShadows.sm,
            border: Border.all(
              color: isDark ? PanAfricanColors.borderDark : Colors.transparent,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: 0.05,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: PanAfricanRadius.xlBR,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: PanAfricanRadius.lgBR,
                      boxShadow: PanAfricanShadows.sm,
                    ),
                    child: Icon(icon, color: Theme.of(context).colorScheme.onPrimary, size: 32.sp),
                  ),
                  SizedBox(width: PanAfricanSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: PanAfricanTypography.titleMedium(context),
                        ),
                        SizedBox(height: PanAfricanSpacing.xxs),
                        Text(
                          '$articles articles',
                          style: PanAfricanTypography.bodySmall(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


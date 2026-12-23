import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/services/user_generated_content_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/integration_helpers.dart';
import 'package:lingafriq/screens/ugc/create_lesson_screen.dart';
import 'package:lingafriq/screens/ugc/create_quiz_screen.dart';
import 'package:lingafriq/screens/ugc/create_story_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Hub screen for User-Generated Content
class UGCHubScreen extends ConsumerStatefulWidget {
  const UGCHubScreen({super.key});

  @override
  ConsumerState<UGCHubScreen> createState() => _UGCHubScreenState();
}

class _UGCHubScreenState extends ConsumerState<UGCHubScreen> {
  late Future<List<Map<String, dynamic>>> _contentFuture;

  @override
  void initState() {
    super.initState();
    _contentFuture = _loadContent();
  }

  Future<List<Map<String, dynamic>>> _loadContent() {
    return ref.read(userGeneratedContentServiceProvider).getUserContent();
  }

  void _reloadContent() {
    setState(() {
      _contentFuture = _loadContent();
    });
  }

  bool _isStoredCreateResult(Object? result) {
    return storedCreatedUgcItem(result) != null;
  }

  Future<void> _openCreateScreen({
    required Widget destination,
    required String successLabel,
  }) async {
    HapticFeedback.lightImpact();
    final result = await safeNavigate(
      context: context,
      destination: destination,
    );
    if (!mounted) return;
    if (_isStoredCreateResult(result)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            successLabel,
            style: PanAfricanTypography.bodyMedium(
              context,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          backgroundColor: context.panSuccess,
        ),
      );
      _reloadContent();
    }
  }

  Future<void> _shareItem(Map<String, dynamic> item) async {
    HapticFeedback.lightImpact();
    final contentId = storedUgcId(item);
    final contentType = storedUgcType(item);
    if (contentId == null || contentType == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not share content',
            style: PanAfricanTypography.bodyMedium(
              context,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          backgroundColor: context.panError,
        ),
      );
      return;
    }

    final ugcService = ref.read(userGeneratedContentServiceProvider);
    final shared = await ugcService.shareContent(
      contentId: contentId,
      contentType: contentType,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          shared ? 'Content shared!' : 'Could not share content',
          style: PanAfricanTypography.bodyMedium(
            context,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        backgroundColor: shared ? context.panSuccess : context.panError,
      ),
    );
  }

  Widget _buildLoadError(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Could not load content',
          style: PanAfricanTypography.bodyMedium(
            context,
            color: isDark
                ? PanAfricanColors.textSecondaryDark
                : PanAfricanColors.textSecondaryLight,
          ),
        ),
        SizedBox(height: PanAfricanSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _reloadContent,
            child: const Text('Retry'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
      appBar: AppBar(
        title: Text('Create Content', style: PanAfricanTypography.titleLarge(context)),
        backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimaryLight,
        leading: Semantics(
          label: 'Go back',
          button: true,
          child: IconButton(
            icon: const Icon(PanAfricanIcons.back, semanticLabel: 'Back'),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Share Your Knowledge',
              style: PanAfricanTypography.headlineMedium(context),
            ),
            SizedBox(height: PanAfricanSpacing.xs),
            Text(
              'Create and share lessons, quizzes, and stories with the community',
              style: PanAfricanTypography.bodyMedium(context, color: isDark ? PanAfricanColors.textSecondaryDark : PanAfricanColors.textSecondaryLight),
            ),
            SizedBox(height: PanAfricanSpacing.lg),

            Semantics(
              label: 'Create lesson',
              button: true,
              child: _ContentTypeCard(
                title: 'Create Lesson',
                description: 'Share your knowledge by creating a lesson',
                icon: PanAfricanIcons.lesson,
                color: PanAfricanColors.kenteBlue,
                onTap: () => _openCreateScreen(
                  destination: const CreateLessonScreen(),
                  successLabel: 'Lesson created!',
                ),
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),

            Semantics(
              label: 'Create quiz',
              button: true,
              child: _ContentTypeCard(
                title: 'Create Quiz',
                description: 'Test knowledge with interactive quizzes',
                icon: PanAfricanIcons.quiz,
                color: PanAfricanColors.ankaraPurple,
                onTap: () => _openCreateScreen(
                  destination: const CreateQuizScreen(),
                  successLabel: 'Quiz created!',
                ),
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),

            Semantics(
              label: 'Create story',
              button: true,
              child: _ContentTypeCard(
                title: 'Create Story',
                description: 'Share cultural stories and narratives',
                icon: PanAfricanIcons.book,
                color: context.panTertiary,
                onTap: () => _openCreateScreen(
                  destination: const CreateStoryScreen(),
                  successLabel: 'Story created!',
                ),
              ),
            ),
            SizedBox(height: PanAfricanSpacing.lg),

            Text(
              'My Content',
              style: PanAfricanTypography.titleLarge(context),
            ),
            SizedBox(height: PanAfricanSpacing.md),

            FutureBuilder<List<Map<String, dynamic>>>(
              future: _contentFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: ModernGriotColors.primary));
                }

                if (snapshot.hasError) {
                  return _buildLoadError(isDark);
                }

                final content = snapshot.data;
                if (content == null) {
                  return _buildLoadError(isDark);
                }

                final visible = content
                    .where((item) => storedUgcTitle(item) != null)
                    .toList();

                if (visible.isEmpty) {
                  return Container(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    decoration: BoxDecoration(
                      color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                      borderRadius: PanAfricanRadius.lgBR,
                      boxShadow: PanAfricanShadows.sm,
                    ),
                    child: Text(
                      'No content created yet. Start creating!',
                      style: PanAfricanTypography.bodyMedium(context, color: isDark ? PanAfricanColors.textSecondaryDark : PanAfricanColors.textSecondaryLight),
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return Column(
                  children: visible.map((item) {
                    final title = storedUgcTitle(item)!;
                    final type = storedUgcType(item);
                    return Container(
                      margin: EdgeInsets.only(bottom: PanAfricanSpacing.xs),
                      decoration: BoxDecoration(
                        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                        borderRadius: PanAfricanRadius.lgBR,
                        boxShadow: PanAfricanShadows.sm,
                      ),
                      child: ListTile(
                        title: Text(title, style: PanAfricanTypography.titleMedium(context)),
                        subtitle: type == null
                            ? null
                            : Text(type, style: PanAfricanTypography.bodySmall(context)),
                        trailing: Semantics(
                          label: 'Share content',
                          button: true,
                          child: IconButton(
                            icon: const Icon(Icons.share, semanticLabel: 'Share'),
                            onPressed: () => _shareItem(item),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentTypeCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ContentTypeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: PanAfricanRadius.lgBR,
          child: Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(PanAfricanSpacing.sm),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: PanAfricanRadius.mdBR,
                  ),
                  child: Icon(icon, color: color, size: 32.sp),
                ),
                SizedBox(width: PanAfricanSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: PanAfricanTypography.titleMedium(context),
                      ),
                      SizedBox(height: PanAfricanSpacing.xxs),
                      Text(
                        description,
                        style: PanAfricanTypography.bodySmall(context),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: isDark ? PanAfricanColors.textSecondaryDark : PanAfricanColors.textSecondaryLight,
                  size: 20.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

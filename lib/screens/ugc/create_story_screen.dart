import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/ugc/ugc_enhanced_rules.dart';
import 'package:lingafriq/screens/ugc/ugc_quality_badges_widget.dart';
import 'package:lingafriq/services/user_generated_content_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/integration_helpers.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Screen for creating user-generated stories
class CreateStoryScreen extends HookConsumerWidget {
  const CreateStoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titleController = useTextEditingController();
    final storyController = useTextEditingController();
    final themeController = useTextEditingController();
    final vocabController = useTextEditingController();
    final selectedLanguage = useState<String?>(null);
    final languageReady = useState(false);
    final languageUnavailable = useState(false);
    final languageReloadToken = useState(0);
    final isSubmitting = useState(false);
    final qualityBadges = useState<List<String>>(const <String>[]);
    
    final languages = kUgcCreateLanguages;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    useEffect(() {
      languageReady.value = false;
      languageUnavailable.value = false;
      try {
        selectedLanguage.value = resolveStoredUgcLearnerLanguage(
          profileLanguage: ref.read(userProvider)?.learningLanguage,
          prefs: ref.read(sharedPreferencesProvider).prefs,
        );
        languageReady.value = true;
      } catch (_) {
        languageUnavailable.value = true;
      }
      return null;
    }, [languageReloadToken.value]);

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
      appBar: AppBar(
        title: Text('Create Story', style: PanAfricanTypography.titleLarge(context)),
        backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimaryLight,
        leading: IconButton(
          icon: const Icon(PanAfricanIcons.back),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: languageUnavailable.value
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(PanAfricanSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Unavailable',
                      style: PanAfricanTypography.titleMedium(context),
                    ),
                    SizedBox(height: PanAfricanSpacing.sm),
                    TextButton(
                      onPressed: () {
                        languageReloadToken.value = languageReloadToken.value + 1;
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : !languageReady.value
              ? const Center(child: CircularProgressIndicator(color: ModernGriotColors.primary))
              : SingleChildScrollView(
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Language Selection
            DropdownButtonFormField<String>(
              key: ValueKey<String?>(selectedLanguage.value),
              initialValue: selectedLanguage.value,
              hint: Text('Select language', style: PanAfricanTypography.bodyMedium(context)),
              decoration: InputDecoration(
                labelText: 'Language',
                labelStyle: PanAfricanTypography.bodyMedium(context),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
              ),
              items: languages.map((lang) {
                return DropdownMenuItem(
                  value: lang,
                  child: Text(lang.toUpperCase(), style: PanAfricanTypography.bodyMedium(context)),
                );
              }).toList(),
              onChanged: (value) {
                HapticFeedback.selectionClick();
                if (value != null) selectedLanguage.value = value;
              },
            ),
            SizedBox(height: PanAfricanSpacing.md),
            
            // Title
            TextField(
              controller: titleController,
              style: PanAfricanTypography.bodyLarge(context),
              decoration: InputDecoration(
                labelText: 'Story Title',
                labelStyle: PanAfricanTypography.bodyMedium(context),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            
            // Theme
            TextField(
              controller: themeController,
              style: PanAfricanTypography.bodyLarge(context),
              decoration: InputDecoration(
                labelText: 'Theme (Optional)',
                hintText: 'e.g., friendship, adventure, wisdom',
                hintStyle: PanAfricanTypography.bodyMedium(context, color: PanAfricanColors.textSecondaryLight),
                labelStyle: PanAfricanTypography.bodyMedium(context),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            
            // Story Content
            TextField(
              controller: storyController,
              style: PanAfricanTypography.bodyLarge(context),
              decoration: InputDecoration(
                labelText: 'Story Content',
                hintText: 'Write your story here...',
                hintStyle: PanAfricanTypography.bodyMedium(context, color: PanAfricanColors.textSecondaryLight),
                labelStyle: PanAfricanTypography.bodyMedium(context),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
              ),
              maxLines: 15,
            ),
            SizedBox(height: PanAfricanSpacing.md),
            
            // Vocabulary
            TextField(
              controller: vocabController,
              style: PanAfricanTypography.bodyLarge(context),
              decoration: InputDecoration(
                labelText: 'Key Vocabulary (comma-separated)',
                hintText: 'e.g., word1, word2, word3',
                hintStyle: PanAfricanTypography.bodyMedium(context, color: PanAfricanColors.textSecondaryLight),
                labelStyle: PanAfricanTypography.bodyMedium(context),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
              ),
            ),
            SizedBox(height: PanAfricanSpacing.lg),

            if (qualityBadges.value.isNotEmpty)
              UGCQualityBadgesWidget(
                badges: qualityBadges.value,
                isDark: isDark,
              ),
            SizedBox(height: PanAfricanSpacing.md),
            OutlinedButton.icon(
              onPressed: () {
                final check = checkEnhancedStory(
                  title: titleController.text,
                  content: storyController.text,
                );
                qualityBadges.value = check.badges;
              },
              icon: const Icon(Icons.check_circle),
              label: Text(ugcValidateStoryLabel()),
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            
            // Submit Button
            FilledButton(
              onPressed: isSubmitting.value ? null : () async {
                HapticFeedback.mediumImpact();
                final check = checkEnhancedStory(
                  title: titleController.text,
                  content: storyController.text,
                );
                qualityBadges.value = check.badges;
                if (!check.passed) {
                  final notice = check.message.isEmpty
                      ? ugcPleaseFixValidation()
                      : check.message;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(notice, style: PanAfricanTypography.bodyMedium(context, color: Theme.of(context).colorScheme.onPrimary)),
                      backgroundColor: context.panError,
                    ),
                  );
                  return;
                }
                
                if (selectedLanguage.value == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please choose a language', style: PanAfricanTypography.bodyMedium(context, color: Theme.of(context).colorScheme.onPrimary)),
                      backgroundColor: context.panError,
                    ),
                  );
                  return;
                }

                isSubmitting.value = true;
                
                await safeAsync(
                  context: context,
                  operation: () async {
                    final ugcService = ref.read(userGeneratedContentServiceProvider);
                    final vocabulary = vocabController.text
                        .split(',')
                        .map((v) => v.trim())
                        .where((v) => v.isNotEmpty)
                        .toList();
                    
                    final created = storedCreatedUgcItem(
                      await ugcService.createStory(
                        language: selectedLanguage.value!,
                        title: titleController.text,
                        story: storyController.text,
                        theme: themeController.text.isEmpty ? null : themeController.text,
                        vocabulary: vocabulary.isEmpty ? null : vocabulary,
                      ),
                    );
                    if (created == null) {
                      throw Exception('Story was not stored');
                    }
                    
                    if (context.mounted) {
                      HapticFeedback.heavyImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Story created successfully!', style: PanAfricanTypography.bodyMedium(context, color: Theme.of(context).colorScheme.onPrimary)),
                          backgroundColor: context.panSuccess,
                        ),
                      );
                      Navigator.of(context).pop(created);
                    }
                  },
                  errorContext: 'createStory',
                  showError: true,
                );
                
                if (context.mounted) {
                  isSubmitting.value = false;
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: ModernGriotColors.primary,
                padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
                shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.lgBR),
              ),
              child: isSubmitting.value
                  ? SizedBox(
                      width: 20.sp,
                      height: 20.sp,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.onPrimary),
                      ),
                    )
                  : Text('Create Story', style: PanAfricanTypography.labelLarge(context, color: Theme.of(context).colorScheme.onPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}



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

/// Screen for creating user-generated quizzes
class CreateQuizScreen extends HookConsumerWidget {
  const CreateQuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titleController = useTextEditingController();
    final descriptionController = useTextEditingController();
    final selectedLanguage = useState<String?>(null);
    final languageReady = useState(false);
    final languageUnavailable = useState(false);
    final languageReloadToken = useState(0);
    final questions = useState<List<Map<String, dynamic>>>([]);
    final isSubmitting = useState(false);
    final qualityBadges = useState<List<String>>(const <String>[]);
    final currentQuestion = useState<Map<String, dynamic>?>(null);
    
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
        title: Text('Create Quiz', style: PanAfricanTypography.titleLarge(context)),
        backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimaryLight,
        leading: IconButton(
          icon: const Icon(PanAfricanIcons.back),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              HapticFeedback.lightImpact();
              currentQuestion.value = {
                'question': '',
                'options': ['', '', '', ''],
                'correctAnswer': 0,
              };
            },
            tooltip: 'Add Question',
          ),
        ],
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
                labelText: 'Quiz Title',
                labelStyle: PanAfricanTypography.bodyMedium(context),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            
            // Description
            TextField(
              controller: descriptionController,
              style: PanAfricanTypography.bodyLarge(context),
              decoration: InputDecoration(
                labelText: 'Description (Optional)',
                labelStyle: PanAfricanTypography.bodyMedium(context),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
              ),
              maxLines: 2,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            
            // Questions List
            Text(
              'Questions (${questions.value.length})',
              style: PanAfricanTypography.titleMedium(context),
            ),
            SizedBox(height: PanAfricanSpacing.xs),
            
            ...questions.value.asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              return Container(
                margin: EdgeInsets.only(bottom: PanAfricanSpacing.xs),
                decoration: BoxDecoration(
                  color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                  borderRadius: PanAfricanRadius.lgBR,
                  boxShadow: PanAfricanShadows.sm,
                ),
                child: ListTile(
                  title: Text(question['question'] ?? 'Question ${index + 1}', style: PanAfricanTypography.titleSmall(context)),
                  subtitle: Text('${question['options']?.length ?? 0} options', style: PanAfricanTypography.bodySmall(context)),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: context.panError),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      questions.value = List.from(questions.value)..removeAt(index);
                    },
                  ),
                ),
              );
            }),
            
            if (currentQuestion.value != null) ...[
              SizedBox(height: PanAfricanSpacing.md),
              _QuestionEditor(
                question: currentQuestion.value!,
                onSave: (q) {
                  HapticFeedback.mediumImpact();
                  questions.value = [...questions.value, q];
                  currentQuestion.value = null;
                },
                onCancel: () {
                  HapticFeedback.lightImpact();
                  currentQuestion.value = null;
                },
              ),
            ],
            
            SizedBox(height: PanAfricanSpacing.lg),

            if (qualityBadges.value.isNotEmpty)
              UGCQualityBadgesWidget(
                badges: qualityBadges.value,
                isDark: isDark,
              ),
            SizedBox(height: PanAfricanSpacing.md),
            
            // Submit Button
            FilledButton(
              onPressed: isSubmitting.value
                  ? null
                  : () async {
                      HapticFeedback.mediumImpact();
                      final check = checkEnhancedQuiz(
                        title: titleController.text,
                        description: descriptionController.text,
                        questions: questions.value,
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
                          final created = storedCreatedUgcItem(
                            await ugcService.createQuiz(
                              language: selectedLanguage.value!,
                              title: titleController.text,
                              questions: questions.value,
                              description: descriptionController.text.isEmpty
                                  ? null
                                  : descriptionController.text,
                            ),
                          );
                          if (created == null) {
                            throw Exception('Quiz was not stored');
                          }
                          
                          if (context.mounted) {
                            HapticFeedback.heavyImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Quiz created successfully!', style: PanAfricanTypography.bodyMedium(context, color: Theme.of(context).colorScheme.onPrimary)),
                                backgroundColor: context.panSuccess,
                              ),
                            );
                            Navigator.of(context).pop(created);
                          }
                        },
                        errorContext: 'createQuiz',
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
                  : Text('Create Quiz', style: PanAfricanTypography.labelLarge(context, color: Theme.of(context).colorScheme.onPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionEditor extends HookConsumerWidget {
  final Map<String, dynamic> question;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onCancel;

  const _QuestionEditor({
    required this.question,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questionController = useTextEditingController(text: question['question'] ?? '');
    final option0Controller = useTextEditingController(text: question['options']?[0] ?? '');
    final option1Controller = useTextEditingController(text: question['options']?[1] ?? '');
    final option2Controller = useTextEditingController(text: question['options']?[2] ?? '');
    final option3Controller = useTextEditingController(text: question['options']?[3] ?? '');
    final optionControllers = [option0Controller, option1Controller, option2Controller, option3Controller];
    final correctAnswer = useState(question['correctAnswer'] ?? 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: questionController,
              style: PanAfricanTypography.bodyLarge(context),
              decoration: InputDecoration(
                labelText: 'Question',
                labelStyle: PanAfricanTypography.bodyMedium(context),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
              ),
            ),
            SizedBox(height: PanAfricanSpacing.md),
            ...optionControllers.asMap().entries.map((entry) {
              final index = entry.key;
              final controller = entry.value;
              return Padding(
                padding: EdgeInsets.only(bottom: PanAfricanSpacing.xs),
                child: Row(
                  children: [
                    Radio<int>(
                      value: index,
                      groupValue: correctAnswer.value,
                      activeColor: ModernGriotColors.primary,
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        correctAnswer.value = value!;
                      },
                    ),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        style: PanAfricanTypography.bodyMedium(context),
                        decoration: InputDecoration(
                          labelText: 'Option ${index + 1}',
                          labelStyle: PanAfricanTypography.bodySmall(context),
                          border: OutlineInputBorder(
                            borderRadius: PanAfricanRadius.mdBR,
                          ),
                          filled: true,
                          fillColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            SizedBox(height: PanAfricanSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.sm),
                      shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
                      side: const BorderSide(color: ModernGriotColors.primary),
                    ),
                    child: Text('Cancel', style: PanAfricanTypography.labelLarge(context, color: ModernGriotColors.primary)),
                  ),
                ),
                SizedBox(width: PanAfricanSpacing.xs),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      onSave({
                        'question': questionController.text,
                        'options': optionControllers.map((c) => c.text).toList(),
                        'correctAnswer': correctAnswer.value,
                      });
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: ModernGriotColors.primary,
                      padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.sm),
                      shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
                    ),
                    child: Text('Add Question', style: PanAfricanTypography.labelLarge(context, color: Theme.of(context).colorScheme.onPrimary)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'import_media_dialogs.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/api.dart';
import 'package:lingafriq/widgets/loading/loading_overlay.dart';
import 'package:lingafriq/widgets/lingafriq_ui_helpers.dart';
import 'package:lingafriq/widgets/primary_button.dart';
import 'package:lingafriq/services/user_generated_content_service.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/navigation/minor_gates.dart';
import 'package:lingafriq/screens/media/media_clip_player_screen.dart';
import 'package:lingafriq/services/connectivity_service.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Extracts an ID string from a map, checking both '_id' and 'id' keys.
String? _extractId(Map<String, dynamic>? m) {
  if (m == null) return null;
  final v = m['_id'] ?? m['id'];
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

/// Extracts media ID from upload response. Handles multiple backend response shapes.
String? _extractMediaIdFromUploadResponse(dynamic data) {
  if (data is! Map<String, dynamic>) return null;
  final inner = data['data'] as Map<String, dynamic>?;
  final media = data['media'] as Map<String, dynamic>?;
  return _extractId(inner) ?? _extractId(media) ?? _extractId(data);
}

/// Save action for a generated lesson. Saving creates user-generated content,
/// so the action is hidden unless [MinorGates] opens
/// [MinorGateSurface.userContent] for this learner.
class ImportMediaSaveLessonButton extends ConsumerWidget {
  const ImportMediaSaveLessonButton({required this.onSave, super.key});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MinorGateDecision decision = MinorGates.decide(
      MinorGateSurface.userContent,
      ref.watch(minorGateAudienceProvider),
    );
    if (decision != MinorGateDecision.open) return const SizedBox.shrink();
    return PrimaryButton(
      text: 'Save Lesson',
      onTap: onSave,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.save, size: 20),
          SizedBox(width: 8),
          Text('Save Lesson'),
        ],
      ),
    );
  }
}

/// Enhanced Import Media Screen with Transcription Preview, Lesson Generation Preview, Edit/Customize
class ImportMediaScreenEnhanced extends HookConsumerWidget {
  const ImportMediaScreenEnhanced({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFile = useState<PlatformFile?>(null);
    final selectedLanguage = useState<String>('yoruba');
    final transcriptionResult = useState<Map<String, dynamic>?>(null);
    final lessonResult = useState<Map<String, dynamic>?>(null);
    final isUploading = useState(false);
    final isTranscribing = useState(false);
    final isGeneratingLesson = useState(false);
    final showTranscriptionPreview = useState(false);
    final showLessonPreview = useState(false);
    final uploadProgress = useState(0.0);
    final lastError = useState<String?>(null);
    final offline = useState(false);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    const int maxFileSizeBytes = 100 * 1024 * 1024; // 100 MB
    const allowedExt = <String>{
      '.mp3',
      '.wav',
      '.m4a',
      '.aac',
      '.flac',
      '.ogg',
      '.opus',
      '.mp4',
      '.mov',
      '.mkv',
      '.webm',
      '.avi',
    };

    Future<void> pickFile() async {
      try {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.media,
          allowMultiple: false,
          withData: false,
        );

        if (result != null && result.files.single.path != null) {
          final file = result.files.single;
          final size = file.size;
          final nameLower = file.name.toLowerCase();
          final dot = nameLower.lastIndexOf('.');
          final ext = dot >= 0 ? nameLower.substring(dot) : '';
          if (!allowedExt.contains(ext)) {
            if (context.mounted) {
              showLingAfriqError(
                context,
                'Unsupported format. Use common audio or video files (for example MP3, M4A, WAV, MP4, or MOV).',
              );
            }
            return;
          }
          if (size <= 0) {
            if (context.mounted) {
              showLingAfriqError(
                context,
                'This file appears empty. Choose a different file.',
              );
            }
            return;
          }
          if (size > maxFileSizeBytes && context.mounted) {
            showLingAfriqError(context, 'File is too large. Please choose a file under 100 MB.');
            return;
          }
          selectedFile.value = file;
        }
      } catch (e, stack) {
        if (context.mounted) {
          showLingAfriqError(context, 'Could not pick file. Try a smaller file or different format.');
        }
        logError('Import media pick error', tag: 'import_media', error: e, stackTrace: stack);
      }
    }

    Future<void> pollTranscription(String mediaId) async {
      const maxAttempts = 45; // 45 x 2s = 90 seconds max
      for (int i = 0; i < maxAttempts; i++) {
        await Future.delayed(const Duration(seconds: 2));
        try {
          final response = await ApiService.get(Api.mediaDetails(mediaId));

          if (response.statusCode == 200) {
            final media = response.data['data'];
            if (media['processing_status'] == 'completed' && media['transcription'] != null) {
              transcriptionResult.value = {
                'transcription': media['transcription'],
                'translation': media['translation'],
                'mediaId': mediaId,
              };
              showTranscriptionPreview.value = true;

              // Extract living dictionary entries from this media (server-backed),
              // then persist them into the offline vocabulary store for immediate SRS use.
              try {
                await ApiService.post(Api.mediaExtractLivingDictionary(mediaId));
                final living = LivingDictionaryService();
                final entries = (await living.listEntries(
                  sourceMediaId: mediaId,
                  language: selectedLanguage.value,
                ))
                    .entries;
                final words = <LocalVocabulary>[];
                for (final e in entries) {
                  final id = (e['_id'] ?? e['id'] ?? '').toString();
                  final lemma = (e['lemma'] ?? '').toString();
                  final tr = (e['translation'] ?? '').toString();
                  final lang2 = (e['language'] ?? selectedLanguage.value).toString();
                  final ctx = (e['context'] ?? '').toString();
                  final startMs = (e['startMs'] is num) ? (e['startMs'] as num).round() : null;
                  final endMs = (e['endMs'] is num) ? (e['endMs'] as num).round() : null;
                  if (id.isEmpty || lemma.isEmpty) continue;
                  words.add(LocalVocabulary(
                    id: id,
                    word: lemma,
                    translation: (tr.isEmpty ||
                            tr.toLowerCase() == lemma.toLowerCase())
                        ? '—'
                        : tr,
                    language: lang2,
                    exampleSentence: ctx.isEmpty ? null : ctx,
                    category: 'imported_media',
                    sourceMediaId: mediaId,
                    sourceStartMs: startMs,
                    sourceEndMs: endMs,
                  ));
                }
                final n = words.length;
                if (n > 0) {
                  await VocabularyStore().addWordsBatch(words);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          n == 1
                              ? 'Saved 1 living dictionary entry for offline study'
                              : 'Saved $n living dictionary entries for offline study',
                        ),
                      ),
                    );
                  }
                }
              } catch (e, st) {
                logError(
                  'Living dictionary extraction/index failed',
                  tag: 'import_media',
                  error: e,
                  stackTrace: st,
                );
              }
              return;
            } else if (media['processing_status'] == 'failed') {
              throw Exception('Transcription failed');
            }
          }
        } catch (e) {
          if (e.toString().contains('Transcription failed')) rethrow;
        }
      }
      throw Exception('Transcription timed out after ${maxAttempts * 2} seconds. Please try again.');
    }

    Future<void> uploadAndTranscribe() async {
      if (selectedFile.value == null) {
        showLingAfriqError(context, 'Please select a file first');
        return;
      }

      isUploading.value = true;
      uploadProgress.value = 0.0;
      lastError.value = null;
      try {
        final online = await ConnectivityService.hasInternet();
        if (!online) {
          offline.value = true;
          throw Exception('offline');
        }
        offline.value = false;
        // Validate language via allowlist (treat input as hostile).
        final lang = selectedLanguage.value.toLowerCase().trim();
        if (!SupportedLanguages.allLanguages.contains(lang)) {
          throw Exception('Unsupported language selected.');
        }

        // Upload file
        final uploadResponse = await ApiService.uploadFile(
          Api.mediaUpload(),
          selectedFile.value!.path!,
          additionalData: {
            'title': selectedFile.value!.name,
            'language': lang,
          },
          onSendProgress: (sent, total) {
            if (total > 0) {
              uploadProgress.value = sent / total;
            }
          },
        );

        if (uploadResponse.statusCode == 200) {
          final data = uploadResponse.data;
          final mediaId = _extractMediaIdFromUploadResponse(data);
          if (mediaId == null || mediaId.isEmpty) {
            throw Exception(
              'Upload succeeded but backend did not return a media ID. '
              'Expected: data.data._id, data.data.id, data._id, data.id, data.media._id, or data.media.id.',
            );
          }

          // Start transcription
          isTranscribing.value = true;
          final transcribeResponse = await ApiService.post(
            Api.mediaTranscribe(mediaId),
            data: {
              'language': lang,
            },
          );

          if (transcribeResponse.statusCode == 202) {
            // Poll for transcription result
            await pollTranscription(mediaId);
          }
        }
      } catch (e, stack) {
        logError('Import media upload error', tag: 'import_media', error: e, stackTrace: stack);
        final msg = e.toString().toLowerCase();
        String friendly = 'Upload or transcription failed. Please check your connection and try again.';
        if (msg.contains('offline')) {
          friendly = context.mounted
              ? l10nOf(context).lensOfflineTranslateWhy
              : friendly;
        } else if (msg.contains('unsupported language')) {
          friendly = 'Please select a supported language.';
        } else if (msg.contains('timeout') || msg.contains('socket')) {
          friendly = 'Connection timed out. Please try again.';
        } else if (msg.contains('too large') || msg.contains('size')) {
          friendly = 'File is too large. Try a file under 100 MB.';
        }
        lastError.value = friendly;
        if (context.mounted) {
          showLingAfriqError(context, friendly);
        }
      } finally {
        isUploading.value = false;
        isTranscribing.value = false;
      }
    }

    Future<void> generateLesson() async {
      if (transcriptionResult.value == null) {
        showLingAfriqError(context, 'Please transcribe media first');
        return;
      }

      isGeneratingLesson.value = true;
      try {
        final lang = selectedLanguage.value.toLowerCase().trim();
        if (!SupportedLanguages.allLanguages.contains(lang)) {
          throw Exception('Unsupported language selected.');
        }

        final mediaId = transcriptionResult.value!['mediaId'];
        final response = await ApiService.post(
          Api.mediaGenerateLesson(mediaId),
          data: {
            'language': lang,
            'userLevel': 'A1',
          },
        );

        if (response.statusCode == 200) {
          lessonResult.value = response.data['data'];
          showLessonPreview.value = true;
        }
      } catch (e) {
        if (context.mounted) {
          showLingAfriqError(context, 'Lesson generation failed. You can try again or use the transcription only.');
        }
      } finally {
        isGeneratingLesson.value = false;
      }
    }
    
    return LoadingOverlay(
      isLoading: isUploading.value || isTranscribing.value || isGeneratingLesson.value,
      message: isUploading.value
          ? 'Uploading...'
          : isTranscribing.value
              ? 'Transcribing...'
              : isGeneratingLesson.value
                  ? 'Generating lesson...'
                  : 'Processing media...',
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Import Media', style: PanAfricanTypography.titleLarge(context)),
              Text('LingAfriq', style: PanAfricanTypography.labelSmall(context)),
            ],
          ),
          backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
          foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimaryLight,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(PanAfricanIcons.back),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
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
          child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(PanAfricanSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Purpose
                Text(
                  'Import audio or video to get a transcription and an optional lesson. '
                  'Pick a file, choose the language, then upload.',
                  style: PanAfricanTypography.bodyMedium(context).copyWith(
                    color: isDark ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7) : PanAfricanColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: PanAfricanSpacing.md),
                // File Picker
                _buildFilePicker(
                  context,
                  selectedFile.value,
                  pickFile,
                  isDark,
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Language Selector
                DropdownButtonFormField<String>(
                  initialValue: selectedLanguage.value,
                  decoration: InputDecoration(
                    labelText: 'Language',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                    ),
                    filled: true,
                    fillColor: isDark
                        ? PanAfricanColors.surfaceContainerDark
                        : PanAfricanColors.surfaceContainerLight,
                  ),
                  items: SupportedLanguages.allLanguages.map((lang) {
                    final info = SupportedLanguages.getLanguageInfo(lang);
                    final name = (info['name']?.toString().isNotEmpty ?? false)
                        ? info['name'].toString()
                        : lang;
                    final flag = info['flag']?.toString() ?? '';
                    return DropdownMenuItem<String>(
                      value: lang,
                      child: Text(flag.isNotEmpty ? '$flag  $name' : name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    HapticFeedback.selectionClick();
                    selectedLanguage.value = value;
                  },
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Upload & Transcribe Button
                PrimaryButton(
                  text: isTranscribing.value
                      ? 'Transcribing...'
                      : isUploading.value
                          ? 'Uploading...'
                          : 'Upload & Transcribe',
                  enabled: !isUploading.value && !isTranscribing.value,
                  onTap: uploadAndTranscribe,
                  child: (isUploading.value || isTranscribing.value)
                      ? SizedBox(
                          height: 48,
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.onPrimary),
                            ),
                          ),
                        )
                      : null,
                ),
                if (offline.value) ...[
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(l10nOf(context).lensOfflineTranslateWhy),
                ],
                if (selectedFile.value == null) ...[
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(l10nOf(context).lensNoWordWhat),
                ],
                if (lastError.value != null) ...[
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(lastError.value!),
                  TextButton(
                    onPressed: uploadAndTranscribe,
                    child: Text(l10nOf(context).commonActionTryAgain),
                  ),
                ],
                if (isUploading.value) ...[
                  SizedBox(height: PanAfricanSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(PanAfricanRadius.sm),
                    child: LinearProgressIndicator(
                      value: uploadProgress.value,
                      minHeight: 6,
                      backgroundColor: isDark
                          ? PanAfricanColors.surfaceContainerDark
                          : PanAfricanColors.surfaceContainerLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(ModernGriotColors.primary),
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.xs),
                  Text(
                    '${(uploadProgress.value * 100).toInt()}% uploaded',
                    style: PanAfricanTypography.labelSmall(context).copyWith(
                      color: ModernGriotColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                SizedBox(height: PanAfricanSpacing.xl),

                // Transcription Preview
                if (showTranscriptionPreview.value && transcriptionResult.value != null)
                  _buildTranscriptionPreview(
                    context,
                    transcriptionResult.value!,
                    showTranscriptionPreview.value,
                    (show) => showTranscriptionPreview.value = show,
                    isDark,
                    (updatedResult) {
                      transcriptionResult.value = updatedResult;
                    },
                  ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2),

                // Edit Transcription Button
                if (transcriptionResult.value != null && !showTranscriptionPreview.value)
                  TextButton.icon(
                    onPressed: () => showTranscriptionPreview.value = true,
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Transcription'),
                  ),

                // Generate Lesson Button
                if (transcriptionResult.value != null && !showLessonPreview.value) ...[
                  SizedBox(height: PanAfricanSpacing.lg),
                  PrimaryButton(
                    text: isGeneratingLesson.value ? 'Generating Lesson...' : 'Generate Lesson',
                    enabled: !isGeneratingLesson.value,
                    color: context.panSecondary,
                    textColor: Theme.of(context).colorScheme.onSecondary,
                    onTap: generateLesson,
                    child: isGeneratingLesson.value
                        ? const SizedBox(
                            height: 48,
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          )
                        : null,
                  ),
                ],

                // Lesson Preview
                if (showLessonPreview.value && lessonResult.value != null)
                  _buildLessonPreview(
                    context,
                    ref,
                    lessonResult.value!,
                    showLessonPreview.value,
                    (show) => showLessonPreview.value = show,
                    selectedLanguage.value,
                    transcriptionResult,
                    lessonResult,
                    isDark,
                  ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildFilePicker(
    BuildContext context,
    PlatformFile? file,
    VoidCallback onPick,
    bool isDark,
  ) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onPick();
      },
      child: Container(
        padding: EdgeInsets.all(PanAfricanSpacing.xl),
        decoration: BoxDecoration(
          color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
          borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
          border: Border.all(
            color: ModernGriotColors.primary.withValues(alpha: 0.3),
            width: 2,
            style: BorderStyle.solid,
          ),
          boxShadow: PanAfricanShadows.md,
        ),
        child: Column(
          children: [
            Icon(
              Icons.cloud_upload_outlined,
              size: 64.sp,
              color: ModernGriotColors.primary,
            ),
            SizedBox(height: PanAfricanSpacing.md),
            Text(
              file?.name ?? 'Tap to select audio/video file',
              style: PanAfricanTypography.bodyMedium(context),
              textAlign: TextAlign.center,
            ),
            if (file != null) ...[
              SizedBox(height: PanAfricanSpacing.sm),
              Text(
                '${(file.size / 1024 / 1024).toStringAsFixed(2)} MB',
                style: PanAfricanTypography.bodySmall(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTranscriptionPreview(
    BuildContext context,
    Map<String, dynamic> result,
    bool isExpanded,
    Function(bool) onToggle,
    bool isDark,
    Function(Map<String, dynamic>) onUpdateResult,
  ) {
    return Card(
      color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      child: ExpansionTile(
        title: Text(
          'Transcription Preview',
          style: PanAfricanTypography.titleMedium(context),
        ),
        initiallyExpanded: isExpanded,
        onExpansionChanged: onToggle,
        children: [
          Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Original Text',
                  style: PanAfricanTypography.labelMedium(context),
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                Text(
                  result['transcription'] ?? '',
                  style: PanAfricanTypography.bodyMedium(context),
                ),
                if (result['translation'] != null) ...[
                  SizedBox(height: PanAfricanSpacing.md),
                  const Divider(),
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(
                    'Translation',
                    style: PanAfricanTypography.labelMedium(context),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  Text(
                    result['translation'],
                    style: PanAfricanTypography.bodyMedium(context),
                  ),
                ],
                SizedBox(height: PanAfricanSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        showDialog(
                          context: context,
                          builder: (context) => EditTranscriptionDialog(
                            initialText: result['transcription'] ?? '',
                            onSave: (editedText) {
                              onUpdateResult({
                                ...result,
                                'transcription': editedText,
                              });
                            },
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                    SizedBox(width: PanAfricanSpacing.sm),
                    TextButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        showDialog(
                          context: context,
                          builder: (context) => CustomizeTranscriptionDialog(
                            transcription: result['transcription'] ?? '',
                            onCustomize: (customized) {
                              final original = result['transcription']?.toString() ?? '';
                              final transformed = _applyTextCustomizations(original, customized);
                              onUpdateResult({
                                ...result,
                                'transcription': transformed,
                              });
                            },
                          ),
                        );
                      },
                      icon: const Icon(Icons.tune),
                      label: const Text('Customize'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonPreview(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> lesson,
    bool isExpanded,
    Function(bool) onToggle,
    String language,
    ValueNotifier<Map<String, dynamic>?> transcriptionResult,
    ValueNotifier<Map<String, dynamic>?> lessonResultNotifier,
    bool isDark,
  ) {
    return Card(
      color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      child: ExpansionTile(
        title: Text(
          'Generated Lesson Preview',
          style: PanAfricanTypography.titleMedium(context),
        ),
        subtitle: Text(
          '${lesson['title'] ?? 'Lesson'} · ${l10nOf(context).aiDisclosureShort}',
        ),
        initiallyExpanded: isExpanded,
        onExpansionChanged: onToggle,
        children: [
          Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10nOf(context).aiDisclosureShort),
                SizedBox(height: PanAfricanSpacing.sm),
                Text(l10nOf(context).content_not_available_yet),
                SizedBox(height: PanAfricanSpacing.sm),
                Builder(
                  builder: (context) {
                    final mediaId =
                        transcriptionResult.value?['mediaId']?.toString();
                    final hasAudio = mediaId != null && mediaId.isNotEmpty;
                    if (!hasAudio) {
                      return Text(l10nOf(context).onboardingAudioUnavailable);
                    }
                    return TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => MediaClipPlayerScreen(
                              mediaId: mediaId,
                              title: l10nOf(context).hubHSpeakShadowing,
                            ),
                          ),
                        );
                      },
                      child: Text(l10nOf(context).hubHSpeakShadowing),
                    );
                  },
                ),
                if (lesson['sections'] != null)
                  ...(lesson['sections'] as List).map((section) {
                    final sec = section as Map<String, dynamic>;
                    return Card(
                      margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
                      child: ListTile(
                        leading: Icon(_getIconForSectionType(sec['type'])),
                        title: Text(sec['type'] ?? ''),
                        subtitle: Text(
                          sec['content'] ?? '',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  }),
                SizedBox(height: PanAfricanSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => EditLessonDialog(
                            initialLesson: lesson,
                            onSave: (editedLesson) {
                              lessonResultNotifier.value = editedLesson;
                            },
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                    SizedBox(width: PanAfricanSpacing.sm),
                    ImportMediaSaveLessonButton(
                      onSave: () async {
                        try {
                          final ugcService = ref.read(userGeneratedContentServiceProvider);
                          final sections = lesson['sections'] as List? ?? [];
                          final contentString = sections.map((s) {
                            final sec = s as Map<String, dynamic>;
                            return '${sec['type']}: ${sec['content']}';
                          }).join('\n\n');

                          final result = await ugcService.createLesson(
                            language: language,
                            title: lesson['title']?.toString() ?? 'Generated Lesson',
                            content: contentString,
                            description: 'Lesson generated from imported media',
                            tags: ['imported', 'media-generated'],
                          );

                          if (result != null) {
                            final lessonId = _extractId(result);
                            if (lessonId != null &&
                                transcriptionResult.value?['mediaId'] != null) {
                              try {
                                await ApiService.post(
                                  Api.mediaLinkLesson(
                                    transcriptionResult.value!['mediaId'],
                                  ),
                                  data: {'lesson_id': lessonId},
                                );
                              } catch (e, st) {
                                logError(
                                  'Failed to link media to lesson',
                                  tag: 'import_media',
                                  error: e,
                                  stackTrace: st,
                                );
                              }
                            }
                            if (context.mounted) {
                              showLingAfriqSuccess(context, 'Lesson saved successfully!');
                              Navigator.pop(context);
                            }
                          } else {
                            throw Exception('Failed to save lesson');
                          }
                        } catch (e) {
                          if (context.mounted) {
                            showLingAfriqError(context, 'Failed to save lesson. Please try again.');
                          }
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForSectionType(String? type) {
    switch (type) {
      case 'introduction':
        return Icons.info;
      case 'vocabulary':
        return Icons.book;
      case 'grammar':
        return Icons.menu_book;
      case 'practice':
        return Icons.fitness_center;
      case 'cultural':
        return Icons.public;
      default:
        return Icons.description;
    }
  }

  String _applyTextCustomizations(
    String input,
    Map<String, dynamic> options,
  ) {
    var output = input;

    if (options['normalizeWhitespace'] == true) {
      output = output.replaceAll(RegExp(r'\s+'), ' ').trim();
    }
    if (options['removeExtraSpaces'] == true) {
      output = output.replaceAll(RegExp(r' {2,}'), ' ');
    }
    if (options['removePunctuation'] == true) {
      output = output.replaceAll(
        RegExp(r'[^\p{L}\p{M}\s]', unicode: true),
        '',
      );
    }
    if (options['capitalizeSentences'] == true) {
      final sentencePattern = RegExp(r'(^\s*[a-z])|([.!?]\s+[a-z])');
      output = output.replaceAllMapped(sentencePattern, (match) {
        final value = match.group(0) ?? '';
        return value.toUpperCase();
      });
    }
    if (options['addLineBreaks'] == true) {
      output = output.replaceAll(RegExp(r'([.!?])\s+'), r'$1\n');
    }
    if (options['formatNumbers'] == true) {
      output = output.replaceAllMapped(RegExp(r'\b(\d{4,})\b'), (match) {
        final value = match.group(1) ?? '';
        return value.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m.group(1)},');
      });
    }
    if (options['fixCommonErrors'] == true) {
      output = _fixCommonTranscriptionErrors(output);
    }

    return output.trim();
  }

  String _fixCommonTranscriptionErrors(String input) {
    return input
        .replaceAll(RegExp(r"\bi\s"), 'I ')
        .replaceAll(RegExp(r"\bdont\b", caseSensitive: false), "don't")
        .replaceAll(RegExp(r"\bcant\b", caseSensitive: false), "can't")
        .replaceAll(RegExp(r"\bwont\b", caseSensitive: false), "won't")
        .replaceAll(RegExp(r"\bim\b", caseSensitive: false), "I'm");
  }
}


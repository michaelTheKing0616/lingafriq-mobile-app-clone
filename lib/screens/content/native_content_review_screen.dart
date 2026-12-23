import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/services/content/native_review_checklist_service.dart';
import 'package:lingafriq/utils/curriculum_languages.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// In-app native reviewer sign-off for bundled curriculum content.
class NativeContentReviewScreen extends ConsumerStatefulWidget {
  const NativeContentReviewScreen({super.key});

  static const retryKey = Key('native-content-review-retry');
  static const loadErrorKey = Key('native-content-review-load-error');
  static const saveErrorKey = Key('native-content-review-save-error');

  @override
  ConsumerState<NativeContentReviewScreen> createState() =>
      _NativeContentReviewScreenState();
}

class _NativeContentReviewScreenState
    extends ConsumerState<NativeContentReviewScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _loadFailed = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
      _saveError = null;
    });
    try {
      final data =
          await ref.read(nativeReviewChecklistServiceProvider).load();
      if (mounted) {
        setState(() {
          _data = data;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _data = null;
          _loadFailed = true;
          _loading = false;
        });
      }
    }
  }

  Future<void> _setStatus(String langKey, String status) async {
    final reviewer = await _promptReviewerName();
    if (reviewer == null) return;
    try {
      await ref.read(nativeReviewChecklistServiceProvider).updateLanguage(
            languageKey: langKey,
            status: status,
            reviewer: reviewer,
            signedAt: DateTime.now().toIso8601String(),
          );
      HapticFeedback.mediumImpact();
      if (mounted) {
        setState(() {
          _saveError = null;
        });
      }
      await _load();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saveError = 'Could not save the review sign-off.';
        });
      }
    }
  }

  Future<String?> _promptReviewerName() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reviewer name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Your name or team',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.isEmpty) return null;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Native content review'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? PanAfricanGradients.darkSurface
              : PanAfricanGradients.forest,
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
                ? _buildLoadError()
                : _buildBody(context),
      ),
    );
  }

  Widget _buildLoadError() {
    return Center(
      child: Column(
        key: NativeContentReviewScreen.loadErrorKey,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Could not load the review checklist.'),
          TextButton(
            key: NativeContentReviewScreen.retryKey,
            onPressed: _load,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final data = _data;
    if (data == null) {
      return _buildLoadError();
    }
    final checks = _storedChecks(data['checks']);
    final languages = _storedLanguages(data['languages']);
    if (languages == null) {
      return _buildLoadError();
    }
    final keys = languages.keys.toList();

    return ListView(
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      children: [
        if (_saveError != null) ...[
          Text(
            _saveError!,
            key: NativeContentReviewScreen.saveErrorKey,
            style: PanAfricanTypography.bodySmall(context),
          ),
          SizedBox(height: PanAfricanSpacing.sm),
        ],
        PanAfricanCard(
          padding: EdgeInsets.all(PanAfricanSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sign-off checklist',
                style: PanAfricanTypography.titleMedium(context),
              ),
              SizedBox(height: PanAfricanSpacing.sm),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: checks.length,
                itemBuilder: (context, index) {
                  final c = checks[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 6.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 18.sp,
                          color: ModernGriotColors.primary,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            c,
                            style: PanAfricanTypography.bodySmall(context),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(height: PanAfricanSpacing.md),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: keys.length,
          itemBuilder: (context, index) {
            final key = keys[index];
            final rawEntry = languages[key];
            if (rawEntry is! Map) {
              return const SizedBox.shrink();
            }
            final entry = Map<String, dynamic>.from(rawEntry);
            final status = _storedText(entry['status']);
            final reviewer = _storedText(entry['reviewer']);
            return Padding(
              padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
              child: PanAfricanCard(
                padding: EdgeInsets.all(PanAfricanSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            CurriculumLanguages.displayName(key),
                            style: PanAfricanTypography.titleSmall(context),
                          ),
                        ),
                        if (status != null) _StatusChip(status: status),
                      ],
                    ),
                    if (reviewer != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        'Reviewer: $reviewer',
                        style: PanAfricanTypography.bodySmall(context),
                      ),
                    ],
                    SizedBox(height: PanAfricanSpacing.sm),
                    Wrap(
                      spacing: 8.w,
                      children: [
                        OutlinedButton(
                          onPressed: () => _setStatus(key, 'in_review'),
                          child: const Text('In review'),
                        ),
                        FilledButton(
                          onPressed: () => _setStatus(key, 'certified'),
                          child: const Text('Certify'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  List<String> _storedChecks(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw.whereType<String>().toList();
  }

  Map<String, dynamic>? _storedLanguages(Object? raw) {
    if (raw is! Map) return null;
    return Map<String, dynamic>.from(raw);
  }

  String? _storedText(Object? raw) {
    if (raw is! String) return null;
    final value = raw.trim();
    if (value.isEmpty) return null;
    return value;
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'certified':
        color = context.panSuccess;
        break;
      case 'in_review':
        color = context.panWarning;
        break;
      default:
        color = PanAfricanColors.neutralMedium;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        status,
        style: PanAfricanTypography.labelSmall(context).copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

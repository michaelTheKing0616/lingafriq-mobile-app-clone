import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

const String dataSubjectExportApiPath = '/api/v2/data-subject/export';
const String dataSubjectDeletionApiPath = '/api/v2/data-subject/deletion';

String? storedDataSubjectStatus(dynamic data) {
  if (data is! Map) return null;
  final status = data['status'];
  if (status is String && status.trim().isNotEmpty) return status.trim();
  return null;
}

String? storedDataSubjectJobId(dynamic data) {
  if (data is! Map) return null;
  for (final key in <String>['job_id', 'jobId', 'export_id', 'request_id']) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is num) return value.toString();
  }
  return null;
}

bool hasStoredExportReceipt(dynamic data) {
  return storedDataSubjectStatus(data) != null ||
      storedDataSubjectJobId(data) != null;
}

bool hasStoredDeletionReceipt(dynamic data) {
  final status = storedDataSubjectStatus(data);
  return status == 'pending' || status == 'processing' || status == 'completed';
}

/// P10-925 — export archive + account deletion (Apple Settings / Google Takeout pattern).
class DataExportScreen extends HookConsumerWidget {
  const DataExportScreen({super.key, this.loadStatusOnMount = true});

  final bool loadStatusOnMount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    final exportStatus = useState<String>('');
    final exportError = useState<String?>(null);
    final exportLoading = useState(false);
    final exportHasStoredReceipt = useState(false);
    final deletionStatus = useState<String>('idle');
    final deletionError = useState<String?>(null);
    final deletionLoading = useState(false);
    final passwordController = useTextEditingController();

    void applyExportReceipt(dynamic data) {
      final status = storedDataSubjectStatus(data);
      final jobId = storedDataSubjectJobId(data);
      if (status == null && jobId == null) return;
      exportHasStoredReceipt.value = true;
      if (status != null) {
        exportStatus.value = status;
      } else {
        exportStatus.value = 'requested';
      }
      if (data is Map) {
        exportError.value = data['error_code'] as String?;
      }
    }

    Future<void> refreshExportStatus() async {
      try {
        final res = await ApiService.get('$dataSubjectExportApiPath/status');
        final data = res.data;
        if (!hasStoredExportReceipt(data)) {
          if (!exportHasStoredReceipt.value) {
            exportStatus.value = 'failed';
            exportError.value = 'malformed_status';
          }
          return;
        }
        applyExportReceipt(data);
      } catch (_) {
        exportStatus.value = 'failed';
        exportError.value = 'offline';
      }
    }

    Future<void> refreshDeletionStatus() async {
      try {
        final res = await ApiService.get('$dataSubjectDeletionApiPath/status');
        final data = res.data;
        final status = storedDataSubjectStatus(data);
        if (status == null) {
          return;
        }
        deletionStatus.value = status;
        if (data is Map) {
          deletionError.value = data['last_error'] as String?;
        }
      } catch (_) {
        // keep last known
      }
    }

    useEffect(() {
      if (!loadStatusOnMount) return null;
      refreshExportStatus();
      refreshDeletionStatus();
      return null;
    }, [loadStatusOnMount]);

    Future<void> requestExport() async {
      HapticFeedback.mediumImpact();
      exportLoading.value = true;
      exportError.value = null;
      try {
        final posted = await ApiService.post('$dataSubjectExportApiPath/request');
        if (hasStoredExportReceipt(posted.data)) {
          applyExportReceipt(posted.data);
        }
        await refreshExportStatus();
        if (!exportHasStoredReceipt.value) {
          exportStatus.value = 'failed';
          exportError.value = 'request_failed';
        }
      } catch (_) {
        exportStatus.value = 'failed';
        exportError.value = 'request_failed';
      } finally {
        exportLoading.value = false;
      }
    }

    String exportStatusLabel() {
      switch (exportStatus.value) {
        case 'ready':
          return 'Your download is ready';
        case 'processing':
        case 'requested':
          return 'We are preparing your file (up to 7 days)';
        case 'failed':
          return 'Something went wrong — try again';
        case 'idle':
          return 'Request a copy of your learning data';
        default:
          return loadStatusOnMount && !exportHasStoredReceipt.value
              ? 'Something went wrong — try again'
              : 'Request a copy of your learning data';
      }
    }

    Future<void> confirmDeletion() async {
      final password = passwordController.text;
      if (password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter your password to confirm deletion.')),
        );
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete your account?'),
          content: const Text(
            'This permanently removes your profile, progress, and personal data from LingAfriq. '
            'You cannot undo this.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep account'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete forever'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      deletionLoading.value = true;
      deletionError.value = null;
      try {
        final posted = await ApiService.post(
          '$dataSubjectDeletionApiPath/request',
          data: {'current_password': password},
        );
        if (hasStoredDeletionReceipt(posted.data)) {
          deletionStatus.value = storedDataSubjectStatus(posted.data)!;
        }
        await refreshDeletionStatus();
        if (deletionStatus.value == 'completed' && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Your account has been deleted.')),
          );
        } else if (deletionStatus.value != 'pending' &&
            deletionStatus.value != 'processing' &&
            context.mounted) {
          deletionError.value = 'deletion_failed';
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'We could not start deletion. Check your password and connection.',
              ),
            ),
          );
        }
      } catch (_) {
        deletionStatus.value = 'failed';
        deletionError.value = 'deletion_failed';
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'We could not start deletion. Check your password and connection.',
              ),
            ),
          );
        }
      } finally {
        deletionLoading.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: colorScheme.onPrimary),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
        title: Text(
          'Your data',
          style: PanAfricanTypography.titleLarge(context)
              .copyWith(color: colorScheme.onPrimary),
        ),
        backgroundColor: ModernGriotColors.primary,
      ),
      body: ResponsiveSafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(PanAfricanSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Export my data',
                style: PanAfricanTypography.titleMedium(context),
              ),
              SizedBox(height: PanAfricanSpacing.sm),
              Text(
                exportStatusLabel(),
                style: PanAfricanTypography.bodyMedium(context),
              ),
              if (exportError.value != null) ...[
                SizedBox(height: PanAfricanSpacing.xs),
                Text(
                  'We will retry automatically. Status: ${exportError.value}',
                  style: PanAfricanTypography.bodySmall(context),
                ),
              ],
              SizedBox(height: PanAfricanSpacing.md),
              Semantics(
                label: 'Export my data',
                button: true,
                child: FilledButton(
                  onPressed: exportLoading.value ? null : requestExport,
                  style: FilledButton.styleFrom(
                    minimumSize: Size.fromHeight(48.h),
                  ),
                  child: exportLoading.value
                      ? SizedBox(
                          height: 22.h,
                          width: 22.h,
                          child: const CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Export my data'),
                ),
              ),
              if (exportStatus.value == 'ready') ...[
                SizedBox(height: PanAfricanSpacing.sm),
                Semantics(
                  label: 'Download data archive',
                  button: true,
                  child: OutlinedButton(
                    onPressed: () async {
                      try {
                        await ApiService.get('$dataSubjectExportApiPath/download');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Download started. Check your browser or files app.',
                              ),
                            ),
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Download is not ready yet.'),
                            ),
                          );
                        }
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size.fromHeight(48.h),
                    ),
                    child: const Text('Download archive'),
                  ),
                ),
              ],
              SizedBox(height: PanAfricanSpacing.xl),
              Divider(color: isDark ? PanAfricanColors.borderDark : PanAfricanColors.borderLight),
              SizedBox(height: PanAfricanSpacing.lg),
              Text(
                'Delete account',
                style: PanAfricanTypography.titleMedium(context),
              ),
              SizedBox(height: PanAfricanSpacing.sm),
              Text(
                deletionStatus.value == 'pending' || deletionStatus.value == 'processing'
                    ? 'Deletion is in progress. We will email you when it finishes.'
                    : 'Remove your LingAfriq account and personal data. Re-enter your password to confirm.',
                style: PanAfricanTypography.bodyMedium(context),
              ),
              SizedBox(height: PanAfricanSpacing.md),
              Semantics(
                label: 'Current password for account deletion',
                textField: true,
                child: TextField(
                  controller: passwordController,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: 'Current password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                    ),
                  ),
                ),
              ),
              SizedBox(height: PanAfricanSpacing.md),
              Semantics(
                label: 'Delete account',
                button: true,
                child: TextButton(
                  onPressed: deletionLoading.value ? null : confirmDeletion,
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    minimumSize: Size.fromHeight(48.h),
                  ),
                  child: deletionLoading.value
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Delete account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

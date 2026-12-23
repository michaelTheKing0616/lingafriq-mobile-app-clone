import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/screens/profile/global_handle_edit_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Global ID Display and Edit Section for Profile
/// Shows user's unique handle and allows editing with uniqueness validation
class ProfileGlobalIdSection extends HookConsumerWidget {
  const ProfileGlobalIdSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final isEditing = useState(false);
    final handleController = useTextEditingController(
      text: user?.global_id?.replaceFirst('@', '') ?? '',
    );
    final isUpdating = useState(false);
    final colorScheme = Theme.of(context).colorScheme;

    Future<void> updateGlobalId() async {
      final newHandle = handleController.text.trim();
      if (newHandle.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Handle cannot be empty')));
        return;
      }

      if (newHandle.length < 3 || newHandle.length > 30) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Handle must be between 3 and 30 characters'),
          ),
        );
        return;
      }

      if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(newHandle)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Handle may only contain letters, numbers, and underscores',
            ),
          ),
        );
        return;
      }

      isUpdating.value = true;
      try {
        final response = await ApiService.put(
          ApiContract.auth.userInfo,
          data: {'handle': newHandle},
        );

        final HandleView stored = parseHandleLoad(response.data);
        final String? kept = stored.handle;
        if (response.statusCode != 200 ||
            stored.status != HandlePageStatus.ready ||
            kept == null ||
            kept.isEmpty) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Failed to update handle'),
              backgroundColor: context.panError,
            ),
          );
          return;
        }

        await ref.read(userProvider.notifier).refreshUser();
        if (!context.mounted) return;

        isEditing.value = false;
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Handle updated successfully!'),
            backgroundColor: context.panSuccess,
          ),
        );
      } catch (e) {
        final errorMsg = e.toString();
        String message = 'Failed to update handle';

        if (errorMsg.contains('already taken')) {
          message = 'This handle is already taken. Please choose another.';
        } else if (errorMsg.contains('reserved')) {
          message = 'This handle is reserved. Please choose another.';
        } else if (errorMsg.contains('between 3 and 30')) {
          message = 'Handle must be between 3 and 30 characters.';
        } else if (errorMsg.contains('letters, numbers, and underscores')) {
          message =
              'Handle may only contain letters, numbers, and underscores.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: context.panError),
        );
      } finally {
        isUpdating.value = false;
      }
    }

    final currentHandle = user?.global_id?.trim();
    final hasHandle = currentHandle != null && currentHandle.isNotEmpty;
    final displayHandle = hasHandle
        ? (currentHandle.startsWith('@') ? currentHandle : '@$currentHandle')
        : 'Not set';

    return PanAfricanCard(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.alternate_email,
                    color: ModernGriotColors.primary,
                    size: 20.sp,
                  ),
                  SizedBox(width: PanAfricanSpacing.sm),
                  Text(
                    'Your Handle',
                    style: PanAfricanTypography.titleMedium(context),
                  ),
                ],
              ),
              if (!isEditing.value && user?.is_current_user == true)
                TextButton.icon(
                  onPressed: () {
                    isEditing.value = true;
                    handleController.text = (currentHandle ?? '').replaceFirst(
                      '@',
                      '',
                    );
                    HapticFeedback.lightImpact();
                  },
                  icon: Icon(Icons.edit, size: 16.sp),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: ModernGriotColors.primary,
                  ),
                ),
            ],
          ),
          SizedBox(height: PanAfricanSpacing.sm),

          if (!isEditing.value)
            Container(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              decoration: BoxDecoration(
                color: ModernGriotColors.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                border: Border.all(
                  color: ModernGriotColors.primary.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      displayHandle,
                      style: PanAfricanTypography.titleLarge(context).copyWith(
                        color: ModernGriotColors.primary,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  Icon(
                    Icons.copy,
                    size: 18.sp,
                    color: ModernGriotColors.primary,
                  ),
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: handleController,
                  maxLength: 30,
                  decoration: InputDecoration(
                    labelText: 'Handle',
                    hintText: 'e.g., myhandle123',
                    prefixText: '@',
                    helperText:
                        '3-30 characters, letters, numbers, and underscores only',
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isUpdating.value
                            ? null
                            : () {
                                isEditing.value = false;
                                handleController.text = (currentHandle ?? '')
                                    .replaceFirst('@', '');
                              },
                        child: const Text('Cancel'),
                      ),
                    ),
                    SizedBox(width: PanAfricanSpacing.sm),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isUpdating.value ? null : updateGlobalId,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ModernGriotColors.primary,
                          foregroundColor: colorScheme.onPrimary,
                        ),
                        child: isUpdating.value
                            ? SizedBox(
                                width: 16.w,
                                height: 16.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),

          SizedBox(height: PanAfricanSpacing.xs),
          Text(
            'Your unique handle for finding you in chats and connecting with other learners',
            style: PanAfricanTypography.bodySmall(
              context,
            ).copyWith(color: PanAfricanColors.textSecondaryLight),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

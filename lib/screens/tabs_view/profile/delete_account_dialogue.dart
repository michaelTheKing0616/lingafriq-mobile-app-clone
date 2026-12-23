import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 0.3.sw,
            height: 0.3.sw,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surface,
            ),
            child: Icon(Icons.close, color: context.panError, size: 0.2.sw),
          ),
          l10nOf(context).shellAreYouSureYouWantToecc5
              .text
              .center
              .xl2
              .white
              .make()
              .pSymmetric(h: 0.15.sw, v: 24),
          PanAfricanButton(
            width: 0.5.sw,
            label: l10nOf(context).shellNo,
            isOutlined: true,
            backgroundColor: ModernGriotColors.primary,
            foregroundColor: ModernGriotColors.primary,
            onPressed: () {
              Navigator.of(context).pop(false);
            },
          ),
          16.heightBox,
          PanAfricanButton(
            width: 0.5.sw,
            label: l10nOf(context).shellYes,
            backgroundColor: context.panError,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            onPressed: () {
              Navigator.of(context).pop(true);
            },
          ),
        ],
      ),
    );
  }

  static Future showDeleteAccountDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.85),
      builder: (context) => const DeleteAccountDialog(),
    );
  }
}

class EnterPasswordDialog extends HookConsumerWidget {
  const EnterPasswordDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useTextEditingController();
    return Material(
      color: Colors.transparent,
      child: CupertinoAlertDialog(
        title: Text(l10nOf(context).shellConfirmation),
        content: CupertinoTextField(
          controller: controller,
          placeholder: l10nOf(context).shellEnterCurrentPassword,
          obscureText: true,
        ).pOnly(top: 24),
        actions: <Widget>[
          CupertinoDialogAction(
            child: Text(l10nOf(context).shellCancel),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            child: Text(l10nOf(context).shellDeleteNow),
            onPressed: () => Navigator.pop(context, controller.text),
          ),
        ],
      ),
    );
  }

  static Future show(BuildContext context) async {
    return await showDialog(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.85),
      builder: (context) => const EnterPasswordDialog(),
    );
  }
}

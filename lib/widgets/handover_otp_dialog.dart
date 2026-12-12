import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'ui/app_dialog.dart';
import '../l10n/l10n.dart';

class HandoverOtpDialog extends StatelessWidget {
  final Function(String) onSubmit;
  const HandoverOtpDialog({super.key, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    final TextEditingController otpController = TextEditingController();
    return AppDialog(
      icon: Icons.lock_open_rounded,
      title: context.l10n.handoverTitle,
      message: context.l10n.handoverMessage,
      body: TextField(
        controller: otpController,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        style: const TextStyle(
            fontFamily: AppText.fontFamily,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: 8,
            color: AppColors.ink),
        decoration: InputDecoration(
          hintText: '••••••',
          hintStyle: AppText.title
              .copyWith(color: AppColors.inkTertiary, letterSpacing: 8),
          fillColor: AppColors.surfaceMuted,
          counterText: '',
        ),
      ),
      actions: [
        AppDialogButton.primary(
            label: context.l10n.confirm,
            onPressed: () {
              Navigator.pop(context);
              onSubmit(otpController.text.trim());
            }),
        AppDialogButton.secondary(
            label: context.l10n.cancel, onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}

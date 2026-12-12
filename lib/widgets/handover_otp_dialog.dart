import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'ui/app_dialog.dart';

class HandoverOtpDialog extends StatelessWidget {
  final Function(String) onSubmit;
  const HandoverOtpDialog({super.key, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    final TextEditingController otpController = TextEditingController();
    return AppDialog(
      icon: Icons.lock_open_rounded,
      title: 'ยืนยันการรับของ',
      message: 'ขอรหัส 6 หลักจากอีกฝ่ายตอนได้รับของแล้ว',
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
            label: 'ยืนยัน',
            onPressed: () {
              Navigator.pop(context);
              onSubmit(otpController.text.trim());
            }),
        AppDialogButton.secondary(
            label: 'ยกเลิก', onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/auth_repository.dart';
import '../theme/app_theme.dart';
import 'ui/app_dialog.dart';
import '../l10n/l10n.dart';

/// The "you must verify your email before doing X" dialog, shown before
/// gated actions (posting a listing, submitting an offer). Previously
/// duplicated verbatim in `add_post_screen.dart` and `item_detail_screen.dart`
/// — including the same async/`mounted`-guard bug, fixed in only one of the
/// two copies until this extraction. [message] is the action-specific body
/// text; [themeColor] matches the calling screen's accent color.
void showEmailVerificationDialog(
  BuildContext context, {
  required String message,
  required Color themeColor,
}) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return AppDialog(
        icon: Icons.mark_email_unread_outlined,
        color: themeColor,
        title: context.l10n.verifyEmailTitle,
        message: message,
        actions: [
          AppDialogButton.primary(
            label: context.l10n.resendVerifyEmail,
            color: themeColor,
            onPressed: () async {
              try {
                await context.read<AuthRepository>().sendEmailVerification();
                // `context` is the caller's own context (the screen behind
                // the dialog), not `dialogContext` — guard each on its own
                // `mounted` instead of using dialogContext.mounted as a
                // stand-in for both.
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(L10n.t.verifyEmailResent),
                      backgroundColor: themeColor,
                      behavior: SnackBarBehavior.floating));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(e.toString()),
                      backgroundColor: AppColors.danger,
                      behavior: SnackBarBehavior.floating));
                }
              }
            },
          ),
          AppDialogButton.secondary(
            label: context.l10n.close,
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      );
    },
  );
}

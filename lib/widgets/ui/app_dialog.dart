import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// The one dialog look used across the app: a soft tinted icon badge, a
/// centred title and message, optional extra content, then full-width
/// buttons stacked with the main action on top.
class AppDialog extends StatelessWidget {
  final IconData? icon;

  /// Accent for the icon badge (primary, danger, warning, gold, student…).
  final Color color;
  final String title;
  final String? message;

  /// Extra content under the message (a text field, a form, a list…).
  final Widget? body;

  /// Usually [AppDialogButton]s, main action first.
  final List<Widget> actions;

  const AppDialog({
    super.key,
    this.icon,
    this.color = AppColors.primary,
    required this.title,
    this.message,
    this.body,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (icon != null) ...[
                Center(child: DialogIconBadge(icon: icon!, color: color)),
                const SizedBox(height: 16),
              ],
              Text(title, textAlign: TextAlign.center, style: AppText.title),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(message!,
                    textAlign: TextAlign.center,
                    style: AppText.bodySecondary.copyWith(fontSize: 15)),
              ],
              if (body != null) ...[
                const SizedBox(height: 20),
                body!,
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 24),
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  actions[i],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Round soft-tinted badge with a coloured icon, shown at the top of dialogs.
class DialogIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const DialogIconBadge({super.key, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }
}

enum _ButtonKind { primary, secondary, quiet }

/// Full-width dialog button.
/// - [AppDialogButton.primary]: filled, for the main action ([color] = red
///   for deletes).
/// - [AppDialogButton.secondary]: outlined, for cancel / the other choice.
/// - [AppDialogButton.quiet]: text only, for a third, low-key choice.
class AppDialogButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final Widget? child;
  final _ButtonKind _kind;

  const AppDialogButton.primary(
      {super.key, required this.label, this.onPressed, this.color, this.child})
      : _kind = _ButtonKind.primary;

  const AppDialogButton.secondary(
      {super.key, required this.label, this.onPressed, this.color})
      : _kind = _ButtonKind.secondary,
        child = null;

  const AppDialogButton.quiet(
      {super.key, required this.label, this.onPressed, this.color})
      : _kind = _ButtonKind.quiet,
        child = null;

  @override
  Widget build(BuildContext context) {
    final content = child ?? Text(label);
    switch (_kind) {
      case _ButtonKind.primary:
        return ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
          ),
          child: content,
        );
      case _ButtonKind.secondary:
        return OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: color ?? AppColors.ink,
            minimumSize: const Size.fromHeight(50),
            textStyle: AppText.subtitle,
          ),
          child: content,
        );
      case _ButtonKind.quiet:
        return TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: color ?? AppColors.inkSecondary,
            minimumSize: const Size.fromHeight(44),
            textStyle: AppText.subtitle,
          ),
          child: content,
        );
    }
  }
}

/// A one-button information dialog ("got it").
Future<void> showNoticeDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  Color color = AppColors.primary,
  String? okLabel,
  Key? okKey,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AppDialog(
      icon: icon,
      color: color,
      title: title,
      message: message,
      actions: [
        AppDialogButton.primary(
            key: okKey,
            label: okLabel ?? context.l10n.ok,
            onPressed: () => Navigator.pop(dialogContext)),
      ],
    ),
  );
}

/// Ask the user to confirm. Resolves true only when they tap the confirm
/// button. [destructive] makes the badge and confirm button red.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  Key? confirmKey,
}) async {
  final color = destructive ? AppColors.danger : AppColors.primary;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      icon: icon,
      color: color,
      title: title,
      message: message,
      actions: [
        AppDialogButton.primary(
            key: confirmKey,
            label: confirmLabel,
            color: color,
            onPressed: () => Navigator.pop(dialogContext, true)),
        AppDialogButton.secondary(
            label: cancelLabel ?? context.l10n.cancel,
            onPressed: () => Navigator.pop(dialogContext, false)),
      ],
    ),
  );
  return result ?? false;
}

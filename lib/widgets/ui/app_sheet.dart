import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Opens a bottom sheet with the app's one sheet look (white, rounded top,
/// safe-area aware, grows with the keyboard). Build the content with
/// [SheetFrame].
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
    builder: builder,
  );
}

/// Shared sheet layout: drag handle, title row with a round close button,
/// optional subtitle, the content, then an optional footer (main button).
class SheetFrame extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;

  /// Cap the sheet at this share of the screen height; the content scrolls
  /// inside when taller. Null lets the content decide.
  final double? maxHeightFactor;

  const SheetFrame({
    super.key,
    this.title,
    this.subtitle,
    required this.child,
    this.footer,
    this.maxHeightFactor,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
                color: AppColors.hairline,
                borderRadius: BorderRadius.circular(2)),
          ),
        ),
        if (title != null) ...[
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title!, style: AppText.title),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(subtitle!, style: AppText.bodySecondary),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const SheetCloseButton(),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (maxHeightFactor != null)
          Flexible(child: child)
        else
          child,
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.xl, AppSpace.md, AppSpace.xl, 0),
            child: footer,
          ),
        SizedBox(height: AppSpace.xl + media.viewInsets.bottom),
      ],
    );
    return SafeArea(
      top: false,
      child: maxHeightFactor == null
          ? column
          : ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: media.size.height * maxHeightFactor!),
              child: column,
            ),
    );
  }
}

/// Round grey close button used in sheet headers.
class SheetCloseButton extends StatelessWidget {
  const SheetCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      shape: const CircleBorder(),
      child: InkWell(
        key: const Key('sheet-close'),
        customBorder: const CircleBorder(),
        onTap: () => Navigator.maybePop(context),
        child: const Padding(
          padding: EdgeInsets.all(8),
          child:
              Icon(Icons.close_rounded, size: 20, color: AppColors.inkSecondary),
        ),
      ),
    );
  }
}

/// One tappable row in a sheet: icon in a soft circle, label, optional
/// hint underneath, and a check when [selected].
class SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? hint;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const SheetOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.hint,
    this.selected = false,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.xl, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? color : color.withValues(alpha: 0.10),
              ),
              child: Icon(icon,
                  size: 20, color: selected ? Colors.white : color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppText.body.copyWith(
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500)),
                  if (hint != null)
                    Text(hint!, style: AppText.caption),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: color, size: 22),
          ],
        ),
      ),
    );
  }
}

/// Pill chip for multi-select lists in sheets.
class SheetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SheetChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(
          side: BorderSide(
              color: selected ? AppColors.primary : AppColors.hairline)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(label,
              style: AppText.label.copyWith(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? Colors.white : AppColors.ink)),
        ),
      ),
    );
  }
}

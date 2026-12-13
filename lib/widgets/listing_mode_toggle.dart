import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

/// "แลกเปลี่ยน / ให้ฟรี" picker on the add-item and edit-item screens.
/// Shows a short explanation under it while "ให้ฟรี" is selected.
class ListingModeToggle extends StatelessWidget {
  final bool isGiveaway;
  final ValueChanged<bool> onChanged;

  const ListingModeToggle(
      {super.key, required this.isGiveaway, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              _segment(
                key: const Key('mode-trade'),
                selected: !isGiveaway,
                icon: Icons.swap_horiz_rounded,
                label: context.l10n.postModeTrade,
                color: AppColors.primary,
                onTap: () => onChanged(false),
              ),
              _segment(
                key: const Key('mode-giveaway'),
                selected: isGiveaway,
                icon: Icons.volunteer_activism_rounded,
                label: context.l10n.postModeGiveaway,
                color: AppColors.giveaway,
                onTap: () => onChanged(true),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          child: isGiveaway
              ? Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.giveawaySoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          size: 16, color: AppColors.giveaway),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(context.l10n.giveawayPostHint,
                            style: AppText.caption
                                .copyWith(color: AppColors.giveaway)),
                      ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _segment({
    required Key key,
    required bool selected,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        key: key,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md - 3),
            boxShadow: selected ? AppShadows.raised : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18, color: selected ? color : AppColors.inkTertiary),
              const SizedBox(width: 6),
              Text(label,
                  style: AppText.label.copyWith(
                      color: selected ? color : AppColors.inkSecondary,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

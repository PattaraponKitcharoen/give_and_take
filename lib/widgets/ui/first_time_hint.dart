import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/onboarding/onboarding_cubit.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// A small card that explains something the first time it is on screen,
/// until "Got it" is tapped. [guide] is one of [Guide]'s keys.
class FirstTimeHint extends StatelessWidget {
  const FirstTimeHint({
    super.key,
    required this.guide,
    required this.icon,
    required this.title,
    required this.message,
    this.margin = EdgeInsets.zero,
  });

  final String guide;
  final IconData icon;
  final String title;
  final String message;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final show =
        context.select<OnboardingCubit, bool>((c) => c.state.shouldShow(guide));
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !show
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: margin,
              child: Container(
                key: Key('hint-$guide'),
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 12, 6, 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(icon, size: 20, color: AppColors.primaryDark),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: AppText.label
                                  .copyWith(color: AppColors.primaryDark)),
                          const SizedBox(height: 3),
                          Text(message,
                              style: AppText.caption
                                  .copyWith(color: AppColors.ink, height: 1.5)),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              key: Key('hint-$guide-ok'),
                              onPressed: () => context
                                  .read<OnboardingCubit>()
                                  .markSeen(guide),
                              style: TextButton.styleFrom(
                                  foregroundColor: AppColors.primaryDark,
                                  visualDensity: VisualDensity.compact),
                              child: Text(context.l10n.gotIt),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

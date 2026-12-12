import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Graduation-cap icon shown after a verified student's name.
class StudentTag extends StatelessWidget {
  const StudentTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.studentVerified,
      // Nudged up a little so it lines up with the name's letters rather
      // than the Thai line box, which sits low.
      child: Transform.translate(
        offset: const Offset(0, -2),
        child: const Icon(Icons.school_rounded,
            key: Key('student-tag'), size: 26, color: AppColors.primary),
      ),
    );
  }
}

/// White-ringed check on the avatar's bottom-right: email verified.
class AvatarVerifiedBadge extends StatelessWidget {
  final double size;
  const AvatarVerifiedBadge({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('avatar-verified-badge'),
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: AppShadows.raised),
      child: Icon(Icons.verified_rounded, color: AppColors.primary, size: size),
    );
  }
}

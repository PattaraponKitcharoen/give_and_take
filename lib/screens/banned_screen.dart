import 'package:flutter/material.dart';
import 'delete_account_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';
import 'package:intl/intl.dart';

/// Shown instead of the app while the account is banned. The block itself
/// is enforced by Firestore rules and the Cloud Functions; this screen
/// tells the user why and until when.
class BannedScreen extends StatelessWidget {
  final UserModel user;
  const BannedScreen({super.key, required this.user});

  String _formatDate(BuildContext context, DateTime d) {
    if (context.l10n.localeName != 'th') {
      return DateFormat('d MMM y, HH:mm', 'en').format(d.toLocal());
    }
    const months = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.'
    ];
    final local = d.toLocal();
    final time =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return '${local.day} ${months[local.month - 1]} ${local.year + 543} เวลา $time น.';
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthRepository>().signOut();
    // The root shows LoginScreen once signed out; close what's on top.
    if (context.mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final until = user.bannedUntil;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.of(AppColors.danger),
                  boxShadow: AppShadows.glow(AppColors.danger),
                ),
                child: const Icon(Icons.block_rounded,
                    color: Colors.white, size: 40),
              ),
              const SizedBox(height: 24),
              Text(context.l10n.accountSuspended,
                  style: AppText.display, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                until == null
                    ? context.l10n.suspendedPermanent
                    : context.l10n.suspendedUntil(_formatDate(context, until)),
                style: AppText.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: AppShadows.raised,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.reason, style: AppText.overlineFor(context)),
                    const SizedBox(height: 6),
                    Text(
                        user.banReason.isNotEmpty
                            ? user.banReason
                            : context.l10n.violatedTerms,
                        style: AppText.body),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.suspendedExplain,
                style: AppText.caption,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _logout(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size.fromHeight(52),
                    side: const BorderSide(color: AppColors.hairline),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  child: Text(context.l10n.logout),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DeleteAccountScreen())),
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.inkSecondary),
                child: Text(context.l10n.deleteAccount),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

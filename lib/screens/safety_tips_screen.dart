import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

/// "Trade safely": short tips and common questions, opened from Settings.
class SafetyTipsScreen extends StatelessWidget {
  const SafetyTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final tips = [
      (Icons.storefront_outlined, t.tip1Title, t.tip1Body),
      (Icons.search_rounded, t.tip2Title, t.tip2Body),
      (Icons.pin_outlined, t.tip3Title, t.tip3Body),
      (Icons.chat_bubble_outline_rounded, t.tip4Title, t.tip4Body),
      (Icons.flag_outlined, t.tip5Title, t.tip5Body),
    ];
    final faq = [
      (t.faq1Q, t.faq1A),
      (t.faq2Q, t.faq2A),
      (t.faq3Q, t.faq3A),
      (t.faq4Q, t.faq4A),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(t.tradeSafely)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.xxxl),
        children: [
          for (final (icon, title, body) in tips)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpace.md),
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                    color: AppColors.hairline.withValues(alpha: 0.6)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                        color: AppColors.primarySoft, shape: BoxShape.circle),
                    child: Icon(icon, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppText.subtitle),
                        const SizedBox(height: 4),
                        Text(body, style: AppText.bodySecondary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, AppSpace.xl, 4, AppSpace.sm),
            child: Text(t.faq,
                style: AppText.label.copyWith(color: AppColors.inkSecondary)),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border:
                  Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (q, a) in faq)
                  Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Text(q,
                          style: AppText.body
                              .copyWith(fontWeight: FontWeight.w500)),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      expandedAlignment: Alignment.centerLeft,
                      children: [Text(a, style: AppText.bodySecondary)],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'ui/app_dialog.dart';
import '../l10n/l10n.dart';

class RatingReviewDialog extends StatefulWidget {
  final Function(int, String) onSubmit;
  const RatingReviewDialog({super.key, required this.onSubmit});

  @override
  State<RatingReviewDialog> createState() => _RatingReviewDialogState();
}

class _RatingReviewDialogState extends State<RatingReviewDialog> {
  int selectedRating = 5;
  final TextEditingController commentController = TextEditingController();

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: Icons.star_rounded,
      color: AppColors.gold,
      title: context.l10n.rateTradeTitle,
      message: context.l10n.rateTradeMessage,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Plain tappable stars: IconButton's 48pt tap boxes pushed the
          // fifth star past the dialog edge on a 390pt-wide phone.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (idx) => GestureDetector(
                key: Key('rating-star-${idx + 1}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => selectedRating = idx + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Icon(
                      idx < selectedRating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppColors.gold,
                      size: 42),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
              controller: commentController,
              maxLines: 3,
              style: AppText.body,
              decoration: InputDecoration(
                  hintText: context.l10n.reviewHint,
                  fillColor: AppColors.surfaceMuted)),
        ],
      ),
      actions: [
        AppDialogButton.primary(
            label: context.l10n.submitRating,
            onPressed: () {
              Navigator.pop(context);
              widget.onSubmit(selectedRating, commentController.text.trim());
            }),
        AppDialogButton.secondary(
            label: context.l10n.later, onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}

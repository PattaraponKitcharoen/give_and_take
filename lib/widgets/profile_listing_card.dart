import 'package:flutter/material.dart';
import '../constants/listing_photo.dart';
import '../models/listing_model.dart';
import '../screens/item_detail_screen.dart';
import '../theme/app_theme.dart';
import 'ui/glass.dart';
import '../l10n/l10n.dart';

/// Listing card for the profile grids. Same shape as the Home card (3:4
/// photo inside a padded card, coin chip on the photo) without the owner
/// row, since every card on a profile belongs to that person. Traded items
/// get a status tag and a dimmed photo.
class ProfileListingCard extends StatelessWidget {
  final ListingModel item;

  const ProfileListingCard({super.key, required this.item});

  static const double _gridSpacing = 12;
  static const double _cardPadding = 6;

  /// Two per row, sized for the 3:4 photo plus the title line.
  static SliverGridDelegate gridDelegate(BuildContext context,
      {double horizontalPadding = 16}) {
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context);
    final cellWidth = (width - horizontalPadding * 2 - _gridSpacing) / 2;
    final photoHeight =
        (cellWidth - _cardPadding * 2) * kListingPhotoHeightRatio;
    final textBlock = 10 + scale.scale(14) * 1.3 + 8 + 4;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: _gridSpacing,
      mainAxisSpacing: _gridSpacing,
      mainAxisExtent: photoHeight + _cardPadding * 2 + textBlock,
    );
  }

  @override
  Widget build(BuildContext context) {
    final thumbnail = item.thumbnailUrl;
    final isTraded = item.status != 'active';
    final isCompleted = item.status == 'completed';

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.raised,
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => ItemDetailScreen(listing: item))),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
            ),
            padding: const EdgeInsets.all(_cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: kListingPhotoAspectRatio,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: AppColors.surfaceMuted,
                          child: thumbnail.isNotEmpty
                              ? Image.network(thumbnail,
                                  fit: BoxFit.cover,
                                  color: isTraded
                                      ? Colors.black.withValues(alpha: 0.35)
                                      : null,
                                  colorBlendMode:
                                      isTraded ? BlendMode.darken : null)
                              : const Center(
                                  child: Icon(Icons.image_outlined,
                                      size: 36, color: AppColors.inkTertiary)),
                        ),
                        if (isTraded)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: isCompleted
                                      ? Colors.black.withValues(alpha: 0.6)
                                      : AppColors.warning,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill)),
                              child: Text(
                                  isCompleted ? context.l10n.tradedDone : context.l10n.trading,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: Glass(
                            tint: item.isGiveaway
                                ? AppColors.giveaway
                                : AppColors.ink,
                            opacity: item.isGiveaway ? 0.88 : 0.42,
                            blur: 12,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(
                                  item.isGiveaway
                                      ? Icons.volunteer_activism_rounded
                                      : Icons.toll_rounded,
                                  color: Colors.white,
                                  size: 12),
                              const SizedBox(width: 4),
                              Text(
                                  item.isGiveaway
                                      ? context.l10n.free
                                      : '${item.estimatedCoins}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2))
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
                  child: Text(item.title,
                      style: AppText.label.copyWith(fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

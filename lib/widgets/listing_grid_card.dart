import 'package:flutter/material.dart';
import '../models/public_profile.dart';
import '../models/listing_model.dart';
import '../repositories/user_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../screens/item_detail_screen.dart';
import '../constants/listing_photo.dart';
import '../theme/app_theme.dart';
import 'ui/glass.dart';
import '../l10n/l10n.dart';

/// The item card used by both the main feed grid (home_screen.dart) and the
/// student-only listings screen — pulled out once both needed the exact same
/// card so a future tweak doesn't have to be made twice.
class ListingGridCard extends StatelessWidget {
  final ListingModel item;
  final bool isWishlisted;
  final Future<void> Function(ListingModel item) onToggleWishlist;
  // "~1.2 กม." from the viewer; shown on the photo when given.
  final String? distanceLabel;

  const ListingGridCard({
    super.key,
    required this.item,
    required this.isWishlisted,
    required this.onToggleWishlist,
    this.distanceLabel,
  });

  static const double _gridSpacing = 12;
  static const double _cardPadding = 6;

  /// Two cards per row, each sized so the photo shows at the listing's own
  /// 3:4 portrait shape with the title and owner row under it.
  /// [horizontalPadding] is the grid's padding on each side.
  static SliverGridDelegate gridDelegate(BuildContext context,
      {double horizontalPadding = AppSpace.page}) {
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context);
    final cellWidth = (width - horizontalPadding * 2 - _gridSpacing) / 2;
    final photoHeight =
        (cellWidth - _cardPadding * 2) * kListingPhotoHeightRatio;
    // Matches the text block in build(): paddings + title line + gap +
    // owner row, plus a few pixels of slack for font metrics.
    final textBlock = 10 +
        scale.scale(14) * 1.3 +
        6 +
        (scale.scale(11) * 1.35).clamp(16, double.infinity) +
        4 +
        6;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: _gridSpacing,
      mainAxisSpacing: _gridSpacing,
      mainAxisExtent: photoHeight + _cardPadding * 2 + textBlock,
    );
  }

  Future<void> _handleToggleWishlist(BuildContext context) async {
    try {
      await onToggleWishlist(item);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(L10n.t.favoriteSaveFailed),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Small frosted label on the photo (price, distance).
  Widget _photoPill(IconData icon, String text,
      {Key? key, Color tint = AppColors.ink, double opacity = 0.42}) {
    return Glass(
      key: key,
      tint: tint,
      opacity: opacity,
      blur: 12,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.white, size: 10),
        const SizedBox(width: 3),
        Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w700)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = item.title;
    final coins = item.estimatedCoins;
    final thumbnail = item.thumbnailUrl;

    final ownerName =
        item.ownerName.trim().isEmpty ? context.l10n.defaultUserName : item.ownerName;
    final ratingScore = item.ownerRatingScores;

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
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => ItemDetailScreen(listing: item)));
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
            ),
            padding: const EdgeInsets.all(_cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Same 3:4 portrait shape the photo was cropped to.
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
                              ? Image.network(thumbnail, fit: BoxFit.cover)
                              : const Center(
                                  child: Icon(Icons.image_outlined,
                                      size: 36, color: AppColors.inkTertiary)),
                        ),
                        // Coins left, distance right. Each pill gets half the
                        // row and shrinks to fit, so a 5-digit price next to
                        // "~120 กม." never overlaps.
                        Positioned(
                          left: 6,
                          right: 6,
                          bottom: 6,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.bottomLeft,
                                  child: item.isGiveaway
                                      ? _photoPill(
                                          Icons.volunteer_activism_rounded,
                                          context.l10n.free,
                                          key: const Key('card-free'),
                                          tint: AppColors.giveaway,
                                          opacity: 0.88)
                                      : _photoPill(
                                          Icons.toll_rounded, '$coins',
                                          key: const Key('card-coins')),
                                ),
                              ),
                              if (distanceLabel != null) ...[
                                const SizedBox(width: 4),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.bottomRight,
                                    child: _photoPill(
                                        Icons.near_me_rounded, distanceLabel!,
                                        key: const Key('card-distance')),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () => _handleToggleWishlist(context),
                            child: Glass(
                              blur: 12,
                              opacity: 0.7,
                              child: SizedBox(
                                width: 30,
                                height: 30,
                                child: Icon(
                                    isWishlisted
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 16,
                                    color: isWishlisted
                                        ? AppColors.danger
                                        : AppColors.ink),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: AppText.label.copyWith(fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                StreamBuilder<PublicProfile?>(
                                  stream: context
                                      .read<UserRepository>()
                                      .getPublicProfileStream(item.ownerId),
                                  builder: (context, ownerSnapshot) {
                                    // Falls back to the listing's own (possibly
                                    // stale, snapshotted at creation time)
                                    // owner_profile_img until the live user doc
                                    // loads, so the avatar always reflects the
                                    // owner's current profile picture rather
                                    // than the one they had when they posted.
                                    final profileImg =
                                        ownerSnapshot.data?.profileImgUrl ??
                                            item.ownerProfileImg;
                                    return CircleAvatar(
                                        radius: 8,
                                        backgroundColor: AppColors.surfaceMuted,
                                        backgroundImage: profileImg.isNotEmpty
                                            ? NetworkImage(profileImg)
                                            : null,
                                        child: profileImg.isEmpty
                                            ? const Icon(Icons.person,
                                                size: 10,
                                                color: AppColors.inkTertiary)
                                            : null);
                                  },
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                    child: Text(ownerName,
                                        maxLines: 1,
                                        style: AppText.caption
                                            .copyWith(fontSize: 11),
                                        overflow: TextOverflow.ellipsis)),
                              ],
                            ),
                          ),
                          // No reviews yet: show nothing rather than "New".
                          if (ratingScore > 0) ...[
                            const Icon(Icons.star_rounded,
                                size: 13, color: AppColors.gold),
                            const SizedBox(width: 2),
                            Text(ratingScore.toStringAsFixed(1),
                                style: AppText.caption.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink)),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

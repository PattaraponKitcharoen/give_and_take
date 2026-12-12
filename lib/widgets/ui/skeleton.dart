import 'package:flutter/material.dart';

import '../../constants/listing_photo.dart';
import '../../theme/app_theme.dart';
import '../listing_grid_card.dart';

/// Grey placeholder shapes shown while a screen loads, in the layout of the
/// content that is coming, instead of a lone spinner. [Skeleton] fades its
/// child in and out; [SkeletonBox] is one grey block.
class Skeleton extends StatefulWidget {
  final Widget child;
  const Skeleton({super.key, required this.child});

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;
  final bool circle;

  const SkeletonBox(
      {super.key, this.width, this.height, this.radius = 6, this.circle = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.hairline,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// One placeholder in the shape of [ListingGridCard] (and ProfileListingCard).
class _ListingCardSkeleton extends StatelessWidget {
  final bool showOwner;
  const _ListingCardSkeleton({this.showOwner = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(
            aspectRatio: kListingPhotoAspectRatio,
            child: SkeletonBox(radius: AppRadius.md),
          ),
          const SizedBox(height: 10),
          const FractionallySizedBox(
              widthFactor: 0.8, child: SkeletonBox(height: 13)),
          if (showOwner) ...[
            const SizedBox(height: 8),
            const Row(children: [
              SkeletonBox(width: 16, height: 16, circle: true),
              SizedBox(width: 6),
              SkeletonBox(width: 50, height: 10),
            ]),
          ],
        ],
      ),
    );
  }
}

/// Feed-style grid of card placeholders, as a sliver (home screen).
class SliverListingGridSkeleton extends StatelessWidget {
  final int count;
  const SliverListingGridSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: ListingGridCard.gridDelegate(context),
      itemCount: count,
      itemBuilder: (_, __) =>
          const Skeleton(child: _ListingCardSkeleton()),
    );
  }
}

/// Feed-style grid of card placeholders as a scrollable box.
class ListingGridSkeleton extends StatelessWidget {
  final int count;
  final EdgeInsetsGeometry padding;
  final double horizontalPadding;
  final bool showOwner;
  final bool shrinkWrap;
  // Defaults to the feed card's grid; pass ProfileListingCard's for profiles.
  final SliverGridDelegate? gridDelegate;

  const ListingGridSkeleton({
    super.key,
    this.count = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpace.page),
    this.horizontalPadding = AppSpace.page,
    this.showOwner = true,
    this.shrinkWrap = false,
    this.gridDelegate,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      key: const Key('listing-grid-skeleton'),
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: gridDelegate ??
          ListingGridCard.gridDelegate(context,
              horizontalPadding: horizontalPadding),
      itemCount: count,
      itemBuilder: (_, __) =>
          Skeleton(child: _ListingCardSkeleton(showOwner: showOwner)),
    );
  }
}

/// Placeholder rows for lists (chats, notifications, wallet, my listings):
/// a thumbnail or avatar, then two lines of text.
class ListRowSkeleton extends StatelessWidget {
  final int count;
  final double leadingSize;
  final bool circleLeading;
  final EdgeInsetsGeometry padding;

  const ListRowSkeleton({
    super.key,
    this.count = 6,
    this.leadingSize = 56,
    this.circleLeading = false,
    this.padding =
        const EdgeInsets.symmetric(horizontal: AppSpace.page, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: const Key('list-row-skeleton'),
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      itemBuilder: (_, i) => Skeleton(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              SkeletonBox(
                  width: leadingSize,
                  height: leadingSize,
                  radius: AppRadius.md,
                  circle: circleLeading),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FractionallySizedBox(
                        // Vary the widths a little so it reads as text.
                        widthFactor: i.isEven ? 0.55 : 0.4,
                        child: const SkeletonBox(height: 13)),
                    const SizedBox(height: 8),
                    FractionallySizedBox(
                        widthFactor: i.isEven ? 0.85 : 0.7,
                        child: const SkeletonBox(height: 11)),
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

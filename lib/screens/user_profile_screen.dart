import 'package:flutter/material.dart';
import '../models/public_profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/report_repository.dart';
import '../widgets/report_sheet.dart';
import '../widgets/star_rating.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/user_repository.dart';
import '../repositories/listing_repository.dart';
import '../models/listing_model.dart';
import 'item_detail_screen.dart';
import '../widgets/ui/skeleton.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/student_tag.dart';
import '../widgets/profile_listing_card.dart';
import '../l10n/l10n.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;

  const UserProfileScreen({super.key, required this.userId});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final Color tealColor = AppColors.primary;
  final Color bgColor = AppColors.background;

  String _selectedTab = 'Active';
  List<Map<String, dynamic>> _reviewsData = [];
  bool _isLoadingReviews = true;

  @override
  void initState() {
    super.initState();
    _fetchReviewDetails();
  }

  Future<void> _fetchReviewDetails() async {
    try {
      final reviews = await context
          .read<UserRepository>()
          .getEnrichedReviews(widget.userId);
      if (mounted) {
        setState(() {
          _reviewsData = reviews;
          _isLoadingReviews = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingReviews = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.ink),
        actions: [
          if (widget.userId !=
              context.read<AuthRepository>().currentUser?.uid)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (_) => showReportSheet(context,
                  type: ReportTarget.user, targetId: widget.userId),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'report',
                  child: Row(children: [
                    const Icon(Icons.flag_outlined, color: AppColors.danger, size: 20),
                    const SizedBox(width: 10),
                    Text(context.l10n.reportUserTitle),
                  ]),
                ),
              ],
            ),
        ],
      ),
      body: StreamBuilder<PublicProfile?>(
          stream: context
              .read<UserRepository>()
              .getPublicProfileStream(widget.userId),
          builder: (context, userSnapshot) {
            if (userSnapshot.hasError) {
              return Center(child: Text(context.l10n.somethingWrong));
            }
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator(color: tealColor));
            }

            final userData = userSnapshot.data;
            if (userData == null) {
              return Center(child: Text(context.l10n.userNotFound));
            }

            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                width: 104,
                                height: 104,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.hairline,
                                  border:
                                      Border.all(color: Colors.white, width: 4),
                                  image: userData.profileImgUrl.isNotEmpty
                                      ? DecorationImage(
                                          image: NetworkImage(
                                              userData.profileImgUrl),
                                          fit: BoxFit.cover)
                                      : null,
                                  boxShadow: AppShadows.lifted,
                                ),
                                child: userData.profileImgUrl.isEmpty
                                    ? const Icon(Icons.person,
                                        size: 50, color: Colors.white)
                                    : null,
                              ),
                              if (userData.isEmailVerified)
                                const AvatarVerifiedBadge()
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                  child: Text(userData.name,
                                      style: AppText.display,
                                      overflow: TextOverflow.ellipsis)),
                              if (userData.isStudent) ...[
                                const SizedBox(width: 8),
                                const StudentTag(),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: userData.bio.trim().isEmpty
                                ? Text(context.l10n.userNoBio,
                                    textAlign: TextAlign.center,
                                    style: AppText.bodySecondary
                                        .copyWith(color: AppColors.inkTertiary))
                                : Text(userData.bio,
                                    textAlign: TextAlign.center,
                                    style: AppText.bodySecondary),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FutureBuilder<int>(
                                  future: context
                                      .read<ListingRepository>()
                                      .getActiveListingCount(widget.userId),
                                  builder: (context, itemSnap) {
                                    int itemCount = itemSnap.data ?? 0;
                                    return _buildStatPill(
                                        Icons.inventory_2_outlined,
                                        context.l10n.itemsCount(itemCount));
                                  }),
                              const SizedBox(width: 8),
                              FutureBuilder<int>(
                                  future: context
                                      .read<UserRepository>()
                                      .getTradeCount(widget.userId),
                                  builder: (context, tradeSnap) {
                                    int tradeCount = tradeSnap.data ?? 0;
                                    return _buildStatPill(
                                        Icons.swap_horiz, context.l10n.tradesCount(tradeCount));
                                  }),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _buildRatingCard(userData.rating, userData.ratingCount),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceMuted,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                              child: Row(
                                children: [
                                  Expanded(child: _buildTabButton('Active')),
                                  Expanded(child: _buildTabButton('Reviews')),
                                  Expanded(child: _buildTabButton('Traded')),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ];
              },
              body: switch (_selectedTab) {
                'Active' => _buildListingsGrid(
                    context
                        .read<ListingRepository>()
                        .getUserActiveListingsStream(widget.userId),
                    context.l10n.userNoItems),
                'Reviews' => _buildReviewsList(),
                // Items this user has already traded away — public, so anyone
                // can check their history before making an offer.
                _ => _buildListingsGrid(
                    context
                        .read<ListingRepository>()
                        .getUserListings(widget.userId, status: 'completed'),
                    context.l10n.noTradeHistory,
                    traded: true),
              },
            );
          }),
    );
  }

  Widget _buildStatPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: AppShadows.raised,
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(text, style: AppText.label.copyWith(fontSize: 13)),
        ],
      ),
    );
  }

  // Rating summary. With no reviews yet, say so instead of five empty
  // stars.
  Widget _buildRatingCard(double rating, int reviewCount) {
    final hasReviews = reviewCount > 0 && rating > 0;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.raised,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                gradient: AppGradients.of(AppColors.gold),
                shape: BoxShape.circle,
                boxShadow: AppShadows.glow(AppColors.gold)),
            child:
                const Icon(Icons.star_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasReviews)
                  Row(
                    children: [
                      Text(rating.toStringAsFixed(1), style: AppText.title),
                      const SizedBox(width: 8),
                      StarRating(rating: rating),
                    ],
                  )
                else
                  Text(context.l10n.noReviewsYet,
                      key: const Key('rating-no-reviews'),
                      style: AppText.subtitle),
                const SizedBox(height: 4),
                Text(
                    hasReviews
                        ? context.l10n.fromReviews(reviewCount)
                        : context.l10n.reviewsAfterTrade,
                    style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title) {
    bool isSelected = _selectedTab == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          boxShadow: isSelected ? AppShadows.raised : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                switch (title) {
                  'Active' => Icons.inventory_2,
                  'Reviews' => Icons.chat_bubble_outline,
                  _ => Icons.history,
                },
                size: 16,
                color: isSelected ? AppColors.primary : AppColors.inkTertiary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                  switch (title) {
                    'Active' => context.l10n.tabActive,
                    'Reviews' => context.l10n.tabReviews,
                    _ => context.l10n.tabTraded,
                  },
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label.copyWith(
                      color:
                          isSelected ? AppColors.ink : AppColors.inkSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  // [traded] greys the cards out with a "แลกไปแล้ว" badge — same look as
  // the Traded tab on your own profile (ProfileScreen._buildTradeHistoryGrid).
  Widget _buildListingsGrid(Stream<List<ListingModel>> stream, String emptyText,
      {bool traded = false}) {
    return StreamBuilder<List<ListingModel>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return ListingGridSkeleton(
                padding: const EdgeInsets.all(16),
                showOwner: false,
                gridDelegate: ProfileListingCard.gridDelegate(context));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
                child: Text(emptyText,
                    style: const TextStyle(color: AppColors.inkTertiary)));
          }

          final listings = snapshot.data!;
          return GridView.builder(
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
            gridDelegate: ProfileListingCard.gridDelegate(context),
            itemCount: listings.length,
            itemBuilder: (context, index) =>
                ProfileListingCard(item: listings[index]),
          );
        });
  }

  Widget _buildItemSide(
      BuildContext context, Map<String, dynamic>? item, String label,
      {bool isRight = false}) {
    final title = item?['title'] ?? context.l10n.deletedShort;
    final img = item?['thumbnail_url'] ?? '';

    Widget imageWidget = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppColors.hairline,
        image: img.isNotEmpty
            ? DecorationImage(image: NetworkImage(img), fit: BoxFit.cover)
            : null,
        border: Border.all(color: AppColors.hairline),
      ),
      child: img.isEmpty
          ? const Icon(Icons.image, size: 16, color: AppColors.inkTertiary)
          : null,
    );

    Widget textWidget = Expanded(
      child: Column(
        crossAxisAlignment:
            isRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 9, color: AppColors.inkTertiary)),
          Text(title,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: item == null ? AppColors.danger : AppColors.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );

    return GestureDetector(
      onTap: () {
        if (item != null) {
          final listing = ListingModel.fromJson(item, item['listing_id'] ?? '');
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => ItemDetailScreen(listing: listing)));
        }
      },
      child: Container(
        color: Colors.transparent,
        child: Row(
          mainAxisAlignment:
              isRight ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: isRight
              ? [textWidget, const SizedBox(width: 8), imageWidget]
              : [imageWidget, const SizedBox(width: 8), textWidget],
        ),
      ),
    );
  }

  Widget _buildTradedItemBox(BuildContext context,
      Map<String, dynamic>? ownerItem, Map<String, dynamic>? reviewerItem) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          Expanded(child: _buildItemSide(context, reviewerItem, context.l10n.partnerItem)),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: tealColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.hairline)),
            child: Icon(Icons.swap_horiz, size: 16, color: tealColor),
          ),
          Expanded(
              child: _buildItemSide(context, ownerItem, context.l10n.ownerItem,
                  isRight: true)),
        ],
      ),
    );
  }

  Widget _buildReviewsList() {
    if (_isLoadingReviews) {
      return Center(child: CircularProgressIndicator(color: tealColor));
    }

    if (_reviewsData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.chat_bubble_outline,
                size: 40, color: AppColors.hairline),
            const SizedBox(height: 12),
            Text(context.l10n.noReviewsYet,
                style: const TextStyle(color: AppColors.inkTertiary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _reviewsData.length,
      itemBuilder: (context, index) {
        final entry = _reviewsData[index];
        // getEnrichedReviews returns {review, name, img, myItem, theirItem};
        // this screen used to read rating/comment/reviewer_name off the top
        // level, so every review showed 0 stars, no text and "ผู้ใช้งาน".
        final data = Map<String, dynamic>.from(entry['review'] ?? {});
        final double rating = (data['rating'] ?? 0).toDouble();
        final String comment = data['comment'] ?? '';
        final DateTime? time = data['created_at'] != null
            ? (data['created_at'] is DateTime
                ? data['created_at']
                : (data['created_at']).toDate())
            : null;

        String timeText = '';
        if (time != null) {
          timeText = '${time.day}/${time.month}/${time.year}';
        }

        String reviewerName = entry['name'] ?? context.l10n.defaultUserName;
        String reviewerImg = entry['img'] ?? '';
        Map<String, dynamic>? ownerItem = entry['myItem'];
        Map<String, dynamic>? reviewerItem = entry['theirItem'];

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
            boxShadow: AppShadows.raised,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primarySoft,
                    backgroundImage: reviewerImg.isNotEmpty
                        ? NetworkImage(reviewerImg)
                        : null,
                    child: reviewerImg.isEmpty
                        ? Icon(Icons.person, color: tealColor)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                                child: Text(reviewerName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis)),
                            Text(timeText,
                                style: const TextStyle(
                                    color: AppColors.inkTertiary,
                                    fontSize: 11)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: List.generate(
                              5,
                              (starIndex) => Icon(
                                    starIndex < rating.floor()
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: AppColors.warning,
                                    size: 14,
                                  )),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (comment.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(comment,
                    style: const TextStyle(
                        color: AppColors.inkSecondary,
                        fontSize: 13,
                        height: 1.4)),
              ],
              if (ownerItem != null || reviewerItem != null)
                _buildTradedItemBox(context, ownerItem, reviewerItem),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/student_listings/student_listings_cubit.dart';
import '../cubits/student_listings/student_listings_state.dart';
import '../repositories/auth_repository.dart';
import '../repositories/listing_repository.dart';
import '../repositories/user_repository.dart';
import '../widgets/listing_grid_card.dart';
import '../widgets/ui/skeleton.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

/// Destination of the home feed's "Student" banner — every active listing
/// whose owner is a verified student (UserModel.isStudent), for people who
/// only want to trade with fellow students.
class StudentListingsScreen extends StatelessWidget {
  /// Also the destination of the "ให้ฟรี" banner, with [BannerFeed.giveaway].
  final BannerFeed feed;
  const StudentListingsScreen({super.key, this.feed = BannerFeed.student});

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthRepository>().currentUser?.uid ?? '';

    return BlocProvider(
      create: (context) => StudentListingsCubit(
        listingRepository: context.read<ListingRepository>(),
        userRepository: context.read<UserRepository>(),
        currentUserId: currentUserId,
        feed: feed,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(feed == BannerFeed.giveaway
              ? context.l10n.giveawayItems
              : context.l10n.studentItems),
          centerTitle: true,
        ),
        body: BlocBuilder<StudentListingsCubit, StudentListingsState>(
          builder: (context, state) {
            if (state is StudentListingsLoading) {
              return const ListingGridSkeleton(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
                  horizontalPadding: 20);
            }
            if (state is StudentListingsError) {
              return Center(child: Text(context.l10n.loadError));
            }
            if (state is StudentListingsLoaded) {
              if (state.items.isEmpty) {
                return Center(
                    child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    feed == BannerFeed.giveaway
                        ? context.l10n.noGiveawayItems
                        : context.l10n.noStudentItems,
                    textAlign: TextAlign.center,
                    style: AppText.bodySecondary,
                  ),
                ));
              }

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                gridDelegate: ListingGridCard.gridDelegate(context,
                    horizontalPadding: 20),
                itemCount: state.items.length,
                itemBuilder: (context, index) {
                  final item = state.items[index];
                  final isWishlisted = state.wishlist.contains(item.listingId);
                  return ListingGridCard(
                    item: item,
                    isWishlisted: isWishlisted,
                    onToggleWishlist: (item) => context
                        .read<StudentListingsCubit>()
                        .toggleWishlist(item),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

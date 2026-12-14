import 'dart:async';
import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart'; // 🟢 เพิ่ม BLoC
import 'item_search_delegate.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import 'student_listings_screen.dart';
import '../cubits/student_listings/student_listings_cubit.dart' show BannerFeed;
import 'match_screen.dart';
import '../cubits/match/match_badge_cubit.dart';
import '../repositories/match_repository.dart';
import '../cubits/home/home_cubit.dart';
import '../cubits/location/location_cubit.dart';
import '../models/place_location.dart';
import '../repositories/location_repository.dart';
import '../cubits/home/home_state.dart';
import '../repositories/listing_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/chat_repository.dart';
import '../models/user_model.dart';
import '../widgets/listing_grid_card.dart';
import '../widgets/ui/skeleton.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/app_sheet.dart';
import '../widgets/ui/empty_state.dart';
import 'add_post_screen.dart';
import '../l10n/l10n.dart';
import '../widgets/ui/coach_tour.dart';
import '../onboarding/tours.dart';
import '../cubits/onboarding/onboarding_cubit.dart';
import '../l10n/option_labels.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color tealColor = AppColors.primary;
  final Color bgColor = AppColors.background;

  String? get currentUserId => context.read<AuthRepository>().currentUser?.uid;

  // The carousel loops: the PageView has a huge page count and starts in
  // the middle, so swiping past the last banner shows the first again (and
  // back from the first shows the last). Real banner = page % _bannerCount.
  static const int _bannerCount = 3;
  static const int _bannerLoopStart = _bannerCount * 1000;
  final PageController _bannerPageController =
      PageController(initialPage: _bannerLoopStart);
  int _currentBannerPage = 0;
  // Auto-advances the banner carousel; restarted whenever the page changes
  // so a manual swipe gets a full 5 s before the next automatic move.
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    _restartBannerTimer();
  }

  void _restartBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_bannerPageController.hasClients) return;
      _bannerPageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerPageController.dispose();
    super.dispose();
  }

  final List<String> _allCategories = [
    'Wishlists',
    'อุปกรณ์ไอที & แก็ดเจ็ต',
    'แฟชั่น & เครื่องแต่งกาย',
    'เกม & ของเล่น',
    'ของใช้ในบ้าน & เฟอร์นิเจอร์',
    'ดนตรี & ศิลปะ',
    'หนังสือ & เครื่องเขียน',
    'กีฬา & กิจกรรมกลางแจ้ง',
    'สุขภาพ & ความงาม',
    'อุปกรณ์สัตว์เลี้ยง',
    'ยานพาหนะ & อะไหล่',
    'อื่นๆ (Miscellaneous)'
  ];

  /// Tapping the location bar: ask again (shows the system prompt if the
  /// user hasn't decided yet) and explain what's wrong if it still fails.
  Future<void> _refreshLocation() async {
    final cubit = context.read<LocationCubit>();
    await cubit.refresh(askPermission: true);
    if (!mounted) return;
    final issue = cubit.state.issue;
    if (issue == null) return;
    _showSnackBar(switch (issue) {
      LocationIssue.serviceOff => context.l10n.gpsOff,
      LocationIssue.denied => context.l10n.locationDenied,
      LocationIssue.deniedForever => context.l10n.locationDeniedForever,
      LocationIssue.failed => context.l10n.locationFailed,
    });
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showSortOptions(BuildContext parentContext) {
    final cubit = parentContext.read<HomeCubit>();
    showAppSheet(
      parentContext,
      builder: (context) {
        return BlocProvider.value(
          value: cubit,
          child: BlocBuilder<HomeCubit, HomeState>(builder: (context, state) {
            final sortBy = state is HomeLoaded ? state.sortBy : 'newest';
            void pick(String value) {
              cubit.updateSort(value);
              Navigator.pop(context);
            }

            return SheetFrame(
              title: context.l10n.sortBy,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SheetOption(
                    icon: Icons.schedule_rounded,
                    label: context.l10n.sortNewest,
                    selected: sortBy == 'newest',
                    onTap: () => pick('newest'),
                  ),
                  SheetOption(
                    icon: Icons.near_me_outlined,
                    label: context.l10n.sortNearest,
                    hint: state is HomeLoaded && state.userLocation == null
                        ? context.l10n.needLocationFirst
                        : null,
                    selected: sortBy == 'nearest',
                    onTap: () {
                      pick('nearest');
                      if (context.read<LocationCubit>().state.location ==
                          null) {
                        _refreshLocation();
                      }
                    },
                  ),
                  SheetOption(
                    icon: Icons.trending_up_rounded,
                    label: context.l10n.sortValueAsc,
                    selected: sortBy == 'coins_asc',
                    onTap: () => pick('coins_asc'),
                  ),
                  SheetOption(
                    icon: Icons.trending_down_rounded,
                    label: context.l10n.sortValueDesc,
                    selected: sortBy == 'coins_desc',
                    onTap: () => pick('coins_desc'),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  void _showAllCategoriesPopup(BuildContext parentContext) {
    final cubit = parentContext.read<HomeCubit>();
    showAppSheet(
      parentContext,
      builder: (context) {
        return BlocProvider.value(
          value: cubit,
          child: BlocBuilder<HomeCubit, HomeState>(builder: (context, state) {
            final selectedCategories =
                state is HomeLoaded ? state.selectedCategories : ['All'];
            return SheetFrame(
              title: context.l10n.chooseCategories,
              subtitle: context.l10n.chooseManyCategories,
              maxHeightFactor: 0.8,
              footer: ElevatedButton(
                key: const Key('categories-done'),
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52)),
                child: Text(context.l10n.done),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: ['All', ..._allCategories]
                      .map((cat) => SheetChip(
                            label: optionLabel(context, cat),
                            selected: selectedCategories.contains(cat),
                            onTap: () => cubit.toggleCategory(cat),
                          ))
                      .toList(),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => HomeCubit(
            listingRepository: context.read<ListingRepository>(),
            userRepository: context.read<UserRepository>(),
            currentUserId: currentUserId ?? '',
          )
            ..setUserLocation(context.read<LocationCubit>().state.location)
            ..fetchItems(),
        ),
        BlocProvider(
          create: (context) => MatchBadgeCubit(
            matchRepository: context.read<MatchRepository>(),
            userId: currentUserId ?? '',
          ),
        ),
      ],
      child: Builder(builder: (context) {
        return BlocListener<LocationCubit, LocationState>(
          listenWhen: (a, b) => a.location != b.location,
          listener: (context, loc) =>
              context.read<HomeCubit>().setUserLocation(loc.location),
          child: Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              backgroundColor: bgColor,
              elevation: 0,
              titleSpacing: AppSpace.page,
              title: Row(
                children: [
                  Image.asset('assets/logo.png',
                      width: 34, height: 34, fit: BoxFit.contain),
                  const SizedBox(width: 8),
                  // The font's line box reserves room for Thai marks, so a
                  // Latin-only title sits ~3pt above the logo and buttons.
                  Transform.translate(
                    offset: const Offset(0, 3),
                    child: const Text('Give & Take',
                        style: TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            fontSize: 21)),
                  ),
                ],
              ),
              actions: [
                StreamBuilder<bool>(
                  stream: currentUserId != null
                      ? context
                          .read<ChatRepository>()
                          .hasUnreadNotifications(currentUserId!)
                      : Stream.value(false),
                  builder: (context, snapshot) {
                    bool hasUnreadNoti = snapshot.data ?? false;

                    return Container(
                      margin: const EdgeInsets.only(right: 10),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.hairline)),
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.notifications_none_rounded,
                                color: AppColors.ink, size: 22),
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const NotificationScreen())),
                          ),
                          if (hasUnreadNoti)
                            Positioned(
                                right: 9,
                                top: 9,
                                child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                        color: AppColors.danger,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 1.5)))),
                        ],
                      ),
                    );
                  },
                ),
                StreamBuilder<UserModel>(
                  stream: currentUserId != null
                      ? context
                          .read<UserRepository>()
                          .getUserStream(currentUserId!)
                      : const Stream.empty(),
                  builder: (context, snapshot) {
                    String profileImg = '';
                    if (snapshot.hasData) {
                      profileImg = snapshot.data!.profileImgUrl;
                    }
                    return GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ProfileScreen())),
                      child: Container(
                        margin: const EdgeInsets.only(right: AppSpace.page - 8),
                        width: 42,
                        height: 42,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.hairline)),
                        child: CircleAvatar(
                          backgroundColor: AppColors.surfaceMuted,
                          backgroundImage: profileImg.isNotEmpty
                              ? NetworkImage(profileImg)
                              : null,
                          child: profileImg.isEmpty
                              ? const Icon(Icons.person,
                                  color: AppColors.inkTertiary, size: 20)
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            // CustomScrollView + slivers instead of a SingleChildScrollView
            // wrapping a Column: the product grid below is a SliverGrid, so
            // only items actually scrolled into view get built, instead of
            // every item in the feed being laid out up front (which is what
            // GridView.builder's `shrinkWrap: true` was forcing to make it
            // fit inside a box-constrained Column/ScrollView).
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchBar(context),
                      _buildLocationBar(),
                      _buildBannerCarousel(),
                      CoachTarget(
                        id: 'home.categories',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionHeader(
                                context.l10n.categories, context.l10n.seeAll,
                                onTrailingTap: () =>
                                    _showAllCategoriesPopup(context)),
                            _buildCategoryChips(context),
                          ],
                        ),
                      ),
                      // The grid follows the chips directly, no heading.
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                _buildProductGrid(context),
                // 30 + room for the floating glass nav bar.
                SliverToBoxAdapter(
                    child: SizedBox(
                        height: 30 + MediaQuery.paddingOf(context).bottom)),
              ],
            ),
          ),
        );
      }),
    );
  }

  // Slim, pill-shaped search field and a round filter button beside it.
  Widget _buildSearchBar(BuildContext context) {
    const height = 44.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, 8, AppSpace.page, 4),
      child: Row(
        children: [
          Expanded(
            child: CoachTarget(
              id: 'home.search',
              child: GestureDetector(
                onTap: () => showSearch(
                    context: context, delegate: ItemSearchDelegate()),
                child: Container(
                  height: height,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.hairline)),
                  child: Row(children: [
                    const Icon(Icons.search_rounded,
                        color: AppColors.inkSecondary, size: 20),
                    const SizedBox(width: 8),
                    Text(context.l10n.searchItems,
                        style: AppText.bodySecondary
                            .copyWith(color: AppColors.inkTertiary))
                  ]),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CoachTarget(
            id: 'home.sort',
            child: GestureDetector(
              key: const Key('home-filter'),
              onTap: () => _showSortOptions(context),
              child: Container(
                  width: height,
                  height: height,
                  decoration: const BoxDecoration(
                      color: AppColors.ink, shape: BoxShape.circle),
                  child: const Icon(Icons.tune_rounded,
                      color: Colors.white, size: 20)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, 12, AppSpace.page, 4),
      child: Row(
        children: [
          BlocBuilder<LocationCubit, LocationState>(
            builder: (context, loc) {
              final name = loc.location?.displayName ?? '';
              final label = name.isNotEmpty
                  ? name
                  : (loc.location != null
                      ? context.l10n.currentLocation
                      : context.l10n.tapToUseLocation);
              // Pin, place name and refresh share one 20 px line, each
              // centred in it. The text drops the extra line height above
              // and below the glyphs (Thai fonts reserve a lot), otherwise
              // it sits visibly off the icons.
              Widget slot(Widget child) =>
                  SizedBox(height: 20, child: Center(child: child));
              const spinner = SizedBox(
                  height: 14,
                  width: 14,
                  child: CircularProgressIndicator(strokeWidth: 2));
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: loc.loading ? null : _refreshLocation,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    slot(const Icon(Icons.location_on_outlined,
                        color: AppColors.primary, size: 18)),
                    const SizedBox(width: 6),
                    // First read: a grey bar where the place name will go
                    // (the tiny spinner looked like a stray dot).
                    slot(loc.loading && loc.location == null
                        ? const Skeleton(
                            key: Key('location-skeleton'),
                            child: SkeletonBox(width: 110, height: 12))
                        : Text(label,
                            style: AppText.label.copyWith(height: 1.0),
                            textHeightBehavior: const TextHeightBehavior(
                                applyHeightToFirstAscent: false,
                                applyHeightToLastDescent: false),
                            strutStyle: const StrutStyle(
                                height: 1.0, forceStrutHeight: true))),
                    const SizedBox(width: 6),
                    // Refresh the location on demand; spins while reading.
                    if (loc.loading && loc.location != null)
                      slot(spinner)
                    else if (!loc.loading)
                      slot(const Icon(Icons.refresh_rounded,
                          key: Key('location-refresh'),
                          color: AppColors.inkSecondary,
                          size: 18)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Shared look for both carousel banners: solid deep colour, a fine
  // highlight in the corner, small overline chip and a large headline.
  Widget _bannerShell(
      {required Color color,
      required IconData chipIcon,
      required String chip,
      required String headline,
      Widget? footer}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpace.page),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, 0.16)!,
            color,
            Color.lerp(color, Colors.black, 0.12)!
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: 0.22),
              blurRadius: 16,
              offset: const Offset(0, 6)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
                decoration: BoxDecoration(gradient: AppGradients.gloss)),
          ),
          Positioned(
            right: -40,
            top: -50,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10), width: 22),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppRadius.pill)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(chipIcon, color: Colors.white, size: 12),
                      const SizedBox(width: 5),
                      Text(chip,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.4))
                    ])),
                const SizedBox(height: 12),
                // Shrinks instead of overflowing when a translation or a
                // large system font size makes the headline too tall.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(headline,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            height: 1.25)),
                  ),
                ),
                if (footer != null) ...[const SizedBox(height: 10), footer],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Entry to "แลกตามความต้องการ" (want-based matching). Shows how many
  // matches the user hasn't opened yet.
  Widget _buildMatchBanner() {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (context) => const MatchScreen())),
      child: BlocBuilder<MatchBadgeCubit, int>(
        builder: (context, unseen) => Stack(
          children: [
            Positioned.fill(
              child: _bannerShell(
                color: AppColors.primary,
                chipIcon: Icons.sync_alt_rounded,
                chip: context.l10n.bannerMatchChip,
                headline: context.l10n.bannerMatchHeadline,
                footer: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                      unseen > 0
                          ? context.l10n.viewMatches
                          : context.l10n.getStarted,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 15),
                ]),
              ),
            ),
            if (unseen > 0)
              Positioned(
                top: 14,
                right: AppSpace.page + 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    boxShadow: AppShadows.glow(AppColors.danger),
                  ),
                  child: Text(context.l10n.newMatches(unseen),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Muted plum to read as clearly distinct from the brand-teal "everyone"
  // banner — this one filters down to student-owned listings only.
  Widget _buildStudentBanner() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const StudentListingsScreen()));
      },
      child: _bannerShell(
        color: AppColors.student,
        chipIcon: Icons.school_rounded,
        chip: context.l10n.bannerStudentChip,
        headline: context.l10n.bannerStudentHeadline,
        footer: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(context.l10n.seeAll,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward_rounded,
              color: Colors.white, size: 15),
        ]),
      ),
    );
  }

  // Warm terracotta for "พื้นที่แห่งการให้": free items only.
  Widget _buildGiveawayBanner() {
    return GestureDetector(
      key: const Key('banner-giveaway'),
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    const StudentListingsScreen(feed: BannerFeed.giveaway)));
      },
      child: _bannerShell(
        color: AppColors.giveaway,
        chipIcon: Icons.volunteer_activism_rounded,
        chip: context.l10n.bannerGiveawayChip,
        headline: context.l10n.bannerGiveawayHeadline,
        footer: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(context.l10n.seeAll,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward_rounded,
              color: Colors.white, size: 15),
        ]),
      ),
    );
  }

  Widget _buildBannerCarousel() {
    final banners = [
      _buildMatchBanner(),
      _buildGiveawayBanner(),
      _buildStudentBanner(),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        children: [
          // 168 banner + 10 above / 12 below. The PageView doesn't clip, so
          // the banner's glow can spill past that into the gap around the
          // dots instead of needing its own empty band.
          SizedBox(
            height: 190,
            child: PageView.builder(
              clipBehavior: Clip.none,
              controller: _bannerPageController,
              itemCount: _bannerLoopStart * 2,
              onPageChanged: (index) {
                setState(() => _currentBannerPage = index % banners.length);
                _restartBannerTimer();
              },
              itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
                  child: banners[index % banners.length]),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(banners.length, (index) {
              final isActive = index == _currentBannerPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.ink : AppColors.hairline,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String trailing,
      {VoidCallback? onTrailingTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, 14, AppSpace.page, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title, style: AppText.title),
          GestureDetector(
            onTap: onTrailingTap,
            child: Row(
              children: [
                Text(trailing,
                    style: AppText.caption.copyWith(
                        color: AppColors.inkSecondary,
                        fontWeight: FontWeight.w600)),
                if (onTrailingTap != null)
                  const Icon(Icons.chevron_right_rounded,
                      size: 18, color: AppColors.inkSecondary),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCategoryChips(BuildContext context) {
    final displayCategories = ['All', ..._allCategories];
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final selectedCategories =
            state is HomeLoaded ? state.selectedCategories : ['All'];
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
          child: Row(
            children: displayCategories.map((cat) {
              bool isActive = selectedCategories.contains(cat);
              return GestureDetector(
                onTap: () => context.read<HomeCubit>().toggleCategory(cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.ink : AppColors.surface,
                    border: Border.all(
                        color: isActive ? AppColors.ink : AppColors.hairline),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    children: [
                      Icon(
                          cat == 'All'
                              ? Icons.grid_view_rounded
                              : _getCategoryIcon(cat),
                          size: 15,
                          color: isActive ? Colors.white : AppColors.ink),
                      const SizedBox(width: 7),
                      Text(optionLabel(context, cat),
                          style: AppText.label.copyWith(
                              color: isActive ? Colors.white : AppColors.ink,
                              fontWeight: isActive
                                  ? FontWeight.w600
                                  : FontWeight.w500)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Wishlists':
        return Icons.favorite;
      case 'อุปกรณ์ไอที & แก็ดเจ็ต':
        return Icons.devices_rounded;
      case 'แฟชั่น & เครื่องแต่งกาย':
        return Icons.checkroom_rounded;
      case 'เกม & ของเล่น':
        return Icons.sports_esports_rounded;
      case 'ของใช้ในบ้าน & เฟอร์นิเจอร์':
        return Icons.chair_rounded;
      case 'หนังสือ & เครื่องเขียน':
        return Icons.menu_book_rounded;
      case 'กีฬา & กิจกรรมกลางแจ้ง':
        return Icons.sports_basketball_rounded;
      case 'สุขภาพ & ความงาม':
        return Icons.health_and_safety_rounded;
      case 'ดนตรี & ศิลปะ':
        return Icons.music_note_rounded;
      case 'อุปกรณ์สัตว์เลี้ยง':
        return Icons.pets_rounded;
      case 'ยานพาหนะ & อะไหล่':
        return Icons.two_wheeler_rounded;
      case 'อื่นๆ (Miscellaneous)':
        return Icons.category_rounded;
      default:
        return Icons.category_outlined;
    }
  }

  // Returns a sliver (not a box widget) — this is placed directly inside
  // the CustomScrollView's `slivers:` list in build(), so SliverGrid.builder
  // below only builds the item cards actually scrolled near the viewport,
  // instead of every item up front (which is what GridView.builder's
  // `shrinkWrap: true` forced when this lived inside a boxed Column).
  Widget _buildProductGrid(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
      sliver: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const SliverListingGridSkeleton();
          }
          if (state is HomeError) {
            return SliverToBoxAdapter(
                child: Center(child: Text(context.l10n.loadError)));
          }
          if (state is HomeLoaded) {
            final filteredDocs = state.filteredItems;

            if (state.allItems.isEmpty) {
              return SliverToBoxAdapter(
                  child: EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: context.l10n.noItemsYet,
                      message: context.l10n.noItemsYetHint,
                      actionLabel: context.l10n.postItem,
                      onAction: () => AddPostScreen.open(context)));
            }
            if (filteredDocs.isEmpty) {
              return SliverToBoxAdapter(
                  child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: context.l10n.noItemsInCategory,
                      message: context.l10n.noItemsInCategoryHint));
            }

            return SliverGrid.builder(
              gridDelegate: ListingGridCard.gridDelegate(context),
              itemCount: filteredDocs.length,
              itemBuilder: (context, index) {
                final item = filteredDocs[index];
                final isWishlisted = state.wishlist.contains(item.listingId);

                final here = state.userLocation;
                final there = item.location;
                final card = ListingGridCard(
                  item: item,
                  isWishlisted: isWishlisted,
                  distanceLabel: here != null && there != null
                      ? PlaceLocation.formatDistance(there.distanceKmTo(here))
                      : null,
                  onToggleWishlist: (item) =>
                      context.read<HomeCubit>().toggleWishlist(item),
                );
                return index == 0
                    ? FirstCardTip(
                        id: 'home.firstItem',
                        guide: Guide.tipHomeItem,
                        child: card)
                    : card;
              },
            );
          }
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        },
      ),
    );
  }
}

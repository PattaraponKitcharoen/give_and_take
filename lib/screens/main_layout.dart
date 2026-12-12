import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/auth_repository.dart';
import '../repositories/chat_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/listing_repository.dart';
import '../repositories/draft_repository.dart';
import '../cubits/drafts/drafts_cubit.dart';
import '../cubits/location/location_cubit.dart';
import '../cubits/notification/notification_tap_cubit.dart';
import '../models/notification_target.dart';
import '../cubits/profile/profile_cubit.dart';
import '../cubits/profile/profile_state.dart';
import '../models/user_model.dart';
import '../widgets/student_verification_dialog.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/glass.dart';
import '../cubits/onboarding/onboarding_cubit.dart';
import '../onboarding/tours.dart';
import '../widgets/ui/coach_tour.dart';
import 'banned_screen.dart';
import 'welcome_screen.dart';
import 'home_screen.dart';
import 'my_listing_screen.dart';
import 'add_post_screen.dart';
import 'chat_list_screen.dart';
import 'chat_screen.dart';
import 'match_screen.dart';
import 'profile_screen.dart';
import '../l10n/l10n.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  // Sliding selection pill: animates from the previous tab to the new one,
  // swelling into a glass "lens" mid-way (iOS 26 tab bar feel).
  int _fromIndex = 0;
  late final AnimationController _pillController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  static const double _addGap = 72; // space left for the raised + button
  static const double _barPadding = 6;

  @override
  void dispose() {
    _pillController.dispose();
    super.dispose();
  }

  void _selectTab(int index, {bool tour = true}) {
    if (index == _currentIndex) return;
    // Start from wherever the pill is right now (it may still be moving).
    setState(() {
      _fromIndex = _currentIndex;
      _currentIndex = index;
    });
    _pillController.forward(from: 0);
    if (tour) _tabTour(context, index);
  }

  double _slotCenter(int index, double slotWidth) =>
      slotWidth * index + slotWidth / 2 + (index >= 2 ? _addGap : 0);

  Widget _buildSlidingPill(double barWidth) {
    final slotWidth = (barWidth - _addGap) / 4;
    return AnimatedBuilder(
      animation: _pillController,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_pillController.value);
        // 0 at rest, 1 at the middle of the move.
        final lift = math.sin(math.pi * _pillController.value);
        final x = lerpDouble(_slotCenter(_fromIndex, slotWidth),
            _slotCenter(_currentIndex, slotWidth), t)!;
        final width = 58 + 22 * lift;
        final height = 40 + 12 * lift;
        return Positioned(
          left: x - width / 2,
          top: (_barHeight - height) / 2,
          width: width,
          height: height,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                // Grey pill at rest → bright glass lens while travelling.
                // Both ends are light colours so the blend never passes
                // through a dark grey (lerping from translucent ink did).
                color: Color.lerp(const Color(0xFFE8E8E5),
                    Colors.white.withValues(alpha: 0.92), lift),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.9 * lift),
                    width: 1),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.14 * lift),
                      blurRadius: 18,
                      offset: Offset(0, 6 * lift)),
                  BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12 * lift),
                      blurRadius: 10,
                      spreadRadius: -2),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    // Signed in from here on: start following the user's coarse position.
    context.read<LocationCubit>().start();
  }

  Future<void> _openNotification(NotificationTarget target) async {
    context.read<NotificationTapCubit>().handled();
    final navigator = Navigator.of(context);
    // Back to the tabs, but leave dialogs (e.g. student verification) be.
    navigator.popUntil((route) => route.isFirst || route is PopupRoute);
    switch (target.destination) {
      case NotificationDestination.offerChat:
        _selectTab(2);
        final uid = context.read<AuthRepository>().currentUser?.uid;
        final offerId = target.offerId;
        if (uid == null || offerId == null) return;
        final roomId = await context
            .read<ChatRepository>()
            .findRoomForOffer(uid, offerId)
            .catchError((Object _) => null);
        if (roomId == null || !mounted) return;
        navigator.push(MaterialPageRoute(
            builder: (context) => ChatScreen(roomId: roomId)));
      case NotificationDestination.matches:
        navigator
            .push(MaterialPageRoute(builder: (context) => const MatchScreen()));
      case NotificationDestination.myListings:
        _selectTab(1);
      case NotificationDestination.chatRoom:
        _selectTab(2);
        navigator.push(MaterialPageRoute(
            builder: (context) => ChatScreen(roomId: target.roomId!)));
    }
  }

  bool _hasShownStudentDialog = false;

  /// Once per app start: the welcome pages and the Home tour (first sign-in
  /// on this device only), and the student question (until answered).
  Future<void> _firstTimeFlow(BuildContext context, UserModel user) async {
    final onboarding = context.read<OnboardingCubit>();
    if (!onboarding.state.loaded) {
      await onboarding.stream.firstWhere((s) => s.loaded);
    }
    if (!context.mounted) return;
    final tour = await _welcome(context);
    if (!context.mounted) return;
    if (user.isStudent != true) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => StudentVerificationDialog(user: user),
      );
      if (!context.mounted) return;
    }
    if (tour) await _tabTour(context, 0);
  }

  /// The welcome pages, if not seen yet. False when the user skipped the
  /// whole guide there.
  Future<bool> _welcome(BuildContext context) async {
    final onboarding = context.read<OnboardingCubit>();
    if (!onboarding.state.shouldShow(Guide.welcome)) return true;
    final tour = await WelcomeScreen.open(context);
    if (tour) {
      await onboarding.markSeen(Guide.welcome);
    } else {
      await onboarding.skipAll();
    }
    return tour;
  }

  /// "How to use" in Settings cleared everything: start over from Home.
  Future<void> _replay(BuildContext context) async {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _selectTab(0, tour: false);
    final tour = await _welcome(context);
    if (tour && context.mounted) await _tabTour(context, 0);
  }

  static const _tabTours = [
    Guide.tourHome,
    Guide.tourMyListings,
    Guide.tourChats,
    Guide.tourProfile,
  ];

  Future<void> _tabTour(BuildContext context, int index) async {
    // Let the tab (and its data) settle before measuring it.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!context.mounted || _currentIndex != index) return;
    await maybeRunTour(context, _tabTours[index]);
  }

  final Color activeColor = AppColors.ink;
  final Color inactiveColor = AppColors.inkTertiary;
  static const double _barHeight = 56;
  static const double _fabRise = 18;

  Widget _buildNavItem(
      IconData icon, IconData activeIcon, String label, int index,
      {bool isChat = false}) {
    bool isSelected = _currentIndex == index;
    final color = isSelected ? activeColor : inactiveColor;

    Widget iconWidget =
        Icon(isSelected ? activeIcon : icon, color: color, size: 24);

    if (isChat) {
      final currentUserId = context.read<AuthRepository>().currentUser?.uid;
      iconWidget = StreamBuilder<bool>(
        stream: currentUserId != null
            ? context
                .read<ChatRepository>()
                .hasUnreadNotifications(currentUserId)
            : Stream.value(false),
        builder: (context, snapshot) {
          bool hasUnreadChat = snapshot.data ?? false;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(isSelected ? activeIcon : icon, color: color, size: 24),
              if (hasUnreadChat)
                Positioned(
                  right: -3,
                  top: -2,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          );
        },
      );
    }

    return Expanded(
      child: GestureDetector(
        onTap: () => _selectTab(index),
        behavior: HitTestBehavior.opaque,
        // Icon-only bar; the label stays for screen readers.
        child: Semantics(
          label: label,
          button: true,
          selected: isSelected,
          child: Center(child: iconWidget),
        ),
      ),
    );
  }

  // [context] must sit under the DraftsCubit provider in build(), not be
  // this State's own context, which is above it.
  Widget _buildAddButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AddPostScreen.open(context);
      },
      child: CoachTarget(
        id: 'nav.add',
        child: Container(
          height: 62,
          width: 62,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Light mint at the top deepening to dark teal, with a wide soft
            // halo so the edge melts into the bar instead of a hard rim.
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(AppColors.primary, Colors.white, 0.28)!,
                AppColors.primary,
                AppColors.primaryDark,
              ],
              stops: const [0, 0.5, 1],
            ),
            boxShadow: [
              BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.30),
                  blurRadius: 26,
                  spreadRadius: 2,
                  offset: const Offset(0, 8)),
              BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  blurRadius: 10,
                  spreadRadius: 1),
            ],
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Unposted listings on this device. The add-post page is pushed
        // outside this subtree, so AddPostScreen.open hands it over.
        BlocProvider(
          create: (context) => DraftsCubit(
            draftRepository: context.read<DraftRepository>(),
            userId: context.read<AuthRepository>().currentUser?.uid ?? '',
          )..load(),
        ),
        BlocProvider(
          create: (context) {
            final authRepo = context.read<AuthRepository>();
            return ProfileCubit(
              userRepository: context.read<UserRepository>(),
              listingRepository: context.read<ListingRepository>(),
              authRepository: authRepo,
              userId: authRepo.currentUser?.uid ?? '',
            );
          },
        ),
      ],
      // A banned account sees only the ban notice; the live user stream
      // switches back to the app as soon as the ban is lifted.
      child: BlocBuilder<ProfileCubit, ProfileState>(
        buildWhen: (prev, next) => _bannedUser(prev) != _bannedUser(next),
        builder: (context, state) {
          final banned = _bannedUser(state);
          return banned != null
              ? BannedScreen(user: banned)
              : _buildTabs(context);
        },
      ),
    );
  }

  UserModel? _bannedUser(ProfileState state) =>
      state is ProfileLoaded && state.user.isBanned ? state.user : null;

  Widget _buildTabs(BuildContext context) {
    // Only while the tabs are up: a banned user's taps wait until the ban
    // is lifted.
    return _NotificationOpener(
      onOpen: _openNotification,
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      body: BlocListener<OnboardingCubit, OnboardingState>(
        listenWhen: (a, b) =>
            a.loaded &&
            b.loaded &&
            a.uid == b.uid &&
            a.seen.contains(Guide.welcome) &&
            !b.seen.contains(Guide.welcome),
        listener: (context, _) => _replay(context),
        child: BlocListener<ProfileCubit, ProfileState>(
          listener: (context, state) {
            if (state is ProfileLoaded &&
                !state.user.isBanned &&
                !_hasShownStudentDialog) {
              _hasShownStudentDialog = true;
              _firstTimeFlow(context, state.user);
            }
          },
          child: IndexedStack(
            index: _currentIndex,
            children: const [
              HomeScreen(),
              MyListingScreen(),
              ChatListScreen(),
              ProfileScreen(),
            ],
          ),
        ),
      ),
      // The bar floats over the content (extendBody) so lists scroll under
      // the frosted glass; MediaQuery bottom padding grows by the bar's
      // height, which the tab screens add to their scroll padding.
      extendBody: true,
      bottomNavigationBar: Stack(
        children: [
          // Progressive blur + fade behind the bar: content dissolves into
          // the page colour as it scrolls toward the bottom edge, instead of
          // staying sharp around the floating pill.
          Positioned.fill(
            child: IgnorePointer(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black, Colors.black],
                  stops: [0, 0.45, 1],
                ).createShader(rect),
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            // Sits closer to the bottom edge than the full safe-area inset,
            // just clear of the home indicator.
            padding: EdgeInsets.fromLTRB(20, 10, 20,
                math.max(MediaQuery.viewPaddingOf(context).bottom - 14, 10)),
            child: SizedBox(
              // Bar (56) + room for the + button rising 18 above it, kept
              // inside the Stack so its top half still receives taps.
              height: _barHeight + _fabRise,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: _barHeight,
                    child: Glass(
                      borderRadius: BorderRadius.circular(_barHeight / 2),
                      shadows: AppShadows.raised,
                      padding:
                          const EdgeInsets.symmetric(horizontal: _barPadding),
                      child: LayoutBuilder(
                        builder: (context, constraints) => Stack(
                          fit: StackFit.expand,
                          children: [
                            _buildSlidingPill(constraints.maxWidth),
                            Row(
                              children: [
                                _buildNavItem(
                                    Icons.home_outlined,
                                    Icons.home_rounded,
                                    context.l10n.navHome,
                                    0),
                                _buildNavItem(
                                    Icons.grid_view_outlined,
                                    Icons.grid_view_rounded,
                                    context.l10n.navMine,
                                    1),
                                const SizedBox(width: _addGap),
                                _buildNavItem(
                                    Icons.chat_bubble_outline_rounded,
                                    Icons.chat_bubble_rounded,
                                    context.l10n.navChat,
                                    2,
                                    isChat: true),
                                _buildNavItem(
                                    Icons.person_outline_rounded,
                                    Icons.person_rounded,
                                    context.l10n.navProfile,
                                    3),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(child: _buildAddButton(context)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens tapped notifications while the tabs are on screen: one that was
/// already waiting when they appear (app launched by the tap, tapped on the
/// login screen, or during a ban), and any tapped after.
class _NotificationOpener extends StatefulWidget {
  final void Function(NotificationTarget target) onOpen;
  final Widget child;

  const _NotificationOpener({required this.onOpen, required this.child});

  @override
  State<_NotificationOpener> createState() => _NotificationOpenerState();
}

class _NotificationOpenerState extends State<_NotificationOpener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pending = context.read<NotificationTapCubit>().state;
      if (pending != null) widget.onOpen(pending);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationTapCubit, NotificationTarget?>(
      listenWhen: (previous, current) => current != null,
      listener: (context, target) => widget.onOpen(target!),
      child: widget.child,
    );
  }
}

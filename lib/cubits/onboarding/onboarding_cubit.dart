import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/onboarding_store.dart';

/// The first-time guides. Each one is shown once per account on a device.
abstract final class Guide {
  /// The welcome pages, right after the first sign-in.
  static const welcome = 'welcome';

  /// Step-by-step tours, the first time each page is opened.
  static const tourHome = 'tour_home';
  static const tourMyListings = 'tour_my_listings';
  static const tourChats = 'tour_chats';
  static const tourProfile = 'tour_profile';
  static const tourAddPost = 'tour_add_post';
  static const tourItemDetail = 'tour_item_detail';

  /// One-step tips for things a new account may not have yet (a listing
  /// nearby, its own listing, a chat). Each shows the first time the thing
  /// is on screen, after that page's tour.
  static const tipHomeItem = 'tip_home_item';
  static const tipListingsItem = 'tip_listings_item';
  static const tipChatsRoom = 'tip_chats_room';

  /// In the offer sheet: what adding or asking for Coins means.
  static const offerCoins = 'tip_offer_coins';

  /// When a deal is agreed: escrow and the handover codes.
  static const handover = 'tip_handover';

  static const all = [
    welcome,
    tourHome,
    tourMyListings,
    tourChats,
    tourProfile,
    tourAddPost,
    tourItemDetail,
    tipHomeItem,
    tipListingsItem,
    tipChatsRoom,
    offerCoins,
    handover,
  ];
}

class OnboardingState extends Equatable {
  final String uid;

  /// False until the account's record has been read, so nothing is shown
  /// to someone who has already seen it.
  final bool loaded;
  final Set<String> seen;

  const OnboardingState(
      {this.uid = '', this.loaded = false, this.seen = const {}});

  bool shouldShow(String guide) => loaded && !seen.contains(guide);

  @override
  List<Object?> get props => [uid, loaded, seen];
}

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({required this.store}) : super(const OnboardingState());

  final OnboardingStore store;

  /// After sign-in.
  Future<void> load(String uid) async {
    if (uid.isEmpty) return;
    if (state.uid == uid && state.loaded) return;
    emit(OnboardingState(uid: uid));
    final seen = await store.read(uid);
    if (isClosed || state.uid != uid) return;
    emit(OnboardingState(uid: uid, loaded: true, seen: seen));
  }

  Future<void> markSeen(String guide) async {
    if (!state.loaded || state.seen.contains(guide)) return;
    final seen = {...state.seen, guide};
    emit(OnboardingState(uid: state.uid, loaded: true, seen: seen));
    await store.write(state.uid, seen);
  }

  /// "Skip all" in a tour or on the welcome pages: no more guides.
  Future<void> skipAll() async {
    if (!state.loaded) return;
    final seen = {...state.seen, ...Guide.all};
    emit(OnboardingState(uid: state.uid, loaded: true, seen: seen));
    await store.write(state.uid, seen);
  }

  /// "How to use" in Settings: every guide comes back, from the welcome
  /// pages on.
  Future<void> replayAll() async {
    if (!state.loaded) return;
    emit(OnboardingState(uid: state.uid, loaded: true, seen: const {}));
    await store.write(state.uid, const {});
  }
}

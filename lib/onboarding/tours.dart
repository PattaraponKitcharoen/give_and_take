import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/onboarding/onboarding_cubit.dart';
import '../l10n/l10n.dart';
import '../widgets/ui/coach_tour.dart';

/// What each page's tour points at, in order. Target ids are set with
/// [CoachTarget] on the page itself.
List<CoachStep> tourSteps(AppLocalizations t, String guide) => switch (guide) {
      Guide.tourHome => [
          CoachStep('home.search', t.tourHomeSearchTitle, t.tourHomeSearchBody),
          CoachStep('home.sort', t.tourHomeSortTitle, t.tourHomeSortBody),
          CoachStep('home.categories', t.tourHomeCategoriesTitle,
              t.tourHomeCategoriesBody),
          CoachStep('nav.add', t.tourNavAddTitle, t.tourNavAddBody),
        ],
      Guide.tourMyListings => [
          CoachStep('listings.filters', t.tourListingsFiltersTitle,
              t.tourListingsFiltersBody),
        ],
      Guide.tourChats => [
          CoachStep(
              'chats.filters', t.tourChatsFiltersTitle, t.tourChatsFiltersBody),
        ],
      Guide.tourProfile => [
          CoachStep(
              'profile.coins', t.tourProfileCoinsTitle, t.tourProfileCoinsBody),
          CoachStep('profile.rating', t.tourProfileRatingTitle,
              t.tourProfileRatingBody),
          CoachStep('profile.settings', t.tourProfileSettingsTitle,
              t.tourProfileSettingsBody),
        ],
      Guide.tourAddPost => [
          CoachStep('post.photos', t.tourPostPhotosTitle, t.tourPostPhotosBody),
          CoachStep('post.ai', t.tourPostAiTitle, t.tourPostAiBody),
          CoachStep('post.value', t.tourPostValueTitle, t.tourPostValueBody),
        ],
      Guide.tourItemDetail => [
          CoachStep('item.value', t.tourItemValueTitle, t.tourItemValueBody),
          CoachStep('item.offer', t.tourItemOfferTitle, t.tourItemOfferBody),
          CoachStep('item.more', t.tourItemMoreTitle, t.tourItemMoreBody),
        ],
      Guide.tipHomeItem => [
          CoachStep('home.firstItem', t.tourHomeItemTitle, t.tourHomeItemBody),
        ],
      Guide.tipListingsItem => [
          CoachStep('listings.firstItem', t.tourListingsItemTitle,
              t.tourListingsItemBody),
        ],
      Guide.tipChatsRoom => [
          CoachStep(
              'chats.firstRoom', t.tourChatsRoomTitle, t.tourChatsRoomBody),
        ],
      _ => const [],
    };

/// The tip that follows a page's tour, once its thing is on screen.
const _followUp = {
  Guide.tourHome: Guide.tipHomeItem,
  Guide.tourMyListings: Guide.tipListingsItem,
  Guide.tourChats: Guide.tipChatsRoom,
};
final _tourOf = {for (final e in _followUp.entries) e.value: e.key};

bool _running = false;

/// Runs [guide]'s tour if this account hasn't seen it and [context]'s page
/// is the one on top, then that page's follow-up tip if its thing is
/// there. "Skip all" turns every guide off.
Future<void> maybeRunTour(BuildContext context, String guide) async {
  // Null in widget tests that don't provide it.
  final onboarding = context.read<OnboardingCubit?>();
  if (onboarding == null || _running) return;
  final state = onboarding.state;
  if (!state.loaded) return;
  // A tip never comes before its page's tour.
  final tour = _tourOf[guide];
  if (tour != null && state.shouldShow(tour)) return;
  if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
  final next = _followUp[guide];
  if (!state.shouldShow(guide)) {
    if (next != null) await maybeRunTour(context, next);
    return;
  }
  CoachTourResult result;
  _running = true;
  try {
    result = await showCoachTour(context, tourSteps(context.l10n, guide));
    switch (result) {
      case CoachTourResult.finished:
        await onboarding.markSeen(guide);
      case CoachTourResult.skippedAll:
        await onboarding.skipAll();
      case CoachTourResult.notShown:
        break;
    }
  } finally {
    _running = false;
  }
  if (result == CoachTourResult.finished && next != null && context.mounted) {
    await maybeRunTour(context, next);
  }
}

/// Marks the first card of a list for [guide]'s one-step tip, and shows the
/// tip when the card first appears on a page the user is looking at.
class FirstCardTip extends StatefulWidget {
  const FirstCardTip(
      {super.key, required this.id, required this.guide, required this.child});

  final String id;
  final String guide;
  final Widget child;

  @override
  State<FirstCardTip> createState() => _FirstCardTipState();
}

class _FirstCardTipState extends State<FirstCardTip> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Let the list settle first.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      // Tabs kept alive behind the current one are not visible.
      if (!mounted || !Visibility.of(context)) return;
      await maybeRunTour(context, widget.guide);
    });
  }

  @override
  Widget build(BuildContext context) =>
      CoachTarget(id: widget.id, child: widget.child);
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/repositories/user_repository.dart';
import 'package:give_and_take/widgets/listing_grid_card.dart';

import 'package:mocktail/mocktail.dart';

import '../helpers.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  testWidgets(
      'a 5-digit price and a long distance fit side by side on a small phone',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final users = MockUserRepository();
    when(() => users.getPublicProfileStream(any()))
        .thenAnswer((_) => Stream.value(null));

    await tester.pumpWidget(RepositoryProvider<UserRepository>.value(
        value: users,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView(
                  gridDelegate: ListingGridCard.gridDelegate(context),
                  children: [
                    ListingGridCard(
                      item: listing('l1', coins: 12345),
                      isWishlisted: false,
                      onToggleWishlist: (_) async {},
                      distanceLabel: '~123 กม.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        )));
    await tester.pump();

    expect(tester.takeException(), isNull);
    final coins = tester.getRect(find.byKey(const Key('card-coins')));
    final distance = tester.getRect(find.byKey(const Key('card-distance')));
    // Measured after any scale-down: the two pills must not overlap.
    final coinsBox =
        tester.renderObject<RenderBox>(find.byKey(const Key('card-coins')));
    final distanceBox =
        tester.renderObject<RenderBox>(find.byKey(const Key('card-distance')));
    final coinsRight =
        coinsBox.localToGlobal(Offset(coinsBox.size.width, 0)).dx;
    final distanceLeft = distanceBox.localToGlobal(Offset.zero).dx;
    expect(coinsRight, lessThanOrEqualTo(distanceLeft));
    expect(coins.bottom, closeTo(distance.bottom, 1));
  });

  testWidgets('a giveaway shows a free pill instead of coins', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final users = MockUserRepository();
    when(() => users.getPublicProfileStream(any()))
        .thenAnswer((_) => Stream.value(null));
    await tester.pumpWidget(RepositoryProvider<UserRepository>.value(
        value: users,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView(
                  gridDelegate: ListingGridCard.gridDelegate(context),
                  children: [
                    ListingGridCard(
                      item: listing('g1', type: 'giveaway', coins: 0),
                      isWishlisted: false,
                      onToggleWishlist: (_) async {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        )));
    await tester.pump();
    expect(find.byKey(const Key('card-free')), findsOneWidget);
    expect(find.byKey(const Key('card-coins')), findsNothing);
  });
}

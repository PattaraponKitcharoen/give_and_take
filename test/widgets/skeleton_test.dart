import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/widgets/ui/skeleton.dart';

Widget _wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('list placeholder shows grey rows without overflow',
      (tester) async {
    await tester.pumpWidget(_wrap(const ListRowSkeleton(count: 3)));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('list-row-skeleton')), findsOneWidget);
    expect(find.byType(Skeleton), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('card grid placeholder lays out like the feed', (tester) async {
    await tester.pumpWidget(_wrap(const ListingGridSkeleton(count: 4)));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(Skeleton), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('sliver grid placeholder works inside a scroll view',
      (tester) async {
    await tester.pumpWidget(_wrap(const CustomScrollView(
        // Same side padding as the home feed's SliverPadding.
        slivers: [
          SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverListingGridSkeleton(count: 2)),
        ])));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(Skeleton), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}

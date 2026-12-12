import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/cubits/drafts/drafts_cubit.dart';
import 'package:give_and_take/models/listing_draft.dart';
import 'package:give_and_take/repositories/auth_repository.dart';
import 'package:give_and_take/repositories/draft_repository.dart';
import 'package:give_and_take/repositories/listing_repository.dart';
import 'package:give_and_take/screens/my_listing_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';

class MockDraftRepository extends Mock implements DraftRepository {}

class MockListingRepository extends Mock implements ListingRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('Draft tab lists drafts and deletes one after confirming',
      (tester) async {
    final repo = MockDraftRepository();
    when(() => repo.loadDrafts('u1')).thenAnswer((_) async => [
          ListingDraft(
              id: 'd1',
              title: 'โคมไฟ',
              category: 'c',
              condition: 'c',
              updatedAt: DateTime(2026, 12, 11, 9, 5)),
          ListingDraft(
              id: 'd2', category: 'c', condition: 'c', updatedAt: DateTime(2026)),
        ]);
    when(() => repo.deleteDraft(any(), any())).thenAnswer((_) async {});
    final cubit = DraftsCubit(draftRepository: repo, userId: 'u1');
    await cubit.load();

    final auth = MockAuthRepository();
    when(() => auth.currentUser).thenReturn(null);
    final listings = MockListingRepository();
    when(() => listings.getUserListings(any()))
        .thenAnswer((_) => Stream.value([listing('l1', owner: 'u1')]));

    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: auth),
        RepositoryProvider<ListingRepository>.value(value: listings),
      ],
      child: BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: MyListingScreen()),
      ),
    ));
    await tester.pumpAndSettle();

    // Published listings by default; drafts only under the Draft tab.
    expect(find.text('Item l1'), findsOneWidget);
    expect(find.text('แบบร่าง (2)'), findsOneWidget);
    expect(find.text('โคมไฟ'), findsNothing);

    await tester.tap(find.byKey(const Key('my-listings-filter-Draft')));
    await tester.pumpAndSettle();
    expect(find.text('Item l1'), findsNothing);
    expect(find.text('โคมไฟ'), findsOneWidget);
    expect(find.text('ยังไม่ได้ตั้งชื่อ'), findsOneWidget);
    expect(find.text('แก้ไขล่าสุด 11/12/2026 09:05'), findsOneWidget);

    await tester.tap(find.byKey(const Key('draft-delete-d1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('draft-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('โคมไฟ'), findsNothing);
    expect(find.text('แบบร่าง (1)'), findsOneWidget);
    verify(() => repo.deleteDraft('u1', 'd1')).called(1);
  });
}

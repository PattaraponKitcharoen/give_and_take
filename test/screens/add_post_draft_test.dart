import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:give_and_take/widgets/ui/app_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/cubits/drafts/drafts_cubit.dart';
import 'package:give_and_take/cubits/location/location_cubit.dart';
import 'package:give_and_take/models/listing_draft.dart';
import 'package:give_and_take/repositories/ai_repository.dart';
import 'package:give_and_take/repositories/auth_repository.dart';
import 'package:give_and_take/repositories/draft_repository.dart';
import 'package:give_and_take/repositories/listing_repository.dart';
import 'package:give_and_take/repositories/user_repository.dart';
import 'package:give_and_take/screens/add_post_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockDraftRepository extends Mock implements DraftRepository {}

class MockListingRepository extends Mock implements ListingRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockAiRepository extends Mock implements AiRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockLocationCubit extends MockCubit<LocationState>
    implements LocationCubit {}

void main() {
  late MockDraftRepository drafts;
  late DraftsCubit draftsCubit;

  setUpAll(() => registerFallbackValue(ListingDraft(
      id: 'x', category: '', condition: '', updatedAt: DateTime(2026))));

  setUp(() {
    drafts = MockDraftRepository();
    when(() => drafts.saveDraft(any(), any()))
        .thenAnswer((i) async => i.positionalArguments[1] as ListingDraft);
    when(() => drafts.deleteDraft(any(), any())).thenAnswer((_) async {});
    draftsCubit = DraftsCubit(draftRepository: drafts, userId: 'u1');
  });

  Future<void> openPage(WidgetTester tester, {ListingDraft? draft}) async {
    final auth = MockAuthRepository();
    when(() => auth.isEmailVerified()).thenAnswer((_) async => true);
    final location = MockLocationCubit();
    when(() => location.state).thenReturn(const LocationState());
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ListingRepository>.value(
            value: MockListingRepository()),
        RepositoryProvider<UserRepository>.value(value: MockUserRepository()),
        RepositoryProvider<AiRepository>.value(value: MockAiRepository()),
        RepositoryProvider<AuthRepository>.value(value: auth),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<DraftsCubit>.value(value: draftsCubit),
          BlocProvider<LocationCubit>.value(value: location),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => AddPostScreen.open(context, draft: draft),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
  }

  final titleField = find.byType(TextField).first;

  testWidgets('leaving an untouched form asks nothing', (tester) async {
    await openPage(tester);
    await pressBack(tester);

    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('open'), findsOneWidget);
    verifyNever(() => drafts.saveDraft(any(), any()));
  });

  testWidgets('back with something typed offers to keep it as a draft',
      (tester) async {
    await openPage(tester);
    await tester.enterText(titleField, 'โคมไฟ');
    await pressBack(tester);

    expect(find.text('เก็บเป็นแบบร่างไว้ไหม?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('draft-save')));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget);
    expect(draftsCubit.state.drafts.single.title, 'โคมไฟ');
  });

  testWidgets('"ลบทิ้ง" leaves without saving', (tester) async {
    await openPage(tester);
    await tester.enterText(titleField, 'โคมไฟ');
    await pressBack(tester);
    await tester.tap(find.byKey(const Key('draft-discard')));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget);
    verifyNever(() => drafts.saveDraft(any(), any()));
  });

  testWidgets('"แก้ต่อ" stays on the page with the text kept', (tester) async {
    await openPage(tester);
    await tester.enterText(titleField, 'โคมไฟ');
    await pressBack(tester);
    await tester.tap(find.byKey(const Key('draft-keep-editing')));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsNothing);
    expect(find.text('โคมไฟ'), findsOneWidget);
  });

  testWidgets('system back goes through the same question', (tester) async {
    await openPage(tester);
    await tester.enterText(titleField, 'โคมไฟ');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('เก็บเป็นแบบร่างไว้ไหม?'), findsOneWidget);
  });

  testWidgets('a draft opens filled in and saves back under the same id',
      (tester) async {
    final draft = ListingDraft(
      id: 'd1',
      title: 'หนังสือ',
      description: 'มือสอง',
      category: 'หนังสือ & เครื่องเขียน',
      condition: 'มือหนึ่ง',
      coins: '120',
      updatedAt: DateTime(2026),
    );
    await openPage(tester, draft: draft);

    expect(find.text('หนังสือ'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('หนังสือ & เครื่องเขียน'), findsOneWidget);

    // Untouched draft: back leaves quietly.
    await pressBack(tester);
    expect(find.byType(AppDialog), findsNothing);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(titleField, 'หนังสือเรียน');
    await pressBack(tester);
    expect(find.text('บันทึกการแก้ไขแบบร่างไหม?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('draft-save')));
    await tester.pumpAndSettle();

    final saved = draftsCubit.state.drafts.single;
    expect(saved.id, 'd1');
    expect(saved.title, 'หนังสือเรียน');
  });

  testWidgets('the "บันทึกร่าง" button saves straight away', (tester) async {
    await openPage(tester);
    await tester.enterText(titleField, 'พัดลม');
    await tester.tap(find.byKey(const Key('draft-save-action')));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget);
    expect(draftsCubit.state.drafts.single.title, 'พัดลม');
  });

  testWidgets('posting without a photo is blocked', (tester) async {
    await openPage(tester);
    await tester.enterText(titleField, 'โคมไฟ');
    await tester.ensureVisible(find.text('โพสต์สิ่งของ'));
    await tester.tap(find.text('โพสต์สิ่งของ'));
    await tester.pump();

    expect(find.text('กรุณาเพิ่มรูปสินค้าอย่างน้อย 1 รูป'), findsOneWidget);
  });

  testWidgets('no category is picked for the user', (tester) async {
    await openPage(tester);
    expect(find.text('เลือกหมวดหมู่'), findsOneWidget);
  });

  testWidgets('no condition is picked for the user', (tester) async {
    await openPage(tester);
    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
    expect(chips, isNotEmpty);
    expect(chips.where((c) => c.selected), isEmpty);
  });
}

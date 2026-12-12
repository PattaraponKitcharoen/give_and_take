import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/cubits/onboarding/onboarding_cubit.dart';
import 'package:give_and_take/l10n/app_localizations.dart';
import 'package:give_and_take/onboarding/tours.dart';
import 'package:give_and_take/repositories/onboarding_store.dart';
import 'package:give_and_take/screens/welcome_screen.dart';
import 'package:give_and_take/widgets/ui/coach_tour.dart';
import 'package:give_and_take/widgets/ui/first_time_hint.dart';

/// Keeps the record in memory: real file I/O never finishes under the
/// widget tester's fake clock.
class _MemoryStore extends OnboardingStore {
  final Map<String, Set<String>> data = {};
  @override
  Future<Set<String>> read(String uid) async => {...?data[uid]};
  @override
  Future<void> write(String uid, Set<String> seen) async =>
      data[uid] = {...seen};
}

Widget _app(Widget child, OnboardingCubit cubit) => BlocProvider.value(
      value: cubit,
      child: MaterialApp(
        locale: const Locale('th'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    );

void main() {
  group('OnboardingStore', () {
    test('remembers per account on disk', () async {
      final dir = await Directory.systemTemp.createTemp('onb');
      addTearDown(() => dir.delete(recursive: true));
      final store = OnboardingStore(baseDir: () async => dir);
      expect(await store.read('a'), isEmpty);
      await store.write('a', {Guide.welcome, Guide.tourHome});
      expect(await store.read('a'), {Guide.welcome, Guide.tourHome});
      expect(await store.read('b'), isEmpty);
    });
  });

  group('OnboardingCubit', () {
    test('shows nothing until loaded, then each guide once', () async {
      final store = _MemoryStore();
      final cubit = OnboardingCubit(store: store);
      expect(cubit.state.shouldShow(Guide.welcome), isFalse);
      await cubit.load('u1');
      expect(cubit.state.shouldShow(Guide.welcome), isTrue);
      await cubit.markSeen(Guide.welcome);
      expect(cubit.state.shouldShow(Guide.welcome), isFalse);
      expect(store.data['u1'], {Guide.welcome});

      // Another account on the same device starts fresh.
      await cubit.load('u2');
      expect(cubit.state.shouldShow(Guide.welcome), isTrue);
    });

    test('skipAll turns every guide off', () async {
      final store = _MemoryStore();
      final cubit = OnboardingCubit(store: store);
      await cubit.load('u1');
      await cubit.skipAll();
      for (final g in Guide.all) {
        expect(cubit.state.shouldShow(g), isFalse);
      }
      expect(store.data['u1'], Guide.all.toSet());
    });

    test('replayAll brings every guide back', () async {
      final store = _MemoryStore()..data['u1'] = Guide.all.toSet();
      final cubit = OnboardingCubit(store: store);
      await cubit.load('u1');
      await cubit.replayAll();
      for (final g in Guide.all) {
        expect(cubit.state.shouldShow(g), isTrue);
      }
      expect(store.data['u1'], isEmpty);
    });
  });

  testWidgets('FirstTimeHint hides for good after "Got it"', (tester) async {
    final store = _MemoryStore();
    final cubit = OnboardingCubit(store: store);
    await cubit.load('u1');
    await tester.pumpWidget(_app(
        const Scaffold(
          body: FirstTimeHint(
              guide: Guide.handover,
              icon: Icons.info,
              title: 'หัวข้อ',
              message: 'ข้อความ'),
        ),
        cubit));
    expect(find.byKey(const Key('hint-tip_handover')), findsOneWidget);
    await tester.tap(find.byKey(const Key('hint-tip_handover-ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hint-tip_handover')), findsNothing);
    expect(store.data['u1'], {Guide.handover});
  });

  bool? result;
  setUp(() => result = null);

  testWidgets('WelcomeScreen pages through and closes', (tester) async {
    final cubit = OnboardingCubit(store: _MemoryStore());
    await tester.pumpWidget(_app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
                onPressed: () async =>
                    result = await WelcomeScreen.open(context),
                child: const Text('open')),
          ),
        ),
        cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('ลงของที่ไม่ได้ใช้'), findsOneWidget);

    await tester.tap(find.byKey(const Key('welcome-next')));
    await tester.pumpAndSettle();
    expect(find.text('ยื่นข้อเสนอแลก'), findsOneWidget);
    await tester.tap(find.byKey(const Key('welcome-next')));
    await tester.pumpAndSettle();
    expect(find.text('นัดเจอ แล้วยืนยันด้วยรหัส'), findsOneWidget);
    expect(find.text('เริ่มทัวร์แนะนำ'), findsOneWidget);

    await tester.tap(find.byKey(const Key('welcome-next')));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(result, isTrue);
  });

  testWidgets('WelcomeScreen can be skipped', (tester) async {
    final cubit = OnboardingCubit(store: _MemoryStore());
    await tester.pumpWidget(_app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
                onPressed: () async =>
                    result = await WelcomeScreen.open(context),
                child: const Text('open')),
          ),
        ),
        cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('welcome-skip')));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(result, isFalse);
  });

  group('showCoachTour', () {
    CoachTourResult? tour;
    Widget page() => Builder(
          builder: (context) => Scaffold(
            body: Column(children: [
              const CoachTarget(id: 't.a', child: Text('A')),
              const SizedBox(height: 200),
              const CoachTarget(id: 't.b', child: Text('B')),
              TextButton(
                onPressed: () async => tour = await showCoachTour(context, [
                  const CoachStep('t.a', 'หนึ่ง', 'ข้อแรก'),
                  const CoachStep('t.missing', 'ไม่มี', 'ไม่ควรขึ้น'),
                  const CoachStep('t.b', 'สอง', 'ข้อสอง'),
                ]),
                child: const Text('go'),
              ),
            ]),
          ),
        );

    testWidgets('steps through targets on screen, skipping missing ones',
        (tester) async {
      tour = null;
      await tester
          .pumpWidget(_app(page(), OnboardingCubit(store: _MemoryStore())));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('หนึ่ง'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('coach-next')));
      await tester.pumpAndSettle();
      expect(find.text('สอง'), findsOneWidget);
      expect(find.text('เสร็จแล้ว'), findsOneWidget);
      await tester.tap(find.byKey(const Key('coach-next')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('coach-tour')), findsNothing);
      expect(tour, CoachTourResult.finished);
    });

    testWidgets('"Skip all" ends it', (tester) async {
      tour = null;
      await tester
          .pumpWidget(_app(page(), OnboardingCubit(store: _MemoryStore())));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('coach-skip')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('coach-tour')), findsNothing);
      expect(tour, CoachTourResult.skippedAll);
    });
  });

  group('follow-up tips', () {
    Future<OnboardingCubit> loaded() async {
      final cubit = OnboardingCubit(store: _MemoryStore());
      await cubit.load('u');
      return cubit;
    }

    // The chats page: filters and search always, a first room only when
    // the account has one.
    Widget chats({required bool hasRoom}) => Builder(
          builder: (context) => Scaffold(
            body: Column(children: [
              const CoachTarget(id: 'chats.filters', child: Text('filters')),
              const CoachTarget(id: 'chats.search', child: Text('search')),
              if (hasRoom)
                const FirstCardTip(
                    id: 'chats.firstRoom',
                    guide: Guide.tipChatsRoom,
                    child: Text('room')),
              TextButton(
                onPressed: () => maybeRunTour(context, Guide.tourChats),
                child: const Text('go'),
              ),
            ]),
          ),
        );

    const tourTitle = 'แยกห้องแชต';
    const tipTitle = 'ห้องแชตของดีล';

    Future<void> next(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('coach-next')));
      await tester.pumpAndSettle();
    }

    testWidgets('a new account gets the short tour, then the tip later',
        (tester) async {
      final cubit = await loaded();
      await tester.pumpWidget(_app(chats(hasRoom: false), cubit));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('1/1'), findsOneWidget);
      await next(tester);
      expect(cubit.state.seen, contains(Guide.tourChats));
      expect(cubit.state.seen, isNot(contains(Guide.tipChatsRoom)));

      // The first chat arrives.
      await tester.pumpWidget(_app(chats(hasRoom: true), cubit));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.text('1/1'), findsOneWidget);
      await next(tester);
      expect(cubit.state.seen, contains(Guide.tipChatsRoom));
    });

    testWidgets('the tip waits for its page tour', (tester) async {
      final cubit = await loaded();
      await tester.pumpWidget(_app(chats(hasRoom: true), cubit));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('coach-tour')), findsNothing);

      // Running the tour now: its step, then the tip right after.
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text(tourTitle), findsOneWidget);
      await next(tester);
      expect(find.text(tipTitle), findsOneWidget);
      await next(tester);
      expect(
          cubit.state.seen, containsAll([Guide.tourChats, Guide.tipChatsRoom]));
    });
  });
}

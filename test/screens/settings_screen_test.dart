import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/cubits/locale/locale_cubit.dart';
import 'package:give_and_take/l10n/l10n.dart';
import 'package:give_and_take/repositories/locale_store.dart';
import 'package:give_and_take/cubits/settings/settings_cubit.dart';
import 'package:give_and_take/cubits/settings/settings_state.dart';
import 'package:give_and_take/repositories/auth_repository.dart';
import 'package:give_and_take/repositories/user_repository.dart';
import 'package:give_and_take/screens/settings_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';

class MockUserRepository extends Mock implements UserRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockUserRepository users;
  late MockAuthRepository auth;
  late LocaleCubit locale;

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<UserRepository>.value(value: users),
        RepositoryProvider<AuthRepository>.value(value: auth),
      ],
      child: BlocProvider.value(
        value: locale,
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, current) => MaterialApp(
            locale: current,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: SettingsScreen(
              userId: 'u1',
              createCubit: (_) => SettingsCubit(
                userRepository: users,
                authRepository: auth,
                userId: 'u1',
                loadVersion: () async => '1.0.0',
                readDevicePush: () async => DevicePush.allowed,
                requestDevicePush: () async => DevicePush.allowed,
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  setUp(() {
    users = MockUserRepository();
    auth = MockAuthRepository();
    when(() => users.getUserStream('u1'))
        .thenAnswer((_) => Stream.value(user('u1')));
    when(() => auth.reauthProvider).thenReturn('password');
    when(() => auth.isEmailVerified()).thenAnswer((_) async => true);
    when(() => users.setNotificationPref(any(), any(), any()))
        .thenAnswer((_) async {});
    when(() => auth.signOut()).thenAnswer((_) async {});
    when(() => users.setLanguage(any(), any())).thenAnswer((_) async {});
    locale = LocaleCubit(store: _MemoryLocaleStore(), userRepository: users);
  });

  tearDown(() => L10n.use(const Locale('th')));

  testWidgets('switching to English changes the screen and saves it',
      (tester) async {
    await open(tester);
    expect(find.text('ไทย'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-en')));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    verify(() => users.setLanguage('u1', 'en')).called(1);
  });

  testWidgets('turning off chat message pushes saves it', (tester) async {
    await open(tester);
    await tester.tap(find.descendant(
        of: find.byKey(const Key('settings-notify-chats')),
        matching: find.byType(Switch)));
    await tester.pumpAndSettle();
    verify(() => users.setNotificationPref('u1', 'chats', false)).called(1);
  });

  testWidgets('shows every section, the email status and the version',
      (tester) async {
    await open(tester);
    for (final label in [
      'บัญชี',
      'การแจ้งเตือน',
      'ความเป็นส่วนตัวและความปลอดภัย',
      'ช่วยเหลือ',
      'เกี่ยวกับ',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('u1@test.dev'), findsOneWidget);
    expect(find.text('ยืนยันแล้ว'), findsOneWidget);
    expect(find.text('เปลี่ยนรหัสผ่าน'), findsOneWidget);
    expect(find.text('Give & Take · เวอร์ชัน 1.0.0'), findsOneWidget);
  });

  testWidgets('turning off offer pushes saves it', (tester) async {
    await open(tester);
    await tester.tap(find.descendant(
        of: find.byKey(const Key('settings-notify-offers')),
        matching: find.byType(Switch)));
    await tester.pump();
    verify(() => users.setNotificationPref('u1', 'offers', false)).called(1);
  });

  testWidgets('log out asks first, then signs out', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('settings-logout')));
    await tester.pumpAndSettle();
    expect(find.text('ออกจากระบบ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('logout-confirm')));
    await tester.pumpAndSettle();
    verify(() => auth.signOut()).called(1);
  });
}

class _MemoryLocaleStore extends LocaleStore {
  String? code;
  @override
  Future<String?> read() async => code;
  @override
  Future<void> write(String code) async => this.code = code;
}

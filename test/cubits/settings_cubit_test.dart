import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/cubits/settings/settings_cubit.dart';
import 'package:give_and_take/cubits/settings/settings_state.dart';
import 'package:give_and_take/models/user_model.dart';
import 'package:give_and_take/repositories/auth_repository.dart';
import 'package:give_and_take/repositories/user_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';

class MockUserRepository extends Mock implements UserRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockUserRepository users;
  late MockAuthRepository auth;

  SettingsCubit build({
    DevicePush device = DevicePush.allowed,
    DevicePush afterAsk = DevicePush.allowed,
  }) =>
      SettingsCubit(
        userRepository: users,
        authRepository: auth,
        userId: 'u1',
        loadVersion: () async => '1.0.0',
        readDevicePush: () async => device,
        requestDevicePush: () async => afterAsk,
      );

  setUp(() {
    users = MockUserRepository();
    auth = MockAuthRepository();
    when(() => users.getUserStream('u1'))
        .thenAnswer((_) => Stream.value(user('u1')));
    when(() => auth.reauthProvider).thenReturn('password');
    when(() => auth.isEmailVerified()).thenAnswer((_) async => true);
  });

  test('start loads the user, version, password flag and push status',
      () async {
    final cubit = build(device: DevicePush.denied);
    await cubit.start();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.user?.uid, 'u1');
    expect(cubit.state.version, '1.0.0');
    expect(cubit.state.hasPassword, isTrue);
    expect(cubit.state.emailVerified, isTrue);
    expect(cubit.state.devicePush, DevicePush.denied);
    await cubit.close();
  });

  test('Google accounts have no password row', () async {
    when(() => auth.reauthProvider).thenReturn('google.com');
    final cubit = build();
    await cubit.start();
    expect(cubit.state.hasPassword, isFalse);
    await cubit.close();
  });

  test('switches save to the users doc; a failure shows a message', () async {
    when(() => users.setNotificationPref('u1', 'offers', false))
        .thenAnswer((_) async {});
    when(() => users.setNotificationPref('u1', 'matches', false))
        .thenThrow(Exception('offline'));
    final cubit = build();
    await cubit.setNotify('offers', false);
    verify(() => users.setNotificationPref('u1', 'offers', false)).called(1);
    expect(cubit.state.message, isNull);
    await cubit.setNotify('matches', false);
    expect(cubit.state.messageIsError, isTrue);
    await cubit.close();
  });

  test('asks the phone only when it never asked before', () async {
    final cubit = build(device: DevicePush.notAsked);
    await cubit.start();
    expect(await cubit.askDevicePush(), DevicePush.allowed);
    expect(cubit.state.devicePush, DevicePush.allowed);
    await cubit.close();

    final denied =
        build(device: DevicePush.denied, afterAsk: DevicePush.allowed);
    await denied.start();
    // Already refused: the phone won't ask again, the page sends the user
    // to the phone's settings instead.
    expect(await denied.askDevicePush(), DevicePush.denied);
    await denied.close();
  });

  test('password reset goes to the account email', () async {
    when(() => auth.sendPasswordResetEmail('u1@test.dev'))
        .thenAnswer((_) async {});
    final cubit = build();
    await cubit.start();
    await Future<void>.delayed(Duration.zero);
    await cubit.sendPasswordReset();
    verify(() => auth.sendPasswordResetEmail('u1@test.dev')).called(1);
    expect(cubit.state.message, contains('u1@test.dev'));
    await cubit.close();
  });

  test('prefs read from the users doc, missing means on', () {
    final on = UserModel.fromJson({'name': 'a'}, 'x');
    expect(on.notifyOffers, isTrue);
    expect(on.notifyMatches, isTrue);
    final off = UserModel.fromJson({
      'notification_prefs': {'offers': false}
    }, 'x');
    expect(off.notifyOffers, isFalse);
    expect(off.notifyMatches, isTrue);
  });
}

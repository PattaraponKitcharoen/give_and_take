import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/user_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/user_repository.dart';
import 'settings_state.dart';

/// Backs the Settings page: the user's own doc (live), push preferences,
/// account actions that only send something, the app version and whether
/// the phone allows notifications. Platform calls come in as functions so
/// tests can stand them in.
class SettingsCubit extends Cubit<SettingsState> {
  final UserRepository userRepository;
  final AuthRepository authRepository;
  final String userId;
  final Future<String> Function() loadVersion;
  final Future<DevicePush> Function() readDevicePush;
  final Future<DevicePush> Function() requestDevicePush;
  StreamSubscription<UserModel>? _userSub;

  SettingsCubit({
    required this.userRepository,
    required this.authRepository,
    required this.userId,
    required this.loadVersion,
    required this.readDevicePush,
    required this.requestDevicePush,
  }) : super(const SettingsState());

  Future<void> start() async {
    emit(state.copyWith(
        hasPassword: authRepository.reauthProvider == 'password'));
    _userSub = userRepository.getUserStream(userId).listen(
        (user) => emit(state.copyWith(
            user: user,
            emailVerified: state.emailVerified || user.isEmailVerified)),
        onError: (_) {});
    // Each lookup is optional decoration; a failure leaves its default.
    try {
      final verified = await authRepository.isEmailVerified();
      if (!isClosed) emit(state.copyWith(emailVerified: verified));
    } catch (_) {}
    try {
      final v = await loadVersion();
      if (!isClosed) emit(state.copyWith(version: v));
    } catch (_) {}
    await refreshDevicePush();
  }

  Future<void> refreshDevicePush() async {
    try {
      final p = await readDevicePush();
      if (!isClosed) emit(state.copyWith(devicePush: p));
    } catch (_) {}
  }

  /// Asks the phone for permission when it never asked before. Returns the
  /// status afterwards so the page can send the user to the phone's
  /// settings when it is still off.
  Future<DevicePush> askDevicePush() async {
    var p = state.devicePush;
    if (p == DevicePush.notAsked || p == DevicePush.unknown) {
      try {
        p = await requestDevicePush();
      } catch (_) {}
      if (!isClosed) emit(state.copyWith(devicePush: p));
    }
    return p;
  }

  /// [kind] is 'offers' or 'matches'.
  Future<void> setNotify(String kind, bool on) async {
    try {
      await userRepository.setNotificationPref(userId, kind, on);
    } catch (_) {
      emit(state.withMessage('บันทึกไม่สำเร็จ ลองใหม่อีกครั้ง', error: true));
    }
  }

  Future<void> sendPasswordReset() async {
    final email = state.user?.email ?? authRepository.currentUser?.email;
    if (email == null || email.isEmpty) return;
    try {
      await authRepository.sendPasswordResetEmail(email);
      emit(state.withMessage('ส่งลิงก์ตั้งรหัสผ่านใหม่ไปที่ $email แล้ว'));
    } catch (_) {
      emit(state.withMessage('ส่งอีเมลไม่สำเร็จ ลองใหม่อีกครั้ง', error: true));
    }
  }

  Future<void> resendVerification() async {
    try {
      await authRepository.sendEmailVerification();
      emit(state.withMessage('ส่งอีเมลยืนยันแล้ว กรุณาตรวจสอบกล่องจดหมาย'));
    } catch (e) {
      // AuthRepository throws Thai text for known cases (sent too often).
      emit(state.withMessage(
          e is String ? e : 'ส่งอีเมลไม่สำเร็จ ลองใหม่อีกครั้ง',
          error: true));
    }
  }

  @override
  Future<void> close() {
    _userSub?.cancel();
    return super.close();
  }
}

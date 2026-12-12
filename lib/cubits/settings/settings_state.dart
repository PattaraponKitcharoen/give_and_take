import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

/// Whether the phone lets this app show notifications at all.
enum DevicePush { unknown, notAsked, allowed, denied }

class SettingsState extends Equatable {
  final UserModel? user;

  /// From Firebase Auth (fresher than the users doc right after verifying).
  final bool emailVerified;

  /// True for email + password accounts (they can reset a password).
  final bool hasPassword;
  final String version;
  final DevicePush devicePush;

  /// One-off message for a snackbar; [messageId] changes with each one.
  final String? message;
  final bool messageIsError;
  final int messageId;

  const SettingsState({
    this.user,
    this.emailVerified = false,
    this.hasPassword = false,
    this.version = '',
    this.devicePush = DevicePush.unknown,
    this.message,
    this.messageIsError = false,
    this.messageId = 0,
  });

  SettingsState copyWith({
    UserModel? user,
    bool? emailVerified,
    bool? hasPassword,
    String? version,
    DevicePush? devicePush,
  }) {
    return SettingsState(
      user: user ?? this.user,
      emailVerified: emailVerified ?? this.emailVerified,
      hasPassword: hasPassword ?? this.hasPassword,
      version: version ?? this.version,
      devicePush: devicePush ?? this.devicePush,
      message: message,
      messageIsError: messageIsError,
      messageId: messageId,
    );
  }

  SettingsState withMessage(String text, {bool error = false}) {
    return SettingsState(
      user: user,
      emailVerified: emailVerified,
      hasPassword: hasPassword,
      version: version,
      devicePush: devicePush,
      message: text,
      messageIsError: error,
      messageId: messageId + 1,
    );
  }

  @override
  List<Object?> get props => [
        user?.notifyOffers,
        user?.notifyMatches,
        user?.notifyChats,
        user,
        emailVerified,
        hasPassword,
        version,
        devicePush,
        message,
        messageIsError,
        messageId,
      ];
}

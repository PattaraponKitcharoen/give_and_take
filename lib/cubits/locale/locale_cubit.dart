import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/l10n.dart';
import '../../repositories/locale_store.dart';
import '../../repositories/user_repository.dart';

/// The app's language. Kept on the device (for the login screen) and on the
/// user's doc as `language`, so it follows the account to a new phone and
/// Cloud Functions can send push notifications in it.
class LocaleCubit extends Cubit<Locale> {
  final LocaleStore store;
  final UserRepository userRepository;

  LocaleCubit({
    required this.store,
    required this.userRepository,
    String? initialCode,
  }) : super(Locale(_valid(initialCode) ?? 'th')) {
    L10n.use(state);
  }

  static String? _valid(String? code) =>
      supportedLanguageCodes.contains(code) ? code : null;

  void _apply(String code) {
    final locale = Locale(code);
    L10n.use(locale);
    emit(locale);
  }

  /// Picked in Settings.
  Future<void> setLanguage(String code, {String? uid}) async {
    if (_valid(code) == null) return;
    _apply(code);
    await store.write(code);
    if (uid != null && uid.isNotEmpty) {
      try {
        await userRepository.setLanguage(uid, code);
      } catch (_) {}
    }
  }

  /// After sign-in: the account's language wins; an account without one
  /// takes this device's.
  Future<void> syncWithAccount(String uid) async {
    try {
      final saved = _valid(await userRepository.getLanguage(uid));
      if (saved == null) {
        await userRepository.setLanguage(uid, state.languageCode);
      } else if (saved != state.languageCode) {
        _apply(saved);
        await store.write(saved);
      }
    } catch (_) {}
  }
}

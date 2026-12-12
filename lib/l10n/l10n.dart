import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Languages the app speaks. Thai is the default.
const supportedLanguageCodes = ['th', 'en'];

/// Texts made outside widgets (cubits, repositories) use [L10n.t], which
/// LocaleCubit keeps on the language picked in Settings.
class L10n {
  static AppLocalizations t = lookupAppLocalizations(const Locale('th'));

  static void use(Locale locale) => t = lookupAppLocalizations(locale);
}

extension L10nContext on BuildContext {
  /// Falls back to [L10n.t] where no Localizations are set up (widget tests
  /// that pump a bare MaterialApp).
  AppLocalizations get l10n => AppLocalizations.of(this) ?? L10n.t;
}

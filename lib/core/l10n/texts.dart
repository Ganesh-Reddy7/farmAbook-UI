import 'package:farmabook/l10n/generated/app_texts.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'app_language.dart';

export 'package:farmabook/l10n/generated/app_texts.dart';

extension TextsOfContext on BuildContext {
  /// Texts in the chosen language. Use this in widgets, so they change when the
  /// language does.
  AppTexts get texts => AppTexts.of(this) ?? appTexts;
}

var _language = AppLanguage.english;

/// Texts in the chosen language for code without a context: errors, reminders
/// and shared statements.
AppTexts get appTexts => lookupAppTexts(_language.locale);

/// Makes [appTexts] and all dates follow [language].
void useLanguage(AppLanguage language) {
  _language = language;
  // Without a value the date formats use their built-in English
  Intl.defaultLocale = language == AppLanguage.english ? null : language.code;
}

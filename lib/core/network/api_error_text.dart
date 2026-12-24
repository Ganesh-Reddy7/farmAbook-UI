import 'package:farmabook/core/l10n/texts.dart';

import 'api_exception.dart';

/// Text to show the user for any error. Messages of the backend that are not
/// listed here are shown as they are, in English.
String apiErrorText(Object error) {
  if (error is! ApiException) return appTexts.errorUnknown;
  return switch (error.message) {
    'PROFILE_INCOMPLETE' => appTexts.errorProfileIncomplete,
    'ACCESS_DENIED' => appTexts.errorAccessDenied,
    'ACCOUNT_DISABLED' => appTexts.errorAccountDisabled,
    'ACCOUNT_LOCKED' => appTexts.errorAccountLocked,
    'This mobile number is already registered' => appTexts.errorPhoneTaken,
    'This email is already registered' => appTexts.errorEmailTaken,
    'This Aadhaar number is already registered' => appTexts.errorAadhaarTaken,
    'Please choose a password you are not using now' =>
      appTexts.passwordNotNew,
    'Please choose a JPEG or PNG picture' => appTexts.errorPhotoType,
    'Photo is too large' => appTexts.errorPhotoTooLarge,
    final other => other,
  };
}

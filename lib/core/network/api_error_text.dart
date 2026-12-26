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
    'Loan not found' => appTexts.errorLoanNotFound,
    'Loan already closed' => appTexts.errorLoanClosed,
    'Payment date cannot be before the loan started' => appTexts.errorPaymentBeforeLoan,
    'Payment date cannot be in the future' => appTexts.errorPaymentInFuture,
    'Payment is more than the balance' => appTexts.errorPaymentTooHigh,
    'End date must be after start date' => appTexts.errorEndBeforeStart,
    'The order has already moved on. Please refresh' => appTexts.errorOrderMoved,
    'You already answered this order' => appTexts.errorOrderMoved,
    'This order can no longer be cancelled' => appTexts.errorOrderMoved,
    'The pickup can no longer be changed' => appTexts.errorOrderMoved,
    'A price has changed. Please check the order again' => appTexts.errorPriceChanged,
    'This crop is no longer on sale' => appTexts.errorNotOnSale,
    'This listing is closed' => appTexts.errorNotOnSale,
    'Less is left than you want to buy' => appTexts.errorLessLeft,
    'The farmer does not sell such a small quantity' => appTexts.errorTooSmall,
    'You already have an open offer for this listing' => appTexts.errorOpenOffer,
    'This offer is already answered' => appTexts.errorOfferDone,
    'Please wait for the answer of the other side' => appTexts.errorOfferDone,
    'This offer has expired' => appTexts.errorOfferExpired,
    'You already asked for a sample' => appTexts.errorSampleAsked,
    'This transaction number was already used' => appTexts.errorReferenceUsed,
    'The refund must cover what was not handed over' => appTexts.errorRefundTooLow,
    'The refund cannot be more than the order' => appTexts.errorRefundTooHigh,
    'Please choose the village where the crop is' => appTexts.errorNoVillage,
    'No more files can be added' => appTexts.errorNoMoreFiles,
    'You cannot inspect your own crop' => appTexts.errorOwnInspection,
    'The assistant is not available now' => appTexts.askNotReady,
    'The assistant is busy. Please try again in a moment' => appTexts.askBusy,
    'Payments are not set up yet' => appTexts.marketNoPaymentSetup,
    'Please get your account verified before buying' => appTexts.marketVerifyFirstText,
    'The price of this listing is fixed' => appTexts.marketFixedPrice,
    final other => other,
  };
}

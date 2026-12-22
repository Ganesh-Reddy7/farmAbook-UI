import 'api_exception.dart';

/// The backend sends these codes as the message of a failed call.
const _codes = {
  'PROFILE_INCOMPLETE': 'Please complete your farmer profile first',
  'ACCESS_DENIED': 'You do not have access to this',
};

/// Text to show the user for any error.
String apiErrorText(Object error) => error is ApiException
    ? _codes[error.message] ?? error.message
    : 'Something went wrong. Please try again.';

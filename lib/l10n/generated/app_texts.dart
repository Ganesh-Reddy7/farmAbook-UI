import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_texts_en.dart';
import 'app_texts_hi.dart';
import 'app_texts_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppTexts
/// returned by `AppTexts.of(context)`.
///
/// Applications need to include `AppTexts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppTexts.localizationsDelegates,
///   supportedLocales: AppTexts.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppTexts.supportedLocales
/// property.
abstract class AppTexts {
  AppTexts(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppTexts? of(BuildContext context) {
    return Localizations.of<AppTexts>(context, AppTexts);
  }

  static const LocalizationsDelegate<AppTexts> delegate = _AppTextsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('te'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get pleaseWait;

  /// No description provided for @acresValue.
  ///
  /// In en, this message translates to:
  /// **'{value} acres'**
  String acresValue(String value);

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorStatus.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code})'**
  String errorStatus(Object code);

  /// No description provided for @errorTapToRetry.
  ///
  /// In en, this message translates to:
  /// **'{error}. Tap to try again.'**
  String errorTapToRetry(String error);

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please login again.'**
  String get errorSessionExpired;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond'**
  String get errorTimeout;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to server'**
  String get errorNoConnection;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid server response'**
  String get errorInvalidResponse;

  /// No description provided for @errorProfileIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Please complete your farmer profile first'**
  String get errorProfileIncomplete;

  /// No description provided for @errorAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this'**
  String get errorAccessDenied;

  /// No description provided for @errorWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong mobile number or password'**
  String get errorWrongLogin;

  /// No description provided for @errorAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled'**
  String get errorAccountDisabled;

  /// No description provided for @errorAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Please try again later.'**
  String get errorAccountLocked;

  /// No description provided for @errorTooManyWrong.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Please try again later.'**
  String get errorTooManyWrong;

  /// No description provided for @errorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That is not your current password'**
  String get errorWrongPassword;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This mobile number is already registered'**
  String get errorPhoneTaken;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered'**
  String get errorEmailTaken;

  /// No description provided for @errorAadhaarTaken.
  ///
  /// In en, this message translates to:
  /// **'This Aadhaar number is already registered'**
  String get errorAadhaarTaken;

  /// No description provided for @errorPhotoType.
  ///
  /// In en, this message translates to:
  /// **'Please choose a JPEG or PNG picture'**
  String get errorPhotoType;

  /// No description provided for @errorPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Photo is too large'**
  String get errorPhotoTooLarge;

  /// No description provided for @errorSaveDetails.
  ///
  /// In en, this message translates to:
  /// **'Could not save your details'**
  String get errorSaveDetails;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Smart farming.\nSmarter profits.'**
  String get tagline;

  /// No description provided for @tabDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get tabDashboard;

  /// No description provided for @tabLoans.
  ///
  /// In en, this message translates to:
  /// **'Loan Management'**
  String get tabLoans;

  /// No description provided for @tabTractor.
  ///
  /// In en, this message translates to:
  /// **'Tractor'**
  String get tabTractor;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your farm.'**
  String get signInSubtitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordText.
  ///
  /// In en, this message translates to:
  /// **'Password reset is not available in the app yet.'**
  String get forgotPasswordText;

  /// No description provided for @newToApp.
  ///
  /// In en, this message translates to:
  /// **'New to FarmAbook?'**
  String get newToApp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created. Enter your password to sign in.'**
  String get accountCreated;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @enterMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get enterMobile;

  /// No description provided for @enterTenDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter all 10 digits'**
  String get enterTenDigits;

  /// No description provided for @enterIndianMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Indian mobile number'**
  String get enterIndianMobile;

  /// No description provided for @strengthTooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short'**
  String get strengthTooShort;

  /// No description provided for @strengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get strengthWeak;

  /// No description provided for @strengthGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get strengthGood;

  /// No description provided for @strengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strengthStrong;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You will sign in with your mobile number.'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get enterEmail;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @roleFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get roleFarmer;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'Select role'**
  String get selectRole;

  /// No description provided for @loadingRoles.
  ///
  /// In en, this message translates to:
  /// **'Loading roles…'**
  String get loadingRoles;

  /// No description provided for @tapToTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Tap to try again'**
  String get tapToTryAgain;

  /// No description provided for @rolesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load roles'**
  String get rolesFailed;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a password'**
  String get setPassword;

  /// No description provided for @setPasswordFor.
  ///
  /// In en, this message translates to:
  /// **'For the account with +91 {phone}.'**
  String setPasswordFor(String phone);

  /// No description provided for @passwordMin.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMin;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy'**
  String get acceptTerms;

  /// No description provided for @acceptTermsFirst.
  ///
  /// In en, this message translates to:
  /// **'Accept the terms to continue'**
  String get acceptTermsFirst;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(Object step, Object total);

  /// No description provided for @hiName.
  ///
  /// In en, this message translates to:
  /// **'Hi {name},'**
  String hiName(String name);

  /// No description provided for @finishProfile.
  ///
  /// In en, this message translates to:
  /// **'Let\'s finish setting up your profile'**
  String get finishProfile;

  /// No description provided for @farmerDetails.
  ///
  /// In en, this message translates to:
  /// **'Farmer details'**
  String get farmerDetails;

  /// No description provided for @farmerDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'These details help us tailor recommendations for your farm.'**
  String get farmerDetailsHint;

  /// No description provided for @fullNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameTitle;

  /// No description provided for @exampleName.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ramesh Kumar'**
  String get exampleName;

  /// No description provided for @pleaseEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterName;

  /// No description provided for @dateOfBirthTitle.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirthTitle;

  /// No description provided for @aadhaarTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Number'**
  String get aadhaarTitle;

  /// No description provided for @aadhaarHint.
  ///
  /// In en, this message translates to:
  /// **'12-digit Aadhaar number'**
  String get aadhaarHint;

  /// No description provided for @pleaseEnterAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Please enter your Aadhaar number'**
  String get pleaseEnterAadhaar;

  /// No description provided for @aadhaarDigits.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number must be 12 digits'**
  String get aadhaarDigits;

  /// No description provided for @farmSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Farm Size (in acres)'**
  String get farmSizeTitle;

  /// No description provided for @exampleFarmSize.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2.5'**
  String get exampleFarmSize;

  /// No description provided for @pleaseEnterFarmSize.
  ///
  /// In en, this message translates to:
  /// **'Please enter your farm size'**
  String get pleaseEnterFarmSize;

  /// No description provided for @validFarmSize.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid farm size'**
  String get validFarmSize;

  /// No description provided for @pincodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit pincode'**
  String get pincodeHint;

  /// No description provided for @pleaseEnterPincode.
  ///
  /// In en, this message translates to:
  /// **'Please enter your pincode'**
  String get pleaseEnterPincode;

  /// No description provided for @pincodeDigits.
  ///
  /// In en, this message translates to:
  /// **'Pincode must be 6 digits'**
  String get pincodeDigits;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @selectDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get selectDateOfBirth;

  /// No description provided for @selectGender.
  ///
  /// In en, this message translates to:
  /// **'Select gender'**
  String get selectGender;

  /// No description provided for @needDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Please select your date of birth'**
  String get needDateOfBirth;

  /// No description provided for @needGender.
  ///
  /// In en, this message translates to:
  /// **'Please select your gender'**
  String get needGender;

  /// No description provided for @needVillage.
  ///
  /// In en, this message translates to:
  /// **'Please select your village'**
  String get needVillage;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get saveAndContinue;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @subDistrict.
  ///
  /// In en, this message translates to:
  /// **'Sub-District'**
  String get subDistrict;

  /// No description provided for @village.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get village;

  /// No description provided for @selectState.
  ///
  /// In en, this message translates to:
  /// **'Select state'**
  String get selectState;

  /// No description provided for @selectDistrict.
  ///
  /// In en, this message translates to:
  /// **'Select district'**
  String get selectDistrict;

  /// No description provided for @selectSubDistrict.
  ///
  /// In en, this message translates to:
  /// **'Select sub-district'**
  String get selectSubDistrict;

  /// No description provided for @selectVillage.
  ///
  /// In en, this message translates to:
  /// **'Select village'**
  String get selectVillage;

  /// No description provided for @selectStateFirst.
  ///
  /// In en, this message translates to:
  /// **'Select state first'**
  String get selectStateFirst;

  /// No description provided for @selectDistrictFirst.
  ///
  /// In en, this message translates to:
  /// **'Select district first'**
  String get selectDistrictFirst;

  /// No description provided for @selectSubDistrictFirst.
  ///
  /// In en, this message translates to:
  /// **'Select sub-district first'**
  String get selectSubDistrictFirst;

  /// No description provided for @couldNotLoadRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load · Tap to retry'**
  String get couldNotLoadRetry;

  /// No description provided for @noOptions.
  ///
  /// In en, this message translates to:
  /// **'No options available'**
  String get noOptions;

  /// No description provided for @myLand.
  ///
  /// In en, this message translates to:
  /// **'My land'**
  String get myLand;

  /// No description provided for @addLand.
  ///
  /// In en, this message translates to:
  /// **'Add land'**
  String get addLand;

  /// No description provided for @saveLand.
  ///
  /// In en, this message translates to:
  /// **'Save land'**
  String get saveLand;

  /// No description provided for @noLand.
  ///
  /// In en, this message translates to:
  /// **'No land added yet.'**
  String get noLand;

  /// No description provided for @removeLand.
  ///
  /// In en, this message translates to:
  /// **'Remove land'**
  String get removeLand;

  /// No description provided for @removeLandTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this land?'**
  String get removeLandTitle;

  /// No description provided for @removeLandText.
  ///
  /// In en, this message translates to:
  /// **'{land} will be removed from your land. Crops already recorded on it stay in your crop list.'**
  String removeLandText(String land);

  /// No description provided for @landRemoved.
  ///
  /// In en, this message translates to:
  /// **'Land removed'**
  String get landRemoved;

  /// No description provided for @pleaseSelectVillage.
  ///
  /// In en, this message translates to:
  /// **'Please select the village'**
  String get pleaseSelectVillage;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @enterArea.
  ///
  /// In en, this message translates to:
  /// **'Enter the area, at least 0.01'**
  String get enterArea;

  /// No description provided for @areaTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This area is too large'**
  String get areaTooLarge;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @surveyOptional.
  ///
  /// In en, this message translates to:
  /// **'Survey number (optional)'**
  String get surveyOptional;

  /// No description provided for @ownershipOptional.
  ///
  /// In en, this message translates to:
  /// **'Ownership (optional)'**
  String get ownershipOptional;

  /// No description provided for @sizeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Size in acres unknown'**
  String get sizeUnknown;

  /// No description provided for @unknownVillage.
  ///
  /// In en, this message translates to:
  /// **'Unknown village'**
  String get unknownVillage;

  /// No description provided for @surveyTitle.
  ///
  /// In en, this message translates to:
  /// **'{village} · Survey {number}'**
  String surveyTitle(String village, String number);

  /// No description provided for @unitAcre.
  ///
  /// In en, this message translates to:
  /// **'Acres'**
  String get unitAcre;

  /// No description provided for @unitHectare.
  ///
  /// In en, this message translates to:
  /// **'Hectares'**
  String get unitHectare;

  /// No description provided for @unitGuntha.
  ///
  /// In en, this message translates to:
  /// **'Guntha'**
  String get unitGuntha;

  /// No description provided for @unitBigha.
  ///
  /// In en, this message translates to:
  /// **'Bigha'**
  String get unitBigha;

  /// No description provided for @unitKanal.
  ///
  /// In en, this message translates to:
  /// **'Kanal'**
  String get unitKanal;

  /// No description provided for @unitMarla.
  ///
  /// In en, this message translates to:
  /// **'Marla'**
  String get unitMarla;

  /// No description provided for @unitCent.
  ///
  /// In en, this message translates to:
  /// **'Cents'**
  String get unitCent;

  /// No description provided for @unitSquareFeet.
  ///
  /// In en, this message translates to:
  /// **'Square feet'**
  String get unitSquareFeet;

  /// No description provided for @unitSquareMeter.
  ///
  /// In en, this message translates to:
  /// **'Square metres'**
  String get unitSquareMeter;

  /// No description provided for @ownOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get ownOwned;

  /// No description provided for @ownLeased.
  ///
  /// In en, this message translates to:
  /// **'Leased'**
  String get ownLeased;

  /// No description provided for @ownSharecropped.
  ///
  /// In en, this message translates to:
  /// **'Sharecropped'**
  String get ownSharecropped;

  /// No description provided for @ownSharedFamily.
  ///
  /// In en, this message translates to:
  /// **'Shared family land'**
  String get ownSharedFamily;

  /// No description provided for @ownGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government allotted'**
  String get ownGovernment;

  /// No description provided for @ownDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get ownDisputed;

  /// No description provided for @logOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutTitle;

  /// No description provided for @logOutText.
  ///
  /// In en, this message translates to:
  /// **'Your records stay saved. You can log in again at any time.'**
  String get logOutText;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @lockTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on the app lock'**
  String get lockTurnOn;

  /// No description provided for @lockTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off the app lock'**
  String get lockTurnOff;

  /// No description provided for @setScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock on your phone first'**
  String get setScreenLock;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for FarmAbook in your phone settings'**
  String get allowNotifications;

  /// No description provided for @remindersFailed.
  ///
  /// In en, this message translates to:
  /// **'Reminders do not work here'**
  String get remindersFailed;

  /// No description provided for @openAppOn.
  ///
  /// In en, this message translates to:
  /// **'Open the app on'**
  String get openAppOn;

  /// No description provided for @reportsAndRecords.
  ///
  /// In en, this message translates to:
  /// **'Reports and records'**
  String get reportsAndRecords;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @reportsHint.
  ///
  /// In en, this message translates to:
  /// **'Yearly statement to view and share'**
  String get reportsHint;

  /// No description provided for @tractorClients.
  ///
  /// In en, this message translates to:
  /// **'Tractor clients'**
  String get tractorClients;

  /// No description provided for @tractorClientsHint.
  ///
  /// In en, this message translates to:
  /// **'Work done and money due'**
  String get tractorClientsHint;

  /// No description provided for @interestCalculator.
  ///
  /// In en, this message translates to:
  /// **'Interest calculator'**
  String get interestCalculator;

  /// No description provided for @accountAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account and security'**
  String get accountAndSecurity;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @personalDetailsFarmer.
  ///
  /// In en, this message translates to:
  /// **'Name, email, address and farm'**
  String get personalDetailsFarmer;

  /// No description provided for @personalDetailsOther.
  ///
  /// In en, this message translates to:
  /// **'Name and email'**
  String get personalDetailsOther;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockHint.
  ///
  /// In en, this message translates to:
  /// **'Open with fingerprint or phone PIN'**
  String get appLockHint;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans;

  /// No description provided for @loanRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'A week before a loan matures, and on the day'**
  String get loanRemindersHint;

  /// No description provided for @tractorJobs.
  ///
  /// In en, this message translates to:
  /// **'Tractor jobs'**
  String get tractorJobs;

  /// No description provided for @jobRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'One hour before a job starts'**
  String get jobRemindersHint;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @howAppWorks.
  ///
  /// In en, this message translates to:
  /// **'How FarmAbook works'**
  String get howAppWorks;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @closeAccount.
  ///
  /// In en, this message translates to:
  /// **'Close account'**
  String get closeAccount;

  /// No description provided for @yourParcels.
  ///
  /// In en, this message translates to:
  /// **'Your parcels of land'**
  String get yourParcels;

  /// No description provided for @landSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 parcel} other{{count} parcels}}, {acres} acres'**
  String landSummary(int count, String acres);

  /// No description provided for @completeProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfile;

  /// No description provided for @addYour.
  ///
  /// In en, this message translates to:
  /// **'Add your {details}'**
  String addYour(String details);

  /// No description provided for @missingDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'date of birth'**
  String get missingDateOfBirth;

  /// No description provided for @missingGender.
  ///
  /// In en, this message translates to:
  /// **'gender'**
  String get missingGender;

  /// No description provided for @missingAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar'**
  String get missingAadhaar;

  /// No description provided for @missingFarmSize.
  ///
  /// In en, this message translates to:
  /// **'farm size'**
  String get missingFarmSize;

  /// No description provided for @missingVillage.
  ///
  /// In en, this message translates to:
  /// **'village'**
  String get missingVillage;

  /// No description provided for @missingPincode.
  ///
  /// In en, this message translates to:
  /// **'pincode'**
  String get missingPincode;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @themeAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Follows your phone\'s setting'**
  String get themeAutoHint;

  /// No description provided for @profitInYear.
  ///
  /// In en, this message translates to:
  /// **'Profit in {year}'**
  String profitInYear(String year);

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showAmounts;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideAmounts;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @spending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spending;

  /// No description provided for @youLent.
  ///
  /// In en, this message translates to:
  /// **'You lent'**
  String get youLent;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returns;

  /// No description provided for @investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get investment;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @loss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get loss;

  /// No description provided for @totalProfit.
  ///
  /// In en, this message translates to:
  /// **'Total profit'**
  String get totalProfit;

  /// No description provided for @totalLoss.
  ///
  /// In en, this message translates to:
  /// **'Total loss'**
  String get totalLoss;

  /// No description provided for @crops.
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get crops;

  /// No description provided for @nothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded in {year}'**
  String nothingRecorded(String year);

  /// No description provided for @incomeAndSpending.
  ///
  /// In en, this message translates to:
  /// **'{income} income, {spending} spending'**
  String incomeAndSpending(String income, String spending);

  /// No description provided for @openLoansToday.
  ///
  /// In en, this message translates to:
  /// **'Open loans today'**
  String get openLoansToday;

  /// No description provided for @openLoansNote.
  ///
  /// In en, this message translates to:
  /// **'With interest up to today, whichever year is selected.'**
  String get openLoansNote;

  /// No description provided for @lastFiveYears.
  ///
  /// In en, this message translates to:
  /// **'Crops in the last five years'**
  String get lastFiveYears;

  /// No description provided for @selectYear.
  ///
  /// In en, this message translates to:
  /// **'Select year'**
  String get selectYear;

  /// No description provided for @shareStatement.
  ///
  /// In en, this message translates to:
  /// **'Share statement'**
  String get shareStatement;

  /// No description provided for @shareAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Share as PDF'**
  String get shareAsPdf;

  /// No description provided for @sendOnWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get sendOnWhatsApp;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @pdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not make the PDF'**
  String get pdfFailed;

  /// No description provided for @statementCopied.
  ///
  /// In en, this message translates to:
  /// **'Statement copied'**
  String get statementCopied;

  /// No description provided for @whatsAppFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp'**
  String get whatsAppFailed;

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'FarmAbook statement, {year}'**
  String statementTitle(String year);

  /// No description provided for @statementPeriod.
  ///
  /// In en, this message translates to:
  /// **'Yearly statement, April to March'**
  String get statementPeriod;

  /// No description provided for @madeOn.
  ///
  /// In en, this message translates to:
  /// **'Made on {date}'**
  String madeOn(String date);

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @openLoansOn.
  ///
  /// In en, this message translates to:
  /// **'Open loans on {date}, with interest'**
  String openLoansOn(String date);

  /// No description provided for @labelValue.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String labelValue(String label, String value);

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @aadhaarNumber.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number'**
  String get aadhaarNumber;

  /// No description provided for @farmSize.
  ///
  /// In en, this message translates to:
  /// **'Farm size'**
  String get farmSize;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @pincode.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get pincode;

  /// No description provided for @notAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get notAdded;

  /// No description provided for @detailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Details saved'**
  String get detailsSaved;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editDetails;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterEmail;

  /// No description provided for @mobileIsLogin.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number {phone} is your login and cannot be changed here.'**
  String mobileIsLogin(String phone);

  /// No description provided for @newAadhaar.
  ///
  /// In en, this message translates to:
  /// **'New Aadhaar number (optional)'**
  String get newAadhaar;

  /// No description provided for @savedValue.
  ///
  /// In en, this message translates to:
  /// **'Saved: {value}'**
  String savedValue(String value);

  /// No description provided for @farmSizeInAcres.
  ///
  /// In en, this message translates to:
  /// **'Farm size in acres'**
  String get farmSizeInAcres;

  /// No description provided for @farmSizeNote.
  ///
  /// In en, this message translates to:
  /// **'Adding a parcel under My land sets the farm size to the total of your parcels.'**
  String get farmSizeNote;

  /// No description provided for @mustBeDigits.
  ///
  /// In en, this message translates to:
  /// **'Must be {count} digits'**
  String mustBeDigits(Object count);

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @photoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoGallery;

  /// No description provided for @photoCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoCamera;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// No description provided for @photoOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera or gallery'**
  String get photoOpenFailed;

  /// No description provided for @photoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get photoChange;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get enterCurrentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @useAtLeast8.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get useAtLeast8;

  /// No description provided for @useAtMost72.
  ///
  /// In en, this message translates to:
  /// **'Use at most 72 characters'**
  String get useAtMost72;

  /// No description provided for @passwordNotNew.
  ///
  /// In en, this message translates to:
  /// **'Choose a password you are not using now'**
  String get passwordNotNew;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get repeatPassword;

  /// No description provided for @passwordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords differ'**
  String get passwordsDiffer;

  /// No description provided for @showPasswords.
  ///
  /// In en, this message translates to:
  /// **'Show passwords'**
  String get showPasswords;

  /// No description provided for @closeAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Close your account?'**
  String get closeAccountTitle;

  /// No description provided for @closeAccountText.
  ///
  /// In en, this message translates to:
  /// **'You will be logged out and cannot log in again.'**
  String get closeAccountText;

  /// No description provided for @whatHappens.
  ///
  /// In en, this message translates to:
  /// **'What happens'**
  String get whatHappens;

  /// No description provided for @closeNoLogin.
  ///
  /// In en, this message translates to:
  /// **'You can no longer log in.'**
  String get closeNoLogin;

  /// No description provided for @closeRecordsKept.
  ///
  /// In en, this message translates to:
  /// **'Your records are kept, not erased.'**
  String get closeRecordsKept;

  /// No description provided for @closeNumberKept.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number and email stay in use, so you cannot register again with them.'**
  String get closeNumberKept;

  /// No description provided for @closeNoReopen.
  ///
  /// In en, this message translates to:
  /// **'You cannot open the account again yourself.'**
  String get closeNoReopen;

  /// No description provided for @confirmWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get confirmWithPassword;

  /// No description provided for @yourPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get yourPassword;

  /// No description provided for @closing.
  ///
  /// In en, this message translates to:
  /// **'Closing…'**
  String get closing;

  /// No description provided for @unlockApp.
  ///
  /// In en, this message translates to:
  /// **'Unlock FarmAbook'**
  String get unlockApp;

  /// No description provided for @noScreenLock.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock. Set one up, or log out and log in again.'**
  String get noScreenLock;

  /// No description provided for @appLocked.
  ///
  /// In en, this message translates to:
  /// **'FarmAbook is locked'**
  String get appLocked;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @loanInWeek.
  ///
  /// In en, this message translates to:
  /// **'Loan matures in a week'**
  String get loanInWeek;

  /// No description provided for @loanToday.
  ///
  /// In en, this message translates to:
  /// **'Loan matures today'**
  String get loanToday;

  /// No description provided for @lentMaturesOn.
  ///
  /// In en, this message translates to:
  /// **'The loan you gave {name} matures on {date}'**
  String lentMaturesOn(String name, String date);

  /// No description provided for @owedMaturesOn.
  ///
  /// In en, this message translates to:
  /// **'Your loan from {name} matures on {date}'**
  String owedMaturesOn(String name, String date);

  /// No description provided for @lentMaturesToday.
  ///
  /// In en, this message translates to:
  /// **'The loan you gave {name} matures today'**
  String lentMaturesToday(String name);

  /// No description provided for @owedMaturesToday.
  ///
  /// In en, this message translates to:
  /// **'Your loan from {name} matures today'**
  String owedMaturesToday(String name);

  /// No description provided for @jobInHour.
  ///
  /// In en, this message translates to:
  /// **'Tractor job in an hour'**
  String get jobInHour;

  /// No description provided for @jobAt.
  ///
  /// In en, this message translates to:
  /// **'{job} for {client} at {time}'**
  String jobAt(String job, String client, String time);

  /// No description provided for @remindersChannelHint.
  ///
  /// In en, this message translates to:
  /// **'Loans that mature and tractor jobs'**
  String get remindersChannelHint;

  /// No description provided for @couldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open this'**
  String get couldNotOpen;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUs;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @questions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get questions;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'Crops, loans and tractor work in one account book.'**
  String get aboutText;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licences;

  /// No description provided for @helpYearQ.
  ///
  /// In en, this message translates to:
  /// **'Which months does a year cover?'**
  String get helpYearQ;

  /// No description provided for @helpYearA.
  ///
  /// In en, this message translates to:
  /// **'A year runs from April to March. 2026-27 means April 2026 to March 2027. Crops, tractor and reports all use the same year.'**
  String get helpYearA;

  /// No description provided for @helpProfitQ.
  ///
  /// In en, this message translates to:
  /// **'How is my profit worked out?'**
  String get helpProfitQ;

  /// No description provided for @helpProfitA.
  ///
  /// In en, this message translates to:
  /// **'Crop returns and tractor returns, minus crop investments and tractor expenses. Loans are not part of the profit and are shown separately.'**
  String get helpProfitA;

  /// No description provided for @helpCropQ.
  ///
  /// In en, this message translates to:
  /// **'How do I record a crop?'**
  String get helpCropQ;

  /// No description provided for @helpCropA.
  ///
  /// In en, this message translates to:
  /// **'Add your land under Profile, My land. Then open Dashboard, Crops and add the crop on that land. Investments and returns are added to the crop.'**
  String get helpCropA;

  /// No description provided for @helpClientQ.
  ///
  /// In en, this message translates to:
  /// **'How do I count tractor work in a client\'s balance?'**
  String get helpClientQ;

  /// No description provided for @helpClientA.
  ///
  /// In en, this message translates to:
  /// **'Choose the saved client when you add a return. A return with only a typed name appears in your returns, but not in a client’s balance.'**
  String get helpClientA;

  /// No description provided for @helpJobQ.
  ///
  /// In en, this message translates to:
  /// **'What is a tractor job?'**
  String get helpJobQ;

  /// No description provided for @helpJobA.
  ///
  /// In en, this message translates to:
  /// **'Work planned for later. Open the clock button on the Tractor tab to add, start and end jobs. Add a return as well to record the money you earned.'**
  String get helpJobA;

  /// No description provided for @helpShareQ.
  ///
  /// In en, this message translates to:
  /// **'How do I share my accounts?'**
  String get helpShareQ;

  /// No description provided for @helpShareA.
  ///
  /// In en, this message translates to:
  /// **'Open Profile, Reports, choose the year and tap Share statement. You can share a PDF, send it on WhatsApp or copy the text.'**
  String get helpShareA;

  /// No description provided for @errorWithRetry.
  ///
  /// In en, this message translates to:
  /// **'{error} · Tap to retry'**
  String errorWithRetry(String error);

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data to display'**
  String get noData;

  /// No description provided for @noDataHint.
  ///
  /// In en, this message translates to:
  /// **'Data will appear once available.'**
  String get noDataHint;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @amountUnpaid.
  ///
  /// In en, this message translates to:
  /// **'{amount} unpaid'**
  String amountUnpaid(String amount);

  /// No description provided for @investments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get investments;

  /// No description provided for @profitOrLoss.
  ///
  /// In en, this message translates to:
  /// **'Profit/Loss'**
  String get profitOrLoss;

  /// No description provided for @profitOrLossPercent.
  ///
  /// In en, this message translates to:
  /// **'Profit/Loss %'**
  String get profitOrLossPercent;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @quantityValue.
  ///
  /// In en, this message translates to:
  /// **'Quantity {value}'**
  String quantityValue(String value);

  /// No description provided for @investedAmount.
  ///
  /// In en, this message translates to:
  /// **'Invested {amount}'**
  String investedAmount(String amount);

  /// No description provided for @returnsAmount.
  ///
  /// In en, this message translates to:
  /// **'Returns {amount}'**
  String returnsAmount(String amount);

  /// No description provided for @seasonKharif.
  ///
  /// In en, this message translates to:
  /// **'Kharif'**
  String get seasonKharif;

  /// No description provided for @seasonRabi.
  ///
  /// In en, this message translates to:
  /// **'Rabi'**
  String get seasonRabi;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// No description provided for @seasonYearly.
  ///
  /// In en, this message translates to:
  /// **'Year-round'**
  String get seasonYearly;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @cropYear.
  ///
  /// In en, this message translates to:
  /// **'Crop year'**
  String get cropYear;

  /// No description provided for @unknownCrop.
  ///
  /// In en, this message translates to:
  /// **'Unknown crop'**
  String get unknownCrop;

  /// No description provided for @noCrop.
  ///
  /// In en, this message translates to:
  /// **'No crop'**
  String get noCrop;

  /// No description provided for @addCrop.
  ///
  /// In en, this message translates to:
  /// **'Add crop'**
  String get addCrop;

  /// No description provided for @saveCrop.
  ///
  /// In en, this message translates to:
  /// **'Save crop'**
  String get saveCrop;

  /// No description provided for @removeCrop.
  ///
  /// In en, this message translates to:
  /// **'Remove crop'**
  String get removeCrop;

  /// No description provided for @cropRemoved.
  ///
  /// In en, this message translates to:
  /// **'Crop removed'**
  String get cropRemoved;

  /// No description provided for @cropSaved.
  ///
  /// In en, this message translates to:
  /// **'Crop saved'**
  String get cropSaved;

  /// No description provided for @cropSavedTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Crop saved. The crops on this land now add up to more than its size.'**
  String get cropSavedTooLarge;

  /// No description provided for @removeCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {crop}?'**
  String removeCropTitle(String crop);

  /// No description provided for @removeCropText.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from {season} {year}. Money already recorded for it stays in your investments and returns.'**
  String removeCropText(String season, String year);

  /// No description provided for @noCropsInYear.
  ///
  /// In en, this message translates to:
  /// **'No crops recorded for {year}.'**
  String noCropsInYear(String year);

  /// No description provided for @noSeasonCropsInYear.
  ///
  /// In en, this message translates to:
  /// **'No {season} crops recorded for {year}.'**
  String noSeasonCropsInYear(String season, String year);

  /// No description provided for @cropCountAndArea.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 crop} other{{count} crops}} · {acres} acres'**
  String cropCountAndArea(int count, String acres);

  /// No description provided for @landNotInList.
  ///
  /// In en, this message translates to:
  /// **'Land no longer in your list'**
  String get landNotInList;

  /// No description provided for @sownOn.
  ///
  /// In en, this message translates to:
  /// **'Sown {date}'**
  String sownOn(String date);

  /// No description provided for @alreadyRecorded.
  ///
  /// In en, this message translates to:
  /// **'{crop} is already recorded here for {season} {year}. Saving replaces its area and dates.'**
  String alreadyRecorded(String crop, String season, String year);

  /// No description provided for @onlyAcresFree.
  ///
  /// In en, this message translates to:
  /// **'Only {acres} acres are free on this land. Continue if you grow crops together.'**
  String onlyAcresFree(String acres);

  /// No description provided for @replaceCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace this crop?'**
  String get replaceCropTitle;

  /// No description provided for @notEnoughLand.
  ///
  /// In en, this message translates to:
  /// **'Not enough free land'**
  String get notEnoughLand;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @selectLand.
  ///
  /// In en, this message translates to:
  /// **'Please select the land'**
  String get selectLand;

  /// No description provided for @chooseCropFirst.
  ///
  /// In en, this message translates to:
  /// **'Please choose a crop'**
  String get chooseCropFirst;

  /// No description provided for @harvestAfterSowing.
  ///
  /// In en, this message translates to:
  /// **'Harvest date must be after the sowing date'**
  String get harvestAfterSowing;

  /// No description provided for @addLandFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your land first, then record crops on it.'**
  String get addLandFirst;

  /// No description provided for @land.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get land;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @areaInAcres.
  ///
  /// In en, this message translates to:
  /// **'Area in acres'**
  String get areaInAcres;

  /// No description provided for @sowingDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Sowing date (optional)'**
  String get sowingDateOptional;

  /// No description provided for @harvestDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Expected harvest (optional)'**
  String get harvestDateOptional;

  /// No description provided for @freeLandFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check how much land is free'**
  String get freeLandFailed;

  /// No description provided for @freeLandChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking free land…'**
  String get freeLandChecking;

  /// No description provided for @landSizeUnknown.
  ///
  /// In en, this message translates to:
  /// **'The size of this land in acres is unknown'**
  String get landSizeUnknown;

  /// No description provided for @freeLand.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} acres free this season'**
  String freeLand(String free, String total);

  /// No description provided for @chooseCrop.
  ///
  /// In en, this message translates to:
  /// **'Choose crop'**
  String get chooseCrop;

  /// No description provided for @searchCrops.
  ///
  /// In en, this message translates to:
  /// **'Search crops'**
  String get searchCrops;

  /// No description provided for @noCropsFound.
  ///
  /// In en, this message translates to:
  /// **'No crops found.'**
  String get noCropsFound;

  /// No description provided for @addReturn.
  ///
  /// In en, this message translates to:
  /// **'Add return'**
  String get addReturn;

  /// No description provided for @saveReturn.
  ///
  /// In en, this message translates to:
  /// **'Save return'**
  String get saveReturn;

  /// No description provided for @returnSaved.
  ///
  /// In en, this message translates to:
  /// **'Return saved'**
  String get returnSaved;

  /// No description provided for @removeReturn.
  ///
  /// In en, this message translates to:
  /// **'Remove return'**
  String get removeReturn;

  /// No description provided for @removeReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this return?'**
  String get removeReturnTitle;

  /// No description provided for @removeReturnText.
  ///
  /// In en, this message translates to:
  /// **'{crop}, {amount} on {date}, will be removed from your records.'**
  String removeReturnText(String crop, String amount, String date);

  /// No description provided for @returnRemoved.
  ///
  /// In en, this message translates to:
  /// **'Return removed'**
  String get returnRemoved;

  /// No description provided for @noReturnsInYear.
  ///
  /// In en, this message translates to:
  /// **'No returns recorded for {year}.'**
  String noReturnsInYear(String year);

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @returnsByCrop.
  ///
  /// In en, this message translates to:
  /// **'Returns by crop'**
  String get returnsByCrop;

  /// No description provided for @allReturns.
  ///
  /// In en, this message translates to:
  /// **'All returns'**
  String get allReturns;

  /// No description provided for @pleaseSelectCrop.
  ///
  /// In en, this message translates to:
  /// **'Please select the crop'**
  String get pleaseSelectCrop;

  /// No description provided for @amountReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received (₹)'**
  String get amountReceived;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @quantityOptional.
  ///
  /// In en, this message translates to:
  /// **'Quantity (optional)'**
  String get quantityOptional;

  /// No description provided for @enterValidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get enterValidQuantity;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @addInvestment.
  ///
  /// In en, this message translates to:
  /// **'Add investment'**
  String get addInvestment;

  /// No description provided for @saveInvestment.
  ///
  /// In en, this message translates to:
  /// **'Save investment'**
  String get saveInvestment;

  /// No description provided for @investmentSaved.
  ///
  /// In en, this message translates to:
  /// **'Investment saved'**
  String get investmentSaved;

  /// No description provided for @removeInvestment.
  ///
  /// In en, this message translates to:
  /// **'Remove investment'**
  String get removeInvestment;

  /// No description provided for @removeInvestmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this investment?'**
  String get removeInvestmentTitle;

  /// No description provided for @removeInvestmentText.
  ///
  /// In en, this message translates to:
  /// **'{description}, {amount}, will be removed from your records.'**
  String removeInvestmentText(String description, String amount);

  /// No description provided for @savedNotReloaded.
  ///
  /// In en, this message translates to:
  /// **'Saved, but the latest details could not be loaded'**
  String get savedNotReloaded;

  /// No description provided for @markAsPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get markAsPaid;

  /// No description provided for @markAsUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as unpaid'**
  String get markAsUnpaid;

  /// No description provided for @nothingInYear.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded for {year}.'**
  String nothingInYear(String year);

  /// No description provided for @spendingByCrop.
  ///
  /// In en, this message translates to:
  /// **'Spending by crop'**
  String get spendingByCrop;

  /// No description provided for @allInvestments.
  ///
  /// In en, this message translates to:
  /// **'All investments'**
  String get allInvestments;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get noDescription;

  /// No description provided for @whatFor.
  ///
  /// In en, this message translates to:
  /// **'What was it for?'**
  String get whatFor;

  /// No description provided for @enterWhatFor.
  ///
  /// In en, this message translates to:
  /// **'Enter what it was for'**
  String get enterWhatFor;

  /// No description provided for @enterTheName.
  ///
  /// In en, this message translates to:
  /// **'Enter the name'**
  String get enterTheName;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @worker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get worker;

  /// No description provided for @workers.
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get workers;

  /// No description provided for @workersCount.
  ///
  /// In en, this message translates to:
  /// **'Workers ({count})'**
  String workersCount(int count);

  /// No description provided for @workerNumber.
  ///
  /// In en, this message translates to:
  /// **'Worker {number}'**
  String workerNumber(int number);

  /// No description provided for @removeWorker.
  ///
  /// In en, this message translates to:
  /// **'Remove worker {number}'**
  String removeWorker(int number);

  /// No description provided for @addWorker.
  ///
  /// In en, this message translates to:
  /// **'Add worker'**
  String get addWorker;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get amountLabel;

  /// No description provided for @alreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'Already paid'**
  String get alreadyPaid;

  /// No description provided for @wage.
  ///
  /// In en, this message translates to:
  /// **'Wage (₹)'**
  String get wage;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @totalWages.
  ///
  /// In en, this message translates to:
  /// **'Total wages {amount}'**
  String totalWages(String amount);

  /// No description provided for @nothingInYearHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded for {year}. Add investments and returns to see your profit.'**
  String nothingInYearHint(String year);

  /// No description provided for @stillToPay.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to pay'**
  String stillToPay(String amount);

  /// No description provided for @betterThan.
  ///
  /// In en, this message translates to:
  /// **'{amount} better than {year}'**
  String betterThan(String amount, String year);

  /// No description provided for @worseThan.
  ///
  /// In en, this message translates to:
  /// **'{amount} worse than {year}'**
  String worseThan(String amount, String year);

  /// No description provided for @allYears.
  ///
  /// In en, this message translates to:
  /// **'all years'**
  String get allYears;

  /// No description provided for @cropsByProfit.
  ///
  /// In en, this message translates to:
  /// **'Crops by profit, {period}'**
  String cropsByProfit(String period);

  /// No description provided for @bestCrops.
  ///
  /// In en, this message translates to:
  /// **'Best crops, {period}'**
  String bestCrops(String period);

  /// No description provided for @lowestCrops.
  ///
  /// In en, this message translates to:
  /// **'Lowest crops, {period}'**
  String lowestCrops(String period);

  /// No description provided for @categoryAnnualVegetables.
  ///
  /// In en, this message translates to:
  /// **'Annual Vegetables'**
  String get categoryAnnualVegetables;

  /// No description provided for @categoryCereals.
  ///
  /// In en, this message translates to:
  /// **'Cereals'**
  String get categoryCereals;

  /// No description provided for @categoryFibre.
  ///
  /// In en, this message translates to:
  /// **'Fibre Crops'**
  String get categoryFibre;

  /// No description provided for @categoryFlowers.
  ///
  /// In en, this message translates to:
  /// **'Floriculture Crops'**
  String get categoryFlowers;

  /// No description provided for @categoryFodder.
  ///
  /// In en, this message translates to:
  /// **'Fodder, Forage & Green Manures'**
  String get categoryFodder;

  /// No description provided for @categoryForestry.
  ///
  /// In en, this message translates to:
  /// **'Forestry and Agro-forestry'**
  String get categoryForestry;

  /// No description provided for @categoryFruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get categoryFruits;

  /// No description provided for @categoryMedicinal.
  ///
  /// In en, this message translates to:
  /// **'Medicinal and Aromatic Plants'**
  String get categoryMedicinal;

  /// No description provided for @categoryOilSeeds.
  ///
  /// In en, this message translates to:
  /// **'Oil Seeds'**
  String get categoryOilSeeds;

  /// No description provided for @categoryCommercial.
  ///
  /// In en, this message translates to:
  /// **'Other Commercial Crops'**
  String get categoryCommercial;

  /// No description provided for @categoryOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get categoryOthers;

  /// No description provided for @categoryPerennialVegetables.
  ///
  /// In en, this message translates to:
  /// **'Perennial Vegetables'**
  String get categoryPerennialVegetables;

  /// No description provided for @categoryPlantation.
  ///
  /// In en, this message translates to:
  /// **'Plantation Crops other than fruits and vegetables'**
  String get categoryPlantation;

  /// No description provided for @categoryPulses.
  ///
  /// In en, this message translates to:
  /// **'Pulses'**
  String get categoryPulses;

  /// No description provided for @categorySpices.
  ///
  /// In en, this message translates to:
  /// **'Spices & Condiments'**
  String get categorySpices;

  /// No description provided for @categorySugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar Crops'**
  String get categorySugar;

  /// No description provided for @lent.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get lent;

  /// No description provided for @debt.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get debt;

  /// No description provided for @maturity.
  ///
  /// In en, this message translates to:
  /// **'Maturity'**
  String get maturity;

  /// No description provided for @addLent.
  ///
  /// In en, this message translates to:
  /// **'Add money you lent'**
  String get addLent;

  /// No description provided for @addOwed.
  ///
  /// In en, this message translates to:
  /// **'Add money you owe'**
  String get addOwed;

  /// No description provided for @lentTo.
  ///
  /// In en, this message translates to:
  /// **'Lent to'**
  String get lentTo;

  /// No description provided for @borrowedFrom.
  ///
  /// In en, this message translates to:
  /// **'Borrowed from'**
  String get borrowedFrom;

  /// No description provided for @enterRate.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate from 0 to 100'**
  String get enterRate;

  /// No description provided for @enterYears.
  ///
  /// In en, this message translates to:
  /// **'Enter whole years, from 1 to {max}'**
  String enterYears(String max);

  /// No description provided for @interestPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Interest (% per month)'**
  String get interestPerMonth;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @maturityYearsOptional.
  ///
  /// In en, this message translates to:
  /// **'Maturity period in years (optional)'**
  String get maturityYearsOptional;

  /// No description provided for @maturityYearsHint.
  ///
  /// In en, this message translates to:
  /// **'When this period ends, unpaid interest is added to the principal.'**
  String get maturityYearsHint;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @saveLoan.
  ///
  /// In en, this message translates to:
  /// **'Save loan'**
  String get saveLoan;

  /// No description provided for @loanSaved.
  ///
  /// In en, this message translates to:
  /// **'Loan saved'**
  String get loanSaved;

  /// No description provided for @loanActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get loanActive;

  /// No description provided for @loanClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get loanClosed;

  /// No description provided for @maturingSoon.
  ///
  /// In en, this message translates to:
  /// **'Maturing soon'**
  String get maturingSoon;

  /// No description provided for @sortMaturity.
  ///
  /// In en, this message translates to:
  /// **'Maturity date'**
  String get sortMaturity;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortAmount.
  ///
  /// In en, this message translates to:
  /// **'Highest amount'**
  String get sortAmount;

  /// No description provided for @sortInterest.
  ///
  /// In en, this message translates to:
  /// **'Highest interest'**
  String get sortInterest;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortByValue.
  ///
  /// In en, this message translates to:
  /// **'Sort by: {value}'**
  String sortByValue(String value);

  /// No description provided for @noLoansHere.
  ///
  /// In en, this message translates to:
  /// **'No loans here.'**
  String get noLoansHere;

  /// No description provided for @noLoansMatch.
  ///
  /// In en, this message translates to:
  /// **'No loans match \"{text}\".'**
  String noLoansMatch(String text);

  /// No description provided for @totalLent.
  ///
  /// In en, this message translates to:
  /// **'Total lent'**
  String get totalLent;

  /// No description provided for @totalDebt.
  ///
  /// In en, this message translates to:
  /// **'Total debt'**
  String get totalDebt;

  /// No description provided for @interest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get interest;

  /// No description provided for @principal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get principal;

  /// No description provided for @activeLoans.
  ///
  /// In en, this message translates to:
  /// **'Active loans'**
  String get activeLoans;

  /// No description provided for @closedLoans.
  ///
  /// In en, this message translates to:
  /// **'Closed loans'**
  String get closedLoans;

  /// No description provided for @loansNearMaturity.
  ///
  /// In en, this message translates to:
  /// **'Loans near maturity'**
  String get loansNearMaturity;

  /// No description provided for @noLentYet.
  ///
  /// In en, this message translates to:
  /// **'You have not added any money you lent.'**
  String get noLentYet;

  /// No description provided for @noDebtYet.
  ///
  /// In en, this message translates to:
  /// **'You have not added any money you owe.'**
  String get noDebtYet;

  /// No description provided for @addLoan.
  ///
  /// In en, this message translates to:
  /// **'Add loan'**
  String get addLoan;

  /// No description provided for @addDebt.
  ///
  /// In en, this message translates to:
  /// **'Add debt'**
  String get addDebt;

  /// No description provided for @noneMature.
  ///
  /// In en, this message translates to:
  /// **'No loans mature in the next 30 days.'**
  String get noneMature;

  /// No description provided for @searchByName.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchByName;

  /// No description provided for @noOpenLoans.
  ///
  /// In en, this message translates to:
  /// **'No open loans. Add money you lent in the Lent tab, or money you borrowed in the Debt tab.'**
  String get noOpenLoans;

  /// No description provided for @loanDistribution.
  ///
  /// In en, this message translates to:
  /// **'Loan distribution'**
  String get loanDistribution;

  /// No description provided for @totalLoans.
  ///
  /// In en, this message translates to:
  /// **'Total loans'**
  String get totalLoans;

  /// No description provided for @lentBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Lent breakdown'**
  String get lentBreakdown;

  /// No description provided for @debtBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Debt breakdown'**
  String get debtBreakdown;

  /// No description provided for @settleYouPay.
  ///
  /// In en, this message translates to:
  /// **'If every loan were settled today, you would pay {amount} more than you get.'**
  String settleYouPay(String amount);

  /// No description provided for @settleYouGet.
  ///
  /// In en, this message translates to:
  /// **'If every loan were settled today, you would get {amount} more than you pay.'**
  String settleYouGet(String amount);

  /// No description provided for @lentLoans.
  ///
  /// In en, this message translates to:
  /// **'Lent loans'**
  String get lentLoans;

  /// No description provided for @debtLoans.
  ///
  /// In en, this message translates to:
  /// **'Debt loans'**
  String get debtLoans;

  /// No description provided for @nearMaturityLoans.
  ///
  /// In en, this message translates to:
  /// **'Near maturity loans'**
  String get nearMaturityLoans;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @interestToReceive.
  ///
  /// In en, this message translates to:
  /// **'Interest to receive'**
  String get interestToReceive;

  /// No description provided for @interestToPay.
  ///
  /// In en, this message translates to:
  /// **'Interest to pay'**
  String get interestToPay;

  /// No description provided for @onlyAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} is due'**
  String onlyAmountDue(String amount);

  /// No description provided for @addPayment.
  ///
  /// In en, this message translates to:
  /// **'Add payment'**
  String get addPayment;

  /// No description provided for @savePayment.
  ///
  /// In en, this message translates to:
  /// **'Save payment'**
  String get savePayment;

  /// No description provided for @paymentSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get paymentSaved;

  /// No description provided for @paymentSavedClosed.
  ///
  /// In en, this message translates to:
  /// **'Payment saved. The loan is paid back and closed.'**
  String get paymentSavedClosed;

  /// No description provided for @paymentDue.
  ///
  /// In en, this message translates to:
  /// **'{interest} interest and {principal} principal are due. Interest is paid first.'**
  String paymentDue(String interest, String principal);

  /// No description provided for @fullAmount.
  ///
  /// In en, this message translates to:
  /// **'Full amount, {amount}'**
  String fullAmount(String amount);

  /// No description provided for @closedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Closed {date}'**
  String closedOnDate(String date);

  /// No description provided for @ratePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{rate}% a month'**
  String ratePerMonth(String rate);

  /// No description provided for @plusInterest.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} interest'**
  String plusInterest(String amount);

  /// No description provided for @interestAmount.
  ///
  /// In en, this message translates to:
  /// **'Interest {amount}'**
  String interestAmount(String amount);

  /// No description provided for @maturesOn.
  ///
  /// In en, this message translates to:
  /// **'Matures {date}'**
  String maturesOn(String date);

  /// No description provided for @maturedOn.
  ///
  /// In en, this message translates to:
  /// **'Matured {date}'**
  String maturedOn(String date);

  /// No description provided for @maturesToday.
  ///
  /// In en, this message translates to:
  /// **'Matures today'**
  String get maturesToday;

  /// No description provided for @maturesTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Matures tomorrow'**
  String get maturesTomorrow;

  /// No description provided for @maturesInDays.
  ///
  /// In en, this message translates to:
  /// **'Matures in {days} days'**
  String maturesInDays(String days);

  /// No description provided for @noName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get noName;

  /// No description provided for @closeLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Close this loan?'**
  String get closeLoanTitle;

  /// No description provided for @closeLoanText.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still due. Closing marks the loan as settled without recording a payment. It cannot be reopened.'**
  String closeLoanText(String amount);

  /// No description provided for @closeLoan.
  ///
  /// In en, this message translates to:
  /// **'Close loan'**
  String get closeLoan;

  /// No description provided for @loanClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'Loan closed'**
  String get loanClosedMessage;

  /// No description provided for @loanDetails.
  ///
  /// In en, this message translates to:
  /// **'Loan details'**
  String get loanDetails;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get paymentHistory;

  /// No description provided for @updatedPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Updated principal'**
  String get updatedPrincipal;

  /// No description provided for @principalLeft.
  ///
  /// In en, this message translates to:
  /// **'Principal left'**
  String get principalLeft;

  /// No description provided for @interestOrReturns.
  ///
  /// In en, this message translates to:
  /// **'Interest / Returns'**
  String get interestOrReturns;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get totalAmount;

  /// No description provided for @interestAtClosing.
  ///
  /// In en, this message translates to:
  /// **'Interest at closing'**
  String get interestAtClosing;

  /// No description provided for @maturityYears.
  ///
  /// In en, this message translates to:
  /// **'Maturity period (years)'**
  String get maturityYears;

  /// No description provided for @noPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get noPayments;

  /// No description provided for @amountActual.
  ///
  /// In en, this message translates to:
  /// **'ACTUAL'**
  String get amountActual;

  /// No description provided for @amountUpdated.
  ///
  /// In en, this message translates to:
  /// **'UPDATED'**
  String get amountUpdated;

  /// No description provided for @amountReturns.
  ///
  /// In en, this message translates to:
  /// **'RETURNS'**
  String get amountReturns;

  /// No description provided for @amountTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get amountTotal;

  /// No description provided for @amountActualHint.
  ///
  /// In en, this message translates to:
  /// **'Amount at the start'**
  String get amountActualHint;

  /// No description provided for @amountUpdatedHint.
  ///
  /// In en, this message translates to:
  /// **'Start amount with interest added at maturity'**
  String get amountUpdatedHint;

  /// No description provided for @amountReturnsHint.
  ///
  /// In en, this message translates to:
  /// **'Interest due today'**
  String get amountReturnsHint;

  /// No description provided for @amountTotalHint.
  ///
  /// In en, this message translates to:
  /// **'Principal left and interest due today'**
  String get amountTotalHint;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusNearMaturity.
  ///
  /// In en, this message translates to:
  /// **'Near maturity'**
  String get statusNearMaturity;

  /// No description provided for @maturityProgress.
  ///
  /// In en, this message translates to:
  /// **'Maturity progress'**
  String get maturityProgress;

  /// No description provided for @paymentSplit.
  ///
  /// In en, this message translates to:
  /// **'Principal {principal} | Interest {interest}'**
  String paymentSplit(String principal, String interest);

  /// No description provided for @validValues.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid values'**
  String get validValues;

  /// No description provided for @selectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select Start Date'**
  String get selectStartDate;

  /// No description provided for @selectEndDate.
  ///
  /// In en, this message translates to:
  /// **'Select End Date'**
  String get selectEndDate;

  /// No description provided for @interestCalculatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Interest Calculator'**
  String get interestCalculatorTitle;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @principalAmount.
  ///
  /// In en, this message translates to:
  /// **'Principal Amount'**
  String get principalAmount;

  /// No description provided for @interestRate.
  ///
  /// In en, this message translates to:
  /// **'Interest Rate (%)'**
  String get interestRate;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculate;

  /// No description provided for @simpleInterest.
  ///
  /// In en, this message translates to:
  /// **'Simple Interest'**
  String get simpleInterest;

  /// No description provided for @compoundInterest.
  ///
  /// In en, this message translates to:
  /// **'Compound Interest'**
  String get compoundInterest;

  /// No description provided for @calcStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get calcStartDate;

  /// No description provided for @calcEndDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get calcEndDate;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @compoundingFrequency.
  ///
  /// In en, this message translates to:
  /// **'Compounding Frequency'**
  String get compoundingFrequency;

  /// No description provided for @selectFrequency.
  ///
  /// In en, this message translates to:
  /// **'Select Frequency'**
  String get selectFrequency;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @halfYearly.
  ///
  /// In en, this message translates to:
  /// **'Half-Yearly'**
  String get halfYearly;

  /// No description provided for @quarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get quarterly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @interestEarned.
  ///
  /// In en, this message translates to:
  /// **'Interest Earned'**
  String get interestEarned;

  /// No description provided for @calcTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get calcTotalAmount;

  /// No description provided for @clearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear History?'**
  String get clearHistoryTitle;

  /// No description provided for @clearHistoryText.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all interest calculations. This action cannot be undone.'**
  String get clearHistoryText;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @calculationHistory.
  ///
  /// In en, this message translates to:
  /// **'Calculation History'**
  String get calculationHistory;

  /// No description provided for @historyTips.
  ///
  /// In en, this message translates to:
  /// **'History Tips'**
  String get historyTips;

  /// No description provided for @swipeToDelete.
  ///
  /// In en, this message translates to:
  /// **'Swipe to Delete'**
  String get swipeToDelete;

  /// No description provided for @swipeToDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Swipe left on a calculation to delete it from history.'**
  String get swipeToDeleteText;

  /// No description provided for @keepHistoryClean.
  ///
  /// In en, this message translates to:
  /// **'Keep History Clean'**
  String get keepHistoryClean;

  /// No description provided for @keepHistoryCleanText.
  ///
  /// In en, this message translates to:
  /// **'Clearing old calculations helps improve performance and avoids overload.'**
  String get keepHistoryCleanText;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// No description provided for @noCalculations.
  ///
  /// In en, this message translates to:
  /// **'No calculations yet'**
  String get noCalculations;

  /// No description provided for @noCalculationsHint.
  ///
  /// In en, this message translates to:
  /// **'Your interest calculations will appear here'**
  String get noCalculationsHint;

  /// No description provided for @simple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get simple;

  /// No description provided for @compound.
  ///
  /// In en, this message translates to:
  /// **'Compound'**
  String get compound;

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'History deleted'**
  String get historyDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'UNDO'**
  String get undo;

  /// No description provided for @errorLoanNotFound.
  ///
  /// In en, this message translates to:
  /// **'Loan not found'**
  String get errorLoanNotFound;

  /// No description provided for @errorLoanClosed.
  ///
  /// In en, this message translates to:
  /// **'Loan already closed'**
  String get errorLoanClosed;

  /// No description provided for @errorPaymentBeforeLoan.
  ///
  /// In en, this message translates to:
  /// **'Payment date cannot be before the loan started'**
  String get errorPaymentBeforeLoan;

  /// No description provided for @errorPaymentInFuture.
  ///
  /// In en, this message translates to:
  /// **'Payment date cannot be in the future'**
  String get errorPaymentInFuture;

  /// No description provided for @errorPaymentTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Payment is more than the balance'**
  String get errorPaymentTooHigh;

  /// No description provided for @errorEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'End date must be after start date'**
  String get errorEndBeforeStart;

  /// No description provided for @monthlyReturnsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Monthly Returns and Expenses (₹)'**
  String get monthlyReturnsExpenses;

  /// No description provided for @monthlyFuelAcres.
  ///
  /// In en, this message translates to:
  /// **'Monthly Fuel and Acres'**
  String get monthlyFuelAcres;

  /// No description provided for @monthlyProfit.
  ///
  /// In en, this message translates to:
  /// **'Monthly Profit (₹)'**
  String get monthlyProfit;

  /// No description provided for @fuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get fuel;

  /// No description provided for @acresWorked.
  ///
  /// In en, this message translates to:
  /// **'Acres Worked'**
  String get acresWorked;

  /// No description provided for @filterMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get filterMonthly;

  /// No description provided for @filterYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get filterYearly;

  /// No description provided for @filterAllTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get filterAllTime;

  /// No description provided for @selectYearTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Year'**
  String get selectYearTitle;

  /// No description provided for @selectMonth.
  ///
  /// In en, this message translates to:
  /// **'Select Month'**
  String get selectMonth;

  /// No description provided for @viewFilter.
  ///
  /// In en, this message translates to:
  /// **'View Filter'**
  String get viewFilter;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @applyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply Filter'**
  String get applyFilter;

  /// No description provided for @titleForPeriod.
  ///
  /// In en, this message translates to:
  /// **'{what} for {period}'**
  String titleForPeriod(String what, String period);

  /// No description provided for @titleAllTime.
  ///
  /// In en, this message translates to:
  /// **'All {what}'**
  String titleAllTime(String what);

  /// No description provided for @jobPending.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get jobPending;

  /// No description provided for @jobRunning.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get jobRunning;

  /// No description provided for @jobCompleted.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get jobCompleted;

  /// No description provided for @jobCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get jobCancelled;

  /// No description provided for @unknownClient.
  ///
  /// In en, this message translates to:
  /// **'Unknown client'**
  String get unknownClient;

  /// No description provided for @othersClient.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get othersClient;

  /// No description provided for @othersTypeName.
  ///
  /// In en, this message translates to:
  /// **'Others (type a name)'**
  String get othersTypeName;

  /// No description provided for @tractorActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tractorActive;

  /// No description provided for @tractorInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get tractorInactive;

  /// No description provided for @tractorMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get tractorMaintenance;

  /// No description provided for @expenseRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get expenseRepair;

  /// No description provided for @expenseMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get expenseMaintenance;

  /// No description provided for @expenseOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseOther;

  /// No description provided for @workPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get workPending;

  /// No description provided for @workPartlyPaid.
  ///
  /// In en, this message translates to:
  /// **'PARTIALLY PAID'**
  String get workPartlyPaid;

  /// No description provided for @workPaid.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get workPaid;

  /// No description provided for @litresValue.
  ///
  /// In en, this message translates to:
  /// **'{value} L'**
  String litresValue(String value);

  /// No description provided for @unknownModel.
  ///
  /// In en, this message translates to:
  /// **'Unknown Model'**
  String get unknownModel;

  /// No description provided for @makeAndPower.
  ///
  /// In en, this message translates to:
  /// **'Make: {make} | Power: {hp} HP'**
  String makeAndPower(String make, String hp);

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status:'**
  String get statusLabel;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @totalReturns.
  ///
  /// In en, this message translates to:
  /// **'Total Returns'**
  String get totalReturns;

  /// No description provided for @fuelUsed.
  ///
  /// In en, this message translates to:
  /// **'Fuel Used'**
  String get fuelUsed;

  /// No description provided for @areaWorked.
  ///
  /// In en, this message translates to:
  /// **'Area Worked'**
  String get areaWorked;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// No description provided for @tractorAdded.
  ///
  /// In en, this message translates to:
  /// **'✅ Tractor added successfully!'**
  String get tractorAdded;

  /// No description provided for @addTractorTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Tractor'**
  String get addTractorTitle;

  /// No description provided for @addTractor.
  ///
  /// In en, this message translates to:
  /// **'Add tractor'**
  String get addTractor;

  /// No description provided for @serialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial Number'**
  String get serialNumber;

  /// No description provided for @enterSerial.
  ///
  /// In en, this message translates to:
  /// **'Enter tractor serial number'**
  String get enterSerial;

  /// No description provided for @needSerial.
  ///
  /// In en, this message translates to:
  /// **'Please enter serial number'**
  String get needSerial;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @enterModel.
  ///
  /// In en, this message translates to:
  /// **'Enter tractor model'**
  String get enterModel;

  /// No description provided for @needModel.
  ///
  /// In en, this message translates to:
  /// **'Please enter model'**
  String get needModel;

  /// No description provided for @capacityHp.
  ///
  /// In en, this message translates to:
  /// **'Capacity (HP)'**
  String get capacityHp;

  /// No description provided for @enterHp.
  ///
  /// In en, this message translates to:
  /// **'Enter horsepower (HP)'**
  String get enterHp;

  /// No description provided for @needHp.
  ///
  /// In en, this message translates to:
  /// **'Please enter capacity'**
  String get needHp;

  /// No description provided for @purchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date'**
  String get purchaseDate;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @needDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get needDate;

  /// No description provided for @purchaseCost.
  ///
  /// In en, this message translates to:
  /// **'Purchase Cost (₹)'**
  String get purchaseCost;

  /// No description provided for @enterPurchaseCost.
  ///
  /// In en, this message translates to:
  /// **'Enter purchase cost'**
  String get enterPurchaseCost;

  /// No description provided for @needCost.
  ///
  /// In en, this message translates to:
  /// **'Please enter cost'**
  String get needCost;

  /// No description provided for @saveTractor.
  ///
  /// In en, this message translates to:
  /// **'Save Tractor'**
  String get saveTractor;

  /// No description provided for @callFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to make call'**
  String get callFailed;

  /// No description provided for @whatsAppNotOpened.
  ///
  /// In en, this message translates to:
  /// **'Unable to open WhatsApp'**
  String get whatsAppNotOpened;

  /// No description provided for @appFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to open app'**
  String get appFailed;

  /// No description provided for @helloClient.
  ///
  /// In en, this message translates to:
  /// **'Hello {name},'**
  String helloClient(String name);

  /// No description provided for @earned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get earned;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @acres.
  ///
  /// In en, this message translates to:
  /// **'Acres'**
  String get acres;

  /// No description provided for @clientWorkActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get clientWorkActive;

  /// No description provided for @partiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partially Paid'**
  String get partiallyPaid;

  /// No description provided for @clientWorkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get clientWorkCompleted;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No Records found'**
  String get noRecords;

  /// No description provided for @clientAdded.
  ///
  /// In en, this message translates to:
  /// **'✅ Client added successfully!'**
  String get clientAdded;

  /// No description provided for @addClient.
  ///
  /// In en, this message translates to:
  /// **'Add Client'**
  String get addClient;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Person’s Name'**
  String get personName;

  /// No description provided for @enterClientName.
  ///
  /// In en, this message translates to:
  /// **'Enter full name'**
  String get enterClientName;

  /// No description provided for @needName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get needName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumber;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get invalidPhone;

  /// No description provided for @addressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (Optional)'**
  String get addressOptional;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get enterAddress;

  /// No description provided for @descriptionOptionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get descriptionOptionalTitle;

  /// No description provided for @writeNotes.
  ///
  /// In en, this message translates to:
  /// **'Write any notes or details'**
  String get writeNotes;

  /// No description provided for @saveClient.
  ///
  /// In en, this message translates to:
  /// **'Save Client'**
  String get saveClient;

  /// No description provided for @searchClients.
  ///
  /// In en, this message translates to:
  /// **'Search clients...'**
  String get searchClients;

  /// No description provided for @clients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clients;

  /// No description provided for @noClients.
  ///
  /// In en, this message translates to:
  /// **'No Client Data found'**
  String get noClients;

  /// No description provided for @dueAndAcres.
  ///
  /// In en, this message translates to:
  /// **'{amount} due • {acres} acres'**
  String dueAndAcres(String amount, String acres);

  /// No description provided for @activityDate.
  ///
  /// In en, this message translates to:
  /// **'Activity Date'**
  String get activityDate;

  /// No description provided for @amountReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount Received'**
  String get amountReceivedLabel;

  /// No description provided for @remainingAmount.
  ///
  /// In en, this message translates to:
  /// **'Remaining Amount'**
  String get remainingAmount;

  /// No description provided for @fullyReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount fully received.'**
  String get fullyReceived;

  /// No description provided for @addPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Payment'**
  String get addPaymentTitle;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get enterAmount;

  /// No description provided for @closePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Close Payment'**
  String get closePaymentTitle;

  /// No description provided for @validAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter valid amount'**
  String get validAmount;

  /// No description provided for @paymentAdded.
  ///
  /// In en, this message translates to:
  /// **'Payment added!'**
  String get paymentAdded;

  /// No description provided for @closePaymentQ.
  ///
  /// In en, this message translates to:
  /// **'Close payment?'**
  String get closePaymentQ;

  /// No description provided for @closePaymentText.
  ///
  /// In en, this message translates to:
  /// **'This marks the remaining {amount} from {name} as received.'**
  String closePaymentText(String amount, String name);

  /// No description provided for @closePayment.
  ///
  /// In en, this message translates to:
  /// **'Close payment'**
  String get closePayment;

  /// No description provided for @paymentClosed.
  ///
  /// In en, this message translates to:
  /// **'Payment closed!'**
  String get paymentClosed;

  /// No description provided for @endJob.
  ///
  /// In en, this message translates to:
  /// **'End job'**
  String get endJob;

  /// No description provided for @startJob.
  ///
  /// In en, this message translates to:
  /// **'Start job'**
  String get startJob;

  /// No description provided for @cancelJob.
  ///
  /// In en, this message translates to:
  /// **'Cancel job'**
  String get cancelJob;

  /// No description provided for @endJobQ.
  ///
  /// In en, this message translates to:
  /// **'End job?'**
  String get endJobQ;

  /// No description provided for @startJobQ.
  ///
  /// In en, this message translates to:
  /// **'Start job?'**
  String get startJobQ;

  /// No description provided for @cancelJobQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel job?'**
  String get cancelJobQ;

  /// No description provided for @jobFor.
  ///
  /// In en, this message translates to:
  /// **'{type} for {client}'**
  String jobFor(String type, String client);

  /// No description provided for @jobNow.
  ///
  /// In en, this message translates to:
  /// **'Job is now {status}'**
  String jobNow(String status);

  /// No description provided for @tractorDashboard.
  ///
  /// In en, this message translates to:
  /// **'Tractor Dashboard'**
  String get tractorDashboard;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @activeTask.
  ///
  /// In en, this message translates to:
  /// **'Active Task'**
  String get activeTask;

  /// No description provided for @todaySummary.
  ///
  /// In en, this message translates to:
  /// **'Today Summary'**
  String get todaySummary;

  /// No description provided for @upcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Tasks'**
  String get upcomingTasks;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @tractorStatus.
  ///
  /// In en, this message translates to:
  /// **'Tractor Status'**
  String get tractorStatus;

  /// No description provided for @noTractorsYet.
  ///
  /// In en, this message translates to:
  /// **'No tractors added yet'**
  String get noTractorsYet;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @earnedInWeek.
  ///
  /// In en, this message translates to:
  /// **'{amount} in the last 7 days'**
  String earnedInWeek(String amount);

  /// No description provided for @perHour.
  ///
  /// In en, this message translates to:
  /// **'{amount}/hr'**
  String perHour(String amount);

  /// No description provided for @fuelToday.
  ///
  /// In en, this message translates to:
  /// **'{litres} L today'**
  String fuelToday(String litres);

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @noWorkYet.
  ///
  /// In en, this message translates to:
  /// **'No work yet'**
  String get noWorkYet;

  /// No description provided for @noActiveTask.
  ///
  /// In en, this message translates to:
  /// **'No active task'**
  String get noActiveTask;

  /// No description provided for @noUpcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'No upcoming tasks'**
  String get noUpcomingTasks;

  /// No description provided for @noJobsYet.
  ///
  /// In en, this message translates to:
  /// **'No jobs yet'**
  String get noJobsYet;

  /// No description provided for @schedules.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get schedules;

  /// No description provided for @clientValue.
  ///
  /// In en, this message translates to:
  /// **'Client: {name}'**
  String clientValue(String name);

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @hoursValue.
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String hoursValue(String value);

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earnings;

  /// No description provided for @acresAndCost.
  ///
  /// In en, this message translates to:
  /// **'{acres} acres • about {amount}'**
  String acresAndCost(String acres, String amount);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @noPlannedJob.
  ///
  /// In en, this message translates to:
  /// **'There is no planned job to start'**
  String get noPlannedJob;

  /// No description provided for @needActiveTractor.
  ///
  /// In en, this message translates to:
  /// **'Please add an active tractor first'**
  String get needActiveTractor;

  /// No description provided for @expenseAdded.
  ///
  /// In en, this message translates to:
  /// **'Expense added successfully!'**
  String get expenseAdded;

  /// No description provided for @addExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpenseTitle;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @selectTractorTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Tractor'**
  String get selectTractorTitle;

  /// No description provided for @selectTractor.
  ///
  /// In en, this message translates to:
  /// **'Select tractor'**
  String get selectTractor;

  /// No description provided for @expenseType.
  ///
  /// In en, this message translates to:
  /// **'Expense Type'**
  String get expenseType;

  /// No description provided for @selectExpenseType.
  ///
  /// In en, this message translates to:
  /// **'Select Expense Type'**
  String get selectExpenseType;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select type'**
  String get selectType;

  /// No description provided for @litres.
  ///
  /// In en, this message translates to:
  /// **'No. of Litres'**
  String get litres;

  /// No description provided for @enterLitres.
  ///
  /// In en, this message translates to:
  /// **'Enter litres'**
  String get enterLitres;

  /// No description provided for @needLitres.
  ///
  /// In en, this message translates to:
  /// **'Please enter litres'**
  String get needLitres;

  /// No description provided for @validNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter valid number'**
  String get validNumber;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get enterValidNumber;

  /// No description provided for @enterExpenseAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter expense amount'**
  String get enterExpenseAmount;

  /// No description provided for @needAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter amount'**
  String get needAmount;

  /// No description provided for @enterShortDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter short description'**
  String get enterShortDescription;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save Expense'**
  String get saveExpense;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @filterReturns.
  ///
  /// In en, this message translates to:
  /// **'Filter Returns'**
  String get filterReturns;

  /// No description provided for @filterExpenses.
  ///
  /// In en, this message translates to:
  /// **'Filter Expenses'**
  String get filterExpenses;

  /// No description provided for @sortByAmount.
  ///
  /// In en, this message translates to:
  /// **'Sort By Amount'**
  String get sortByAmount;

  /// No description provided for @lowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Low to High'**
  String get lowToHigh;

  /// No description provided for @highToLow.
  ///
  /// In en, this message translates to:
  /// **'High to Low'**
  String get highToLow;

  /// No description provided for @clearSort.
  ///
  /// In en, this message translates to:
  /// **'Clear Sort'**
  String get clearSort;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @yearlyReturns.
  ///
  /// In en, this message translates to:
  /// **'Yearly Returns (₹)'**
  String get yearlyReturns;

  /// No description provided for @monthlyReturns.
  ///
  /// In en, this message translates to:
  /// **'Monthly Returns (₹)'**
  String get monthlyReturns;

  /// No description provided for @returnsSummary.
  ///
  /// In en, this message translates to:
  /// **'Returns Summary, {year}'**
  String returnsSummary(String year);

  /// No description provided for @noReturnsForFilter.
  ///
  /// In en, this message translates to:
  /// **'No returns found for selected filter'**
  String get noReturnsForFilter;

  /// No description provided for @yearlySummary.
  ///
  /// In en, this message translates to:
  /// **'Yearly Summary (₹)'**
  String get yearlySummary;

  /// No description provided for @areaVsFuel.
  ///
  /// In en, this message translates to:
  /// **'Area (Acre) Vs Fuel (L)'**
  String get areaVsFuel;

  /// No description provided for @yearlyProfit.
  ///
  /// In en, this message translates to:
  /// **'Yearly Profit (₹)'**
  String get yearlyProfit;

  /// No description provided for @allTimeExpenses.
  ///
  /// In en, this message translates to:
  /// **'All-Time Expenses'**
  String get allTimeExpenses;

  /// No description provided for @noExpensesForFilter.
  ///
  /// In en, this message translates to:
  /// **'No expenses found for selected filter'**
  String get noExpensesForFilter;

  /// No description provided for @yearlyInvestment.
  ///
  /// In en, this message translates to:
  /// **'Yearly Investment (₹)'**
  String get yearlyInvestment;

  /// No description provided for @totalYearlyInvestment.
  ///
  /// In en, this message translates to:
  /// **'Total Yearly Investment'**
  String get totalYearlyInvestment;

  /// No description provided for @monthlyInvestment.
  ///
  /// In en, this message translates to:
  /// **'Monthly Investment (₹)'**
  String get monthlyInvestment;

  /// No description provided for @totalMonthlyInvestment.
  ///
  /// In en, this message translates to:
  /// **'Total Monthly Investment'**
  String get totalMonthlyInvestment;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get noNotes;

  /// No description provided for @selectClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Client'**
  String get selectClientTitle;

  /// No description provided for @selectClient.
  ///
  /// In en, this message translates to:
  /// **'Select client'**
  String get selectClient;

  /// No description provided for @needStartTime.
  ///
  /// In en, this message translates to:
  /// **'Please select start time'**
  String get needStartTime;

  /// No description provided for @needEndTime.
  ///
  /// In en, this message translates to:
  /// **'Please select end time'**
  String get needEndTime;

  /// No description provided for @needClient.
  ///
  /// In en, this message translates to:
  /// **'Please select the client'**
  String get needClient;

  /// No description provided for @returnAdded.
  ///
  /// In en, this message translates to:
  /// **'✅ Return added successfully!'**
  String get returnAdded;

  /// No description provided for @addReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Return'**
  String get addReturnTitle;

  /// No description provided for @workedWith.
  ///
  /// In en, this message translates to:
  /// **'Worked With / Name'**
  String get workedWith;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get enterName;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTime;

  /// No description provided for @selectStartTime.
  ///
  /// In en, this message translates to:
  /// **'Select start time'**
  String get selectStartTime;

  /// No description provided for @selectEndTime.
  ///
  /// In en, this message translates to:
  /// **'Select end time'**
  String get selectEndTime;

  /// No description provided for @acresTrips.
  ///
  /// In en, this message translates to:
  /// **'Acres/Trips'**
  String get acresTrips;

  /// No description provided for @enterAcresTrips.
  ///
  /// In en, this message translates to:
  /// **'Enter acres or number of trips'**
  String get enterAcresTrips;

  /// No description provided for @earnedAmount.
  ///
  /// In en, this message translates to:
  /// **'Earned Amount (₹)'**
  String get earnedAmount;

  /// No description provided for @enterEarnedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter earned amount'**
  String get enterEarnedAmount;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter description'**
  String get enterDescription;

  /// No description provided for @saveReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Return'**
  String get saveReturnTitle;

  /// No description provided for @totalsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the totals. Tap to try again.'**
  String get totalsFailed;

  /// No description provided for @profitPercent.
  ///
  /// In en, this message translates to:
  /// **'Profit %'**
  String get profitPercent;

  /// No description provided for @unitGuntas.
  ///
  /// In en, this message translates to:
  /// **'Guntas'**
  String get unitGuntas;

  /// No description provided for @unitBighas.
  ///
  /// In en, this message translates to:
  /// **'Bighas'**
  String get unitBighas;

  /// No description provided for @needTractorClient.
  ///
  /// In en, this message translates to:
  /// **'Please choose the tractor and the client'**
  String get needTractorClient;

  /// No description provided for @jobAdded.
  ///
  /// In en, this message translates to:
  /// **'Job added'**
  String get jobAdded;

  /// No description provided for @addJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Job'**
  String get addJobTitle;

  /// No description provided for @fillThisIn.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in'**
  String get fillThisIn;

  /// No description provided for @client.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @clientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Client\'s name'**
  String get clientNameLabel;

  /// No description provided for @typeOfWork.
  ///
  /// In en, this message translates to:
  /// **'Type of work, such as ploughing'**
  String get typeOfWork;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @areaUnit.
  ///
  /// In en, this message translates to:
  /// **'Area unit'**
  String get areaUnit;

  /// No description provided for @ratePerAcre.
  ///
  /// In en, this message translates to:
  /// **'Rate per acre (₹)'**
  String get ratePerAcre;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @saveJob.
  ///
  /// In en, this message translates to:
  /// **'Save Job'**
  String get saveJob;

  /// No description provided for @yourTractors.
  ///
  /// In en, this message translates to:
  /// **'Your Tractors'**
  String get yourTractors;

  /// No description provided for @noTractorsAdded.
  ///
  /// In en, this message translates to:
  /// **'No tractors added yet.'**
  String get noTractorsAdded;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @expensesAndReturns.
  ///
  /// In en, this message translates to:
  /// **'Expenses {expenses} | Returns {returns}'**
  String expensesAndReturns(String expenses, String returns);

  /// No description provided for @fuelAndArea.
  ///
  /// In en, this message translates to:
  /// **'Fuel {litres} L | Area {acres} acres'**
  String fuelAndArea(String litres, String acres);

  /// No description provided for @netAmount.
  ///
  /// In en, this message translates to:
  /// **'Net {amount}'**
  String netAmount(String amount);

  /// No description provided for @noChartData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noChartData;

  /// No description provided for @invalidData.
  ///
  /// In en, this message translates to:
  /// **'Invalid data'**
  String get invalidData;

  /// No description provided for @cancelRunningJob.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelRunningJob;

  /// No description provided for @keepJob.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get keepJob;
}

class _AppTextsDelegate extends LocalizationsDelegate<AppTexts> {
  const _AppTextsDelegate();

  @override
  Future<AppTexts> load(Locale locale) {
    return SynchronousFuture<AppTexts>(lookupAppTexts(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppTextsDelegate old) => false;
}

AppTexts lookupAppTexts(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppTextsEn();
    case 'hi':
      return AppTextsHi();
    case 'te':
      return AppTextsTe();
  }

  throw FlutterError(
    'AppTexts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

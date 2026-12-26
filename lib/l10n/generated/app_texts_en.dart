// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppTextsEn extends AppTexts {
  AppTextsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get clear => 'Clear';

  @override
  String get edit => 'Edit';

  @override
  String get save => 'Save';

  @override
  String get remove => 'Remove';

  @override
  String get search => 'Search';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loading => 'Loading…';

  @override
  String get pleaseWait => 'Please wait';

  @override
  String acresValue(String value) {
    return '$value acres';
  }

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String errorStatus(Object code) {
    return 'Something went wrong ($code)';
  }

  @override
  String errorTapToRetry(String error) {
    return '$error. Tap to try again.';
  }

  @override
  String get errorSessionExpired => 'Session expired. Please login again.';

  @override
  String get errorTimeout => 'The server took too long to respond';

  @override
  String get errorNoConnection => 'Unable to connect to server';

  @override
  String get errorInvalidResponse => 'Invalid server response';

  @override
  String get errorProfileIncomplete =>
      'Please complete your farmer profile first';

  @override
  String get errorAccessDenied => 'You do not have access to this';

  @override
  String get errorWrongLogin => 'Wrong mobile number or password';

  @override
  String get errorAccountDisabled => 'This account has been disabled';

  @override
  String get errorAccountLocked =>
      'Too many failed attempts. Please try again later.';

  @override
  String get errorTooManyWrong =>
      'Too many wrong attempts. Please try again later.';

  @override
  String get errorWrongPassword => 'That is not your current password';

  @override
  String get errorPhoneTaken => 'This mobile number is already registered';

  @override
  String get errorEmailTaken => 'This email is already registered';

  @override
  String get errorAadhaarTaken => 'This Aadhaar number is already registered';

  @override
  String get errorPhotoType => 'Please choose a JPEG or PNG picture';

  @override
  String get errorPhotoTooLarge => 'Photo is too large';

  @override
  String get errorSaveDetails => 'Could not save your details';

  @override
  String get tagline => 'Smart farming.\nSmarter profits.';

  @override
  String get tabDashboard => 'Dashboard';

  @override
  String get tabLoans => 'Loan Management';

  @override
  String get tabTractor => 'Tractor';

  @override
  String get profile => 'Profile';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInSubtitle => 'Sign in to manage your farm.';

  @override
  String get signIn => 'Sign in';

  @override
  String get password => 'Password';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Forgot your password?';

  @override
  String get forgotPasswordText =>
      'Password reset is not available in the app yet.';

  @override
  String get newToApp => 'New to Agrivo?';

  @override
  String get createAccount => 'Create account';

  @override
  String get accountCreated =>
      'Account created. Enter your password to sign in.';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get enterMobile => 'Enter your mobile number';

  @override
  String get enterTenDigits => 'Enter all 10 digits';

  @override
  String get enterIndianMobile => 'Enter a valid Indian mobile number';

  @override
  String get strengthTooShort => 'Too short';

  @override
  String get strengthWeak => 'Weak';

  @override
  String get strengthGood => 'Good';

  @override
  String get strengthStrong => 'Strong';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get registerSubtitle => 'You will sign in with your mobile number.';

  @override
  String get fullName => 'Full name';

  @override
  String get enterFullName => 'Enter your full name';

  @override
  String get email => 'Email';

  @override
  String get enterEmail => 'Enter a valid email address';

  @override
  String get continueLabel => 'Continue';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get role => 'Role';

  @override
  String get roleFarmer => 'Farmer';

  @override
  String get selectRole => 'Select role';

  @override
  String get loadingRoles => 'Loading roles…';

  @override
  String get tapToTryAgain => 'Tap to try again';

  @override
  String get rolesFailed => 'Could not load roles';

  @override
  String get setPassword => 'Set a password';

  @override
  String setPasswordFor(String phone) {
    return 'For the account with +91 $phone.';
  }

  @override
  String get passwordMin => 'Password must be at least 8 characters';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get acceptTerms =>
      'I agree to the Terms of Service and Privacy Policy';

  @override
  String get acceptTermsFirst => 'Accept the terms to continue';

  @override
  String stepOf(Object step, Object total) {
    return 'Step $step of $total';
  }

  @override
  String hiName(String name) {
    return 'Hi $name,';
  }

  @override
  String get finishProfile => 'Let\'s finish setting up your profile';

  @override
  String get farmerDetails => 'Farmer details';

  @override
  String get farmerDetailsHint =>
      'These details help us tailor recommendations for your farm.';

  @override
  String get fullNameTitle => 'Full Name';

  @override
  String get exampleName => 'e.g. Ramesh Kumar';

  @override
  String get pleaseEnterName => 'Please enter your name';

  @override
  String get dateOfBirthTitle => 'Date of Birth';

  @override
  String get aadhaarTitle => 'Aadhaar Number';

  @override
  String get aadhaarHint => '12-digit Aadhaar number';

  @override
  String get pleaseEnterAadhaar => 'Please enter your Aadhaar number';

  @override
  String get aadhaarDigits => 'Aadhaar number must be 12 digits';

  @override
  String get farmSizeTitle => 'Farm Size (in acres)';

  @override
  String get exampleFarmSize => 'e.g. 2.5';

  @override
  String get pleaseEnterFarmSize => 'Please enter your farm size';

  @override
  String get validFarmSize => 'Enter a valid farm size';

  @override
  String get pincodeHint => '6-digit pincode';

  @override
  String get pleaseEnterPincode => 'Please enter your pincode';

  @override
  String get pincodeDigits => 'Pincode must be 6 digits';

  @override
  String get location => 'Location';

  @override
  String get selectDateOfBirth => 'Select date of birth';

  @override
  String get selectGender => 'Select gender';

  @override
  String get needDateOfBirth => 'Please select your date of birth';

  @override
  String get needGender => 'Please select your gender';

  @override
  String get needVillage => 'Please select your village';

  @override
  String get saveAndContinue => 'Save & Continue';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get state => 'State';

  @override
  String get district => 'District';

  @override
  String get subDistrict => 'Sub-District';

  @override
  String get village => 'Village';

  @override
  String get selectState => 'Select state';

  @override
  String get selectDistrict => 'Select district';

  @override
  String get selectSubDistrict => 'Select sub-district';

  @override
  String get selectVillage => 'Select village';

  @override
  String get selectStateFirst => 'Select state first';

  @override
  String get selectDistrictFirst => 'Select district first';

  @override
  String get selectSubDistrictFirst => 'Select sub-district first';

  @override
  String get couldNotLoadRetry => 'Could not load · Tap to retry';

  @override
  String get noOptions => 'No options available';

  @override
  String get myLand => 'My land';

  @override
  String get addLand => 'Add land';

  @override
  String get saveLand => 'Save land';

  @override
  String get noLand => 'No land added yet.';

  @override
  String get removeLand => 'Remove land';

  @override
  String get removeLandTitle => 'Remove this land?';

  @override
  String removeLandText(String land) {
    return '$land will be removed from your land. Crops already recorded on it stay in your crop list.';
  }

  @override
  String get landRemoved => 'Land removed';

  @override
  String get pleaseSelectVillage => 'Please select the village';

  @override
  String get area => 'Area';

  @override
  String get enterArea => 'Enter the area, at least 0.01';

  @override
  String get areaTooLarge => 'This area is too large';

  @override
  String get unit => 'Unit';

  @override
  String get surveyOptional => 'Survey number (optional)';

  @override
  String get ownershipOptional => 'Ownership (optional)';

  @override
  String get sizeUnknown => 'Size in acres unknown';

  @override
  String get unknownVillage => 'Unknown village';

  @override
  String surveyTitle(String village, String number) {
    return '$village · Survey $number';
  }

  @override
  String get unitAcre => 'Acres';

  @override
  String get unitHectare => 'Hectares';

  @override
  String get unitGuntha => 'Guntha';

  @override
  String get unitBigha => 'Bigha';

  @override
  String get unitKanal => 'Kanal';

  @override
  String get unitMarla => 'Marla';

  @override
  String get unitCent => 'Cents';

  @override
  String get unitSquareFeet => 'Square feet';

  @override
  String get unitSquareMeter => 'Square metres';

  @override
  String get ownOwned => 'Owned';

  @override
  String get ownLeased => 'Leased';

  @override
  String get ownSharecropped => 'Sharecropped';

  @override
  String get ownSharedFamily => 'Shared family land';

  @override
  String get ownGovernment => 'Government allotted';

  @override
  String get ownDisputed => 'Disputed';

  @override
  String get logOutTitle => 'Log out?';

  @override
  String get logOutText =>
      'Your records stay saved. You can log in again at any time.';

  @override
  String get logOut => 'Log out';

  @override
  String get lockTurnOn => 'Turn on the app lock';

  @override
  String get lockTurnOff => 'Turn off the app lock';

  @override
  String get setScreenLock => 'Set up a screen lock on your phone first';

  @override
  String get allowNotifications =>
      'Allow notifications for Agrivo in your phone settings';

  @override
  String get remindersFailed => 'Reminders do not work here';

  @override
  String get openAppOn => 'Open the app on';

  @override
  String get reportsAndRecords => 'Reports and records';

  @override
  String get reports => 'Reports';

  @override
  String get reportsHint => 'Yearly statement to view and share';

  @override
  String get tractorClients => 'Tractor clients';

  @override
  String get tractorClientsHint => 'Work done and money due';

  @override
  String get interestCalculator => 'Interest calculator';

  @override
  String get accountAndSecurity => 'Account and security';

  @override
  String get personalDetails => 'Personal details';

  @override
  String get personalDetailsFarmer => 'Name, email, address and farm';

  @override
  String get personalDetailsOther => 'Name and email';

  @override
  String get changePassword => 'Change password';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockHint => 'Open with fingerprint or phone PIN';

  @override
  String get reminders => 'Reminders';

  @override
  String get loans => 'Loans';

  @override
  String get loanRemindersHint =>
      'A week before a loan matures, and on the day';

  @override
  String get tractorJobs => 'Tractor jobs';

  @override
  String get jobRemindersHint => 'One hour before a job starts';

  @override
  String get settings => 'Settings';

  @override
  String get help => 'Help';

  @override
  String get howAppWorks => 'How Agrivo works';

  @override
  String get about => 'About';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get closeAccount => 'Close account';

  @override
  String get yourParcels => 'Your parcels of land';

  @override
  String landSummary(int count, String acres) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parcels',
      one: '1 parcel',
    );
    return '$_temp0, $acres acres';
  }

  @override
  String get completeProfile => 'Complete your profile';

  @override
  String addYour(String details) {
    return 'Add your $details';
  }

  @override
  String get missingDateOfBirth => 'date of birth';

  @override
  String get missingGender => 'gender';

  @override
  String get missingAadhaar => 'Aadhaar';

  @override
  String get missingFarmSize => 'farm size';

  @override
  String get missingVillage => 'village';

  @override
  String get missingPincode => 'pincode';

  @override
  String get theme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeAutoHint => 'Follows your phone\'s setting';

  @override
  String profitInYear(String year) {
    return 'Profit in $year';
  }

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get income => 'Income';

  @override
  String get spending => 'Spending';

  @override
  String get youLent => 'You lent';

  @override
  String get youOwe => 'You owe';

  @override
  String get returns => 'Returns';

  @override
  String get investment => 'Investment';

  @override
  String get expenses => 'Expenses';

  @override
  String get profit => 'Profit';

  @override
  String get loss => 'Loss';

  @override
  String get totalProfit => 'Total profit';

  @override
  String get totalLoss => 'Total loss';

  @override
  String get crops => 'Crops';

  @override
  String nothingRecorded(String year) {
    return 'Nothing recorded in $year';
  }

  @override
  String incomeAndSpending(String income, String spending) {
    return '$income income, $spending spending';
  }

  @override
  String get openLoansToday => 'Open loans today';

  @override
  String get openLoansNote =>
      'With interest up to today, whichever year is selected.';

  @override
  String get lastFiveYears => 'Crops in the last five years';

  @override
  String get selectYear => 'Select year';

  @override
  String get shareStatement => 'Share statement';

  @override
  String get shareAsPdf => 'Share as PDF';

  @override
  String get sendOnWhatsApp => 'Send on WhatsApp';

  @override
  String get copyText => 'Copy text';

  @override
  String get pdfFailed => 'Could not make the PDF';

  @override
  String get statementCopied => 'Statement copied';

  @override
  String get whatsAppFailed => 'Could not open WhatsApp';

  @override
  String statementTitle(String year) {
    return 'Agrivo statement, $year';
  }

  @override
  String get statementPeriod => 'Yearly statement, April to March';

  @override
  String madeOn(String date) {
    return 'Made on $date';
  }

  @override
  String get summary => 'Summary';

  @override
  String openLoansOn(String date) {
    return 'Open loans on $date, with interest';
  }

  @override
  String labelValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get account => 'Account';

  @override
  String get name => 'Name';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get gender => 'Gender';

  @override
  String get aadhaarNumber => 'Aadhaar number';

  @override
  String get farmSize => 'Farm size';

  @override
  String get address => 'Address';

  @override
  String get pincode => 'Pincode';

  @override
  String get notAdded => 'Not added';

  @override
  String get detailsSaved => 'Details saved';

  @override
  String get editDetails => 'Edit details';

  @override
  String get pleaseEnterEmail => 'Please enter a valid email';

  @override
  String mobileIsLogin(String phone) {
    return 'Your mobile number $phone is your login and cannot be changed here.';
  }

  @override
  String get newAadhaar => 'New Aadhaar number (optional)';

  @override
  String savedValue(String value) {
    return 'Saved: $value';
  }

  @override
  String get farmSizeInAcres => 'Farm size in acres';

  @override
  String get farmSizeNote =>
      'Adding a parcel under My land sets the farm size to the total of your parcels.';

  @override
  String mustBeDigits(Object count) {
    return 'Must be $count digits';
  }

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoOpenFailed => 'Could not open the camera or gallery';

  @override
  String get photoChange => 'Change photo';

  @override
  String get saving => 'Saving…';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get currentPassword => 'Current password';

  @override
  String get enterCurrentPassword => 'Enter your current password';

  @override
  String get newPassword => 'New password';

  @override
  String get useAtLeast8 => 'Use at least 8 characters';

  @override
  String get useAtMost72 => 'Use at most 72 characters';

  @override
  String get passwordNotNew => 'Choose a password you are not using now';

  @override
  String get repeatPassword => 'Repeat new password';

  @override
  String get passwordsDiffer => 'The passwords differ';

  @override
  String get showPasswords => 'Show passwords';

  @override
  String get closeAccountTitle => 'Close your account?';

  @override
  String get closeAccountText =>
      'You will be logged out and cannot log in again.';

  @override
  String get whatHappens => 'What happens';

  @override
  String get closeNoLogin => 'You can no longer log in.';

  @override
  String get closeRecordsKept => 'Your records are kept, not erased.';

  @override
  String get closeNumberKept =>
      'Your mobile number and email stay in use, so you cannot register again with them.';

  @override
  String get closeNoReopen => 'You cannot open the account again yourself.';

  @override
  String get confirmWithPassword => 'Enter your password to confirm';

  @override
  String get yourPassword => 'Your password';

  @override
  String get closing => 'Closing…';

  @override
  String get unlockApp => 'Unlock Agrivo';

  @override
  String get noScreenLock =>
      'This phone has no screen lock. Set one up, or log out and log in again.';

  @override
  String get appLocked => 'Agrivo is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get loanInWeek => 'Loan matures in a week';

  @override
  String get loanToday => 'Loan matures today';

  @override
  String lentMaturesOn(String name, String date) {
    return 'The loan you gave $name matures on $date';
  }

  @override
  String owedMaturesOn(String name, String date) {
    return 'Your loan from $name matures on $date';
  }

  @override
  String lentMaturesToday(String name) {
    return 'The loan you gave $name matures today';
  }

  @override
  String owedMaturesToday(String name) {
    return 'Your loan from $name matures today';
  }

  @override
  String get jobInHour => 'Tractor job in an hour';

  @override
  String jobAt(String job, String client, String time) {
    return '$job for $client at $time';
  }

  @override
  String get remindersChannelHint => 'Loans that mature and tractor jobs';

  @override
  String get couldNotOpen => 'Could not open this';

  @override
  String get contactUs => 'Contact us';

  @override
  String get call => 'Call';

  @override
  String get questions => 'Questions';

  @override
  String get aboutText => 'Crops, loans and tractor work in one account book.';

  @override
  String get licences => 'Open-source licences';

  @override
  String get helpYearQ => 'Which months does a year cover?';

  @override
  String get helpYearA =>
      'A year runs from April to March. 2026-27 means April 2026 to March 2027. Crops, tractor and reports all use the same year.';

  @override
  String get helpProfitQ => 'How is my profit worked out?';

  @override
  String get helpProfitA =>
      'Crop returns and tractor returns, minus crop investments and tractor expenses. Loans are not part of the profit and are shown separately.';

  @override
  String get helpCropQ => 'How do I record a crop?';

  @override
  String get helpCropA =>
      'Add your land under Profile, My land. Then open Dashboard, Crops and add the crop on that land. Investments and returns are added to the crop.';

  @override
  String get helpClientQ =>
      'How do I count tractor work in a client\'s balance?';

  @override
  String get helpClientA =>
      'Choose the saved client when you add a return. A return with only a typed name appears in your returns, but not in a client’s balance.';

  @override
  String get helpJobQ => 'What is a tractor job?';

  @override
  String get helpJobA =>
      'Work planned for later. Open the clock button on the Tractor tab to add, start and end jobs. Add a return as well to record the money you earned.';

  @override
  String get helpShareQ => 'How do I share my accounts?';

  @override
  String get helpShareA =>
      'Open Profile, Reports, choose the year and tap Share statement. You can share a PDF, send it on WhatsApp or copy the text.';

  @override
  String errorWithRetry(String error) {
    return '$error · Tap to retry';
  }

  @override
  String get noData => 'No data to display';

  @override
  String get noDataHint => 'Data will appear once available.';

  @override
  String get year => 'Year';

  @override
  String get date => 'Date';

  @override
  String get all => 'All';

  @override
  String get total => 'Total';

  @override
  String get paid => 'Paid';

  @override
  String get unpaid => 'Unpaid';

  @override
  String amountUnpaid(String amount) {
    return '$amount unpaid';
  }

  @override
  String get investments => 'Investments';

  @override
  String get profitOrLoss => 'Profit/Loss';

  @override
  String get profitOrLossPercent => 'Profit/Loss %';

  @override
  String get quantity => 'Quantity';

  @override
  String quantityValue(String value) {
    return 'Quantity $value';
  }

  @override
  String investedAmount(String amount) {
    return 'Invested $amount';
  }

  @override
  String returnsAmount(String amount) {
    return 'Returns $amount';
  }

  @override
  String get seasonKharif => 'Kharif';

  @override
  String get seasonRabi => 'Rabi';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonYearly => 'Year-round';

  @override
  String get crop => 'Crop';

  @override
  String get cropYear => 'Crop year';

  @override
  String get unknownCrop => 'Unknown crop';

  @override
  String get noCrop => 'No crop';

  @override
  String get addCrop => 'Add crop';

  @override
  String get saveCrop => 'Save crop';

  @override
  String get removeCrop => 'Remove crop';

  @override
  String get cropRemoved => 'Crop removed';

  @override
  String get cropSaved => 'Crop saved';

  @override
  String get cropSavedTooLarge =>
      'Crop saved. The crops on this land now add up to more than its size.';

  @override
  String removeCropTitle(String crop) {
    return 'Remove $crop?';
  }

  @override
  String removeCropText(String season, String year) {
    return 'It will be removed from $season $year. Money already recorded for it stays in your investments and returns.';
  }

  @override
  String noCropsInYear(String year) {
    return 'No crops recorded for $year.';
  }

  @override
  String noSeasonCropsInYear(String season, String year) {
    return 'No $season crops recorded for $year.';
  }

  @override
  String cropCountAndArea(int count, String acres) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count crops',
      one: '1 crop',
    );
    return '$_temp0 · $acres acres';
  }

  @override
  String get landNotInList => 'Land no longer in your list';

  @override
  String sownOn(String date) {
    return 'Sown $date';
  }

  @override
  String alreadyRecorded(String crop, String season, String year) {
    return '$crop is already recorded here for $season $year. Saving replaces its area and dates.';
  }

  @override
  String onlyAcresFree(String acres) {
    return 'Only $acres acres are free on this land. Continue if you grow crops together.';
  }

  @override
  String get replaceCropTitle => 'Replace this crop?';

  @override
  String get notEnoughLand => 'Not enough free land';

  @override
  String get replace => 'Replace';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get selectLand => 'Please select the land';

  @override
  String get chooseCropFirst => 'Please choose a crop';

  @override
  String get harvestAfterSowing => 'Harvest date must be after the sowing date';

  @override
  String get addLandFirst => 'Add your land first, then record crops on it.';

  @override
  String get land => 'Land';

  @override
  String get season => 'Season';

  @override
  String get areaInAcres => 'Area in acres';

  @override
  String get sowingDateOptional => 'Sowing date (optional)';

  @override
  String get harvestDateOptional => 'Expected harvest (optional)';

  @override
  String get freeLandFailed => 'Could not check how much land is free';

  @override
  String get freeLandChecking => 'Checking free land…';

  @override
  String get landSizeUnknown => 'The size of this land in acres is unknown';

  @override
  String freeLand(String free, String total) {
    return '$free of $total acres free this season';
  }

  @override
  String get chooseCrop => 'Choose crop';

  @override
  String get searchCrops => 'Search crops';

  @override
  String get noCropsFound => 'No crops found.';

  @override
  String get addReturn => 'Add return';

  @override
  String get saveReturn => 'Save return';

  @override
  String get returnSaved => 'Return saved';

  @override
  String get removeReturn => 'Remove return';

  @override
  String get removeReturnTitle => 'Remove this return?';

  @override
  String removeReturnText(String crop, String amount, String date) {
    return '$crop, $amount on $date, will be removed from your records.';
  }

  @override
  String get returnRemoved => 'Return removed';

  @override
  String noReturnsInYear(String year) {
    return 'No returns recorded for $year.';
  }

  @override
  String get received => 'Received';

  @override
  String get returnsByCrop => 'Returns by crop';

  @override
  String get allReturns => 'All returns';

  @override
  String get pleaseSelectCrop => 'Please select the crop';

  @override
  String get amountReceived => 'Amount received (₹)';

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String get quantityOptional => 'Quantity (optional)';

  @override
  String get enterValidQuantity => 'Enter a valid quantity';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get addInvestment => 'Add investment';

  @override
  String get saveInvestment => 'Save investment';

  @override
  String get investmentSaved => 'Investment saved';

  @override
  String get removeInvestment => 'Remove investment';

  @override
  String get removeInvestmentTitle => 'Remove this investment?';

  @override
  String removeInvestmentText(String description, String amount) {
    return '$description, $amount, will be removed from your records.';
  }

  @override
  String get savedNotReloaded =>
      'Saved, but the latest details could not be loaded';

  @override
  String get markAsPaid => 'Mark as paid';

  @override
  String get markAsUnpaid => 'Mark as unpaid';

  @override
  String nothingInYear(String year) {
    return 'Nothing recorded for $year.';
  }

  @override
  String get spendingByCrop => 'Spending by crop';

  @override
  String get allInvestments => 'All investments';

  @override
  String get noDescription => 'No description';

  @override
  String get whatFor => 'What was it for?';

  @override
  String get enterWhatFor => 'Enter what it was for';

  @override
  String get enterTheName => 'Enter the name';

  @override
  String get expense => 'Expense';

  @override
  String get worker => 'Worker';

  @override
  String get workers => 'Workers';

  @override
  String workersCount(int count) {
    return 'Workers ($count)';
  }

  @override
  String workerNumber(int number) {
    return 'Worker $number';
  }

  @override
  String removeWorker(int number) {
    return 'Remove worker $number';
  }

  @override
  String get addWorker => 'Add worker';

  @override
  String get amountLabel => 'Amount (₹)';

  @override
  String get alreadyPaid => 'Already paid';

  @override
  String get wage => 'Wage (₹)';

  @override
  String get work => 'Work';

  @override
  String totalWages(String amount) {
    return 'Total wages $amount';
  }

  @override
  String nothingInYearHint(String year) {
    return 'Nothing recorded for $year. Add investments and returns to see your profit.';
  }

  @override
  String stillToPay(String amount) {
    return '$amount still to pay';
  }

  @override
  String betterThan(String amount, String year) {
    return '$amount better than $year';
  }

  @override
  String worseThan(String amount, String year) {
    return '$amount worse than $year';
  }

  @override
  String get allYears => 'all years';

  @override
  String cropsByProfit(String period) {
    return 'Crops by profit, $period';
  }

  @override
  String bestCrops(String period) {
    return 'Best crops, $period';
  }

  @override
  String lowestCrops(String period) {
    return 'Lowest crops, $period';
  }

  @override
  String get categoryAnnualVegetables => 'Annual Vegetables';

  @override
  String get categoryCereals => 'Cereals';

  @override
  String get categoryFibre => 'Fibre Crops';

  @override
  String get categoryFlowers => 'Floriculture Crops';

  @override
  String get categoryFodder => 'Fodder, Forage & Green Manures';

  @override
  String get categoryForestry => 'Forestry and Agro-forestry';

  @override
  String get categoryFruits => 'Fruits';

  @override
  String get categoryMedicinal => 'Medicinal and Aromatic Plants';

  @override
  String get categoryOilSeeds => 'Oil Seeds';

  @override
  String get categoryCommercial => 'Other Commercial Crops';

  @override
  String get categoryOthers => 'Others';

  @override
  String get categoryPerennialVegetables => 'Perennial Vegetables';

  @override
  String get categoryPlantation =>
      'Plantation Crops other than fruits and vegetables';

  @override
  String get categoryPulses => 'Pulses';

  @override
  String get categorySpices => 'Spices & Condiments';

  @override
  String get categorySugar => 'Sugar Crops';

  @override
  String get lent => 'Lent';

  @override
  String get debt => 'Debt';

  @override
  String get maturity => 'Maturity';

  @override
  String get addLent => 'Add money you lent';

  @override
  String get addOwed => 'Add money you owe';

  @override
  String get lentTo => 'Lent to';

  @override
  String get borrowedFrom => 'Borrowed from';

  @override
  String get enterRate => 'Enter a rate from 0 to 100';

  @override
  String enterYears(String max) {
    return 'Enter whole years, from 1 to $max';
  }

  @override
  String get interestPerMonth => 'Interest (% per month)';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get maturityYearsOptional => 'Maturity period in years (optional)';

  @override
  String get maturityYearsHint =>
      'When this period ends, unpaid interest is added to the principal.';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get description => 'Description';

  @override
  String get saveLoan => 'Save loan';

  @override
  String get loanSaved => 'Loan saved';

  @override
  String get loanActive => 'Active';

  @override
  String get loanClosed => 'Closed';

  @override
  String get maturingSoon => 'Maturing soon';

  @override
  String get sortMaturity => 'Maturity date';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortAmount => 'Highest amount';

  @override
  String get sortInterest => 'Highest interest';

  @override
  String get sortBy => 'Sort by';

  @override
  String sortByValue(String value) {
    return 'Sort by: $value';
  }

  @override
  String get noLoansHere => 'No loans here.';

  @override
  String noLoansMatch(String text) {
    return 'No loans match \"$text\".';
  }

  @override
  String get totalLent => 'Total lent';

  @override
  String get totalDebt => 'Total debt';

  @override
  String get interest => 'Interest';

  @override
  String get principal => 'Principal';

  @override
  String get activeLoans => 'Active loans';

  @override
  String get closedLoans => 'Closed loans';

  @override
  String get loansNearMaturity => 'Loans near maturity';

  @override
  String get noLentYet => 'You have not added any money you lent.';

  @override
  String get noDebtYet => 'You have not added any money you owe.';

  @override
  String get addLoan => 'Add loan';

  @override
  String get addDebt => 'Add debt';

  @override
  String get noneMature => 'No loans mature in the next 30 days.';

  @override
  String get searchByName => 'Search by name';

  @override
  String get noOpenLoans =>
      'No open loans. Add money you lent in the Lent tab, or money you borrowed in the Debt tab.';

  @override
  String get loanDistribution => 'Loan distribution';

  @override
  String get totalLoans => 'Total loans';

  @override
  String get lentBreakdown => 'Lent breakdown';

  @override
  String get debtBreakdown => 'Debt breakdown';

  @override
  String settleYouPay(String amount) {
    return 'If every loan were settled today, you would pay $amount more than you get.';
  }

  @override
  String settleYouGet(String amount) {
    return 'If every loan were settled today, you would get $amount more than you pay.';
  }

  @override
  String get lentLoans => 'Lent loans';

  @override
  String get debtLoans => 'Debt loans';

  @override
  String get nearMaturityLoans => 'Near maturity loans';

  @override
  String get seeAll => 'See all';

  @override
  String get interestToReceive => 'Interest to receive';

  @override
  String get interestToPay => 'Interest to pay';

  @override
  String onlyAmountDue(String amount) {
    return 'Only $amount is due';
  }

  @override
  String get addPayment => 'Add payment';

  @override
  String get savePayment => 'Save payment';

  @override
  String get paymentSaved => 'Payment saved';

  @override
  String get paymentSavedClosed =>
      'Payment saved. The loan is paid back and closed.';

  @override
  String paymentDue(String interest, String principal) {
    return '$interest interest and $principal principal are due. Interest is paid first.';
  }

  @override
  String fullAmount(String amount) {
    return 'Full amount, $amount';
  }

  @override
  String closedOnDate(String date) {
    return 'Closed $date';
  }

  @override
  String ratePerMonth(String rate) {
    return '$rate% a month';
  }

  @override
  String plusInterest(String amount) {
    return '+ $amount interest';
  }

  @override
  String interestAmount(String amount) {
    return 'Interest $amount';
  }

  @override
  String maturesOn(String date) {
    return 'Matures $date';
  }

  @override
  String maturedOn(String date) {
    return 'Matured $date';
  }

  @override
  String get maturesToday => 'Matures today';

  @override
  String get maturesTomorrow => 'Matures tomorrow';

  @override
  String maturesInDays(String days) {
    return 'Matures in $days days';
  }

  @override
  String get noName => 'No name';

  @override
  String get closeLoanTitle => 'Close this loan?';

  @override
  String closeLoanText(String amount) {
    return '$amount is still due. Closing marks the loan as settled without recording a payment. It cannot be reopened.';
  }

  @override
  String get closeLoan => 'Close loan';

  @override
  String get loanClosedMessage => 'Loan closed';

  @override
  String get loanDetails => 'Loan details';

  @override
  String get paymentHistory => 'Payment history';

  @override
  String get updatedPrincipal => 'Updated principal';

  @override
  String get principalLeft => 'Principal left';

  @override
  String get interestOrReturns => 'Interest / Returns';

  @override
  String get totalAmount => 'Total amount';

  @override
  String get interestAtClosing => 'Interest at closing';

  @override
  String get maturityYears => 'Maturity period (years)';

  @override
  String get noPayments => 'No payments yet.';

  @override
  String get amountActual => 'ACTUAL';

  @override
  String get amountUpdated => 'UPDATED';

  @override
  String get amountReturns => 'RETURNS';

  @override
  String get amountTotal => 'TOTAL';

  @override
  String get amountActualHint => 'Amount at the start';

  @override
  String get amountUpdatedHint =>
      'Start amount with interest added at maturity';

  @override
  String get amountReturnsHint => 'Interest due today';

  @override
  String get amountTotalHint => 'Principal left and interest due today';

  @override
  String get statusActive => 'Active';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusNearMaturity => 'Near maturity';

  @override
  String get maturityProgress => 'Maturity progress';

  @override
  String paymentSplit(String principal, String interest) {
    return 'Principal $principal | Interest $interest';
  }

  @override
  String get validValues => 'Please enter valid values';

  @override
  String get selectStartDate => 'Select Start Date';

  @override
  String get selectEndDate => 'Select End Date';

  @override
  String get interestCalculatorTitle => 'Interest Calculator';

  @override
  String get history => 'History';

  @override
  String get principalAmount => 'Principal Amount';

  @override
  String get interestRate => 'Interest Rate (%)';

  @override
  String get calculate => 'Calculate';

  @override
  String get simpleInterest => 'Simple Interest';

  @override
  String get compoundInterest => 'Compound Interest';

  @override
  String get calcStartDate => 'Start Date';

  @override
  String get calcEndDate => 'End Date';

  @override
  String get select => 'Select';

  @override
  String get compoundingFrequency => 'Compounding Frequency';

  @override
  String get selectFrequency => 'Select Frequency';

  @override
  String get yearly => 'Yearly';

  @override
  String get halfYearly => 'Half-Yearly';

  @override
  String get quarterly => 'Quarterly';

  @override
  String get monthly => 'Monthly';

  @override
  String get interestEarned => 'Interest Earned';

  @override
  String get calcTotalAmount => 'Total Amount';

  @override
  String get clearHistoryTitle => 'Clear History?';

  @override
  String get clearHistoryText =>
      'This will permanently delete all interest calculations. This action cannot be undone.';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get calculationHistory => 'Calculation History';

  @override
  String get historyTips => 'History Tips';

  @override
  String get swipeToDelete => 'Swipe to Delete';

  @override
  String get swipeToDeleteText =>
      'Swipe left on a calculation to delete it from history.';

  @override
  String get keepHistoryClean => 'Keep History Clean';

  @override
  String get keepHistoryCleanText =>
      'Clearing old calculations helps improve performance and avoids overload.';

  @override
  String get gotIt => 'Got it';

  @override
  String get confirmButton => 'Confirm';

  @override
  String get noCalculations => 'No calculations yet';

  @override
  String get noCalculationsHint =>
      'Your interest calculations will appear here';

  @override
  String get simple => 'Simple';

  @override
  String get compound => 'Compound';

  @override
  String get historyDeleted => 'History deleted';

  @override
  String get undo => 'UNDO';

  @override
  String get errorLoanNotFound => 'Loan not found';

  @override
  String get errorLoanClosed => 'Loan already closed';

  @override
  String get errorPaymentBeforeLoan =>
      'Payment date cannot be before the loan started';

  @override
  String get errorPaymentInFuture => 'Payment date cannot be in the future';

  @override
  String get errorPaymentTooHigh => 'Payment is more than the balance';

  @override
  String get errorEndBeforeStart => 'End date must be after start date';

  @override
  String get monthlyReturnsExpenses => 'Monthly Returns and Expenses (₹)';

  @override
  String get monthlyFuelAcres => 'Monthly Fuel and Acres';

  @override
  String get monthlyProfit => 'Monthly Profit (₹)';

  @override
  String get fuel => 'Fuel';

  @override
  String get acresWorked => 'Acres Worked';

  @override
  String get filterMonthly => 'Monthly';

  @override
  String get filterYearly => 'Yearly';

  @override
  String get filterAllTime => 'All Time';

  @override
  String get selectYearTitle => 'Select Year';

  @override
  String get selectMonth => 'Select Month';

  @override
  String get viewFilter => 'View Filter';

  @override
  String get month => 'Month';

  @override
  String get applyFilter => 'Apply Filter';

  @override
  String titleForPeriod(String what, String period) {
    return '$what for $period';
  }

  @override
  String titleAllTime(String what) {
    return 'All $what';
  }

  @override
  String get jobPending => 'Planned';

  @override
  String get jobRunning => 'In progress';

  @override
  String get jobCompleted => 'Finished';

  @override
  String get jobCancelled => 'Cancelled';

  @override
  String get unknownClient => 'Unknown client';

  @override
  String get othersClient => 'Others';

  @override
  String get othersTypeName => 'Others (type a name)';

  @override
  String get tractorActive => 'Active';

  @override
  String get tractorInactive => 'Inactive';

  @override
  String get tractorMaintenance => 'Maintenance';

  @override
  String get expenseRepair => 'Repair';

  @override
  String get expenseMaintenance => 'Maintenance';

  @override
  String get expenseOther => 'Other';

  @override
  String get workPending => 'PENDING';

  @override
  String get workPartlyPaid => 'PARTIALLY PAID';

  @override
  String get workPaid => 'PAID';

  @override
  String litresValue(String value) {
    return '$value L';
  }

  @override
  String get unknownModel => 'Unknown Model';

  @override
  String makeAndPower(String make, String hp) {
    return 'Make: $make | Power: $hp HP';
  }

  @override
  String get statusLabel => 'Status:';

  @override
  String get status => 'Status';

  @override
  String get totalExpenses => 'Total Expenses';

  @override
  String get totalReturns => 'Total Returns';

  @override
  String get fuelUsed => 'Fuel Used';

  @override
  String get areaWorked => 'Area Worked';

  @override
  String get netProfit => 'Net Profit';

  @override
  String get tractorAdded => '✅ Tractor added successfully!';

  @override
  String get addTractorTitle => 'Add Tractor';

  @override
  String get addTractor => 'Add tractor';

  @override
  String get serialNumber => 'Serial Number';

  @override
  String get enterSerial => 'Enter tractor serial number';

  @override
  String get needSerial => 'Please enter serial number';

  @override
  String get model => 'Model';

  @override
  String get enterModel => 'Enter tractor model';

  @override
  String get needModel => 'Please enter model';

  @override
  String get capacityHp => 'Capacity (HP)';

  @override
  String get enterHp => 'Enter horsepower (HP)';

  @override
  String get needHp => 'Please enter capacity';

  @override
  String get purchaseDate => 'Purchase Date';

  @override
  String get selectDate => 'Select date';

  @override
  String get needDate => 'Please select a date';

  @override
  String get purchaseCost => 'Purchase Cost (₹)';

  @override
  String get enterPurchaseCost => 'Enter purchase cost';

  @override
  String get needCost => 'Please enter cost';

  @override
  String get saveTractor => 'Save Tractor';

  @override
  String get callFailed => 'Unable to make call';

  @override
  String get whatsAppNotOpened => 'Unable to open WhatsApp';

  @override
  String get appFailed => 'Unable to open app';

  @override
  String helloClient(String name) {
    return 'Hello $name,';
  }

  @override
  String get earned => 'Earned';

  @override
  String get balance => 'Balance';

  @override
  String get acres => 'Acres';

  @override
  String get clientWorkActive => 'Active';

  @override
  String get partiallyPaid => 'Partially Paid';

  @override
  String get clientWorkCompleted => 'Completed';

  @override
  String get noRecords => 'No Records found';

  @override
  String get clientAdded => '✅ Client added successfully!';

  @override
  String get addClient => 'Add Client';

  @override
  String get personName => 'Person’s Name';

  @override
  String get enterClientName => 'Enter full name';

  @override
  String get needName => 'Please enter a name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get enterPhoneNumber => 'Enter phone number';

  @override
  String get invalidPhone => 'Invalid phone number';

  @override
  String get addressOptional => 'Address (Optional)';

  @override
  String get enterAddress => 'Enter address';

  @override
  String get descriptionOptionalTitle => 'Description (Optional)';

  @override
  String get writeNotes => 'Write any notes or details';

  @override
  String get saveClient => 'Save Client';

  @override
  String get searchClients => 'Search clients...';

  @override
  String get clients => 'Clients';

  @override
  String get noClients => 'No Client Data found';

  @override
  String dueAndAcres(String amount, String acres) {
    return '$amount due • $acres acres';
  }

  @override
  String get activityDate => 'Activity Date';

  @override
  String get amountReceivedLabel => 'Amount Received';

  @override
  String get remainingAmount => 'Remaining Amount';

  @override
  String get fullyReceived => 'Amount fully received.';

  @override
  String get addPaymentTitle => 'Add Payment';

  @override
  String get enterAmount => 'Enter amount';

  @override
  String get closePaymentTitle => 'Close Payment';

  @override
  String get validAmount => 'Enter valid amount';

  @override
  String get paymentAdded => 'Payment added!';

  @override
  String get closePaymentQ => 'Close payment?';

  @override
  String closePaymentText(String amount, String name) {
    return 'This marks the remaining $amount from $name as received.';
  }

  @override
  String get closePayment => 'Close payment';

  @override
  String get paymentClosed => 'Payment closed!';

  @override
  String get endJob => 'End job';

  @override
  String get startJob => 'Start job';

  @override
  String get cancelJob => 'Cancel job';

  @override
  String get endJobQ => 'End job?';

  @override
  String get startJobQ => 'Start job?';

  @override
  String get cancelJobQ => 'Cancel job?';

  @override
  String jobFor(String type, String client) {
    return '$type for $client';
  }

  @override
  String jobNow(String status) {
    return 'Job is now $status';
  }

  @override
  String get tractorDashboard => 'Tractor Dashboard';

  @override
  String get refresh => 'Refresh';

  @override
  String get activeTask => 'Active Task';

  @override
  String get todaySummary => 'Today Summary';

  @override
  String get upcomingTasks => 'Upcoming Tasks';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get tractorStatus => 'Tractor Status';

  @override
  String get noTractorsYet => 'No tractors added yet';

  @override
  String get performance => 'Performance';

  @override
  String earnedInWeek(String amount) {
    return '$amount in the last 7 days';
  }

  @override
  String perHour(String amount) {
    return '$amount/hr';
  }

  @override
  String fuelToday(String litres) {
    return '$litres L today';
  }

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get noWorkYet => 'No work yet';

  @override
  String get noActiveTask => 'No active task';

  @override
  String get noUpcomingTasks => 'No upcoming tasks';

  @override
  String get noJobsYet => 'No jobs yet';

  @override
  String get schedules => 'Schedules';

  @override
  String clientValue(String name) {
    return 'Client: $name';
  }

  @override
  String get end => 'End';

  @override
  String hoursValue(String value) {
    return '$value h';
  }

  @override
  String get hours => 'Hours';

  @override
  String get earnings => 'Earnings';

  @override
  String acresAndCost(String acres, String amount) {
    return '$acres acres • about $amount';
  }

  @override
  String get today => 'Today';

  @override
  String get add => 'Add';

  @override
  String get start => 'Start';

  @override
  String get noPlannedJob => 'There is no planned job to start';

  @override
  String get needActiveTractor => 'Please add an active tractor first';

  @override
  String get expenseAdded => 'Expense added successfully!';

  @override
  String get addExpenseTitle => 'Add Expense';

  @override
  String get addExpense => 'Add expense';

  @override
  String get selectTractorTitle => 'Select Tractor';

  @override
  String get selectTractor => 'Select tractor';

  @override
  String get expenseType => 'Expense Type';

  @override
  String get selectExpenseType => 'Select Expense Type';

  @override
  String get selectType => 'Select type';

  @override
  String get litres => 'No. of Litres';

  @override
  String get enterLitres => 'Enter litres';

  @override
  String get needLitres => 'Please enter litres';

  @override
  String get validNumber => 'Enter valid number';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get enterExpenseAmount => 'Enter expense amount';

  @override
  String get needAmount => 'Please enter amount';

  @override
  String get enterShortDescription => 'Enter short description';

  @override
  String get saveExpense => 'Save Expense';

  @override
  String get pending => 'Pending';

  @override
  String get filterReturns => 'Filter Returns';

  @override
  String get filterExpenses => 'Filter Expenses';

  @override
  String get sortByAmount => 'Sort By Amount';

  @override
  String get lowToHigh => 'Low to High';

  @override
  String get highToLow => 'High to Low';

  @override
  String get clearSort => 'Clear Sort';

  @override
  String get sort => 'Sort';

  @override
  String get filter => 'Filter';

  @override
  String get yearlyReturns => 'Yearly Returns (₹)';

  @override
  String get monthlyReturns => 'Monthly Returns (₹)';

  @override
  String returnsSummary(String year) {
    return 'Returns Summary, $year';
  }

  @override
  String get noReturnsForFilter => 'No returns found for selected filter';

  @override
  String get yearlySummary => 'Yearly Summary (₹)';

  @override
  String get areaVsFuel => 'Area (Acre) Vs Fuel (L)';

  @override
  String get yearlyProfit => 'Yearly Profit (₹)';

  @override
  String get allTimeExpenses => 'All-Time Expenses';

  @override
  String get noExpensesForFilter => 'No expenses found for selected filter';

  @override
  String get yearlyInvestment => 'Yearly Investment (₹)';

  @override
  String get totalYearlyInvestment => 'Total Yearly Investment';

  @override
  String get monthlyInvestment => 'Monthly Investment (₹)';

  @override
  String get totalMonthlyInvestment => 'Total Monthly Investment';

  @override
  String get noNotes => 'No notes';

  @override
  String get selectClientTitle => 'Select Client';

  @override
  String get selectClient => 'Select client';

  @override
  String get needStartTime => 'Please select start time';

  @override
  String get needEndTime => 'Please select end time';

  @override
  String get needClient => 'Please select the client';

  @override
  String get returnAdded => '✅ Return added successfully!';

  @override
  String get addReturnTitle => 'Add Return';

  @override
  String get workedWith => 'Worked With / Name';

  @override
  String get enterName => 'Enter name';

  @override
  String get startTime => 'Start Time';

  @override
  String get endTime => 'End Time';

  @override
  String get selectStartTime => 'Select start time';

  @override
  String get selectEndTime => 'Select end time';

  @override
  String get acresTrips => 'Acres/Trips';

  @override
  String get enterAcresTrips => 'Enter acres or number of trips';

  @override
  String get earnedAmount => 'Earned Amount (₹)';

  @override
  String get enterEarnedAmount => 'Enter earned amount';

  @override
  String get enterDescription => 'Enter description';

  @override
  String get saveReturnTitle => 'Save Return';

  @override
  String get totalsFailed => 'Could not load the totals. Tap to try again.';

  @override
  String get profitPercent => 'Profit %';

  @override
  String get unitGuntas => 'Guntas';

  @override
  String get unitBighas => 'Bighas';

  @override
  String get needTractorClient => 'Please choose the tractor and the client';

  @override
  String get jobAdded => 'Job added';

  @override
  String get addJobTitle => 'Add Job';

  @override
  String get fillThisIn => 'Please fill this in';

  @override
  String get client => 'Client';

  @override
  String get clientNameLabel => 'Client\'s name';

  @override
  String get typeOfWork => 'Type of work, such as ploughing';

  @override
  String get time => 'Time';

  @override
  String get areaUnit => 'Area unit';

  @override
  String get ratePerAcre => 'Rate per acre (₹)';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get saveJob => 'Save Job';

  @override
  String get yourTractors => 'Your Tractors';

  @override
  String get noTractorsAdded => 'No tractors added yet.';

  @override
  String get unknown => 'Unknown';

  @override
  String expensesAndReturns(String expenses, String returns) {
    return 'Expenses $expenses | Returns $returns';
  }

  @override
  String fuelAndArea(String litres, String acres) {
    return 'Fuel $litres L | Area $acres acres';
  }

  @override
  String netAmount(String amount) {
    return 'Net $amount';
  }

  @override
  String get noChartData => 'No data available';

  @override
  String get invalidData => 'Invalid data';

  @override
  String get cancelRunningJob => 'Cancel';

  @override
  String get keepJob => 'Cancel';

  @override
  String get tabMarket => 'E-Market';

  @override
  String get roleBuyer => 'Buyer';

  @override
  String get marketBuy => 'Buy';

  @override
  String get marketSell => 'Sell';

  @override
  String get marketOffers => 'Offers';

  @override
  String get marketOrders => 'Orders';

  @override
  String get marketOnSale => 'On sale';

  @override
  String get marketOffersToAnswer => 'Offers to answer';

  @override
  String get marketOrdersToDo => 'Orders to act on';

  @override
  String get marketMoneyComing => 'Money coming to you';

  @override
  String quintalsValue(String value) {
    return '$value quintals';
  }

  @override
  String perQuintalValue(String price) {
    return '$price per quintal';
  }

  @override
  String get quintalHint => '1 quintal = 100 kg';

  @override
  String get marketAllIndia => 'All India';

  @override
  String get marketAnyDistrict => 'All districts';

  @override
  String get marketChooseRegion => 'Choose region';

  @override
  String get marketAllCrops => 'All crops';

  @override
  String get marketCropsOnSale => 'Crops on sale';

  @override
  String get marketNothingOnSale =>
      'Nothing is on sale here yet. Try a larger region.';

  @override
  String marketFarmersValue(String count) {
    return 'Farmers: $count';
  }

  @override
  String marketPriceRange(String low, String high) {
    return '$low to $high per quintal';
  }

  @override
  String marketAverageValue(String price) {
    return 'Average $price';
  }

  @override
  String get marketFilters => 'Filters';

  @override
  String get marketMinGrade => 'Quality at least';

  @override
  String get marketAnyGrade => 'Any quality';

  @override
  String get marketOrganic => 'Organic';

  @override
  String get marketOrganicOnly => 'Organic only';

  @override
  String get marketInspected => 'Inspected';

  @override
  String get marketInspectedOnly => 'Inspected only';

  @override
  String get marketSortNewest => 'Newest first';

  @override
  String get marketSortPriceLow => 'Lowest price first';

  @override
  String get marketSortPriceHigh => 'Highest price first';

  @override
  String get marketSortRating => 'Best rated first';

  @override
  String get marketBulkBuy => 'Buy a large quantity';

  @override
  String get gradeA => 'Grade A (best)';

  @override
  String get gradeB => 'Grade B (good)';

  @override
  String get gradeC => 'Grade C (average)';

  @override
  String gradeShort(String grade) {
    return 'Grade $grade';
  }

  @override
  String get marketVerified => 'Verified';

  @override
  String get marketNoRating => 'Not rated yet';

  @override
  String marketRatingValue(String stars, String count) {
    return '$stars ($count)';
  }

  @override
  String get marketSoldOut => 'Sold out';

  @override
  String get marketPaused => 'Paused';

  @override
  String get marketClosed => 'Closed';

  @override
  String get marketSellOnlyFarmers => 'Only farmers can sell crops';

  @override
  String get marketNoListings =>
      'You have nothing on sale. Add your first crop.';

  @override
  String get marketAddListing => 'Sell a crop';

  @override
  String get marketEditListing => 'Edit listing';

  @override
  String get marketVariety => 'Variety (optional)';

  @override
  String get marketQuantityQuintals => 'Quantity (quintals)';

  @override
  String get marketMinOrder => 'Smallest order (quintals)';

  @override
  String get marketMinOrderTooHigh => 'Cannot be more than the quantity';

  @override
  String get marketPricePerQuintal => 'Price per quintal (₹)';

  @override
  String get marketNegotiable => 'Buyers can offer another price';

  @override
  String get marketNegotiableShort => 'Negotiable';

  @override
  String get marketFixedPrice => 'Fixed price';

  @override
  String get marketGrade => 'Quality';

  @override
  String get marketMoisture => 'Moisture % (optional)';

  @override
  String get marketMoistureLabel => 'Moisture';

  @override
  String get marketHarvestDate => 'Harvest date (optional)';

  @override
  String get marketHarvestLabel => 'Harvested on';

  @override
  String get marketAvailableFrom => 'Ready for pickup from';

  @override
  String get marketDescription => 'Description (optional)';

  @override
  String get marketCropPlace => 'Where is the crop?';

  @override
  String get marketMyVillage => 'My own village';

  @override
  String get marketOtherVillage => 'Another village';

  @override
  String get marketListingSaved =>
      'Saved. Add photos so buyers can see your crop.';

  @override
  String marketSuggestedPrice(String price) {
    return 'Suggested price: $price';
  }

  @override
  String get marketUsePrice => 'Use this price';

  @override
  String marketBasisSales(String count) {
    return 'From $count recent sales';
  }

  @override
  String marketBasisListings(String count) {
    return 'From $count crops on sale now';
  }

  @override
  String get marketBasisMsp => 'Government support price';

  @override
  String marketMspValue(String price) {
    return 'Support price (MSP): $price';
  }

  @override
  String marketBelowMsp(String price) {
    return 'This is below the support price of $price';
  }

  @override
  String get marketPause => 'Pause';

  @override
  String get marketResume => 'Sell again';

  @override
  String get marketCloseListing => 'Close listing';

  @override
  String get marketCloseListingQ => 'Close this listing?';

  @override
  String get marketCloseListingText =>
      'Buyers will no longer see it. It cannot be opened again.';

  @override
  String get marketPhotos => 'Photos';

  @override
  String get marketAddPhoto => 'Add photo';

  @override
  String get marketCertificates => 'Certificates';

  @override
  String get marketAddCertificate => 'Add certificate';

  @override
  String get marketInspectionReport => 'Inspection report';

  @override
  String get marketRemoveFileQ => 'Remove this file?';

  @override
  String get marketRemoveFileText => 'Buyers will no longer see it.';

  @override
  String get marketAskInspection => 'Ask for an inspection';

  @override
  String get marketInspectionHint =>
      'A passed inspection shows buyers that the quality is right.';

  @override
  String get marketInspectionRequested => 'Inspection requested';

  @override
  String get marketInspectionPassed => 'Inspection passed';

  @override
  String get marketInspectionFailed => 'Inspection not passed';

  @override
  String get marketSeller => 'Seller';

  @override
  String get marketDetails => 'Details';

  @override
  String get marketLeft => 'Still for sale';

  @override
  String get marketSmallestOrder => 'Smallest order';

  @override
  String get marketPlace => 'Place';

  @override
  String get marketReviews => 'What buyers say';

  @override
  String get marketMakeOffer => 'Offer a price';

  @override
  String get marketYourPrice => 'Your price per quintal (₹)';

  @override
  String get marketMessage => 'Message (optional)';

  @override
  String get marketSendOffer => 'Send offer';

  @override
  String get marketOfferSent =>
      'Offer sent. The farmer has 48 hours to answer.';

  @override
  String get marketAskSample => 'Ask for a sample';

  @override
  String get marketAskSampleQ => 'Ask for a sample?';

  @override
  String get marketAskSampleText =>
      'The farmer will see your address and phone number to send it.';

  @override
  String get marketSampleAsked => 'The farmer has received your request';

  @override
  String get marketOrderNow => 'Order';

  @override
  String get marketHowMuch => 'How much do you want?';

  @override
  String marketQuantityBetween(String low, String high) {
    return 'Between $low and $high quintals';
  }

  @override
  String get marketDeliveryAddress => 'Delivery address';

  @override
  String get marketPlaceOrder => 'Place order';

  @override
  String get marketOrderPlaced =>
      'Order placed. The farmers have 48 hours to confirm.';

  @override
  String get marketOrderHint =>
      'You pay only after the farmers have confirmed.';

  @override
  String get marketFindFarmers => 'Find farmers';

  @override
  String get marketBulkHint =>
      'We fill your order from the cheapest farmers of the region. One vehicle collects it all.';

  @override
  String marketMissing(String found, String wanted) {
    return 'Only $found of $wanted quintals are on sale here';
  }

  @override
  String get marketStateNeeded => 'Choose a state';

  @override
  String get marketCropNeeded => 'Choose a crop';

  @override
  String get marketDistrictNeeded => 'Choose a district';

  @override
  String get marketDateNeeded => 'Choose a date';

  @override
  String get marketEnterNumber => 'Enter a valid number';

  @override
  String get marketFieldNeeded => 'Please fill this in';

  @override
  String get marketReceived => 'Received';

  @override
  String get marketSent => 'Sent';

  @override
  String get marketSamples => 'Samples';

  @override
  String get marketNoOffers => 'No offers yet';

  @override
  String get marketNoSamples => 'No sample requests yet';

  @override
  String marketOfferFor(String quantity, String price) {
    return '$quantity quintals at $price';
  }

  @override
  String marketListedPrice(String price) {
    return 'Asked price $price';
  }

  @override
  String marketCounterValue(String price) {
    return 'Farmer\'s price: $price';
  }

  @override
  String get marketAccept => 'Accept';

  @override
  String get marketReject => 'Refuse';

  @override
  String get marketCounter => 'Other price';

  @override
  String get marketWithdraw => 'Take back';

  @override
  String get marketAcceptOfferQ => 'Accept this offer?';

  @override
  String marketAcceptOfferText(String quantity, String total) {
    return '$quantity quintals for $total. This becomes an order.';
  }

  @override
  String get marketOfferAccepted => 'Accepted. The order is ready for payment.';

  @override
  String get marketAnswerSent => 'Answer sent';

  @override
  String marketValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get offerPending => 'Waiting for the farmer';

  @override
  String get offerCountered => 'Waiting for the buyer';

  @override
  String get offerAccepted => 'Accepted';

  @override
  String get offerRejected => 'Refused';

  @override
  String get offerWithdrawn => 'Taken back';

  @override
  String get offerExpired => 'Expired';

  @override
  String get sampleRequested => 'Requested';

  @override
  String get sampleSent => 'Sent';

  @override
  String get sampleDeclined => 'Declined';

  @override
  String get marketSampleSentButton => 'I sent it';

  @override
  String get marketDecline => 'Decline';

  @override
  String get marketSales => 'My sales';

  @override
  String get marketPurchases => 'My purchases';

  @override
  String get marketNoOrders => 'No orders yet';

  @override
  String marketOrderNumber(String number) {
    return 'Order $number';
  }

  @override
  String get orderAwaitingFarmers => 'Farmers confirm';

  @override
  String get orderAwaitingPayment => 'Payment';

  @override
  String get orderPaymentReview => 'Payment being checked';

  @override
  String get orderPaid => 'Paid, arrange pickup';

  @override
  String get orderPickupScheduled => 'Pickup planned';

  @override
  String get orderInTransit => 'On the way';

  @override
  String get orderCompleted => 'Delivered';

  @override
  String get orderDisputed => 'Problem being checked';

  @override
  String get orderRefunded => 'Refunded';

  @override
  String get orderCancelled => 'Cancelled';

  @override
  String get itemPending => 'Waiting for the farmer';

  @override
  String get itemAccepted => 'Confirmed';

  @override
  String get itemDeclined => 'Declined';

  @override
  String get itemHandedOver => 'Handed over';

  @override
  String get itemDelivered => 'Delivered';

  @override
  String get itemCancelled => 'Cancelled';

  @override
  String get marketNextStep => 'Next step';

  @override
  String get marketDoFarmersWait =>
      'Waiting for the farmers to confirm. You pay after that.';

  @override
  String get marketDoConfirm =>
      'Do you still have this crop? Confirm so that the buyer can pay.';

  @override
  String get marketDoOthersConfirm =>
      'You have confirmed. Waiting for the other farmers.';

  @override
  String get marketDoPay =>
      'Pay the total by UPI, then enter the transaction number here.';

  @override
  String get marketDoWaitPay =>
      'Waiting for the buyer\'s payment. Keep the crop, but do not hand it over yet.';

  @override
  String get marketDoReview => 'We are checking that the payment has arrived.';

  @override
  String get marketDoPickup =>
      'Your money is held safely. Send a vehicle to collect the crop.';

  @override
  String get marketDoWaitPickup =>
      'The money is held safely. The buyer will now send a vehicle.';

  @override
  String get marketDoHandOver =>
      'Check the vehicle number, hand over the crop, then confirm here.';

  @override
  String get marketDoWaitHandOver =>
      'The vehicle collects the crop from the farmers.';

  @override
  String get marketDoReceive =>
      'Check the crop when it arrives. Confirm only when everything is right, as the farmers are paid then.';

  @override
  String get marketDoWaitReceive =>
      'On the way to the buyer. You are paid once the buyer confirms.';

  @override
  String get marketDoRate =>
      'Delivered. Rate the farmers to help other buyers.';

  @override
  String get marketDoPaidOut => 'Delivered. Your money is on its way to you.';

  @override
  String get marketDoDispute =>
      'The money stays held until the problem is solved. We will contact both sides.';

  @override
  String get marketDoCancelled =>
      'This order was cancelled. Nothing has to be paid.';

  @override
  String get marketDoRefunded => 'The buyer gets the money back.';

  @override
  String marketUntil(String date) {
    return 'Until $date';
  }

  @override
  String get marketConfirmCrop => 'Confirm';

  @override
  String get marketDeclineOrderQ => 'Decline this order?';

  @override
  String get marketDeclineOrderText =>
      'The crop goes back on sale and the buyer is told.';

  @override
  String get marketCancelOrder => 'Cancel order';

  @override
  String get marketCancelOrderQ => 'Cancel this order?';

  @override
  String get marketCancelOrderText => 'Do not cancel if you have already paid.';

  @override
  String get marketKeepOrder => 'Keep it';

  @override
  String get marketPayTo => 'Pay to';

  @override
  String get marketUpiId => 'UPI ID';

  @override
  String get marketOpenUpi => 'Open UPI app';

  @override
  String get marketUpiFailed => 'No UPI app found. Pay to the UPI ID shown.';

  @override
  String get marketNoPaymentSetup =>
      'Payments are not open yet. Please try again later.';

  @override
  String get marketReference => 'Transaction number (UTR)';

  @override
  String get marketReferenceInvalid =>
      'Enter the letters and digits only, at least 6';

  @override
  String get marketIPaid => 'I have paid';

  @override
  String get marketPaymentSent => 'Thank you. We will check the payment.';

  @override
  String marketPaymentRejected(String note) {
    return 'The payment was not found: $note';
  }

  @override
  String get marketPickup => 'Pickup';

  @override
  String get marketSchedulePickup => 'Plan pickup';

  @override
  String get marketChangePickup => 'Change pickup';

  @override
  String get marketPickupDate => 'Pickup date';

  @override
  String get marketVehicleNumber => 'Vehicle number';

  @override
  String get marketDriverName => 'Driver\'s name';

  @override
  String get marketDriverPhone => 'Driver\'s phone number';

  @override
  String get marketPhoneInvalid => 'Enter a 10-digit mobile number';

  @override
  String get marketPickupSaved => 'Pickup planned. The farmers have been told.';

  @override
  String get marketHandOver => 'Crop handed over';

  @override
  String get marketHandOverQ => 'Have you handed over the crop?';

  @override
  String marketHandOverText(String vehicle) {
    return 'Vehicle $vehicle. Confirm only after it is loaded.';
  }

  @override
  String get marketConfirmDelivery => 'Everything is right';

  @override
  String get marketConfirmDeliveryQ => 'Is everything right?';

  @override
  String get marketConfirmDeliveryText =>
      'The farmers are paid now. You cannot report a problem after this.';

  @override
  String get marketReportProblem => 'Report a problem';

  @override
  String get marketProblem => 'Problem';

  @override
  String get marketProblemWhat => 'What is wrong?';

  @override
  String get marketProblemText => 'Describe the problem';

  @override
  String get marketProblemSent =>
      'Thank you. The money is held until this is solved.';

  @override
  String get marketPhotoAdded => 'Photo added';

  @override
  String get problemQuality => 'Quality is not as promised';

  @override
  String get problemQuantity => 'Quantity is not right';

  @override
  String get problemNotDelivered => 'Not delivered';

  @override
  String get problemDamaged => 'Damaged';

  @override
  String get problemOther => 'Something else';

  @override
  String marketReportedBy(String name) {
    return 'Reported by $name';
  }

  @override
  String marketRefundValue(String amount) {
    return 'Refund: $amount';
  }

  @override
  String get marketFarmers => 'Farmers';

  @override
  String get marketYourPart => 'Your part';

  @override
  String get marketBuyer => 'Buyer';

  @override
  String get marketPayouts => 'Money to you';

  @override
  String get marketPayoutDue => 'Being sent';

  @override
  String marketPayoutPaid(String reference) {
    return 'Sent, number $reference';
  }

  @override
  String get marketAddUpi =>
      'Add your UPI ID in your market profile so that we can pay you.';

  @override
  String get marketInvoice => 'Invoice (PDF)';

  @override
  String get marketInvoiceTitle => 'Invoice';

  @override
  String get marketRate => 'Rate';

  @override
  String marketRateTitle(String name) {
    return 'How was the crop from $name?';
  }

  @override
  String marketStarsLabel(String count) {
    return '$count stars';
  }

  @override
  String get marketRated => 'Thank you for the rating';

  @override
  String get marketProfile => 'Market profile';

  @override
  String get marketProfileHint =>
      'Buyers and sellers see your name. Your phone number and address are shared only once an order is paid.';

  @override
  String get marketNameLabel => 'Name or business name';

  @override
  String get marketBuyerType => 'I buy as';

  @override
  String get marketBuyerTypeOptional => 'I buy as (optional)';

  @override
  String get buyerTrader => 'Trader';

  @override
  String get buyerMiller => 'Miller';

  @override
  String get buyerProcessor => 'Food processor';

  @override
  String get buyerRetailer => 'Shop';

  @override
  String get buyerExporter => 'Exporter';

  @override
  String get buyerCooperative => 'Cooperative or FPO';

  @override
  String get buyerConsumer => 'For my own use';

  @override
  String get marketUpiOptional => 'UPI ID for payments to you (optional)';

  @override
  String get marketUpiInvalid => 'Example: name@bank';

  @override
  String get marketProfileSaved => 'Market profile saved';

  @override
  String get marketVerification => 'Verification';

  @override
  String get verificationNone =>
      'Buyers must be verified. Farmers get a badge that buyers trust.';

  @override
  String get verificationPending => 'We are checking your document';

  @override
  String get verificationDone => 'Your account is verified';

  @override
  String verificationRejected(String note) {
    return 'Not accepted: $note';
  }

  @override
  String get marketGetVerified => 'Get verified';

  @override
  String get marketDocumentType => 'Document';

  @override
  String get marketDocumentPhoto => 'Photo of the document';

  @override
  String get marketDocumentHint =>
      'The photo is deleted as soon as it has been checked.';

  @override
  String get marketSendDocument => 'Send for checking';

  @override
  String get documentAadhaar => 'Aadhaar card';

  @override
  String get documentPan => 'PAN card';

  @override
  String get documentGst => 'GST certificate';

  @override
  String get documentTradeLicence => 'Trade licence';

  @override
  String get documentLandRecord => 'Land record';

  @override
  String get marketVerifyFirstQ => 'Get verified first';

  @override
  String get marketVerifyFirstText =>
      'Farmers sell to verified buyers only. Save your market profile and send a photo of one document.';

  @override
  String get marketNotifications => 'Notifications';

  @override
  String get marketNoNotifications => 'Nothing new';

  @override
  String get noticeVerified => 'Your account is verified. You can buy now.';

  @override
  String get noticeVerificationRejected =>
      'Your document was not accepted. Please send another one.';

  @override
  String noticeInspectionDone(String crop) {
    return '$crop: the inspection is done';
  }

  @override
  String noticeOfferReceived(String person, String amount, String crop) {
    return '$person offers $amount per quintal for your $crop';
  }

  @override
  String noticeOfferCountered(String person, String amount, String crop) {
    return '$person asks $amount per quintal for $crop';
  }

  @override
  String noticeOfferAccepted(String person, String crop, String amount) {
    return '$person accepted the offer for $crop: $amount';
  }

  @override
  String noticeOfferRejected(String person, String crop) {
    return '$person refused the offer for $crop';
  }

  @override
  String noticeSampleRequested(String person, String crop) {
    return '$person asks for a sample of your $crop';
  }

  @override
  String noticeSampleSent(String person, String crop) {
    return '$person sent the sample of $crop';
  }

  @override
  String noticeSampleDeclined(String person, String crop) {
    return '$person cannot send a sample of $crop';
  }

  @override
  String noticeOrderReceived(String person, String crop, String amount) {
    return '$person ordered your $crop for $amount. Please confirm.';
  }

  @override
  String noticeItemDeclined(String person, String crop) {
    return '$person cannot deliver the $crop you ordered';
  }

  @override
  String noticeReadyToPay(String crop, String amount) {
    return '$crop: farmers have confirmed. Please pay $amount.';
  }

  @override
  String noticeOrderCancelled(String crop) {
    return 'The order for $crop was cancelled';
  }

  @override
  String noticePaymentConfirmed(String crop, String amount) {
    return '$crop: the payment of $amount has arrived';
  }

  @override
  String noticePaymentRejected(String crop) {
    return '$crop: the payment was not found. Please check it.';
  }

  @override
  String noticePickupScheduled(String person, String crop) {
    return '$person planned the pickup of $crop';
  }

  @override
  String noticeDispatched(String crop) {
    return 'Your $crop is on the way';
  }

  @override
  String noticeDelivered(String person, String crop, String amount) {
    return '$person received the $crop. You will get $amount.';
  }

  @override
  String noticeDisputeOpened(String person, String crop) {
    return '$person reported a problem with the order for $crop';
  }

  @override
  String noticeDisputeResolved(String crop, String amount) {
    return 'The problem with $crop is solved. Refund: $amount.';
  }

  @override
  String noticePayoutSent(String amount, String crop) {
    return '$amount was sent to you for $crop';
  }

  @override
  String noticeRated(String person, String crop) {
    return '$person rated your $crop';
  }

  @override
  String get adminMarket => 'Market administration';

  @override
  String get adminWaiting => 'Waiting for you';

  @override
  String get adminVerifications => 'Verifications';

  @override
  String get adminPayments => 'Payments to check';

  @override
  String get adminPayouts => 'Payouts to send';

  @override
  String get adminDisputes => 'Problems';

  @override
  String get adminInspections => 'Inspections';

  @override
  String get adminActiveListings => 'Crops on sale';

  @override
  String get adminOpenOrders => 'Open orders';

  @override
  String get adminMoneyHeld => 'Money held';

  @override
  String get adminSales => 'Paid to farmers';

  @override
  String get adminTopCrops => 'Most sold crops';

  @override
  String get adminTopRegions => 'Most ordered from';

  @override
  String get adminMonths => 'Sales by month';

  @override
  String get adminNothing => 'Nothing waits here';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminReason => 'Reason';

  @override
  String get adminPaymentArrived => 'Money has arrived';

  @override
  String adminPaymentArrivedQ(String amount) {
    return 'Has $amount arrived?';
  }

  @override
  String adminPaymentArrivedText(String reference) {
    return 'Check the transaction number $reference in the bank account first.';
  }

  @override
  String get adminNotFound => 'Not found';

  @override
  String get adminMarkPaid => 'Mark as sent';

  @override
  String get adminNoUpi => 'No UPI ID. Please call them.';

  @override
  String get adminPayoutFarmer => 'To farmer';

  @override
  String get adminPayoutRefund => 'Refund to buyer';

  @override
  String get adminRefundAmount => 'Refund to the buyer (₹)';

  @override
  String get adminDecision => 'Decision';

  @override
  String get adminResolve => 'Save decision';

  @override
  String get adminPassed => 'Passed';

  @override
  String get adminFailed => 'Not passed';

  @override
  String get adminReport => 'Report';

  @override
  String get adminOpenOrder => 'Open order';

  @override
  String get errorOrderMoved =>
      'The order has already moved on. Please refresh.';

  @override
  String get errorPriceChanged =>
      'A price has changed. Please check the order again.';

  @override
  String get errorNotOnSale => 'This crop is no longer on sale';

  @override
  String get errorLessLeft => 'Less is left than you want to buy';

  @override
  String get errorTooSmall => 'The farmer does not sell such a small quantity';

  @override
  String get errorOpenOffer => 'You already have an open offer for this crop';

  @override
  String get errorOfferDone => 'This offer is already answered';

  @override
  String get errorOfferExpired => 'This offer has expired';

  @override
  String get errorSampleAsked => 'You already asked for a sample';

  @override
  String get errorReferenceUsed => 'This transaction number was already used';

  @override
  String get errorRefundTooLow =>
      'The refund must cover what was not handed over';

  @override
  String get errorRefundTooHigh => 'The refund cannot be more than the order';

  @override
  String get errorNoVillage => 'Please choose the village where the crop is';

  @override
  String get errorNoMoreFiles => 'No more files can be added';

  @override
  String get marketApply => 'Show';

  @override
  String get marketCheckFields => 'Please check the marked fields';

  @override
  String get marketGradeNeeded => 'Choose the quality';

  @override
  String get tabMandi => 'Mandi';

  @override
  String mandiUpdated(String date) {
    return 'Prices up to $date';
  }

  @override
  String get mandiSearch => 'Search crop';

  @override
  String get mandiFollowed => 'Favorites';

  @override
  String get mandiAll => 'All crops';

  @override
  String get mandiFollowHint => 'Tap the star on a crop to keep it here';

  @override
  String get mandiFollow => 'Add to favorites';

  @override
  String get mandiUnfollow => 'Remove from favorites';

  @override
  String get mandiNoPrices =>
      'No prices have arrived yet. Please check again later.';

  @override
  String get mandiNoneHere =>
      'No recent prices in this region. Choose a larger one.';

  @override
  String get mandiNotFound => 'No crop with this name';

  @override
  String mandiMarketsValue(String count) {
    return 'Markets: $count';
  }

  @override
  String get mandiAverage => 'Average price';

  @override
  String get mandiPerQuintal => '₹ per quintal';

  @override
  String mandiUp(String amount) {
    return 'Up $amount';
  }

  @override
  String mandiDown(String amount) {
    return 'Down $amount';
  }

  @override
  String get mandiSame => 'No change';

  @override
  String get mandiSupport => 'Support price (MSP)';

  @override
  String mandiBelowSupport(String amount) {
    return 'Average is $amount below the support price';
  }

  @override
  String get mandiTrend => 'Price trend';

  @override
  String get mandiTrendFew =>
      'The trend appears after prices of two days have arrived';

  @override
  String mandiDaysValue(String days) {
    return '$days days';
  }

  @override
  String get mandiMarkets => 'Markets, best price first';

  @override
  String mandiRange(String low, String high) {
    return '$low to $high';
  }

  @override
  String get mandiAllMarkets => 'All markets';

  @override
  String get mandiSell => 'Sell in E-Market';

  @override
  String get mandiSource => 'Source: AGMARKNET, data.gov.in';

  @override
  String marketBasisMandi(String count) {
    return 'From $count mandis';
  }

  @override
  String get tabLoansShort => 'Loans';

  @override
  String get inspectorTab => 'Inspections';

  @override
  String get inspectorHint =>
      'Visit the farmer, check the crop and save the result';

  @override
  String get inspectorNothing => 'No crop is waiting for an inspection';

  @override
  String get errorOwnInspection => 'You cannot inspect your own crop';

  @override
  String get inspectorWaiting => 'To inspect';

  @override
  String get inspectorDone => 'Inspected';

  @override
  String get inspectorDoneNone => 'No inspections here yet';

  @override
  String get inspectorName => 'Inspector';

  @override
  String get mandiMovers => 'Biggest changes';

  @override
  String mandiEvery(String count) {
    return 'All $count';
  }

  @override
  String mandiRising(String count) {
    return 'Rising $count';
  }

  @override
  String mandiFalling(String count) {
    return 'Falling $count';
  }

  @override
  String mandiPerKg(String amount) {
    return '$amount per kg';
  }

  @override
  String get mandiLowest => 'Lowest';

  @override
  String get mandiHighest => 'Highest';

  @override
  String get mandiBest => 'Best price';

  @override
  String get mandiMine => 'My crops';

  @override
  String mandiSown(String year) {
    return 'Sown in $year';
  }

  @override
  String mandiNoneSown(String year) {
    return 'Add the crops you have sown in $year to see their prices here';
  }

  @override
  String get mandiCropNoPrice => 'No recent price in this region';

  @override
  String get askTitle => 'Ask Agrivo';

  @override
  String get askHello => 'Ask about your own farm records';

  @override
  String get askHow =>
      'The AI only works out what you are asking. The amounts come straight from your records.';

  @override
  String get askHint => 'Type your question';

  @override
  String get askSend => 'Send';

  @override
  String get askThinking => 'Looking in your records…';

  @override
  String get askSlow => 'The first question can take a minute';

  @override
  String get askNotReady =>
      'Typed questions are not available right now. You can still tap a question.';

  @override
  String get askBusy =>
      'Many farmers are asking right now. Please try again in a moment.';

  @override
  String get askSummary => 'How is my farm doing?';

  @override
  String get askProfit => 'What is my profit?';

  @override
  String get askCrops => 'Which crop is best?';

  @override
  String get askUnpaid => 'Whom do I still have to pay?';

  @override
  String get askLoansTaken => 'What do I have to repay?';

  @override
  String get askLoansGiven => 'Who has to pay me back?';

  @override
  String get askSown => 'What have I sown?';

  @override
  String get askCompare => 'Compare with earlier years';

  @override
  String get askSaySummary => 'Your farm at a glance';

  @override
  String askSayProfit(String amount) {
    return 'You made a profit of $amount';
  }

  @override
  String askSayLoss(String amount) {
    return 'You made a loss of $amount';
  }

  @override
  String get askSayEven => 'No profit and no loss';

  @override
  String askSaySpent(String amount) {
    return 'You spent $amount';
  }

  @override
  String askSayEarned(String amount) {
    return 'You earned $amount';
  }

  @override
  String askSayBest(String crop) {
    return 'Best crop: $crop';
  }

  @override
  String get askSayNoMoney => 'No spending or earnings recorded';

  @override
  String askSayUnpaid(String amount) {
    return 'You still have to pay $amount';
  }

  @override
  String get askSayAllPaid => 'Everything is paid';

  @override
  String askSayOwed(String amount) {
    return 'You have to repay $amount';
  }

  @override
  String get askSayNoneOwed => 'You have no loan to repay';

  @override
  String askSayLent(String amount) {
    return 'You will get back $amount';
  }

  @override
  String get askSayNoneLent => 'Nobody has to pay you back';

  @override
  String askSaySown(String count) {
    return 'Crops you have sown: $count';
  }

  @override
  String get askSayNoneSown => 'No sown crops recorded';

  @override
  String get askSayYears => 'Your last years';

  @override
  String askSayMissing(String crop) {
    return 'You have no records for $crop';
  }

  @override
  String get askSayOther =>
      'I can only answer about your own records: profit, spending, crops, payments and loans. Tap a question below.';

  @override
  String get askSpent => 'Spent';

  @override
  String get askStillToPay => 'Still to pay';

  @override
  String get askToRepay => 'You have to repay';

  @override
  String get askToGetBack => 'You will get back';

  @override
  String askOfInterest(String amount) {
    return '$amount of it is interest';
  }

  @override
  String get askAllYears => 'All years';

  @override
  String get askWithInterest => 'With interest until today';
}

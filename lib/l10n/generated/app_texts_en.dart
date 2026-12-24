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
  String get newToApp => 'New to FarmAbook?';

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
      'Allow notifications for FarmAbook in your phone settings';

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
  String get howAppWorks => 'How FarmAbook works';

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
    return 'FarmAbook statement, $year';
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
  String get unlockApp => 'Unlock FarmAbook';

  @override
  String get noScreenLock =>
      'This phone has no screen lock. Set one up, or log out and log in again.';

  @override
  String get appLocked => 'FarmAbook is locked';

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
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_texts.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppTextsTe extends AppTexts {
  AppTextsTe([String locale = 'te']) : super(locale);

  @override
  String get cancel => 'వద్దు';

  @override
  String get close => 'మూసివేయండి';

  @override
  String get clear => 'తీసివేయండి';

  @override
  String get edit => 'మార్చండి';

  @override
  String get save => 'సేవ్ చేయండి';

  @override
  String get remove => 'తీసివేయండి';

  @override
  String get search => 'వెతకండి';

  @override
  String get nothingFound => 'ఏమీ దొరకలేదు';

  @override
  String get tryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get loading => 'లోడ్ అవుతోంది…';

  @override
  String get pleaseWait => 'దయచేసి వేచి ఉండండి';

  @override
  String acresValue(String value) {
    return '$value ఎకరాలు';
  }

  @override
  String get errorUnknown => 'ఏదో తప్పు జరిగింది. మళ్లీ ప్రయత్నించండి.';

  @override
  String errorStatus(Object code) {
    return 'ఏదో తప్పు జరిగింది ($code)';
  }

  @override
  String errorTapToRetry(String error) {
    return '$error. మళ్లీ ప్రయత్నించడానికి నొక్కండి.';
  }

  @override
  String get errorSessionExpired =>
      'మీ లాగిన్ గడువు ముగిసింది. మళ్లీ లాగిన్ అవ్వండి.';

  @override
  String get errorTimeout => 'సర్వర్ నుండి సమాధానం రావడం ఆలస్యమైంది';

  @override
  String get errorNoConnection => 'సర్వర్‌కు కనెక్ట్ కాలేకపోయాం';

  @override
  String get errorInvalidResponse => 'సర్వర్ నుండి సరైన సమాధానం రాలేదు';

  @override
  String get errorProfileIncomplete => 'ముందుగా మీ రైతు వివరాలు పూర్తి చేయండి';

  @override
  String get errorAccessDenied => 'దీన్ని చూడటానికి మీకు అనుమతి లేదు';

  @override
  String get errorWrongLogin => 'మొబైల్ నంబర్ లేదా పాస్‌వర్డ్ తప్పు';

  @override
  String get errorAccountDisabled => 'ఈ ఖాతా నిలిపివేయబడింది';

  @override
  String get errorAccountLocked =>
      'చాలాసార్లు తప్పుగా ప్రయత్నించారు. కొంతసేపటి తర్వాత ప్రయత్నించండి.';

  @override
  String get errorTooManyWrong =>
      'చాలాసార్లు తప్పుగా ప్రయత్నించారు. కొంతసేపటి తర్వాత ప్రయత్నించండి.';

  @override
  String get errorWrongPassword => 'ఇది మీ ప్రస్తుత పాస్‌వర్డ్ కాదు';

  @override
  String get errorPhoneTaken => 'ఈ మొబైల్ నంబర్ ఇప్పటికే నమోదైంది';

  @override
  String get errorEmailTaken => 'ఈ ఇమెయిల్ ఇప్పటికే నమోదైంది';

  @override
  String get errorAadhaarTaken => 'ఈ ఆధార్ నంబర్ ఇప్పటికే నమోదైంది';

  @override
  String get errorPhotoType => 'JPEG లేదా PNG ఫోటోను ఎంచుకోండి';

  @override
  String get errorPhotoTooLarge => 'ఫోటో సైజు చాలా పెద్దది';

  @override
  String get errorSaveDetails => 'మీ వివరాలు సేవ్ కాలేదు';

  @override
  String get tagline => 'తెలివైన సాగు.\nమంచి లాభాలు.';

  @override
  String get tabDashboard => 'డాష్‌బోర్డ్';

  @override
  String get tabLoans => 'అప్పులు';

  @override
  String get tabTractor => 'ట్రాక్టర్';

  @override
  String get profile => 'ప్రొఫైల్';

  @override
  String get language => 'భాష';

  @override
  String get chooseLanguage => 'భాషను ఎంచుకోండి';

  @override
  String get welcomeBack => 'స్వాగతం';

  @override
  String get signInSubtitle => 'మీ వ్యవసాయ లెక్కల కోసం లాగిన్ అవ్వండి.';

  @override
  String get signIn => 'లాగిన్';

  @override
  String get password => 'పాస్‌వర్డ్';

  @override
  String get enterPassword => 'మీ పాస్‌వర్డ్ ఇవ్వండి';

  @override
  String get showPassword => 'పాస్‌వర్డ్ చూపించు';

  @override
  String get hidePassword => 'పాస్‌వర్డ్ దాచు';

  @override
  String get forgotPassword => 'పాస్‌వర్డ్ మర్చిపోయారా?';

  @override
  String get forgotPasswordTitle => 'పాస్‌వర్డ్ మర్చిపోయారా?';

  @override
  String get forgotPasswordText =>
      'పాస్‌వర్డ్ మార్చుకునే సౌకర్యం యాప్‌లో ఇంకా లేదు.';

  @override
  String get newToApp => 'FarmAbook కు కొత్తవారా?';

  @override
  String get createAccount => 'ఖాతా తెరవండి';

  @override
  String get accountCreated =>
      'ఖాతా తయారైంది. లాగిన్ అవ్వడానికి మీ పాస్‌వర్డ్ ఇవ్వండి.';

  @override
  String get mobileNumber => 'మొబైల్ నంబర్';

  @override
  String get enterMobile => 'మీ మొబైల్ నంబర్ ఇవ్వండి';

  @override
  String get enterTenDigits => 'మొత్తం 10 అంకెలు ఇవ్వండి';

  @override
  String get enterIndianMobile => 'సరైన భారతీయ మొబైల్ నంబర్ ఇవ్వండి';

  @override
  String get strengthTooShort => 'చిన్నది';

  @override
  String get strengthWeak => 'బలహీనం';

  @override
  String get strengthGood => 'బాగుంది';

  @override
  String get strengthStrong => 'బలమైనది';

  @override
  String get createYourAccount => 'మీ ఖాతా తెరవండి';

  @override
  String get registerSubtitle => 'మీ మొబైల్ నంబర్‌తో లాగిన్ అవుతారు.';

  @override
  String get fullName => 'పూర్తి పేరు';

  @override
  String get enterFullName => 'మీ పూర్తి పేరు ఇవ్వండి';

  @override
  String get email => 'ఇమెయిల్';

  @override
  String get enterEmail => 'సరైన ఇమెయిల్ ఇవ్వండి';

  @override
  String get continueLabel => 'కొనసాగించండి';

  @override
  String get haveAccount => 'ఇప్పటికే ఖాతా ఉందా?';

  @override
  String get role => 'పాత్ర';

  @override
  String get roleFarmer => 'రైతు';

  @override
  String get selectRole => 'పాత్రను ఎంచుకోండి';

  @override
  String get loadingRoles => 'పాత్రలు లోడ్ అవుతున్నాయి…';

  @override
  String get tapToTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get rolesFailed => 'పాత్రలు లోడ్ కాలేదు';

  @override
  String get setPassword => 'పాస్‌వర్డ్ పెట్టుకోండి';

  @override
  String setPasswordFor(String phone) {
    return '+91 $phone నంబర్ ఖాతా కోసం.';
  }

  @override
  String get passwordMin => 'పాస్‌వర్డ్‌లో కనీసం 8 అక్షరాలు ఉండాలి';

  @override
  String get confirmPassword => 'పాస్‌వర్డ్ మళ్లీ ఇవ్వండి';

  @override
  String get passwordsDoNotMatch => 'పాస్‌వర్డ్‌లు ఒకేలా లేవు';

  @override
  String get acceptTerms =>
      'సేవా నిబంధనలు, గోప్యతా విధానానికి నేను అంగీకరిస్తున్నాను';

  @override
  String get acceptTermsFirst => 'కొనసాగించడానికి నిబంధనలను అంగీకరించండి';

  @override
  String stepOf(Object step, Object total) {
    return 'దశ $step / $total';
  }

  @override
  String hiName(String name) {
    return 'నమస్తే $name,';
  }

  @override
  String get finishProfile => 'మీ ప్రొఫైల్‌ను పూర్తి చేద్దాం';

  @override
  String get farmerDetails => 'రైతు వివరాలు';

  @override
  String get farmerDetailsHint =>
      'ఈ వివరాలు మీ పొలానికి తగిన సూచనలు ఇవ్వడానికి ఉపయోగపడతాయి.';

  @override
  String get fullNameTitle => 'పూర్తి పేరు';

  @override
  String get exampleName => 'ఉదా. రమేష్ కుమార్';

  @override
  String get pleaseEnterName => 'మీ పేరు ఇవ్వండి';

  @override
  String get dateOfBirthTitle => 'పుట్టిన తేదీ';

  @override
  String get aadhaarTitle => 'ఆధార్ నంబర్';

  @override
  String get aadhaarHint => '12 అంకెల ఆధార్ నంబర్';

  @override
  String get pleaseEnterAadhaar => 'మీ ఆధార్ నంబర్ ఇవ్వండి';

  @override
  String get aadhaarDigits => 'ఆధార్ నంబర్‌లో 12 అంకెలు ఉండాలి';

  @override
  String get farmSizeTitle => 'పొలం విస్తీర్ణం (ఎకరాల్లో)';

  @override
  String get exampleFarmSize => 'ఉదా. 2.5';

  @override
  String get pleaseEnterFarmSize => 'మీ పొలం విస్తీర్ణం ఇవ్వండి';

  @override
  String get validFarmSize => 'సరైన విస్తీర్ణం ఇవ్వండి';

  @override
  String get pincodeHint => '6 అంకెల పిన్‌కోడ్';

  @override
  String get pleaseEnterPincode => 'మీ పిన్‌కోడ్ ఇవ్వండి';

  @override
  String get pincodeDigits => 'పిన్‌కోడ్‌లో 6 అంకెలు ఉండాలి';

  @override
  String get location => 'ప్రాంతం';

  @override
  String get selectDateOfBirth => 'పుట్టిన తేదీని ఎంచుకోండి';

  @override
  String get selectGender => 'లింగాన్ని ఎంచుకోండి';

  @override
  String get needDateOfBirth => 'మీ పుట్టిన తేదీని ఎంచుకోండి';

  @override
  String get needGender => 'మీ లింగాన్ని ఎంచుకోండి';

  @override
  String get needVillage => 'మీ గ్రామాన్ని ఎంచుకోండి';

  @override
  String get saveAndContinue => 'సేవ్ చేసి కొనసాగించండి';

  @override
  String get genderMale => 'పురుషుడు';

  @override
  String get genderFemale => 'స్త్రీ';

  @override
  String get genderOther => 'ఇతరులు';

  @override
  String get state => 'రాష్ట్రం';

  @override
  String get district => 'జిల్లా';

  @override
  String get subDistrict => 'మండలం';

  @override
  String get village => 'గ్రామం';

  @override
  String get selectState => 'రాష్ట్రాన్ని ఎంచుకోండి';

  @override
  String get selectDistrict => 'జిల్లాను ఎంచుకోండి';

  @override
  String get selectSubDistrict => 'మండలాన్ని ఎంచుకోండి';

  @override
  String get selectVillage => 'గ్రామాన్ని ఎంచుకోండి';

  @override
  String get selectStateFirst => 'ముందుగా రాష్ట్రాన్ని ఎంచుకోండి';

  @override
  String get selectDistrictFirst => 'ముందుగా జిల్లాను ఎంచుకోండి';

  @override
  String get selectSubDistrictFirst => 'ముందుగా మండలాన్ని ఎంచుకోండి';

  @override
  String get couldNotLoadRetry =>
      'లోడ్ కాలేదు · మళ్లీ ప్రయత్నించడానికి నొక్కండి';

  @override
  String get noOptions => 'ఎంచుకోవడానికి ఏమీ లేవు';

  @override
  String get myLand => 'నా భూమి';

  @override
  String get addLand => 'భూమిని జోడించండి';

  @override
  String get saveLand => 'భూమిని సేవ్ చేయండి';

  @override
  String get noLand => 'ఇంకా భూమి జోడించలేదు.';

  @override
  String get removeLand => 'భూమిని తీసివేయండి';

  @override
  String get removeLandTitle => 'ఈ భూమిని తీసివేయాలా?';

  @override
  String removeLandText(String land) {
    return '$land మీ భూముల జాబితా నుండి తీసివేయబడుతుంది. దానిపై నమోదు చేసిన పంటలు మీ పంటల జాబితాలోనే ఉంటాయి.';
  }

  @override
  String get landRemoved => 'భూమి తీసివేయబడింది';

  @override
  String get pleaseSelectVillage => 'గ్రామాన్ని ఎంచుకోండి';

  @override
  String get area => 'విస్తీర్ణం';

  @override
  String get enterArea => 'విస్తీర్ణం ఇవ్వండి, కనీసం 0.01';

  @override
  String get areaTooLarge => 'ఈ విస్తీర్ణం చాలా ఎక్కువ';

  @override
  String get unit => 'కొలత';

  @override
  String get surveyOptional => 'సర్వే నంబర్ (ఐచ్ఛికం)';

  @override
  String get ownershipOptional => 'యాజమాన్యం (ఐచ్ఛికం)';

  @override
  String get sizeUnknown => 'ఎకరాల విస్తీర్ణం తెలియదు';

  @override
  String get unknownVillage => 'గ్రామం తెలియదు';

  @override
  String surveyTitle(String village, String number) {
    return '$village · సర్వే $number';
  }

  @override
  String get unitAcre => 'ఎకరాలు';

  @override
  String get unitHectare => 'హెక్టార్లు';

  @override
  String get unitGuntha => 'గుంటలు';

  @override
  String get unitBigha => 'బిఘా';

  @override
  String get unitKanal => 'కనాల్';

  @override
  String get unitMarla => 'మర్లా';

  @override
  String get unitCent => 'సెంట్లు';

  @override
  String get unitSquareFeet => 'చదరపు అడుగులు';

  @override
  String get unitSquareMeter => 'చదరపు మీటర్లు';

  @override
  String get ownOwned => 'సొంతం';

  @override
  String get ownLeased => 'కౌలు';

  @override
  String get ownSharecropped => 'పాలు సాగు';

  @override
  String get ownSharedFamily => 'ఉమ్మడి కుటుంబ భూమి';

  @override
  String get ownGovernment => 'ప్రభుత్వం కేటాయించినది';

  @override
  String get ownDisputed => 'వివాదంలో ఉంది';

  @override
  String get logOutTitle => 'లాగౌట్ అవ్వాలా?';

  @override
  String get logOutText =>
      'మీ రికార్డులు అలాగే ఉంటాయి. ఎప్పుడైనా మళ్లీ లాగిన్ అవ్వవచ్చు.';

  @override
  String get logOut => 'లాగౌట్';

  @override
  String get lockTurnOn => 'యాప్ లాక్ ఆన్ చేయండి';

  @override
  String get lockTurnOff => 'యాప్ లాక్ ఆఫ్ చేయండి';

  @override
  String get setScreenLock => 'ముందుగా మీ ఫోన్‌లో స్క్రీన్ లాక్ పెట్టుకోండి';

  @override
  String get allowNotifications =>
      'మీ ఫోన్ సెట్టింగ్‌లలో FarmAbook కు నోటిఫికేషన్లు అనుమతించండి';

  @override
  String get remindersFailed => 'ఇక్కడ రిమైండర్లు పని చేయవు';

  @override
  String get openAppOn => 'యాప్ తెరిచే పేజీ';

  @override
  String get reportsAndRecords => 'రిపోర్టులు, రికార్డులు';

  @override
  String get reports => 'రిపోర్టులు';

  @override
  String get reportsHint => 'చూడటానికి, పంపడానికి వార్షిక లెక్క';

  @override
  String get tractorClients => 'ట్రాక్టర్ కస్టమర్లు';

  @override
  String get tractorClientsHint => 'చేసిన పని, రావాల్సిన డబ్బు';

  @override
  String get interestCalculator => 'వడ్డీ లెక్క';

  @override
  String get accountAndSecurity => 'ఖాతా, భద్రత';

  @override
  String get personalDetails => 'వ్యక్తిగత వివరాలు';

  @override
  String get personalDetailsFarmer => 'పేరు, ఇమెయిల్, చిరునామా, పొలం';

  @override
  String get personalDetailsOther => 'పేరు, ఇమెయిల్';

  @override
  String get changePassword => 'పాస్‌వర్డ్ మార్చండి';

  @override
  String get appLock => 'యాప్ లాక్';

  @override
  String get appLockHint => 'వేలిముద్ర లేదా ఫోన్ పిన్‌తో తెరవండి';

  @override
  String get reminders => 'రిమైండర్లు';

  @override
  String get loans => 'అప్పులు';

  @override
  String get loanRemindersHint => 'అప్పు గడువుకు వారం ముందు, గడువు రోజున';

  @override
  String get tractorJobs => 'ట్రాక్టర్ పనులు';

  @override
  String get jobRemindersHint => 'పని మొదలయ్యే గంట ముందు';

  @override
  String get settings => 'సెట్టింగ్‌లు';

  @override
  String get help => 'సహాయం';

  @override
  String get howAppWorks => 'యాప్ ఎలా పని చేస్తుంది';

  @override
  String get about => 'యాప్ గురించి';

  @override
  String versionLabel(String version) {
    return 'వెర్షన్ $version';
  }

  @override
  String get closeAccount => 'ఖాతా మూసివేయండి';

  @override
  String get yourParcels => 'మీ భూములు';

  @override
  String landSummary(int count, String acres) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count భూములు',
      one: '1 భూమి',
    );
    return '$_temp0, $acres ఎకరాలు';
  }

  @override
  String get completeProfile => 'మీ ప్రొఫైల్ పూర్తి చేయండి';

  @override
  String addYour(String details) {
    return 'ఇవి జోడించండి: $details';
  }

  @override
  String get missingDateOfBirth => 'పుట్టిన తేదీ';

  @override
  String get missingGender => 'లింగం';

  @override
  String get missingAadhaar => 'ఆధార్';

  @override
  String get missingFarmSize => 'పొలం విస్తీర్ణం';

  @override
  String get missingVillage => 'గ్రామం';

  @override
  String get missingPincode => 'పిన్‌కోడ్';

  @override
  String get theme => 'రంగుల థీమ్';

  @override
  String get themeDark => 'డార్క్';

  @override
  String get themeLight => 'లైట్';

  @override
  String get themeAuto => 'ఆటో';

  @override
  String get themeAutoHint => 'మీ ఫోన్ సెట్టింగ్ ప్రకారం మారుతుంది';

  @override
  String profitInYear(String year) {
    return '$year లాభం';
  }

  @override
  String get showAmounts => 'మొత్తాలు చూపించు';

  @override
  String get hideAmounts => 'మొత్తాలు దాచు';

  @override
  String get income => 'ఆదాయం';

  @override
  String get spending => 'ఖర్చు';

  @override
  String get youLent => 'మీరు ఇచ్చింది';

  @override
  String get youOwe => 'మీరు కట్టాల్సింది';

  @override
  String get returns => 'రాబడి';

  @override
  String get investment => 'పెట్టుబడి';

  @override
  String get expenses => 'ఖర్చులు';

  @override
  String get profit => 'లాభం';

  @override
  String get loss => 'నష్టం';

  @override
  String get totalProfit => 'మొత్తం లాభం';

  @override
  String get totalLoss => 'మొత్తం నష్టం';

  @override
  String get crops => 'పంటలు';

  @override
  String nothingRecorded(String year) {
    return '$yearలో ఏమీ నమోదు కాలేదు';
  }

  @override
  String incomeAndSpending(String income, String spending) {
    return 'ఆదాయం $income, ఖర్చు $spending';
  }

  @override
  String get openLoansToday => 'ఈరోజుకు ఉన్న అప్పులు';

  @override
  String get openLoansNote =>
      'ఏ సంవత్సరం ఎంచుకున్నా, ఈరోజు వరకు వడ్డీతో కలిపి.';

  @override
  String get lastFiveYears => 'గత ఐదేళ్ల పంటలు';

  @override
  String get selectYear => 'సంవత్సరాన్ని ఎంచుకోండి';

  @override
  String get shareStatement => 'లెక్క పంపండి';

  @override
  String get shareAsPdf => 'PDF గా పంపండి';

  @override
  String get sendOnWhatsApp => 'WhatsApp లో పంపండి';

  @override
  String get copyText => 'టెక్స్ట్ కాపీ చేయండి';

  @override
  String get pdfFailed => 'PDF తయారు కాలేదు';

  @override
  String get statementCopied => 'లెక్క కాపీ అయింది';

  @override
  String get whatsAppFailed => 'WhatsApp తెరవలేకపోయాం';

  @override
  String statementTitle(String year) {
    return 'FarmAbook లెక్క, $year';
  }

  @override
  String get statementPeriod => 'వార్షిక లెక్క, ఏప్రిల్ నుండి మార్చి';

  @override
  String madeOn(String date) {
    return 'తయారు చేసిన తేదీ $date';
  }

  @override
  String get summary => 'సారాంశం';

  @override
  String openLoansOn(String date) {
    return '$date నాటికి ఉన్న అప్పులు, వడ్డీతో';
  }

  @override
  String labelValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get account => 'ఖాతా';

  @override
  String get name => 'పేరు';

  @override
  String get dateOfBirth => 'పుట్టిన తేదీ';

  @override
  String get gender => 'లింగం';

  @override
  String get aadhaarNumber => 'ఆధార్ నంబర్';

  @override
  String get farmSize => 'పొలం విస్తీర్ణం';

  @override
  String get address => 'చిరునామా';

  @override
  String get pincode => 'పిన్‌కోడ్';

  @override
  String get notAdded => 'జోడించలేదు';

  @override
  String get detailsSaved => 'వివరాలు సేవ్ అయ్యాయి';

  @override
  String get editDetails => 'వివరాలు మార్చండి';

  @override
  String get pleaseEnterEmail => 'సరైన ఇమెయిల్ ఇవ్వండి';

  @override
  String mobileIsLogin(String phone) {
    return 'మీ మొబైల్ నంబర్ $phone తోనే లాగిన్ అవుతారు. దాన్ని ఇక్కడ మార్చలేరు.';
  }

  @override
  String get newAadhaar => 'కొత్త ఆధార్ నంబర్ (ఐచ్ఛికం)';

  @override
  String savedValue(String value) {
    return 'సేవ్ చేసినది: $value';
  }

  @override
  String get farmSizeInAcres => 'పొలం విస్తీర్ణం (ఎకరాల్లో)';

  @override
  String get farmSizeNote =>
      'నా భూమిలో కొత్త భూమిని జోడిస్తే, మీ భూముల మొత్తమే పొలం విస్తీర్ణంగా మారుతుంది.';

  @override
  String mustBeDigits(Object count) {
    return '$count అంకెలు ఉండాలి';
  }

  @override
  String get profilePhoto => 'ప్రొఫైల్ ఫోటో';

  @override
  String get photoGallery => 'గ్యాలరీ నుండి ఎంచుకోండి';

  @override
  String get photoCamera => 'ఫోటో తీయండి';

  @override
  String get photoRemove => 'ఫోటో తీసివేయండి';

  @override
  String get photoOpenFailed => 'కెమెరా లేదా గ్యాలరీ తెరవలేకపోయాం';

  @override
  String get photoChange => 'ఫోటో మార్చండి';

  @override
  String get saving => 'సేవ్ అవుతోంది…';

  @override
  String get passwordChanged => 'పాస్‌వర్డ్ మారింది';

  @override
  String get currentPassword => 'ప్రస్తుత పాస్‌వర్డ్';

  @override
  String get enterCurrentPassword => 'మీ ప్రస్తుత పాస్‌వర్డ్ ఇవ్వండి';

  @override
  String get newPassword => 'కొత్త పాస్‌వర్డ్';

  @override
  String get useAtLeast8 => 'కనీసం 8 అక్షరాలు ఉండాలి';

  @override
  String get useAtMost72 => '72 అక్షరాలకు మించకూడదు';

  @override
  String get passwordNotNew => 'ఇప్పుడు వాడని పాస్‌వర్డ్ ఎంచుకోండి';

  @override
  String get repeatPassword => 'కొత్త పాస్‌వర్డ్ మళ్లీ ఇవ్వండి';

  @override
  String get passwordsDiffer => 'పాస్‌వర్డ్‌లు ఒకేలా లేవు';

  @override
  String get showPasswords => 'పాస్‌వర్డ్‌లు చూపించు';

  @override
  String get closeAccountTitle => 'మీ ఖాతా మూసివేయాలా?';

  @override
  String get closeAccountText => 'మీరు లాగౌట్ అవుతారు, మళ్లీ లాగిన్ అవ్వలేరు.';

  @override
  String get whatHappens => 'ఏం జరుగుతుంది';

  @override
  String get closeNoLogin => 'మీరు ఇక లాగిన్ అవ్వలేరు.';

  @override
  String get closeRecordsKept => 'మీ రికార్డులు అలాగే ఉంటాయి, తొలగించబడవు.';

  @override
  String get closeNumberKept =>
      'మీ మొబైల్ నంబర్, ఇమెయిల్ అలాగే నమోదై ఉంటాయి. వాటితో మళ్లీ ఖాతా తెరవలేరు.';

  @override
  String get closeNoReopen => 'ఖాతాను మీరే మళ్లీ తెరవలేరు.';

  @override
  String get confirmWithPassword => 'నిర్ధారించడానికి మీ పాస్‌వర్డ్ ఇవ్వండి';

  @override
  String get yourPassword => 'మీ పాస్‌వర్డ్';

  @override
  String get closing => 'మూసివేస్తోంది…';

  @override
  String get unlockApp => 'FarmAbook అన్‌లాక్ చేయండి';

  @override
  String get noScreenLock =>
      'ఈ ఫోన్‌లో స్క్రీన్ లాక్ లేదు. దాన్ని పెట్టుకోండి, లేదా లాగౌట్ చేసి మళ్లీ లాగిన్ అవ్వండి.';

  @override
  String get appLocked => 'FarmAbook లాక్ అయింది';

  @override
  String get unlock => 'అన్‌లాక్ చేయండి';

  @override
  String get loanInWeek => 'అప్పు గడువుకు ఇంకా వారం';

  @override
  String get loanToday => 'ఈరోజు అప్పు గడువు';

  @override
  String lentMaturesOn(String name, String date) {
    return '$name కు మీరు ఇచ్చిన అప్పు గడువు $date';
  }

  @override
  String owedMaturesOn(String name, String date) {
    return '$name దగ్గర మీరు తీసుకున్న అప్పు గడువు $date';
  }

  @override
  String lentMaturesToday(String name) {
    return '$name కు మీరు ఇచ్చిన అప్పు గడువు ఈరోజు';
  }

  @override
  String owedMaturesToday(String name) {
    return '$name దగ్గర మీరు తీసుకున్న అప్పు గడువు ఈరోజు';
  }

  @override
  String get jobInHour => 'గంటలో ట్రాక్టర్ పని';

  @override
  String jobAt(String job, String client, String time) {
    return '$client కోసం $job, $time కు';
  }

  @override
  String get remindersChannelHint => 'అప్పుల గడువులు, ట్రాక్టర్ పనులు';

  @override
  String get couldNotOpen => 'దీన్ని తెరవలేకపోయాం';

  @override
  String get contactUs => 'మమ్మల్ని సంప్రదించండి';

  @override
  String get call => 'కాల్ చేయండి';

  @override
  String get questions => 'ప్రశ్నలు';

  @override
  String get aboutText =>
      'పంటలు, అప్పులు, ట్రాక్టర్ పనులు ఒకే లెక్కల పుస్తకంలో.';

  @override
  String get licences => 'ఓపెన్ సోర్స్ లైసెన్సులు';

  @override
  String get helpYearQ => 'సంవత్సరంలో ఏ నెలలు ఉంటాయి?';

  @override
  String get helpYearA =>
      'సంవత్సరం ఏప్రిల్ నుండి మార్చి వరకు ఉంటుంది. 2026-27 అంటే ఏప్రిల్ 2026 నుండి మార్చి 2027 వరకు. పంటలు, ట్రాక్టర్, రిపోర్టులు అన్నీ ఇదే సంవత్సరాన్ని వాడతాయి.';

  @override
  String get helpProfitQ => 'నా లాభాన్ని ఎలా లెక్కిస్తారు?';

  @override
  String get helpProfitA =>
      'పంటల రాబడి, ట్రాక్టర్ రాబడి కలిపి, అందులో నుండి పంట పెట్టుబడులు, ట్రాక్టర్ ఖర్చులు తీసివేస్తాం. అప్పులు లాభంలో కలపము, విడిగా చూపిస్తాం.';

  @override
  String get helpCropQ => 'పంటను ఎలా నమోదు చేయాలి?';

  @override
  String get helpCropA =>
      'ప్రొఫైల్, నా భూమిలో మీ భూమిని జోడించండి. తర్వాత డాష్‌బోర్డ్, పంటలు తెరిచి ఆ భూమిపై పంటను జోడించండి. పెట్టుబడులు, రాబడి ఆ పంటకే జోడించాలి.';

  @override
  String get helpClientQ => 'ట్రాక్టర్ పనిని కస్టమర్ బాకీలో ఎలా కలపాలి?';

  @override
  String get helpClientA =>
      'రాబడి జోడించేటప్పుడు సేవ్ చేసిన కస్టమర్‌ను ఎంచుకోండి. పేరు మాత్రమే టైప్ చేస్తే అది మీ రాబడిలో కనిపిస్తుంది, కానీ కస్టమర్ బాకీలో కలవదు.';

  @override
  String get helpJobQ => 'ట్రాక్టర్ పని అంటే ఏమిటి?';

  @override
  String get helpJobA =>
      'తర్వాత చేయడానికి అనుకున్న పని. ట్రాక్టర్ పేజీలో గడియారం బటన్ నొక్కి పనులను జోడించండి, మొదలుపెట్టండి, ముగించండి. సంపాదించిన డబ్బు నమోదు చేయడానికి రాబడిని కూడా జోడించండి.';

  @override
  String get helpShareQ => 'నా లెక్కలను ఎలా పంపాలి?';

  @override
  String get helpShareA =>
      'ప్రొఫైల్, రిపోర్టులు తెరిచి, సంవత్సరం ఎంచుకుని, లెక్క పంపండి నొక్కండి. PDF గా లేదా WhatsApp లో పంపవచ్చు, టెక్స్ట్ కాపీ కూడా చేయవచ్చు.';

  @override
  String errorWithRetry(String error) {
    return '$error · మళ్లీ ప్రయత్నించడానికి నొక్కండి';
  }

  @override
  String get noData => 'చూపించడానికి ఏమీ లేదు';

  @override
  String get noDataHint => 'వివరాలు వచ్చాక ఇక్కడ కనిపిస్తాయి.';

  @override
  String get year => 'సంవత్సరం';

  @override
  String get date => 'తేదీ';

  @override
  String get all => 'అన్నీ';

  @override
  String get total => 'మొత్తం';

  @override
  String get paid => 'చెల్లించారు';

  @override
  String get unpaid => 'చెల్లించాలి';

  @override
  String amountUnpaid(String amount) {
    return '$amount చెల్లించాలి';
  }

  @override
  String get investments => 'పెట్టుబడులు';

  @override
  String get profitOrLoss => 'లాభం/నష్టం';

  @override
  String get profitOrLossPercent => 'లాభం/నష్టం %';

  @override
  String get quantity => 'పరిమాణం';

  @override
  String quantityValue(String value) {
    return 'పరిమాణం $value';
  }

  @override
  String investedAmount(String amount) {
    return 'పెట్టుబడి $amount';
  }

  @override
  String returnsAmount(String amount) {
    return 'రాబడి $amount';
  }

  @override
  String get seasonKharif => 'ఖరీఫ్';

  @override
  String get seasonRabi => 'రబీ';

  @override
  String get seasonSummer => 'వేసవి';

  @override
  String get seasonYearly => 'ఏడాది పొడవునా';

  @override
  String get crop => 'పంట';

  @override
  String get cropYear => 'పంట సంవత్సరం';

  @override
  String get unknownCrop => 'పంట తెలియదు';

  @override
  String get noCrop => 'పంట లేదు';

  @override
  String get addCrop => 'పంట జోడించండి';

  @override
  String get saveCrop => 'పంటను సేవ్ చేయండి';

  @override
  String get removeCrop => 'పంటను తీసివేయండి';

  @override
  String get cropRemoved => 'పంట తీసివేయబడింది';

  @override
  String get cropSaved => 'పంట సేవ్ అయింది';

  @override
  String get cropSavedTooLarge =>
      'పంట సేవ్ అయింది. ఈ భూమిపై ఉన్న పంటల మొత్తం ఇప్పుడు భూమి విస్తీర్ణం కంటే ఎక్కువ.';

  @override
  String removeCropTitle(String crop) {
    return '$crop తీసివేయాలా?';
  }

  @override
  String removeCropText(String season, String year) {
    return 'ఇది $season $year నుండి తీసివేయబడుతుంది. దీనికి నమోదు చేసిన డబ్బు మీ పెట్టుబడులు, రాబడిలో అలాగే ఉంటుంది.';
  }

  @override
  String noCropsInYear(String year) {
    return '$yearకు పంటలు నమోదు కాలేదు.';
  }

  @override
  String noSeasonCropsInYear(String season, String year) {
    return '$yearకు $season పంటలు నమోదు కాలేదు.';
  }

  @override
  String cropCountAndArea(int count, String acres) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పంటలు',
      one: '1 పంట',
    );
    return '$_temp0 · $acres ఎకరాలు';
  }

  @override
  String get landNotInList => 'ఈ భూమి ఇప్పుడు మీ జాబితాలో లేదు';

  @override
  String sownOn(String date) {
    return 'విత్తినది $date';
  }

  @override
  String alreadyRecorded(String crop, String season, String year) {
    return '$season $yearకు ఇక్కడ $crop ఇప్పటికే నమోదైంది. సేవ్ చేస్తే దాని విస్తీర్ణం, తేదీలు మారిపోతాయి.';
  }

  @override
  String onlyAcresFree(String acres) {
    return 'ఈ భూమిపై $acres ఎకరాలు మాత్రమే ఖాళీగా ఉంది. పంటలను కలిపి సాగు చేస్తుంటే కొనసాగించండి.';
  }

  @override
  String get replaceCropTitle => 'ఈ పంటను మార్చాలా?';

  @override
  String get notEnoughLand => 'సరిపడా ఖాళీ భూమి లేదు';

  @override
  String get replace => 'మార్చండి';

  @override
  String get saveAnyway => 'అయినా సేవ్ చేయండి';

  @override
  String get selectLand => 'భూమిని ఎంచుకోండి';

  @override
  String get chooseCropFirst => 'పంటను ఎంచుకోండి';

  @override
  String get harvestAfterSowing => 'కోత తేదీ విత్తిన తేదీ తర్వాత ఉండాలి';

  @override
  String get addLandFirst =>
      'ముందుగా మీ భూమిని జోడించి, తర్వాత దానిపై పంటలు నమోదు చేయండి.';

  @override
  String get land => 'భూమి';

  @override
  String get season => 'సీజన్';

  @override
  String get areaInAcres => 'విస్తీర్ణం (ఎకరాల్లో)';

  @override
  String get sowingDateOptional => 'విత్తిన తేదీ (ఐచ్ఛికం)';

  @override
  String get harvestDateOptional => 'కోత అంచనా తేదీ (ఐచ్ఛికం)';

  @override
  String get freeLandFailed => 'ఎంత భూమి ఖాళీగా ఉందో తెలుసుకోలేకపోయాం';

  @override
  String get freeLandChecking => 'ఖాళీ భూమి చూస్తున్నాం…';

  @override
  String get landSizeUnknown => 'ఈ భూమి ఎన్ని ఎకరాలో తెలియదు';

  @override
  String freeLand(String free, String total) {
    return 'ఈ సీజన్‌లో $total ఎకరాల్లో $free ఖాళీ';
  }

  @override
  String get chooseCrop => 'పంటను ఎంచుకోండి';

  @override
  String get searchCrops => 'పంటను వెతకండి';

  @override
  String get noCropsFound => 'పంటలు దొరకలేదు.';

  @override
  String get addReturn => 'రాబడి జోడించండి';

  @override
  String get saveReturn => 'రాబడి సేవ్ చేయండి';

  @override
  String get returnSaved => 'రాబడి సేవ్ అయింది';

  @override
  String get removeReturn => 'రాబడిని తీసివేయండి';

  @override
  String get removeReturnTitle => 'ఈ రాబడిని తీసివేయాలా?';

  @override
  String removeReturnText(String crop, String amount, String date) {
    return '$crop, $amount, $date: ఇది మీ రికార్డుల నుండి తీసివేయబడుతుంది.';
  }

  @override
  String get returnRemoved => 'రాబడి తీసివేయబడింది';

  @override
  String noReturnsInYear(String year) {
    return '$yearకు రాబడి నమోదు కాలేదు.';
  }

  @override
  String get received => 'అందింది';

  @override
  String get returnsByCrop => 'పంటల వారీగా రాబడి';

  @override
  String get allReturns => 'మొత్తం రాబడి జాబితా';

  @override
  String get pleaseSelectCrop => 'పంటను ఎంచుకోండి';

  @override
  String get amountReceived => 'అందిన మొత్తం (₹)';

  @override
  String get enterValidAmount => 'సరైన మొత్తం ఇవ్వండి';

  @override
  String get quantityOptional => 'పరిమాణం (ఐచ్ఛికం)';

  @override
  String get enterValidQuantity => 'సరైన పరిమాణం ఇవ్వండి';

  @override
  String get noteOptional => 'గమనిక (ఐచ్ఛికం)';

  @override
  String get addInvestment => 'పెట్టుబడి జోడించండి';

  @override
  String get saveInvestment => 'పెట్టుబడి సేవ్ చేయండి';

  @override
  String get investmentSaved => 'పెట్టుబడి సేవ్ అయింది';

  @override
  String get removeInvestment => 'పెట్టుబడిని తీసివేయండి';

  @override
  String get removeInvestmentTitle => 'ఈ పెట్టుబడిని తీసివేయాలా?';

  @override
  String removeInvestmentText(String description, String amount) {
    return '$description, $amount: ఇది మీ రికార్డుల నుండి తీసివేయబడుతుంది.';
  }

  @override
  String get savedNotReloaded => 'సేవ్ అయింది, కానీ తాజా వివరాలు లోడ్ కాలేదు';

  @override
  String get markAsPaid => 'చెల్లించినట్లు గుర్తించండి';

  @override
  String get markAsUnpaid => 'చెల్లించలేదని గుర్తించండి';

  @override
  String nothingInYear(String year) {
    return '$yearకు ఏమీ నమోదు కాలేదు.';
  }

  @override
  String get spendingByCrop => 'పంటల వారీగా ఖర్చు';

  @override
  String get allInvestments => 'అన్ని పెట్టుబడులు';

  @override
  String get noDescription => 'వివరణ లేదు';

  @override
  String get whatFor => 'దేని కోసం?';

  @override
  String get enterWhatFor => 'దేని కోసమో ఇవ్వండి';

  @override
  String get enterTheName => 'పేరు ఇవ్వండి';

  @override
  String get expense => 'ఖర్చు';

  @override
  String get worker => 'కూలీ';

  @override
  String get workers => 'కూలీలు';

  @override
  String workersCount(int count) {
    return 'కూలీలు ($count)';
  }

  @override
  String workerNumber(int number) {
    return 'కూలీ $number';
  }

  @override
  String removeWorker(int number) {
    return 'కూలీ $number ను తీసివేయండి';
  }

  @override
  String get addWorker => 'కూలీని జోడించండి';

  @override
  String get amountLabel => 'మొత్తం (₹)';

  @override
  String get alreadyPaid => 'ఇప్పటికే చెల్లించారు';

  @override
  String get wage => 'కూలి (₹)';

  @override
  String get work => 'పని';

  @override
  String totalWages(String amount) {
    return 'మొత్తం కూలి $amount';
  }

  @override
  String nothingInYearHint(String year) {
    return '$yearకు ఏమీ నమోదు కాలేదు. మీ లాభం చూడటానికి పెట్టుబడులు, రాబడి జోడించండి.';
  }

  @override
  String stillToPay(String amount) {
    return 'ఇంకా $amount చెల్లించాలి';
  }

  @override
  String betterThan(String amount, String year) {
    return '$year కంటే $amount ఎక్కువ';
  }

  @override
  String worseThan(String amount, String year) {
    return '$year కంటే $amount తక్కువ';
  }

  @override
  String get allYears => 'అన్ని సంవత్సరాలు';

  @override
  String cropsByProfit(String period) {
    return 'లాభం ప్రకారం పంటలు, $period';
  }

  @override
  String bestCrops(String period) {
    return 'ఎక్కువ లాభం వచ్చిన పంటలు, $period';
  }

  @override
  String lowestCrops(String period) {
    return 'తక్కువ లాభం వచ్చిన పంటలు, $period';
  }

  @override
  String get categoryAnnualVegetables => 'ఏడాది కూరగాయలు';

  @override
  String get categoryCereals => 'ధాన్యాలు';

  @override
  String get categoryFibre => 'నార పంటలు';

  @override
  String get categoryFlowers => 'పూల పంటలు';

  @override
  String get categoryFodder => 'పశుగ్రాసం, పచ్చిరొట్ట';

  @override
  String get categoryForestry => 'అటవీ, చెట్ల పెంపకం';

  @override
  String get categoryFruits => 'పండ్లు';

  @override
  String get categoryMedicinal => 'ఔషధ, సుగంధ మొక్కలు';

  @override
  String get categoryOilSeeds => 'నూనె గింజలు';

  @override
  String get categoryCommercial => 'ఇతర వాణిజ్య పంటలు';

  @override
  String get categoryOthers => 'ఇతరాలు';

  @override
  String get categoryPerennialVegetables => 'బహువార్షిక కూరగాయలు';

  @override
  String get categoryPlantation => 'తోట పంటలు (పండ్లు, కూరగాయలు కాకుండా)';

  @override
  String get categoryPulses => 'పప్పు ధాన్యాలు';

  @override
  String get categorySpices => 'సుగంధ ద్రవ్యాలు';

  @override
  String get categorySugar => 'చక్కెర పంటలు';
}

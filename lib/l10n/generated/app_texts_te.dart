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
  String get newToApp => 'Agrivo కు కొత్తవారా?';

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
      'మీ ఫోన్ సెట్టింగ్‌లలో Agrivo కు నోటిఫికేషన్లు అనుమతించండి';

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
    return 'Agrivo లెక్క, $year';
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
  String get unlockApp => 'Agrivo అన్‌లాక్ చేయండి';

  @override
  String get noScreenLock =>
      'ఈ ఫోన్‌లో స్క్రీన్ లాక్ లేదు. దాన్ని పెట్టుకోండి, లేదా లాగౌట్ చేసి మళ్లీ లాగిన్ అవ్వండి.';

  @override
  String get appLocked => 'Agrivo లాక్ అయింది';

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

  @override
  String get lent => 'ఇచ్చినవి';

  @override
  String get debt => 'తీసుకున్నవి';

  @override
  String get maturity => 'గడువు';

  @override
  String get addLent => 'మీరు ఇచ్చిన అప్పు జోడించండి';

  @override
  String get addOwed => 'మీరు తీసుకున్న అప్పు జోడించండి';

  @override
  String get lentTo => 'ఎవరికి ఇచ్చారు';

  @override
  String get borrowedFrom => 'ఎవరి దగ్గర తీసుకున్నారు';

  @override
  String get enterRate => '0 నుండి 100 లోపు వడ్డీ రేటు ఇవ్వండి';

  @override
  String enterYears(String max) {
    return '1 నుండి $max వరకు పూర్తి సంవత్సరాలు ఇవ్వండి';
  }

  @override
  String get interestPerMonth => 'వడ్డీ (నెలకు %)';

  @override
  String get startDate => 'మొదలైన తేదీ';

  @override
  String get endDate => 'ముగిసిన తేదీ';

  @override
  String get maturityYearsOptional => 'గడువు, సంవత్సరాల్లో (ఐచ్ఛికం)';

  @override
  String get maturityYearsHint =>
      'ఈ గడువు ముగిసినప్పుడు, కట్టని వడ్డీ అసలులో కలుస్తుంది.';

  @override
  String get descriptionOptional => 'వివరణ (ఐచ్ఛికం)';

  @override
  String get description => 'వివరణ';

  @override
  String get saveLoan => 'అప్పు సేవ్ చేయండి';

  @override
  String get loanSaved => 'అప్పు సేవ్ అయింది';

  @override
  String get loanActive => 'నడుస్తున్నవి';

  @override
  String get loanClosed => 'ముగిసినవి';

  @override
  String get maturingSoon => 'గడువు దగ్గరలో';

  @override
  String get sortMaturity => 'గడువు తేదీ';

  @override
  String get sortNewest => 'కొత్తవి ముందు';

  @override
  String get sortAmount => 'ఎక్కువ మొత్తం';

  @override
  String get sortInterest => 'ఎక్కువ వడ్డీ';

  @override
  String get sortBy => 'ఏ వరుసలో చూపించాలి';

  @override
  String sortByValue(String value) {
    return 'వరుస: $value';
  }

  @override
  String get noLoansHere => 'ఇక్కడ అప్పులు లేవు.';

  @override
  String noLoansMatch(String text) {
    return '\"$text\" పేరుతో అప్పులు లేవు.';
  }

  @override
  String get totalLent => 'మొత్తం ఇచ్చింది';

  @override
  String get totalDebt => 'మొత్తం తీసుకుంది';

  @override
  String get interest => 'వడ్డీ';

  @override
  String get principal => 'అసలు';

  @override
  String get activeLoans => 'నడుస్తున్న అప్పులు';

  @override
  String get closedLoans => 'ముగిసిన అప్పులు';

  @override
  String get loansNearMaturity => 'గడువు దగ్గరున్న అప్పులు';

  @override
  String get noLentYet => 'మీరు ఇచ్చిన అప్పులు ఇంకా జోడించలేదు.';

  @override
  String get noDebtYet => 'మీరు తీసుకున్న అప్పులు ఇంకా జోడించలేదు.';

  @override
  String get addLoan => 'అప్పు జోడించండి';

  @override
  String get addDebt => 'అప్పు జోడించండి';

  @override
  String get noneMature => 'రాబోయే 30 రోజుల్లో ఏ అప్పుకూ గడువు లేదు.';

  @override
  String get searchByName => 'పేరుతో వెతకండి';

  @override
  String get noOpenLoans =>
      'అప్పులు ఏమీ లేవు. మీరు ఇచ్చినవి \"ఇచ్చినవి\" పేజీలో, తీసుకున్నవి \"తీసుకున్నవి\" పేజీలో జోడించండి.';

  @override
  String get loanDistribution => 'అప్పుల విభజన';

  @override
  String get totalLoans => 'మొత్తం అప్పులు';

  @override
  String get lentBreakdown => 'ఇచ్చిన అప్పుల వివరం';

  @override
  String get debtBreakdown => 'తీసుకున్న అప్పుల వివరం';

  @override
  String settleYouPay(String amount) {
    return 'ఈరోజే అన్ని అప్పులు తీరిస్తే, మీకు వచ్చే దానికంటే $amount ఎక్కువ కట్టాలి.';
  }

  @override
  String settleYouGet(String amount) {
    return 'ఈరోజే అన్ని అప్పులు తీరిస్తే, మీరు కట్టే దానికంటే $amount ఎక్కువ వస్తుంది.';
  }

  @override
  String get lentLoans => 'ఇచ్చిన అప్పులు';

  @override
  String get debtLoans => 'తీసుకున్న అప్పులు';

  @override
  String get nearMaturityLoans => 'గడువు దగ్గరున్నవి';

  @override
  String get seeAll => 'అన్నీ చూడండి';

  @override
  String get interestToReceive => 'రావాల్సిన వడ్డీ';

  @override
  String get interestToPay => 'కట్టాల్సిన వడ్డీ';

  @override
  String onlyAmountDue(String amount) {
    return 'కట్టాల్సింది $amount మాత్రమే';
  }

  @override
  String get addPayment => 'చెల్లింపు జోడించండి';

  @override
  String get savePayment => 'చెల్లింపు సేవ్ చేయండి';

  @override
  String get paymentSaved => 'చెల్లింపు సేవ్ అయింది';

  @override
  String get paymentSavedClosed =>
      'చెల్లింపు సేవ్ అయింది. అప్పు పూర్తిగా తీరింది, ముగిసింది.';

  @override
  String paymentDue(String interest, String principal) {
    return 'వడ్డీ $interest, అసలు $principal కట్టాలి. ముందుగా వడ్డీకి జమ అవుతుంది.';
  }

  @override
  String fullAmount(String amount) {
    return 'పూర్తి మొత్తం, $amount';
  }

  @override
  String closedOnDate(String date) {
    return 'ముగిసింది $date';
  }

  @override
  String ratePerMonth(String rate) {
    return 'నెలకు $rate%';
  }

  @override
  String plusInterest(String amount) {
    return '+ $amount వడ్డీ';
  }

  @override
  String interestAmount(String amount) {
    return 'వడ్డీ $amount';
  }

  @override
  String maturesOn(String date) {
    return 'గడువు $date';
  }

  @override
  String maturedOn(String date) {
    return 'గడువు ముగిసింది $date';
  }

  @override
  String get maturesToday => 'ఈరోజే గడువు';

  @override
  String get maturesTomorrow => 'రేపు గడువు';

  @override
  String maturesInDays(String days) {
    return 'గడువుకు ఇంకా $days రోజులు';
  }

  @override
  String get noName => 'పేరు లేదు';

  @override
  String get closeLoanTitle => 'ఈ అప్పును ముగించాలా?';

  @override
  String closeLoanText(String amount) {
    return 'ఇంకా $amount కట్టాల్సి ఉంది. ముగిస్తే చెల్లింపు నమోదు కాకుండానే అప్పు తీరినట్లు గుర్తిస్తాం. దీన్ని మళ్లీ తెరవలేరు.';
  }

  @override
  String get closeLoan => 'అప్పు ముగించండి';

  @override
  String get loanClosedMessage => 'అప్పు ముగిసింది';

  @override
  String get loanDetails => 'అప్పు వివరాలు';

  @override
  String get paymentHistory => 'చెల్లింపుల వివరాలు';

  @override
  String get updatedPrincipal => 'వడ్డీ కలిసిన అసలు';

  @override
  String get principalLeft => 'మిగిలిన అసలు';

  @override
  String get interestOrReturns => 'వడ్డీ';

  @override
  String get totalAmount => 'మొత్తం';

  @override
  String get interestAtClosing => 'ముగిసినప్పటి వడ్డీ';

  @override
  String get maturityYears => 'గడువు (సంవత్సరాలు)';

  @override
  String get noPayments => 'ఇంకా చెల్లింపులు లేవు.';

  @override
  String get amountActual => 'అసలు';

  @override
  String get amountUpdated => 'కొత్త అసలు';

  @override
  String get amountReturns => 'వడ్డీ';

  @override
  String get amountTotal => 'మొత్తం';

  @override
  String get amountActualHint => 'మొదట ఇచ్చిన లేదా తీసుకున్న మొత్తం';

  @override
  String get amountUpdatedHint => 'గడువు ముగిసినప్పుడు వడ్డీ కలిపిన అసలు';

  @override
  String get amountReturnsHint => 'ఈరోజు వరకు వడ్డీ';

  @override
  String get amountTotalHint => 'మిగిలిన అసలు, ఈరోజు వరకు వడ్డీ';

  @override
  String get statusActive => 'నడుస్తోంది';

  @override
  String get statusClosed => 'ముగిసింది';

  @override
  String get statusNearMaturity => 'గడువు దగ్గరలో';

  @override
  String get maturityProgress => 'గడువు ఎంత పూర్తయింది';

  @override
  String paymentSplit(String principal, String interest) {
    return 'అసలు $principal | వడ్డీ $interest';
  }

  @override
  String get validValues => 'సరైన వివరాలు ఇవ్వండి';

  @override
  String get selectStartDate => 'మొదలైన తేదీని ఎంచుకోండి';

  @override
  String get selectEndDate => 'చివరి తేదీని ఎంచుకోండి';

  @override
  String get interestCalculatorTitle => 'వడ్డీ లెక్క';

  @override
  String get history => 'పాత లెక్కలు';

  @override
  String get principalAmount => 'అసలు మొత్తం';

  @override
  String get interestRate => 'వడ్డీ రేటు (%)';

  @override
  String get calculate => 'లెక్కించండి';

  @override
  String get simpleInterest => 'సాధారణ వడ్డీ';

  @override
  String get compoundInterest => 'చక్రవడ్డీ';

  @override
  String get calcStartDate => 'మొదటి తేదీ';

  @override
  String get calcEndDate => 'చివరి తేదీ';

  @override
  String get select => 'ఎంచుకోండి';

  @override
  String get compoundingFrequency => 'వడ్డీ అసలులో ఎప్పుడు కలుస్తుంది';

  @override
  String get selectFrequency => 'ఎప్పుడో ఎంచుకోండి';

  @override
  String get yearly => 'ప్రతి సంవత్సరం';

  @override
  String get halfYearly => 'ఆరు నెలలకోసారి';

  @override
  String get quarterly => 'మూడు నెలలకోసారి';

  @override
  String get monthly => 'ప్రతి నెల';

  @override
  String get interestEarned => 'వడ్డీ';

  @override
  String get calcTotalAmount => 'మొత్తం';

  @override
  String get clearHistoryTitle => 'పాత లెక్కలు తొలగించాలా?';

  @override
  String get clearHistoryText =>
      'అన్ని వడ్డీ లెక్కలు శాశ్వతంగా తొలగిపోతాయి. వీటిని తిరిగి తీసుకురాలేరు.';

  @override
  String get clearHistory => 'పాత లెక్కలు తొలగించండి';

  @override
  String get calculationHistory => 'పాత లెక్కలు';

  @override
  String get historyTips => 'సూచనలు';

  @override
  String get swipeToDelete => 'జరిపి తొలగించండి';

  @override
  String get swipeToDeleteText =>
      'లెక్కను తొలగించడానికి దాన్ని ఎడమవైపుకు జరపండి.';

  @override
  String get keepHistoryClean => 'అవసరం లేనివి తొలగించండి';

  @override
  String get keepHistoryCleanText =>
      'పాత లెక్కలు తొలగిస్తే యాప్ వేగంగా పనిచేస్తుంది.';

  @override
  String get gotIt => 'సరే';

  @override
  String get confirmButton => 'సరే';

  @override
  String get noCalculations => 'ఇంకా లెక్కలు లేవు';

  @override
  String get noCalculationsHint => 'మీ వడ్డీ లెక్కలు ఇక్కడ కనిపిస్తాయి';

  @override
  String get simple => 'సాధారణ';

  @override
  String get compound => 'చక్రవడ్డీ';

  @override
  String get historyDeleted => 'లెక్క తొలగించబడింది';

  @override
  String get undo => 'రద్దు చేయండి';

  @override
  String get errorLoanNotFound => 'అప్పు దొరకలేదు';

  @override
  String get errorLoanClosed => 'ఈ అప్పు ఇప్పటికే ముగిసింది';

  @override
  String get errorPaymentBeforeLoan =>
      'చెల్లింపు తేదీ అప్పు మొదలైన తేదీకి ముందు ఉండకూడదు';

  @override
  String get errorPaymentInFuture => 'చెల్లింపు తేదీ రాబోయే తేదీ కాకూడదు';

  @override
  String get errorPaymentTooHigh =>
      'చెల్లింపు మిగిలిన మొత్తం కంటే ఎక్కువగా ఉంది';

  @override
  String get errorEndBeforeStart => 'చివరి తేదీ మొదటి తేదీ తర్వాత ఉండాలి';

  @override
  String get monthlyReturnsExpenses => 'నెలవారీ రాబడి, ఖర్చులు (₹)';

  @override
  String get monthlyFuelAcres => 'నెలవారీ డీజిల్, ఎకరాలు';

  @override
  String get monthlyProfit => 'నెలవారీ లాభం (₹)';

  @override
  String get fuel => 'డీజిల్';

  @override
  String get acresWorked => 'పని చేసిన ఎకరాలు';

  @override
  String get filterMonthly => 'నెల';

  @override
  String get filterYearly => 'సంవత్సరం';

  @override
  String get filterAllTime => 'మొత్తం కాలం';

  @override
  String get selectYearTitle => 'సంవత్సరాన్ని ఎంచుకోండి';

  @override
  String get selectMonth => 'నెలను ఎంచుకోండి';

  @override
  String get viewFilter => 'ఏ కాలానికి చూపించాలి';

  @override
  String get month => 'నెల';

  @override
  String get applyFilter => 'చూపించండి';

  @override
  String titleForPeriod(String what, String period) {
    return '$what, $period';
  }

  @override
  String titleAllTime(String what) {
    return '$what, ఇప్పటి వరకు';
  }

  @override
  String get jobPending => 'చేయాల్సినది';

  @override
  String get jobRunning => 'జరుగుతోంది';

  @override
  String get jobCompleted => 'పూర్తయింది';

  @override
  String get jobCancelled => 'రద్దయింది';

  @override
  String get unknownClient => 'కస్టమర్ పేరు తెలియదు';

  @override
  String get othersClient => 'ఇతరులు';

  @override
  String get othersTypeName => 'ఇతరులు (పేరు రాయండి)';

  @override
  String get tractorActive => 'వాడుకలో ఉంది';

  @override
  String get tractorInactive => 'వాడుకలో లేదు';

  @override
  String get tractorMaintenance => 'రిపేర్‌లో ఉంది';

  @override
  String get expenseRepair => 'రిపేర్';

  @override
  String get expenseMaintenance => 'సర్వీసింగ్';

  @override
  String get expenseOther => 'ఇతర';

  @override
  String get workPending => 'బాకీ ఉంది';

  @override
  String get workPartlyPaid => 'కొంత చెల్లించారు';

  @override
  String get workPaid => 'చెల్లించారు';

  @override
  String litresValue(String value) {
    return '$value లీ';
  }

  @override
  String get unknownModel => 'మోడల్ తెలియదు';

  @override
  String makeAndPower(String make, String hp) {
    return 'కంపెనీ: $make | పవర్: $hp HP';
  }

  @override
  String get statusLabel => 'స్థితి:';

  @override
  String get status => 'స్థితి';

  @override
  String get totalExpenses => 'మొత్తం ఖర్చులు';

  @override
  String get totalReturns => 'మొత్తం రాబడి';

  @override
  String get fuelUsed => 'వాడిన డీజిల్';

  @override
  String get areaWorked => 'పని చేసిన విస్తీర్ణం';

  @override
  String get netProfit => 'నికర లాభం';

  @override
  String get tractorAdded => '✅ ట్రాక్టర్ జోడించబడింది!';

  @override
  String get addTractorTitle => 'ట్రాక్టర్ జోడించండి';

  @override
  String get addTractor => 'ట్రాక్టర్ జోడించండి';

  @override
  String get serialNumber => 'సీరియల్ నంబర్';

  @override
  String get enterSerial => 'ట్రాక్టర్ సీరియల్ నంబర్ రాయండి';

  @override
  String get needSerial => 'సీరియల్ నంబర్ ఇవ్వండి';

  @override
  String get model => 'మోడల్';

  @override
  String get enterModel => 'ట్రాక్టర్ మోడల్ రాయండి';

  @override
  String get needModel => 'మోడల్ ఇవ్వండి';

  @override
  String get capacityHp => 'పవర్ (HP)';

  @override
  String get enterHp => 'ఎన్ని HP అనేది రాయండి';

  @override
  String get needHp => 'పవర్ (HP) ఇవ్వండి';

  @override
  String get purchaseDate => 'కొన్న తేదీ';

  @override
  String get selectDate => 'తేదీని ఎంచుకోండి';

  @override
  String get needDate => 'తేదీని ఎంచుకోండి';

  @override
  String get purchaseCost => 'కొన్న ధర (₹)';

  @override
  String get enterPurchaseCost => 'కొన్న ధర రాయండి';

  @override
  String get needCost => 'ధర ఇవ్వండి';

  @override
  String get saveTractor => 'ట్రాక్టర్ సేవ్ చేయండి';

  @override
  String get callFailed => 'కాల్ చేయలేకపోయాం';

  @override
  String get whatsAppNotOpened => 'WhatsApp తెరవలేకపోయాం';

  @override
  String get appFailed => 'యాప్ తెరవలేకపోయాం';

  @override
  String helloClient(String name) {
    return 'నమస్కారం $name,';
  }

  @override
  String get earned => 'అందింది';

  @override
  String get balance => 'బాకీ';

  @override
  String get acres => 'ఎకరాలు';

  @override
  String get clientWorkActive => 'బాకీ ఉన్నవి';

  @override
  String get partiallyPaid => 'కొంత చెల్లించినవి';

  @override
  String get clientWorkCompleted => 'పూర్తయినవి';

  @override
  String get noRecords => 'వివరాలు ఏమీ లేవు';

  @override
  String get clientAdded => '✅ కస్టమర్ జోడించబడ్డారు!';

  @override
  String get addClient => 'కస్టమర్‌ను జోడించండి';

  @override
  String get personName => 'పేరు';

  @override
  String get enterClientName => 'పూర్తి పేరు రాయండి';

  @override
  String get needName => 'పేరు ఇవ్వండి';

  @override
  String get phoneNumber => 'ఫోన్ నంబర్';

  @override
  String get enterPhoneNumber => 'ఫోన్ నంబర్ రాయండి';

  @override
  String get invalidPhone => 'ఫోన్ నంబర్ సరిగ్గా లేదు';

  @override
  String get addressOptional => 'చిరునామా (ఐచ్ఛికం)';

  @override
  String get enterAddress => 'చిరునామా రాయండి';

  @override
  String get descriptionOptionalTitle => 'వివరణ (ఐచ్ఛికం)';

  @override
  String get writeNotes => 'వివరాలు ఏమైనా ఉంటే రాయండి';

  @override
  String get saveClient => 'కస్టమర్‌ను సేవ్ చేయండి';

  @override
  String get searchClients => 'కస్టమర్‌ను వెతకండి...';

  @override
  String get clients => 'కస్టమర్లు';

  @override
  String get noClients => 'కస్టమర్లు ఎవరూ లేరు';

  @override
  String dueAndAcres(String amount, String acres) {
    return '$amount బాకీ • $acres ఎకరాలు';
  }

  @override
  String get activityDate => 'పని చేసిన తేదీ';

  @override
  String get amountReceivedLabel => 'అందిన మొత్తం';

  @override
  String get remainingAmount => 'మిగిలిన మొత్తం';

  @override
  String get fullyReceived => 'మొత్తం డబ్బు అందింది.';

  @override
  String get addPaymentTitle => 'చెల్లింపు జోడించండి';

  @override
  String get enterAmount => 'మొత్తం రాయండి';

  @override
  String get closePaymentTitle => 'మొత్తం అందినట్లు గుర్తించండి';

  @override
  String get validAmount => 'సరైన మొత్తం ఇవ్వండి';

  @override
  String get paymentAdded => 'చెల్లింపు జోడించబడింది!';

  @override
  String get closePaymentQ => 'మొత్తం అందిందా?';

  @override
  String closePaymentText(String amount, String name) {
    return '$name నుండి మిగిలిన $amount అందినట్లు నమోదవుతుంది.';
  }

  @override
  String get closePayment => 'అందినట్లు గుర్తించండి';

  @override
  String get paymentClosed => 'మొత్తం అందినట్లు నమోదైంది!';

  @override
  String get endJob => 'పని ముగించండి';

  @override
  String get startJob => 'పని మొదలుపెట్టండి';

  @override
  String get cancelJob => 'పని రద్దు చేయండి';

  @override
  String get endJobQ => 'పని ముగించాలా?';

  @override
  String get startJobQ => 'పని మొదలుపెట్టాలా?';

  @override
  String get cancelJobQ => 'పని రద్దు చేయాలా?';

  @override
  String jobFor(String type, String client) {
    return '$client కోసం $type';
  }

  @override
  String jobNow(String status) {
    return 'పని స్థితి: $status';
  }

  @override
  String get tractorDashboard => 'ట్రాక్టర్ పనులు';

  @override
  String get refresh => 'రిఫ్రెష్ చేయండి';

  @override
  String get activeTask => 'ఇప్పుడు జరుగుతున్న పని';

  @override
  String get todaySummary => 'ఈరోజు సారాంశం';

  @override
  String get upcomingTasks => 'రాబోయే పనులు';

  @override
  String get quickActions => 'త్వరిత పనులు';

  @override
  String get tractorStatus => 'ట్రాక్టర్ల స్థితి';

  @override
  String get noTractorsYet => 'ఇంకా ట్రాక్టర్లు జోడించలేదు';

  @override
  String get performance => 'సంపాదన';

  @override
  String earnedInWeek(String amount) {
    return 'గత 7 రోజుల్లో $amount';
  }

  @override
  String perHour(String amount) {
    return 'గంటకు $amount';
  }

  @override
  String fuelToday(String litres) {
    return 'ఈరోజు $litres లీ';
  }

  @override
  String get recentActivity => 'ఇటీవలి పనులు';

  @override
  String get noWorkYet => 'ఇంకా పనులు లేవు';

  @override
  String get noActiveTask => 'ఇప్పుడు ఏ పనీ జరగడం లేదు';

  @override
  String get noUpcomingTasks => 'రాబోయే పనులు లేవు';

  @override
  String get noJobsYet => 'ఇంకా పనులు లేవు';

  @override
  String get schedules => 'పనుల జాబితా';

  @override
  String clientValue(String name) {
    return 'కస్టమర్: $name';
  }

  @override
  String get end => 'ముగించు';

  @override
  String hoursValue(String value) {
    return '$value గం';
  }

  @override
  String get hours => 'గంటలు';

  @override
  String get earnings => 'సంపాదన';

  @override
  String acresAndCost(String acres, String amount) {
    return '$acres ఎకరాలు • సుమారు $amount';
  }

  @override
  String get today => 'ఈరోజు';

  @override
  String get add => 'జోడించు';

  @override
  String get start => 'మొదలు';

  @override
  String get noPlannedJob => 'మొదలుపెట్టడానికి పని ఏదీ లేదు';

  @override
  String get needActiveTractor => 'ముందుగా వాడుకలో ఉన్న ట్రాక్టర్‌ను జోడించండి';

  @override
  String get expenseAdded => 'ఖర్చు జోడించబడింది!';

  @override
  String get addExpenseTitle => 'ఖర్చు జోడించండి';

  @override
  String get addExpense => 'ఖర్చు జోడించండి';

  @override
  String get selectTractorTitle => 'ట్రాక్టర్‌ను ఎంచుకోండి';

  @override
  String get selectTractor => 'ట్రాక్టర్‌ను ఎంచుకోండి';

  @override
  String get expenseType => 'ఖర్చు రకం';

  @override
  String get selectExpenseType => 'ఖర్చు రకాన్ని ఎంచుకోండి';

  @override
  String get selectType => 'రకాన్ని ఎంచుకోండి';

  @override
  String get litres => 'ఎన్ని లీటర్లు';

  @override
  String get enterLitres => 'లీటర్లు రాయండి';

  @override
  String get needLitres => 'లీటర్లు ఇవ్వండి';

  @override
  String get validNumber => 'సరైన సంఖ్య ఇవ్వండి';

  @override
  String get enterValidNumber => 'సరైన సంఖ్య ఇవ్వండి';

  @override
  String get enterExpenseAmount => 'ఖర్చు మొత్తం రాయండి';

  @override
  String get needAmount => 'మొత్తం ఇవ్వండి';

  @override
  String get enterShortDescription => 'చిన్న వివరణ రాయండి';

  @override
  String get saveExpense => 'ఖర్చు సేవ్ చేయండి';

  @override
  String get pending => 'బాకీ';

  @override
  String get filterReturns => 'రాబడి ఎంపిక';

  @override
  String get filterExpenses => 'ఖర్చుల ఎంపిక';

  @override
  String get sortByAmount => 'మొత్తం ప్రకారం వరుస';

  @override
  String get lowToHigh => 'తక్కువ నుండి ఎక్కువకు';

  @override
  String get highToLow => 'ఎక్కువ నుండి తక్కువకు';

  @override
  String get clearSort => 'వరుస తీసివేయండి';

  @override
  String get sort => 'వరుస';

  @override
  String get filter => 'ఎంపిక';

  @override
  String get yearlyReturns => 'సంవత్సరాల వారీగా రాబడి (₹)';

  @override
  String get monthlyReturns => 'నెలవారీ రాబడి (₹)';

  @override
  String returnsSummary(String year) {
    return 'రాబడి సారాంశం, $year';
  }

  @override
  String get noReturnsForFilter => 'ఈ ఎంపికకు రాబడి ఏమీ లేదు';

  @override
  String get yearlySummary => 'సంవత్సరాల వారీగా సారాంశం (₹)';

  @override
  String get areaVsFuel => 'ఎకరాలు, డీజిల్ (లీ)';

  @override
  String get yearlyProfit => 'సంవత్సరాల వారీగా లాభం (₹)';

  @override
  String get allTimeExpenses => 'ఇప్పటి వరకు ఖర్చులు';

  @override
  String get noExpensesForFilter => 'ఈ ఎంపికకు ఖర్చులు ఏమీ లేవు';

  @override
  String get yearlyInvestment => 'సంవత్సరాల వారీగా ఖర్చు (₹)';

  @override
  String get totalYearlyInvestment => 'సంవత్సరం మొత్తం ఖర్చు';

  @override
  String get monthlyInvestment => 'నెలవారీ ఖర్చు (₹)';

  @override
  String get totalMonthlyInvestment => 'నెల మొత్తం ఖర్చు';

  @override
  String get noNotes => 'వివరాలు లేవు';

  @override
  String get selectClientTitle => 'కస్టమర్‌ను ఎంచుకోండి';

  @override
  String get selectClient => 'కస్టమర్‌ను ఎంచుకోండి';

  @override
  String get needStartTime => 'మొదలైన సమయాన్ని ఎంచుకోండి';

  @override
  String get needEndTime => 'ముగిసిన సమయాన్ని ఎంచుకోండి';

  @override
  String get needClient => 'కస్టమర్‌ను ఎంచుకోండి';

  @override
  String get returnAdded => '✅ రాబడి జోడించబడింది!';

  @override
  String get addReturnTitle => 'రాబడి జోడించండి';

  @override
  String get workedWith => 'ఎవరి కోసం పని చేశారు';

  @override
  String get enterName => 'పేరు రాయండి';

  @override
  String get startTime => 'మొదలైన సమయం';

  @override
  String get endTime => 'ముగిసిన సమయం';

  @override
  String get selectStartTime => 'ఎంచుకోండి';

  @override
  String get selectEndTime => 'ఎంచుకోండి';

  @override
  String get acresTrips => 'ఎకరాలు/ట్రిప్పులు';

  @override
  String get enterAcresTrips => 'ఎకరాలు లేదా ట్రిప్పుల సంఖ్య రాయండి';

  @override
  String get earnedAmount => 'సంపాదించిన మొత్తం (₹)';

  @override
  String get enterEarnedAmount => 'సంపాదించిన మొత్తం రాయండి';

  @override
  String get enterDescription => 'వివరణ రాయండి';

  @override
  String get saveReturnTitle => 'రాబడి సేవ్ చేయండి';

  @override
  String get totalsFailed =>
      'మొత్తాలు లోడ్ కాలేదు. మళ్లీ ప్రయత్నించడానికి నొక్కండి.';

  @override
  String get profitPercent => 'లాభం %';

  @override
  String get unitGuntas => 'గుంటలు';

  @override
  String get unitBighas => 'బిఘాలు';

  @override
  String get needTractorClient => 'ట్రాక్టర్‌ను, కస్టమర్‌ను ఎంచుకోండి';

  @override
  String get jobAdded => 'పని జోడించబడింది';

  @override
  String get addJobTitle => 'పని జోడించండి';

  @override
  String get fillThisIn => 'ఇది నింపండి';

  @override
  String get client => 'కస్టమర్';

  @override
  String get clientNameLabel => 'కస్టమర్ పేరు';

  @override
  String get typeOfWork => 'పని రకం, ఉదా: దున్నడం';

  @override
  String get time => 'సమయం';

  @override
  String get areaUnit => 'కొలత';

  @override
  String get ratePerAcre => 'ఎకరానికి ధర (₹)';

  @override
  String get notesOptional => 'గమనికలు (ఐచ్ఛికం)';

  @override
  String get saveJob => 'పని సేవ్ చేయండి';

  @override
  String get yourTractors => 'మీ ట్రాక్టర్లు';

  @override
  String get noTractorsAdded => 'ఇంకా ట్రాక్టర్లు జోడించలేదు.';

  @override
  String get unknown => 'తెలియదు';

  @override
  String expensesAndReturns(String expenses, String returns) {
    return 'ఖర్చులు $expenses | రాబడి $returns';
  }

  @override
  String fuelAndArea(String litres, String acres) {
    return 'డీజిల్ $litres లీ | $acres ఎకరాలు';
  }

  @override
  String netAmount(String amount) {
    return 'నికరం $amount';
  }

  @override
  String get noChartData => 'చూపించడానికి ఏమీ లేదు';

  @override
  String get invalidData => 'వివరాలు సరిగ్గా లేవు';

  @override
  String get cancelRunningJob => 'రద్దు';

  @override
  String get keepJob => 'వద్దు';

  @override
  String get tabMarket => 'ఈ-మార్కెట్';

  @override
  String get roleBuyer => 'కొనుగోలుదారు';

  @override
  String get marketBuy => 'కొనండి';

  @override
  String get marketSell => 'అమ్మండి';

  @override
  String get marketOffers => 'ఆఫర్లు';

  @override
  String get marketOrders => 'ఆర్డర్లు';

  @override
  String get marketOnSale => 'అమ్మకంలో';

  @override
  String get marketOffersToAnswer => 'జవాబివ్వాల్సిన ఆఫర్లు';

  @override
  String get marketOrdersToDo => 'చేయాల్సిన ఆర్డర్లు';

  @override
  String get marketMoneyComing => 'మీకు రావాల్సిన డబ్బు';

  @override
  String quintalsValue(String value) {
    return '$value క్వింటాళ్లు';
  }

  @override
  String perQuintalValue(String price) {
    return 'క్వింటాలుకు $price';
  }

  @override
  String get quintalHint => '1 క్వింటాలు = 100 కిలోలు';

  @override
  String get marketAllIndia => 'భారతదేశం మొత్తం';

  @override
  String get marketAnyDistrict => 'అన్ని జిల్లాలు';

  @override
  String get marketChooseRegion => 'ప్రాంతం ఎంచుకోండి';

  @override
  String get marketAllCrops => 'అన్ని పంటలు';

  @override
  String get marketCropsOnSale => 'అమ్మకంలో ఉన్న పంటలు';

  @override
  String get marketNothingOnSale =>
      'ఇక్కడ ఇంకా ఏమీ అమ్మకానికి లేదు. పెద్ద ప్రాంతం ఎంచుకోండి.';

  @override
  String marketFarmersValue(String count) {
    return 'రైతులు: $count';
  }

  @override
  String marketPriceRange(String low, String high) {
    return 'క్వింటాలుకు $low నుండి $high';
  }

  @override
  String marketAverageValue(String price) {
    return 'సగటు $price';
  }

  @override
  String get marketFilters => 'ఫిల్టర్లు';

  @override
  String get marketMinGrade => 'కనీస నాణ్యత';

  @override
  String get marketAnyGrade => 'ఏ నాణ్యతైనా';

  @override
  String get marketOrganic => 'సేంద్రియ';

  @override
  String get marketOrganicOnly => 'సేంద్రియ మాత్రమే';

  @override
  String get marketInspected => 'తనిఖీ చేసినది';

  @override
  String get marketInspectedOnly => 'తనిఖీ చేసినవి మాత్రమే';

  @override
  String get marketSortNewest => 'కొత్తవి ముందు';

  @override
  String get marketSortPriceLow => 'తక్కువ ధర ముందు';

  @override
  String get marketSortPriceHigh => 'ఎక్కువ ధర ముందు';

  @override
  String get marketSortRating => 'మంచి రేటింగ్ ముందు';

  @override
  String get marketBulkBuy => 'ఎక్కువ మొత్తంలో కొనండి';

  @override
  String get gradeA => 'గ్రేడ్ A (అత్యుత్తమం)';

  @override
  String get gradeB => 'గ్రేడ్ B (మంచిది)';

  @override
  String get gradeC => 'గ్రేడ్ C (సాధారణం)';

  @override
  String gradeShort(String grade) {
    return 'గ్రేడ్ $grade';
  }

  @override
  String get marketVerified => 'ధృవీకరించబడింది';

  @override
  String get marketNoRating => 'ఇంకా రేటింగ్ లేదు';

  @override
  String marketRatingValue(String stars, String count) {
    return '$stars ($count)';
  }

  @override
  String get marketSoldOut => 'అమ్ముడైపోయింది';

  @override
  String get marketPaused => 'నిలిపివేయబడింది';

  @override
  String get marketClosed => 'మూసివేయబడింది';

  @override
  String get marketSellOnlyFarmers => 'రైతులు మాత్రమే పంటలు అమ్మగలరు';

  @override
  String get marketNoListings =>
      'మీరు ఏమీ అమ్మకానికి పెట్టలేదు. మీ మొదటి పంటను జోడించండి.';

  @override
  String get marketAddListing => 'పంటను అమ్మండి';

  @override
  String get marketEditListing => 'వివరాలు మార్చండి';

  @override
  String get marketVariety => 'రకం (ఐచ్ఛికం)';

  @override
  String get marketQuantityQuintals => 'పరిమాణం (క్వింటాళ్లు)';

  @override
  String get marketMinOrder => 'కనీస ఆర్డర్ (క్వింటాళ్లు)';

  @override
  String get marketMinOrderTooHigh => 'పరిమాణం కంటే ఎక్కువ ఉండకూడదు';

  @override
  String get marketPricePerQuintal => 'క్వింటాలు ధర (₹)';

  @override
  String get marketNegotiable => 'కొనుగోలుదారులు వేరే ధర చెప్పవచ్చు';

  @override
  String get marketNegotiableShort => 'బేరం చేయవచ్చు';

  @override
  String get marketFixedPrice => 'స్థిర ధర';

  @override
  String get marketGrade => 'నాణ్యత';

  @override
  String get marketMoisture => 'తేమ % (ఐచ్ఛికం)';

  @override
  String get marketMoistureLabel => 'తేమ';

  @override
  String get marketHarvestDate => 'కోత తేదీ (ఐచ్ఛికం)';

  @override
  String get marketHarvestLabel => 'కోత తేదీ';

  @override
  String get marketAvailableFrom => 'తీసుకెళ్లడానికి సిద్ధమైన తేదీ';

  @override
  String get marketDescription => 'వివరణ (ఐచ్ఛికం)';

  @override
  String get marketCropPlace => 'పంట ఎక్కడ ఉంది?';

  @override
  String get marketMyVillage => 'నా సొంత గ్రామం';

  @override
  String get marketOtherVillage => 'వేరే గ్రామం';

  @override
  String get marketListingSaved =>
      'సేవ్ అయింది. కొనుగోలుదారులు చూడటానికి ఫోటోలు జోడించండి.';

  @override
  String marketSuggestedPrice(String price) {
    return 'సూచించిన ధర: $price';
  }

  @override
  String get marketUsePrice => 'ఈ ధర వాడండి';

  @override
  String marketBasisSales(String count) {
    return 'ఇటీవలి $count అమ్మకాల ఆధారంగా';
  }

  @override
  String marketBasisListings(String count) {
    return 'ఇప్పుడు అమ్మకంలో ఉన్న $count పంటల ఆధారంగా';
  }

  @override
  String get marketBasisMsp => 'ప్రభుత్వ మద్దతు ధర';

  @override
  String marketMspValue(String price) {
    return 'మద్దతు ధర (MSP): $price';
  }

  @override
  String marketBelowMsp(String price) {
    return 'ఇది మద్దతు ధర $price కంటే తక్కువ';
  }

  @override
  String get marketPause => 'నిలిపివేయండి';

  @override
  String get marketResume => 'మళ్లీ అమ్మండి';

  @override
  String get marketCloseListing => 'అమ్మకం ముగించండి';

  @override
  String get marketCloseListingQ => 'ఈ అమ్మకాన్ని ముగించాలా?';

  @override
  String get marketCloseListingText =>
      'కొనుగోలుదారులకు ఇది కనిపించదు. దీన్ని మళ్లీ తెరవలేరు.';

  @override
  String get marketPhotos => 'ఫోటోలు';

  @override
  String get marketAddPhoto => 'ఫోటో జోడించండి';

  @override
  String get marketCertificates => 'ధృవపత్రాలు';

  @override
  String get marketAddCertificate => 'ధృవపత్రం జోడించండి';

  @override
  String get marketInspectionReport => 'తనిఖీ నివేదిక';

  @override
  String get marketRemoveFileQ => 'ఈ ఫైల్‌ను తీసివేయాలా?';

  @override
  String get marketRemoveFileText => 'కొనుగోలుదారులకు ఇది కనిపించదు.';

  @override
  String get marketAskInspection => 'తనిఖీ కోరండి';

  @override
  String get marketInspectionHint =>
      'తనిఖీలో పాసైతే నాణ్యత సరైనదని కొనుగోలుదారులకు తెలుస్తుంది.';

  @override
  String get marketInspectionRequested => 'తనిఖీ కోరారు';

  @override
  String get marketInspectionPassed => 'తనిఖీలో పాసైంది';

  @override
  String get marketInspectionFailed => 'తనిఖీలో పాస్ కాలేదు';

  @override
  String get marketSeller => 'అమ్మకందారు';

  @override
  String get marketDetails => 'వివరాలు';

  @override
  String get marketLeft => 'ఇంకా అమ్మకానికి ఉంది';

  @override
  String get marketSmallestOrder => 'కనీస ఆర్డర్';

  @override
  String get marketPlace => 'ప్రదేశం';

  @override
  String get marketReviews => 'కొనుగోలుదారుల అభిప్రాయాలు';

  @override
  String get marketMakeOffer => 'ధర చెప్పండి';

  @override
  String get marketYourPrice => 'మీ ధర, క్వింటాలుకు (₹)';

  @override
  String get marketMessage => 'సందేశం (ఐచ్ఛికం)';

  @override
  String get marketSendOffer => 'ఆఫర్ పంపండి';

  @override
  String get marketOfferSent => 'ఆఫర్ పంపబడింది. రైతు 48 గంటల్లో జవాబివ్వాలి.';

  @override
  String get marketAskSample => 'నమూనా కోరండి';

  @override
  String get marketAskSampleQ => 'నమూనా కోరాలా?';

  @override
  String get marketAskSampleText =>
      'పంపడానికి మీ చిరునామా, ఫోన్ నంబర్ రైతుకు కనిపిస్తాయి.';

  @override
  String get marketSampleAsked => 'మీ అభ్యర్థన రైతుకు చేరింది';

  @override
  String get marketOrderNow => 'ఆర్డర్ చేయండి';

  @override
  String get marketHowMuch => 'మీకు ఎంత కావాలి?';

  @override
  String marketQuantityBetween(String low, String high) {
    return '$low నుండి $high క్వింటాళ్ల మధ్య';
  }

  @override
  String get marketDeliveryAddress => 'డెలివరీ చిరునామా';

  @override
  String get marketPlaceOrder => 'ఆర్డర్ ఇవ్వండి';

  @override
  String get marketOrderPlaced =>
      'ఆర్డర్ ఇచ్చారు. రైతులు 48 గంటల్లో నిర్ధారించాలి.';

  @override
  String get marketOrderHint =>
      'రైతులు నిర్ధారించిన తర్వాతే మీరు చెల్లిస్తారు.';

  @override
  String get marketFindFarmers => 'రైతులను వెతకండి';

  @override
  String get marketBulkHint =>
      'ప్రాంతంలోని తక్కువ ధర రైతుల నుండి మీ ఆర్డర్ పూర్తి చేస్తాం. ఒకే వాహనం అంతా సేకరిస్తుంది.';

  @override
  String marketMissing(String found, String wanted) {
    return 'ఇక్కడ $wanted లో $found క్వింటాళ్లు మాత్రమే ఉన్నాయి';
  }

  @override
  String get marketStateNeeded => 'రాష్ట్రాన్ని ఎంచుకోండి';

  @override
  String get marketCropNeeded => 'పంటను ఎంచుకోండి';

  @override
  String get marketDistrictNeeded => 'జిల్లాను ఎంచుకోండి';

  @override
  String get marketDateNeeded => 'తేదీని ఎంచుకోండి';

  @override
  String get marketEnterNumber => 'సరైన సంఖ్య ఇవ్వండి';

  @override
  String get marketFieldNeeded => 'దయచేసి ఇది నింపండి';

  @override
  String get marketReceived => 'వచ్చినవి';

  @override
  String get marketSent => 'పంపినవి';

  @override
  String get marketSamples => 'నమూనాలు';

  @override
  String get marketNoOffers => 'ఇంకా ఆఫర్లు లేవు';

  @override
  String get marketNoSamples => 'ఇంకా నమూనా అభ్యర్థనలు లేవు';

  @override
  String marketOfferFor(String quantity, String price) {
    return '$quantity క్వింటాళ్లు, ధర $price';
  }

  @override
  String marketListedPrice(String price) {
    return 'అడిగిన ధర $price';
  }

  @override
  String marketCounterValue(String price) {
    return 'రైతు ధర: $price';
  }

  @override
  String get marketAccept => 'అంగీకరించండి';

  @override
  String get marketReject => 'తిరస్కరించండి';

  @override
  String get marketCounter => 'వేరే ధర';

  @override
  String get marketWithdraw => 'వెనక్కి తీసుకోండి';

  @override
  String get marketAcceptOfferQ => 'ఈ ఆఫర్‌ను అంగీకరించాలా?';

  @override
  String marketAcceptOfferText(String quantity, String total) {
    return '$quantity క్వింటాళ్లు, మొత్తం $total. ఇది ఆర్డర్‌గా మారుతుంది.';
  }

  @override
  String get marketOfferAccepted => 'అంగీకరించారు. ఆర్డర్ చెల్లింపుకు సిద్ధం.';

  @override
  String get marketAnswerSent => 'జవాబు పంపబడింది';

  @override
  String marketValidUntil(String date) {
    return '$date వరకు చెల్లుతుంది';
  }

  @override
  String get offerPending => 'రైతు జవాబు కోసం వేచి ఉంది';

  @override
  String get offerCountered => 'కొనుగోలుదారు జవాబు కోసం వేచి ఉంది';

  @override
  String get offerAccepted => 'అంగీకరించబడింది';

  @override
  String get offerRejected => 'తిరస్కరించబడింది';

  @override
  String get offerWithdrawn => 'వెనక్కి తీసుకున్నారు';

  @override
  String get offerExpired => 'గడువు ముగిసింది';

  @override
  String get sampleRequested => 'కోరారు';

  @override
  String get sampleSent => 'పంపారు';

  @override
  String get sampleDeclined => 'తిరస్కరించారు';

  @override
  String get marketSampleSentButton => 'పంపాను';

  @override
  String get marketDecline => 'తిరస్కరించండి';

  @override
  String get marketSales => 'నా అమ్మకాలు';

  @override
  String get marketPurchases => 'నా కొనుగోళ్లు';

  @override
  String get marketNoOrders => 'ఇంకా ఆర్డర్లు లేవు';

  @override
  String marketOrderNumber(String number) {
    return 'ఆర్డర్ $number';
  }

  @override
  String get orderAwaitingFarmers => 'రైతుల నిర్ధారణ';

  @override
  String get orderAwaitingPayment => 'చెల్లింపు';

  @override
  String get orderPaymentReview => 'చెల్లింపు తనిఖీలో ఉంది';

  @override
  String get orderPaid => 'చెల్లించారు, రవాణా ఏర్పాటు';

  @override
  String get orderPickupScheduled => 'రవాణా నిర్ణయించారు';

  @override
  String get orderInTransit => 'దారిలో ఉంది';

  @override
  String get orderCompleted => 'డెలివరీ అయింది';

  @override
  String get orderDisputed => 'సమస్య పరిశీలనలో ఉంది';

  @override
  String get orderRefunded => 'డబ్బు వాపసు';

  @override
  String get orderCancelled => 'రద్దయింది';

  @override
  String get itemPending => 'రైతు కోసం వేచి ఉంది';

  @override
  String get itemAccepted => 'నిర్ధారించారు';

  @override
  String get itemDeclined => 'తిరస్కరించారు';

  @override
  String get itemHandedOver => 'అప్పగించారు';

  @override
  String get itemDelivered => 'డెలివరీ అయింది';

  @override
  String get itemCancelled => 'రద్దయింది';

  @override
  String get marketNextStep => 'తదుపరి చర్య';

  @override
  String get marketDoFarmersWait =>
      'రైతుల నిర్ధారణ కోసం వేచి ఉంది. ఆ తర్వాత మీరు చెల్లిస్తారు.';

  @override
  String get marketDoConfirm =>
      'ఈ పంట మీ దగ్గర ఇంకా ఉందా? కొనుగోలుదారు చెల్లించడానికి నిర్ధారించండి.';

  @override
  String get marketDoOthersConfirm =>
      'మీరు నిర్ధారించారు. ఇతర రైతుల కోసం వేచి ఉంది.';

  @override
  String get marketDoPay =>
      'మొత్తాన్ని UPI ద్వారా చెల్లించి, లావాదేవీ నంబర్ ఇక్కడ ఇవ్వండి.';

  @override
  String get marketDoWaitPay =>
      'కొనుగోలుదారు చెల్లింపు కోసం వేచి ఉంది. పంటను ఉంచండి, ఇంకా అప్పగించవద్దు.';

  @override
  String get marketDoReview => 'చెల్లింపు వచ్చిందో లేదో తనిఖీ చేస్తున్నాం.';

  @override
  String get marketDoPickup =>
      'మీ డబ్బు సురక్షితంగా ఉంది. పంట తీసుకోవడానికి వాహనం పంపండి.';

  @override
  String get marketDoWaitPickup =>
      'డబ్బు సురక్షితంగా ఉంది. కొనుగోలుదారు ఇప్పుడు వాహనం పంపుతారు.';

  @override
  String get marketDoHandOver =>
      'వాహనం నంబర్ చూసి, పంట అప్పగించి, ఇక్కడ నిర్ధారించండి.';

  @override
  String get marketDoWaitHandOver => 'వాహనం రైతుల నుండి పంటను సేకరిస్తుంది.';

  @override
  String get marketDoReceive =>
      'పంట వచ్చాక పరిశీలించండి. అంతా సరిగ్గా ఉంటేనే నిర్ధారించండి, అప్పుడే రైతులకు డబ్బు అందుతుంది.';

  @override
  String get marketDoWaitReceive =>
      'కొనుగోలుదారు వద్దకు వెళ్తోంది. వారు నిర్ధారించాక మీకు డబ్బు వస్తుంది.';

  @override
  String get marketDoRate =>
      'డెలివరీ అయింది. ఇతరులకు సహాయంగా రైతులకు రేటింగ్ ఇవ్వండి.';

  @override
  String get marketDoPaidOut => 'డెలివరీ అయింది. మీ డబ్బు మీకు పంపుతున్నాం.';

  @override
  String get marketDoDispute =>
      'సమస్య తీరే వరకు డబ్బు సురక్షితంగా ఉంటుంది. ఇరువైపులా సంప్రదిస్తాం.';

  @override
  String get marketDoCancelled => 'ఈ ఆర్డర్ రద్దయింది. ఏమీ చెల్లించనవసరం లేదు.';

  @override
  String get marketDoRefunded => 'కొనుగోలుదారుకు డబ్బు తిరిగి వస్తుంది.';

  @override
  String marketUntil(String date) {
    return '$date వరకు';
  }

  @override
  String get marketConfirmCrop => 'నిర్ధారించండి';

  @override
  String get marketDeclineOrderQ => 'ఈ ఆర్డర్‌ను తిరస్కరించాలా?';

  @override
  String get marketDeclineOrderText =>
      'పంట మళ్లీ అమ్మకానికి వస్తుంది, కొనుగోలుదారుకు తెలియజేస్తాం.';

  @override
  String get marketCancelOrder => 'ఆర్డర్ రద్దు చేయండి';

  @override
  String get marketCancelOrderQ => 'ఈ ఆర్డర్‌ను రద్దు చేయాలా?';

  @override
  String get marketCancelOrderText =>
      'మీరు ఇప్పటికే చెల్లించి ఉంటే రద్దు చేయవద్దు.';

  @override
  String get marketKeepOrder => 'ఉంచండి';

  @override
  String get marketPayTo => 'ఎవరికి చెల్లించాలి';

  @override
  String get marketUpiId => 'UPI ID';

  @override
  String get marketOpenUpi => 'UPI యాప్ తెరవండి';

  @override
  String get marketUpiFailed =>
      'UPI యాప్ దొరకలేదు. చూపిన UPI IDకి చెల్లించండి.';

  @override
  String get marketNoPaymentSetup =>
      'చెల్లింపులు ఇంకా ప్రారంభం కాలేదు. తర్వాత ప్రయత్నించండి.';

  @override
  String get marketReference => 'లావాదేవీ నంబర్ (UTR)';

  @override
  String get marketReferenceInvalid => 'అక్షరాలు, అంకెలు మాత్రమే, కనీసం 6';

  @override
  String get marketIPaid => 'నేను చెల్లించాను';

  @override
  String get marketPaymentSent => 'ధన్యవాదాలు. చెల్లింపును తనిఖీ చేస్తాం.';

  @override
  String marketPaymentRejected(String note) {
    return 'చెల్లింపు కనబడలేదు: $note';
  }

  @override
  String get marketPickup => 'రవాణా';

  @override
  String get marketSchedulePickup => 'రవాణా ఏర్పాటు చేయండి';

  @override
  String get marketChangePickup => 'రవాణా మార్చండి';

  @override
  String get marketPickupDate => 'తీసుకెళ్లే తేదీ';

  @override
  String get marketVehicleNumber => 'వాహనం నంబర్';

  @override
  String get marketDriverName => 'డ్రైవర్ పేరు';

  @override
  String get marketDriverPhone => 'డ్రైవర్ ఫోన్ నంబర్';

  @override
  String get marketPhoneInvalid => '10 అంకెల మొబైల్ నంబర్ ఇవ్వండి';

  @override
  String get marketPickupSaved => 'రవాణా నిర్ణయించారు. రైతులకు తెలియజేశాం.';

  @override
  String get marketHandOver => 'పంట అప్పగించాను';

  @override
  String get marketHandOverQ => 'పంటను అప్పగించారా?';

  @override
  String marketHandOverText(String vehicle) {
    return 'వాహనం $vehicle. లోడ్ చేసిన తర్వాతే నిర్ధారించండి.';
  }

  @override
  String get marketConfirmDelivery => 'అంతా సరిగ్గా ఉంది';

  @override
  String get marketConfirmDeliveryQ => 'అంతా సరిగ్గా ఉందా?';

  @override
  String get marketConfirmDeliveryText =>
      'రైతులకు ఇప్పుడు డబ్బు అందుతుంది. దీని తర్వాత సమస్య తెలియజేయలేరు.';

  @override
  String get marketReportProblem => 'సమస్య తెలియజేయండి';

  @override
  String get marketProblem => 'సమస్య';

  @override
  String get marketProblemWhat => 'ఏమి తప్పు జరిగింది?';

  @override
  String get marketProblemText => 'సమస్యను వివరించండి';

  @override
  String get marketProblemSent =>
      'ధన్యవాదాలు. ఇది తీరే వరకు డబ్బు సురక్షితంగా ఉంటుంది.';

  @override
  String get marketPhotoAdded => 'ఫోటో జోడించారు';

  @override
  String get problemQuality => 'చెప్పిన నాణ్యత లేదు';

  @override
  String get problemQuantity => 'పరిమాణం సరిగ్గా లేదు';

  @override
  String get problemNotDelivered => 'డెలివరీ కాలేదు';

  @override
  String get problemDamaged => 'పాడైంది';

  @override
  String get problemOther => 'మరేదైనా';

  @override
  String marketReportedBy(String name) {
    return 'తెలియజేసినవారు: $name';
  }

  @override
  String marketRefundValue(String amount) {
    return 'వాపసు: $amount';
  }

  @override
  String get marketFarmers => 'రైతులు';

  @override
  String get marketYourPart => 'మీ భాగం';

  @override
  String get marketBuyer => 'కొనుగోలుదారు';

  @override
  String get marketPayouts => 'మీకు వచ్చే డబ్బు';

  @override
  String get marketPayoutDue => 'పంపుతున్నాం';

  @override
  String marketPayoutPaid(String reference) {
    return 'పంపాం, నంబర్ $reference';
  }

  @override
  String get marketAddUpi =>
      'మేము చెల్లించడానికి మీ మార్కెట్ ప్రొఫైల్‌లో UPI ID జోడించండి.';

  @override
  String get marketInvoice => 'ఇన్వాయిస్ (PDF)';

  @override
  String get marketInvoiceTitle => 'ఇన్వాయిస్';

  @override
  String get marketRate => 'రేటింగ్ ఇవ్వండి';

  @override
  String marketRateTitle(String name) {
    return '$name పంట ఎలా ఉంది?';
  }

  @override
  String marketStarsLabel(String count) {
    return '$count నక్షత్రాలు';
  }

  @override
  String get marketRated => 'రేటింగ్ ఇచ్చినందుకు ధన్యవాదాలు';

  @override
  String get marketProfile => 'మార్కెట్ ప్రొఫైల్';

  @override
  String get marketProfileHint =>
      'మీ పేరు కొనుగోలుదారులకు, అమ్మకందారులకు కనిపిస్తుంది. ఆర్డర్ చెల్లింపు తర్వాతే ఫోన్ నంబర్, చిరునామా తెలుస్తాయి.';

  @override
  String get marketNameLabel => 'పేరు లేదా వ్యాపారం పేరు';

  @override
  String get marketBuyerType => 'నేను కొనేది';

  @override
  String get marketBuyerTypeOptional => 'కొనుగోలుదారు రకం (ఐచ్ఛికం)';

  @override
  String get buyerTrader => 'వ్యాపారి';

  @override
  String get buyerMiller => 'మిల్లు యజమాని';

  @override
  String get buyerProcessor => 'ఆహార ప్రాసెసర్';

  @override
  String get buyerRetailer => 'దుకాణం';

  @override
  String get buyerExporter => 'ఎగుమతిదారు';

  @override
  String get buyerCooperative => 'సహకార సంఘం లేదా FPO';

  @override
  String get buyerConsumer => 'సొంత వాడకం';

  @override
  String get marketUpiOptional => 'మీకు చెల్లింపుల UPI ID (ఐచ్ఛికం)';

  @override
  String get marketUpiInvalid => 'ఉదాహరణ: name@bank';

  @override
  String get marketProfileSaved => 'మార్కెట్ ప్రొఫైల్ సేవ్ అయింది';

  @override
  String get marketVerification => 'ధృవీకరణ';

  @override
  String get verificationNone =>
      'కొనుగోలుదారులకు ధృవీకరణ తప్పనిసరి. రైతులకు నమ్మకం కలిగించే బ్యాడ్జ్ వస్తుంది.';

  @override
  String get verificationPending => 'మీ పత్రాన్ని తనిఖీ చేస్తున్నాం';

  @override
  String get verificationDone => 'మీ ఖాతా ధృవీకరించబడింది';

  @override
  String verificationRejected(String note) {
    return 'అంగీకరించలేదు: $note';
  }

  @override
  String get marketGetVerified => 'ధృవీకరణ పొందండి';

  @override
  String get marketDocumentType => 'పత్రం';

  @override
  String get marketDocumentPhoto => 'పత్రం ఫోటో';

  @override
  String get marketDocumentHint =>
      'తనిఖీ పూర్తయిన వెంటనే ఫోటో తొలగించబడుతుంది.';

  @override
  String get marketSendDocument => 'తనిఖీకి పంపండి';

  @override
  String get documentAadhaar => 'ఆధార్ కార్డు';

  @override
  String get documentPan => 'పాన్ కార్డు';

  @override
  String get documentGst => 'GST ధృవపత్రం';

  @override
  String get documentTradeLicence => 'వ్యాపార లైసెన్స్';

  @override
  String get documentLandRecord => 'భూమి పత్రం';

  @override
  String get marketVerifyFirstQ => 'ముందుగా ధృవీకరణ పొందండి';

  @override
  String get marketVerifyFirstText =>
      'రైతులు ధృవీకరించిన కొనుగోలుదారులకే అమ్ముతారు. ప్రొఫైల్ సేవ్ చేసి, ఒక పత్రం ఫోటో పంపండి.';

  @override
  String get marketNotifications => 'నోటిఫికేషన్లు';

  @override
  String get marketNoNotifications => 'కొత్తవి ఏమీ లేవు';

  @override
  String get noticeVerified => 'మీ ఖాతా ధృవీకరించబడింది. ఇప్పుడు కొనవచ్చు.';

  @override
  String get noticeVerificationRejected =>
      'మీ పత్రం అంగీకరించబడలేదు. మరొకటి పంపండి.';

  @override
  String noticeInspectionDone(String crop) {
    return '$crop: తనిఖీ పూర్తయింది';
  }

  @override
  String noticeOfferReceived(String person, String amount, String crop) {
    return 'మీ $cropకు $person క్వింటాలుకు $amount ఇస్తామంటున్నారు';
  }

  @override
  String noticeOfferCountered(String person, String amount, String crop) {
    return '$cropకు $person క్వింటాలుకు $amount అడుగుతున్నారు';
  }

  @override
  String noticeOfferAccepted(String person, String crop, String amount) {
    return '$crop ఆఫర్‌ను $person అంగీకరించారు: $amount';
  }

  @override
  String noticeOfferRejected(String person, String crop) {
    return '$crop ఆఫర్‌ను $person తిరస్కరించారు';
  }

  @override
  String noticeSampleRequested(String person, String crop) {
    return '$person మీ $crop నమూనా కోరుతున్నారు';
  }

  @override
  String noticeSampleSent(String person, String crop) {
    return '$person $crop నమూనా పంపారు';
  }

  @override
  String noticeSampleDeclined(String person, String crop) {
    return '$person $crop నమూనా పంపలేరు';
  }

  @override
  String noticeOrderReceived(String person, String crop, String amount) {
    return '$person మీ $cropను $amountకు ఆర్డర్ చేశారు. నిర్ధారించండి.';
  }

  @override
  String noticeItemDeclined(String person, String crop) {
    return 'మీరు ఆర్డర్ చేసిన $cropను $person ఇవ్వలేరు';
  }

  @override
  String noticeReadyToPay(String crop, String amount) {
    return '$crop: రైతులు నిర్ధారించారు. $amount చెల్లించండి.';
  }

  @override
  String noticeOrderCancelled(String crop) {
    return '$crop ఆర్డర్ రద్దయింది';
  }

  @override
  String noticePaymentConfirmed(String crop, String amount) {
    return '$crop: $amount చెల్లింపు వచ్చింది';
  }

  @override
  String noticePaymentRejected(String crop) {
    return '$crop: చెల్లింపు కనబడలేదు. దయచేసి చూడండి.';
  }

  @override
  String noticePickupScheduled(String person, String crop) {
    return '$person $crop రవాణా ఏర్పాటు చేశారు';
  }

  @override
  String noticeDispatched(String crop) {
    return 'మీ $crop దారిలో ఉంది';
  }

  @override
  String noticeDelivered(String person, String crop, String amount) {
    return '$personకు $crop అందింది. మీకు $amount వస్తుంది.';
  }

  @override
  String noticeDisputeOpened(String person, String crop) {
    return '$crop ఆర్డర్‌లో సమస్య ఉందని $person తెలియజేశారు';
  }

  @override
  String noticeDisputeResolved(String crop, String amount) {
    return '$crop సమస్య తీరింది. వాపసు: $amount.';
  }

  @override
  String noticePayoutSent(String amount, String crop) {
    return '$crop కోసం మీకు $amount పంపాం';
  }

  @override
  String noticeRated(String person, String crop) {
    return '$person మీ $cropకు రేటింగ్ ఇచ్చారు';
  }

  @override
  String get adminMarket => 'మార్కెట్ నిర్వహణ';

  @override
  String get adminWaiting => 'మీ కోసం వేచి ఉన్నవి';

  @override
  String get adminVerifications => 'ధృవీకరణలు';

  @override
  String get adminPayments => 'తనిఖీ చేయాల్సిన చెల్లింపులు';

  @override
  String get adminPayouts => 'పంపాల్సిన చెల్లింపులు';

  @override
  String get adminDisputes => 'సమస్యలు';

  @override
  String get adminInspections => 'తనిఖీలు';

  @override
  String get adminActiveListings => 'అమ్మకంలో ఉన్న పంటలు';

  @override
  String get adminOpenOrders => 'తెరిచి ఉన్న ఆర్డర్లు';

  @override
  String get adminMoneyHeld => 'భద్రంగా ఉన్న డబ్బు';

  @override
  String get adminSales => 'రైతులకు చెల్లించినది';

  @override
  String get adminTopCrops => 'ఎక్కువగా అమ్ముడైన పంటలు';

  @override
  String get adminTopRegions => 'ఎక్కువగా ఆర్డర్ చేసిన ప్రాంతాలు';

  @override
  String get adminMonths => 'నెలవారీ అమ్మకాలు';

  @override
  String get adminNothing => 'ఇక్కడ ఏమీ లేదు';

  @override
  String get adminApprove => 'ఆమోదించండి';

  @override
  String get adminReason => 'కారణం';

  @override
  String get adminPaymentArrived => 'డబ్బు వచ్చింది';

  @override
  String adminPaymentArrivedQ(String amount) {
    return '$amount వచ్చిందా?';
  }

  @override
  String adminPaymentArrivedText(String reference) {
    return 'ముందుగా బ్యాంకు ఖాతాలో లావాదేవీ నంబర్ $reference చూడండి.';
  }

  @override
  String get adminNotFound => 'కనబడలేదు';

  @override
  String get adminMarkPaid => 'పంపినట్లు గుర్తించండి';

  @override
  String get adminNoUpi => 'UPI ID లేదు. ఫోన్ చేయండి.';

  @override
  String get adminPayoutFarmer => 'రైతుకు';

  @override
  String get adminPayoutRefund => 'కొనుగోలుదారుకు వాపసు';

  @override
  String get adminRefundAmount => 'కొనుగోలుదారుకు వాపసు (₹)';

  @override
  String get adminDecision => 'నిర్ణయం';

  @override
  String get adminResolve => 'నిర్ణయం సేవ్ చేయండి';

  @override
  String get adminPassed => 'పాస్';

  @override
  String get adminFailed => 'పాస్ కాలేదు';

  @override
  String get adminReport => 'నివేదిక';

  @override
  String get adminOpenOrder => 'ఆర్డర్ తెరవండి';

  @override
  String get errorOrderMoved =>
      'ఆర్డర్ ఇప్పటికే ముందుకు సాగింది. రిఫ్రెష్ చేయండి.';

  @override
  String get errorPriceChanged => 'ఒక ధర మారింది. ఆర్డర్‌ను మళ్లీ చూడండి.';

  @override
  String get errorNotOnSale => 'ఈ పంట ఇప్పుడు అమ్మకంలో లేదు';

  @override
  String get errorLessLeft => 'మీరు కోరినంత ఇప్పుడు లేదు';

  @override
  String get errorTooSmall => 'రైతు ఇంత తక్కువ పరిమాణం అమ్మరు';

  @override
  String get errorOpenOffer => 'ఈ పంటకు మీ ఆఫర్ ఇప్పటికే ఉంది';

  @override
  String get errorOfferDone => 'ఈ ఆఫర్‌కు ఇప్పటికే జవాబిచ్చారు';

  @override
  String get errorOfferExpired => 'ఈ ఆఫర్ గడువు ముగిసింది';

  @override
  String get errorSampleAsked => 'మీరు ఇప్పటికే నమూనా కోరారు';

  @override
  String get errorReferenceUsed => 'ఈ లావాదేవీ నంబర్ ఇప్పటికే వాడారు';

  @override
  String get errorRefundTooLow => 'అప్పగించని పంట విలువైనా వాపసు ఇవ్వాలి';

  @override
  String get errorRefundTooHigh => 'వాపసు ఆర్డర్ కంటే ఎక్కువ ఉండకూడదు';

  @override
  String get errorNoVillage => 'పంట ఉన్న గ్రామాన్ని ఎంచుకోండి';

  @override
  String get errorNoMoreFiles => 'ఇక ఫైళ్లు జోడించలేరు';

  @override
  String get marketApply => 'చూపించండి';

  @override
  String get marketCheckFields => 'గుర్తించిన వివరాలు సరిచూడండి';

  @override
  String get marketGradeNeeded => 'నాణ్యతను ఎంచుకోండి';

  @override
  String get tabMandi => 'మండి ధరలు';

  @override
  String mandiUpdated(String date) {
    return '$date వరకు ధరలు';
  }

  @override
  String get mandiSearch => 'పంట వెతకండి';

  @override
  String get mandiFollowed => 'ఇష్టమైనవి';

  @override
  String get mandiAll => 'అన్ని పంటలు';

  @override
  String get mandiFollowHint => 'పంటపై నక్షత్రం నొక్కితే అది ఇక్కడ ఉంటుంది';

  @override
  String get mandiFollow => 'ఇష్టమైన వాటిలో చేర్చండి';

  @override
  String get mandiUnfollow => 'ఇష్టమైన వాటి నుండి తీసేయండి';

  @override
  String get mandiNoPrices => 'ఇంకా ధరలు రాలేదు. తర్వాత మళ్లీ చూడండి.';

  @override
  String get mandiNoneHere =>
      'ఈ ప్రాంతంలో ఇటీవలి ధరలు లేవు. పెద్ద ప్రాంతం ఎంచుకోండి.';

  @override
  String get mandiNotFound => 'ఈ పేరుతో పంట లేదు';

  @override
  String mandiMarketsValue(String count) {
    return 'మార్కెట్లు: $count';
  }

  @override
  String get mandiAverage => 'సగటు ధర';

  @override
  String get mandiPerQuintal => 'క్వింటాలుకు ₹';

  @override
  String mandiUp(String amount) {
    return '$amount పెరిగింది';
  }

  @override
  String mandiDown(String amount) {
    return '$amount తగ్గింది';
  }

  @override
  String get mandiSame => 'మార్పు లేదు';

  @override
  String get mandiSupport => 'మద్దతు ధర (MSP)';

  @override
  String mandiBelowSupport(String amount) {
    return 'సగటు ధర మద్దతు ధర కంటే $amount తక్కువ';
  }

  @override
  String get mandiTrend => 'ధరల మార్పు';

  @override
  String get mandiTrendFew => 'రెండు రోజుల ధరలు వచ్చాక ధరల మార్పు కనిపిస్తుంది';

  @override
  String mandiDaysValue(String days) {
    return '$days రోజులు';
  }

  @override
  String get mandiMarkets => 'మార్కెట్లు, ఎక్కువ ధర ముందు';

  @override
  String mandiRange(String low, String high) {
    return '$low నుండి $high';
  }

  @override
  String get mandiAllMarkets => 'అన్ని మార్కెట్లు';

  @override
  String get mandiSell => 'ఈ-మార్కెట్‌లో అమ్మండి';

  @override
  String get mandiSource => 'మూలం: AGMARKNET, data.gov.in';

  @override
  String marketBasisMandi(String count) {
    return '$count మండీల ధరల నుండి';
  }

  @override
  String get tabLoansShort => 'అప్పులు';

  @override
  String get inspectorTab => 'తనిఖీలు';

  @override
  String get inspectorHint => 'రైతును కలిసి పంటను తనిఖీ చేసి ఫలితం సేవ్ చేయండి';

  @override
  String get inspectorNothing => 'తనిఖీ కోసం ఏ పంటా వేచి లేదు';

  @override
  String get errorOwnInspection => 'మీ స్వంత పంటను మీరే తనిఖీ చేయలేరు';

  @override
  String get inspectorWaiting => 'తనిఖీ చేయాల్సినవి';

  @override
  String get inspectorDone => 'తనిఖీ చేసినవి';

  @override
  String get inspectorDoneNone => 'ఇక్కడ ఇంకా తనిఖీలు లేవు';

  @override
  String get inspectorName => 'తనిఖీ అధికారి';

  @override
  String get mandiMovers => 'ఎక్కువ మార్పు';

  @override
  String mandiEvery(String count) {
    return 'అన్నీ $count';
  }

  @override
  String mandiRising(String count) {
    return 'పెరిగినవి $count';
  }

  @override
  String mandiFalling(String count) {
    return 'తగ్గినవి $count';
  }

  @override
  String mandiPerKg(String amount) {
    return 'కిలోకు $amount';
  }

  @override
  String get mandiLowest => 'కనిష్ఠం';

  @override
  String get mandiHighest => 'గరిష్ఠం';

  @override
  String get mandiBest => 'అత్యుత్తమ ధర';

  @override
  String get mandiMine => 'నా పంటలు';

  @override
  String mandiSown(String year) {
    return '$yearలో వేసిన పంటలు';
  }

  @override
  String mandiNoneSown(String year) {
    return '$yearలో వేసిన పంటలను చేర్చండి, వాటి ధరలు ఇక్కడ కనిపిస్తాయి';
  }

  @override
  String get mandiCropNoPrice => 'ఈ ప్రాంతంలో ఇటీవలి ధర లేదు';

  @override
  String get askTitle => 'అగ్రివోను అడగండి';

  @override
  String get askHello => 'మీ సొంత వ్యవసాయ రికార్డుల గురించి అడగండి';

  @override
  String get askHow =>
      'మీరు ఏమి అడుగుతున్నారో మాత్రమే AI గుర్తిస్తుంది. మొత్తాలు నేరుగా మీ రికార్డుల నుండి వస్తాయి.';

  @override
  String get askHint => 'మీ ప్రశ్న రాయండి';

  @override
  String get askSend => 'పంపండి';

  @override
  String get askThinking => 'మీ రికార్డుల్లో చూస్తోంది…';

  @override
  String get askSlow => 'మొదటి ప్రశ్నకు ఒక నిమిషం పట్టవచ్చు';

  @override
  String get askNotReady =>
      'ప్రస్తుతం ప్రశ్నలు రాయడం అందుబాటులో లేదు. అయినా కింది ప్రశ్నను నొక్కవచ్చు.';

  @override
  String get askBusy =>
      'ప్రస్తుతం చాలా మంది అడుగుతున్నారు. కొద్దిసేపటి తర్వాత ప్రయత్నించండి.';

  @override
  String get askSummary => 'నా వ్యవసాయం ఎలా ఉంది?';

  @override
  String get askProfit => 'నా లాభం ఎంత?';

  @override
  String get askCrops => 'ఏ పంట బాగుంది?';

  @override
  String get askUnpaid => 'ఇంకా ఎవరికి డబ్బు ఇవ్వాలి?';

  @override
  String get askLoansTaken => 'నేను ఎంత అప్పు తీర్చాలి?';

  @override
  String get askLoansGiven => 'నాకు ఎవరు తిరిగి ఇవ్వాలి?';

  @override
  String get askSown => 'నేను ఏ పంటలు వేశాను?';

  @override
  String get askCompare => 'గత సంవత్సరాలతో పోల్చండి';

  @override
  String get askSaySummary => 'ఒక్క చూపులో మీ వ్యవసాయం';

  @override
  String askSayProfit(String amount) {
    return 'మీకు $amount లాభం వచ్చింది';
  }

  @override
  String askSayLoss(String amount) {
    return 'మీకు $amount నష్టం వచ్చింది';
  }

  @override
  String get askSayEven => 'లాభం లేదు, నష్టం లేదు';

  @override
  String askSaySpent(String amount) {
    return 'మీరు $amount ఖర్చు చేశారు';
  }

  @override
  String askSayEarned(String amount) {
    return 'మీరు $amount సంపాదించారు';
  }

  @override
  String askSayBest(String crop) {
    return 'ఉత్తమ పంట: $crop';
  }

  @override
  String get askSayNoMoney => 'ఖర్చు, ఆదాయం ఏవీ నమోదు కాలేదు';

  @override
  String askSayUnpaid(String amount) {
    return 'మీరు ఇంకా $amount చెల్లించాలి';
  }

  @override
  String get askSayAllPaid => 'అన్నీ చెల్లించారు';

  @override
  String askSayOwed(String amount) {
    return 'మీరు $amount అప్పు తీర్చాలి';
  }

  @override
  String get askSayNoneOwed => 'మీరు తీర్చాల్సిన అప్పు లేదు';

  @override
  String askSayLent(String amount) {
    return 'మీకు $amount తిరిగి రావాలి';
  }

  @override
  String get askSayNoneLent => 'మీకు ఎవరూ తిరిగి ఇవ్వాల్సింది లేదు';

  @override
  String askSaySown(String count) {
    return 'మీరు వేసిన పంటలు: $count';
  }

  @override
  String get askSayNoneSown => 'వేసిన పంటలు ఏవీ నమోదు కాలేదు';

  @override
  String get askSayYears => 'మీ గత సంవత్సరాలు';

  @override
  String askSayMissing(String crop) {
    return '$crop గురించి మీ రికార్డులు లేవు';
  }

  @override
  String get askSayOther =>
      'నేను మీ సొంత రికార్డుల గురించి మాత్రమే చెప్పగలను: లాభం, ఖర్చు, పంటలు, చెల్లింపులు, అప్పులు. కింది ప్రశ్నను నొక్కండి.';

  @override
  String get askSpent => 'ఖర్చు';

  @override
  String get askStillToPay => 'ఇంకా చెల్లించాలి';

  @override
  String get askToRepay => 'మీరు తీర్చాల్సిన అప్పు';

  @override
  String get askToGetBack => 'మీకు తిరిగి రావాల్సింది';

  @override
  String askOfInterest(String amount) {
    return 'ఇందులో వడ్డీ $amount';
  }

  @override
  String get askAllYears => 'అన్ని సంవత్సరాలు';

  @override
  String get askWithInterest => 'ఈ రోజు వరకు వడ్డీతో కలిపి';
}

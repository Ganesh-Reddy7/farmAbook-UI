// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_texts.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppTextsHi extends AppTexts {
  AppTextsHi([String locale = 'hi']) : super(locale);

  @override
  String get cancel => 'रद्द करें';

  @override
  String get close => 'बंद करें';

  @override
  String get clear => 'हटाएँ';

  @override
  String get edit => 'बदलें';

  @override
  String get save => 'सेव करें';

  @override
  String get remove => 'हटाएँ';

  @override
  String get search => 'खोजें';

  @override
  String get nothingFound => 'कुछ नहीं मिला';

  @override
  String get tryAgain => 'फिर कोशिश करें';

  @override
  String get loading => 'लोड हो रहा है…';

  @override
  String get pleaseWait => 'कृपया रुकें';

  @override
  String acresValue(String value) {
    return '$value एकड़';
  }

  @override
  String get errorUnknown => 'कुछ गड़बड़ हो गई। फिर कोशिश करें।';

  @override
  String errorStatus(Object code) {
    return 'कुछ गड़बड़ हो गई ($code)';
  }

  @override
  String errorTapToRetry(String error) {
    return '$error. फिर कोशिश करने के लिए दबाएँ।';
  }

  @override
  String get errorSessionExpired =>
      'आपका लॉगिन समय खत्म हो गया। फिर से लॉगिन करें।';

  @override
  String get errorTimeout => 'सर्वर से जवाब आने में बहुत देर लगी';

  @override
  String get errorNoConnection => 'सर्वर से कनेक्ट नहीं हो सका';

  @override
  String get errorInvalidResponse => 'सर्वर से सही जवाब नहीं मिला';

  @override
  String get errorProfileIncomplete => 'पहले अपनी किसान प्रोफ़ाइल पूरी करें';

  @override
  String get errorAccessDenied => 'आपको इसे देखने की अनुमति नहीं है';

  @override
  String get errorWrongLogin => 'मोबाइल नंबर या पासवर्ड गलत है';

  @override
  String get errorAccountDisabled => 'यह खाता बंद कर दिया गया है';

  @override
  String get errorAccountLocked =>
      'कई बार गलत कोशिश हुई। कुछ देर बाद फिर कोशिश करें।';

  @override
  String get errorTooManyWrong =>
      'कई बार गलत कोशिश हुई। कुछ देर बाद फिर कोशिश करें।';

  @override
  String get errorWrongPassword => 'यह आपका मौजूदा पासवर्ड नहीं है';

  @override
  String get errorPhoneTaken => 'यह मोबाइल नंबर पहले से दर्ज है';

  @override
  String get errorEmailTaken => 'यह ईमेल पहले से दर्ज है';

  @override
  String get errorAadhaarTaken => 'यह आधार नंबर पहले से दर्ज है';

  @override
  String get errorPhotoType => 'JPEG या PNG फ़ोटो चुनें';

  @override
  String get errorPhotoTooLarge => 'फ़ोटो का साइज़ बहुत बड़ा है';

  @override
  String get errorSaveDetails => 'आपका विवरण सेव नहीं हो सका';

  @override
  String get tagline => 'समझदारी से खेती।\nज़्यादा मुनाफ़ा।';

  @override
  String get tabDashboard => 'डैशबोर्ड';

  @override
  String get tabLoans => 'कर्ज़';

  @override
  String get tabTractor => 'ट्रैक्टर';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get language => 'भाषा';

  @override
  String get chooseLanguage => 'भाषा चुनें';

  @override
  String get welcomeBack => 'आपका स्वागत है';

  @override
  String get signInSubtitle => 'अपनी खेती का हिसाब रखने के लिए लॉगिन करें।';

  @override
  String get signIn => 'लॉगिन करें';

  @override
  String get password => 'पासवर्ड';

  @override
  String get enterPassword => 'अपना पासवर्ड डालें';

  @override
  String get showPassword => 'पासवर्ड दिखाएँ';

  @override
  String get hidePassword => 'पासवर्ड छिपाएँ';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get forgotPasswordTitle => 'पासवर्ड भूल गए?';

  @override
  String get forgotPasswordText =>
      'ऐप में पासवर्ड रीसेट करने की सुविधा अभी नहीं है।';

  @override
  String get newToApp => 'FarmAbook पर नए हैं?';

  @override
  String get createAccount => 'खाता बनाएँ';

  @override
  String get accountCreated =>
      'खाता बन गया। लॉगिन करने के लिए अपना पासवर्ड डालें।';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get enterMobile => 'अपना मोबाइल नंबर डालें';

  @override
  String get enterTenDigits => 'पूरे 10 अंक डालें';

  @override
  String get enterIndianMobile => 'सही भारतीय मोबाइल नंबर डालें';

  @override
  String get strengthTooShort => 'छोटा';

  @override
  String get strengthWeak => 'कमज़ोर';

  @override
  String get strengthGood => 'ठीक';

  @override
  String get strengthStrong => 'मज़बूत';

  @override
  String get createYourAccount => 'अपना खाता बनाएँ';

  @override
  String get registerSubtitle => 'आप अपने मोबाइल नंबर से लॉगिन करेंगे।';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get enterFullName => 'अपना पूरा नाम डालें';

  @override
  String get email => 'ईमेल';

  @override
  String get enterEmail => 'सही ईमेल डालें';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get haveAccount => 'पहले से खाता है?';

  @override
  String get role => 'भूमिका';

  @override
  String get roleFarmer => 'किसान';

  @override
  String get selectRole => 'भूमिका चुनें';

  @override
  String get loadingRoles => 'भूमिकाएँ लोड हो रही हैं…';

  @override
  String get tapToTryAgain => 'फिर कोशिश करें';

  @override
  String get rolesFailed => 'भूमिकाएँ लोड नहीं हो सकीं';

  @override
  String get setPassword => 'पासवर्ड बनाएँ';

  @override
  String setPasswordFor(String phone) {
    return '+91 $phone वाले खाते के लिए।';
  }

  @override
  String get passwordMin => 'पासवर्ड में कम से कम 8 अक्षर होने चाहिए';

  @override
  String get confirmPassword => 'पासवर्ड दोबारा डालें';

  @override
  String get passwordsDoNotMatch => 'पासवर्ड एक जैसे नहीं हैं';

  @override
  String get acceptTerms => 'मैं सेवा की शर्तों और गोपनीयता नीति से सहमत हूँ';

  @override
  String get acceptTermsFirst => 'आगे बढ़ने के लिए शर्तें स्वीकार करें';

  @override
  String stepOf(Object step, Object total) {
    return 'चरण $step / $total';
  }

  @override
  String hiName(String name) {
    return 'नमस्ते $name,';
  }

  @override
  String get finishProfile => 'आइए आपकी प्रोफ़ाइल पूरी करें';

  @override
  String get farmerDetails => 'किसान का विवरण';

  @override
  String get farmerDetailsHint =>
      'इस जानकारी से हम आपके खेत के लिए सही सुझाव दे सकते हैं।';

  @override
  String get fullNameTitle => 'पूरा नाम';

  @override
  String get exampleName => 'जैसे रमेश कुमार';

  @override
  String get pleaseEnterName => 'अपना नाम डालें';

  @override
  String get dateOfBirthTitle => 'जन्म तारीख';

  @override
  String get aadhaarTitle => 'आधार नंबर';

  @override
  String get aadhaarHint => '12 अंकों का आधार नंबर';

  @override
  String get pleaseEnterAadhaar => 'अपना आधार नंबर डालें';

  @override
  String get aadhaarDigits => 'आधार नंबर में 12 अंक होने चाहिए';

  @override
  String get farmSizeTitle => 'खेत का आकार (एकड़ में)';

  @override
  String get exampleFarmSize => 'जैसे 2.5';

  @override
  String get pleaseEnterFarmSize => 'अपने खेत का आकार डालें';

  @override
  String get validFarmSize => 'सही आकार डालें';

  @override
  String get pincodeHint => '6 अंकों का पिनकोड';

  @override
  String get pleaseEnterPincode => 'अपना पिनकोड डालें';

  @override
  String get pincodeDigits => 'पिनकोड में 6 अंक होने चाहिए';

  @override
  String get location => 'स्थान';

  @override
  String get selectDateOfBirth => 'जन्म तारीख चुनें';

  @override
  String get selectGender => 'लिंग चुनें';

  @override
  String get needDateOfBirth => 'अपनी जन्म तारीख चुनें';

  @override
  String get needGender => 'अपना लिंग चुनें';

  @override
  String get needVillage => 'अपना गाँव चुनें';

  @override
  String get saveAndContinue => 'सेव करके आगे बढ़ें';

  @override
  String get genderMale => 'पुरुष';

  @override
  String get genderFemale => 'महिला';

  @override
  String get genderOther => 'अन्य';

  @override
  String get state => 'राज्य';

  @override
  String get district => 'ज़िला';

  @override
  String get subDistrict => 'तहसील';

  @override
  String get village => 'गाँव';

  @override
  String get selectState => 'राज्य चुनें';

  @override
  String get selectDistrict => 'ज़िला चुनें';

  @override
  String get selectSubDistrict => 'तहसील चुनें';

  @override
  String get selectVillage => 'गाँव चुनें';

  @override
  String get selectStateFirst => 'पहले राज्य चुनें';

  @override
  String get selectDistrictFirst => 'पहले ज़िला चुनें';

  @override
  String get selectSubDistrictFirst => 'पहले तहसील चुनें';

  @override
  String get couldNotLoadRetry => 'लोड नहीं हुआ · फिर कोशिश के लिए दबाएँ';

  @override
  String get noOptions => 'कोई विकल्प नहीं है';

  @override
  String get myLand => 'मेरी ज़मीन';

  @override
  String get addLand => 'ज़मीन जोड़ें';

  @override
  String get saveLand => 'ज़मीन सेव करें';

  @override
  String get noLand => 'अभी कोई ज़मीन नहीं जोड़ी गई।';

  @override
  String get removeLand => 'ज़मीन हटाएँ';

  @override
  String get removeLandTitle => 'यह ज़मीन हटाएँ?';

  @override
  String removeLandText(String land) {
    return '$land आपकी ज़मीन की सूची से हट जाएगी। इस पर दर्ज फसलें आपकी फसल सूची में बनी रहेंगी।';
  }

  @override
  String get landRemoved => 'ज़मीन हटा दी गई';

  @override
  String get pleaseSelectVillage => 'गाँव चुनें';

  @override
  String get area => 'क्षेत्रफल';

  @override
  String get enterArea => 'क्षेत्रफल डालें, कम से कम 0.01';

  @override
  String get areaTooLarge => 'यह क्षेत्रफल बहुत ज़्यादा है';

  @override
  String get unit => 'माप';

  @override
  String get surveyOptional => 'सर्वे नंबर (वैकल्पिक)';

  @override
  String get ownershipOptional => 'मालिकाना हक (वैकल्पिक)';

  @override
  String get sizeUnknown => 'एकड़ में आकार पता नहीं';

  @override
  String get unknownVillage => 'अज्ञात गाँव';

  @override
  String surveyTitle(String village, String number) {
    return '$village · सर्वे $number';
  }

  @override
  String get unitAcre => 'एकड़';

  @override
  String get unitHectare => 'हेक्टेयर';

  @override
  String get unitGuntha => 'गुंठा';

  @override
  String get unitBigha => 'बीघा';

  @override
  String get unitKanal => 'कनाल';

  @override
  String get unitMarla => 'मरला';

  @override
  String get unitCent => 'सेंट';

  @override
  String get unitSquareFeet => 'वर्ग फ़ुट';

  @override
  String get unitSquareMeter => 'वर्ग मीटर';

  @override
  String get ownOwned => 'अपनी';

  @override
  String get ownLeased => 'पट्टे पर';

  @override
  String get ownSharecropped => 'बटाई पर';

  @override
  String get ownSharedFamily => 'साझा पारिवारिक ज़मीन';

  @override
  String get ownGovernment => 'सरकार से मिली';

  @override
  String get ownDisputed => 'विवादित';

  @override
  String get logOutTitle => 'लॉगआउट करें?';

  @override
  String get logOutText =>
      'आपके रिकॉर्ड सुरक्षित रहेंगे। आप कभी भी फिर लॉगिन कर सकते हैं।';

  @override
  String get logOut => 'लॉगआउट करें';

  @override
  String get lockTurnOn => 'ऐप लॉक चालू करें';

  @override
  String get lockTurnOff => 'ऐप लॉक बंद करें';

  @override
  String get setScreenLock => 'पहले अपने फ़ोन में स्क्रीन लॉक लगाएँ';

  @override
  String get allowNotifications =>
      'फ़ोन की सेटिंग में FarmAbook को नोटिफ़िकेशन की अनुमति दें';

  @override
  String get remindersFailed => 'यहाँ रिमाइंडर काम नहीं करते';

  @override
  String get openAppOn => 'ऐप इस पेज पर खुले';

  @override
  String get reportsAndRecords => 'रिपोर्ट और रिकॉर्ड';

  @override
  String get reports => 'रिपोर्ट';

  @override
  String get reportsHint => 'साल का हिसाब देखें और भेजें';

  @override
  String get tractorClients => 'ट्रैक्टर के ग्राहक';

  @override
  String get tractorClientsHint => 'किया गया काम और बकाया पैसा';

  @override
  String get interestCalculator => 'ब्याज का हिसाब';

  @override
  String get accountAndSecurity => 'खाता और सुरक्षा';

  @override
  String get personalDetails => 'निजी विवरण';

  @override
  String get personalDetailsFarmer => 'नाम, ईमेल, पता और खेत';

  @override
  String get personalDetailsOther => 'नाम और ईमेल';

  @override
  String get changePassword => 'पासवर्ड बदलें';

  @override
  String get appLock => 'ऐप लॉक';

  @override
  String get appLockHint => 'फ़िंगरप्रिंट या फ़ोन के पिन से खोलें';

  @override
  String get reminders => 'रिमाइंडर';

  @override
  String get loans => 'कर्ज़';

  @override
  String get loanRemindersHint => 'कर्ज़ की तारीख से एक हफ़्ता पहले और उसी दिन';

  @override
  String get tractorJobs => 'ट्रैक्टर के काम';

  @override
  String get jobRemindersHint => 'काम शुरू होने से एक घंटा पहले';

  @override
  String get settings => 'सेटिंग';

  @override
  String get help => 'मदद';

  @override
  String get howAppWorks => 'ऐप कैसे काम करता है';

  @override
  String get about => 'ऐप के बारे में';

  @override
  String versionLabel(String version) {
    return 'वर्शन $version';
  }

  @override
  String get closeAccount => 'खाता बंद करें';

  @override
  String get yourParcels => 'आपकी ज़मीन';

  @override
  String landSummary(int count, String acres) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ज़मीन के $count टुकड़े',
    );
    return '$_temp0, $acres एकड़';
  }

  @override
  String get completeProfile => 'अपनी प्रोफ़ाइल पूरी करें';

  @override
  String addYour(String details) {
    return 'ये जोड़ें: $details';
  }

  @override
  String get missingDateOfBirth => 'जन्म तारीख';

  @override
  String get missingGender => 'लिंग';

  @override
  String get missingAadhaar => 'आधार';

  @override
  String get missingFarmSize => 'खेत का आकार';

  @override
  String get missingVillage => 'गाँव';

  @override
  String get missingPincode => 'पिनकोड';

  @override
  String get theme => 'थीम';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeAuto => 'ऑटो';

  @override
  String get themeAutoHint => 'फ़ोन की सेटिंग के अनुसार बदलती है';

  @override
  String profitInYear(String year) {
    return '$year का मुनाफ़ा';
  }

  @override
  String get showAmounts => 'रकम दिखाएँ';

  @override
  String get hideAmounts => 'रकम छिपाएँ';

  @override
  String get income => 'कुल आमदनी';

  @override
  String get spending => 'कुल खर्च';

  @override
  String get youLent => 'आपने दिया';

  @override
  String get youOwe => 'आपको देना है';

  @override
  String get returns => 'आमदनी';

  @override
  String get investment => 'लागत';

  @override
  String get expenses => 'खर्चे';

  @override
  String get profit => 'मुनाफ़ा';

  @override
  String get loss => 'घाटा';

  @override
  String get totalProfit => 'कुल मुनाफ़ा';

  @override
  String get totalLoss => 'कुल घाटा';

  @override
  String get crops => 'फसलें';

  @override
  String nothingRecorded(String year) {
    return '$year में कुछ दर्ज नहीं है';
  }

  @override
  String incomeAndSpending(String income, String spending) {
    return 'आमदनी $income, खर्च $spending';
  }

  @override
  String get openLoansToday => 'आज तक के बाकी कर्ज़';

  @override
  String get openLoansNote => 'चुना हुआ साल कोई भी हो, आज तक के ब्याज के साथ।';

  @override
  String get lastFiveYears => 'पिछले पाँच साल की फसलें';

  @override
  String get selectYear => 'साल चुनें';

  @override
  String get shareStatement => 'हिसाब भेजें';

  @override
  String get shareAsPdf => 'PDF भेजें';

  @override
  String get sendOnWhatsApp => 'WhatsApp पर भेजें';

  @override
  String get copyText => 'टेक्स्ट कॉपी करें';

  @override
  String get pdfFailed => 'PDF नहीं बन सका';

  @override
  String get statementCopied => 'हिसाब कॉपी हो गया';

  @override
  String get whatsAppFailed => 'WhatsApp नहीं खुल सका';

  @override
  String statementTitle(String year) {
    return 'FarmAbook हिसाब, $year';
  }

  @override
  String get statementPeriod => 'साल का हिसाब, अप्रैल से मार्च';

  @override
  String madeOn(String date) {
    return 'बनाने की तारीख $date';
  }

  @override
  String get summary => 'सारांश';

  @override
  String openLoansOn(String date) {
    return '$date तक के बाकी कर्ज़, ब्याज के साथ';
  }

  @override
  String labelValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get account => 'खाता';

  @override
  String get name => 'नाम';

  @override
  String get dateOfBirth => 'जन्म तारीख';

  @override
  String get gender => 'लिंग';

  @override
  String get aadhaarNumber => 'आधार नंबर';

  @override
  String get farmSize => 'खेत का आकार';

  @override
  String get address => 'पता';

  @override
  String get pincode => 'पिनकोड';

  @override
  String get notAdded => 'नहीं जोड़ा गया';

  @override
  String get detailsSaved => 'विवरण सेव हो गया';

  @override
  String get editDetails => 'विवरण बदलें';

  @override
  String get pleaseEnterEmail => 'सही ईमेल डालें';

  @override
  String mobileIsLogin(String phone) {
    return 'आप मोबाइल नंबर $phone से लॉगिन करते हैं। इसे यहाँ नहीं बदला जा सकता।';
  }

  @override
  String get newAadhaar => 'नया आधार नंबर (वैकल्पिक)';

  @override
  String savedValue(String value) {
    return 'सेव किया हुआ: $value';
  }

  @override
  String get farmSizeInAcres => 'खेत का आकार (एकड़ में)';

  @override
  String get farmSizeNote =>
      'मेरी ज़मीन में नई ज़मीन जोड़ने पर खेत का आकार आपकी कुल ज़मीन के बराबर हो जाता है।';

  @override
  String mustBeDigits(Object count) {
    return '$count अंक होने चाहिए';
  }

  @override
  String get profilePhoto => 'प्रोफ़ाइल फ़ोटो';

  @override
  String get photoGallery => 'गैलरी से चुनें';

  @override
  String get photoCamera => 'फ़ोटो खींचें';

  @override
  String get photoRemove => 'फ़ोटो हटाएँ';

  @override
  String get photoOpenFailed => 'कैमरा या गैलरी नहीं खुल सकी';

  @override
  String get photoChange => 'फ़ोटो बदलें';

  @override
  String get saving => 'सेव हो रहा है…';

  @override
  String get passwordChanged => 'पासवर्ड बदल गया';

  @override
  String get currentPassword => 'मौजूदा पासवर्ड';

  @override
  String get enterCurrentPassword => 'अपना मौजूदा पासवर्ड डालें';

  @override
  String get newPassword => 'नया पासवर्ड';

  @override
  String get useAtLeast8 => 'कम से कम 8 अक्षर डालें';

  @override
  String get useAtMost72 => '72 से ज़्यादा अक्षर न डालें';

  @override
  String get passwordNotNew => 'ऐसा पासवर्ड चुनें जो अभी इस्तेमाल में न हो';

  @override
  String get repeatPassword => 'नया पासवर्ड दोबारा डालें';

  @override
  String get passwordsDiffer => 'पासवर्ड एक जैसे नहीं हैं';

  @override
  String get showPasswords => 'पासवर्ड दिखाएँ';

  @override
  String get closeAccountTitle => 'अपना खाता बंद करें?';

  @override
  String get closeAccountText =>
      'आप लॉगआउट हो जाएँगे और फिर लॉगिन नहीं कर सकेंगे।';

  @override
  String get whatHappens => 'क्या होगा';

  @override
  String get closeNoLogin => 'आप फिर लॉगिन नहीं कर सकेंगे।';

  @override
  String get closeRecordsKept => 'आपके रिकॉर्ड रखे जाएँगे, मिटाए नहीं जाएँगे।';

  @override
  String get closeNumberKept =>
      'आपका मोबाइल नंबर और ईमेल दर्ज रहेंगे, इसलिए उनसे दोबारा खाता नहीं बना सकेंगे।';

  @override
  String get closeNoReopen => 'आप खुद खाता दोबारा चालू नहीं कर सकेंगे।';

  @override
  String get confirmWithPassword => 'पक्का करने के लिए अपना पासवर्ड डालें';

  @override
  String get yourPassword => 'आपका पासवर्ड';

  @override
  String get closing => 'बंद हो रहा है…';

  @override
  String get unlockApp => 'FarmAbook अनलॉक करें';

  @override
  String get noScreenLock =>
      'इस फ़ोन में स्क्रीन लॉक नहीं है। लॉक लगाएँ, या लॉगआउट करके फिर लॉगिन करें।';

  @override
  String get appLocked => 'FarmAbook लॉक है';

  @override
  String get unlock => 'अनलॉक करें';

  @override
  String get loanInWeek => 'कर्ज़ की तारीख में एक हफ़्ता बाकी';

  @override
  String get loanToday => 'आज कर्ज़ की तारीख है';

  @override
  String lentMaturesOn(String name, String date) {
    return '$name को दिए कर्ज़ की तारीख $date है';
  }

  @override
  String owedMaturesOn(String name, String date) {
    return '$name से लिए कर्ज़ की तारीख $date है';
  }

  @override
  String lentMaturesToday(String name) {
    return '$name को दिए कर्ज़ की तारीख आज है';
  }

  @override
  String owedMaturesToday(String name) {
    return '$name से लिए कर्ज़ की तारीख आज है';
  }

  @override
  String get jobInHour => 'एक घंटे में ट्रैक्टर का काम';

  @override
  String jobAt(String job, String client, String time) {
    return '$client के लिए $job, $time बजे';
  }

  @override
  String get remindersChannelHint => 'कर्ज़ की तारीखें और ट्रैक्टर के काम';

  @override
  String get couldNotOpen => 'यह नहीं खुल सका';

  @override
  String get contactUs => 'हमसे संपर्क करें';

  @override
  String get call => 'कॉल करें';

  @override
  String get questions => 'सवाल';

  @override
  String get aboutText => 'फसल, कर्ज़ और ट्रैक्टर के काम का एक ही बहीखाता।';

  @override
  String get licences => 'ओपन सोर्स लाइसेंस';

  @override
  String get helpYearQ => 'साल में कौन से महीने गिने जाते हैं?';

  @override
  String get helpYearA =>
      'साल अप्रैल से मार्च तक चलता है। 2026-27 यानी अप्रैल 2026 से मार्च 2027। फसल, ट्रैक्टर और रिपोर्ट, सब में यही साल चलता है।';

  @override
  String get helpProfitQ => 'मेरा मुनाफ़ा कैसे निकाला जाता है?';

  @override
  String get helpProfitA =>
      'फसल और ट्रैक्टर की आमदनी जोड़कर उसमें से फसल की लागत और ट्रैक्टर के खर्चे घटाए जाते हैं। कर्ज़ मुनाफ़े में नहीं जुड़ता, अलग दिखाया जाता है।';

  @override
  String get helpCropQ => 'फसल कैसे दर्ज करें?';

  @override
  String get helpCropA =>
      'प्रोफ़ाइल, मेरी ज़मीन में अपनी ज़मीन जोड़ें। फिर डैशबोर्ड, फसलें खोलकर उस ज़मीन पर फसल जोड़ें। लागत और आमदनी उसी फसल में जोड़ी जाती है।';

  @override
  String get helpClientQ => 'ट्रैक्टर का काम ग्राहक के हिसाब में कैसे जोड़ें?';

  @override
  String get helpClientA =>
      'आमदनी जोड़ते समय सेव किया हुआ ग्राहक चुनें। सिर्फ़ नाम लिखने पर वह आपकी आमदनी में दिखेगी, लेकिन ग्राहक के हिसाब में नहीं जुड़ेगी।';

  @override
  String get helpJobQ => 'ट्रैक्टर का काम क्या है?';

  @override
  String get helpJobA =>
      'बाद में करने के लिए तय किया गया काम। ट्रैक्टर पेज पर घड़ी का बटन दबाकर काम जोड़ें, शुरू करें और खत्म करें। कमाया हुआ पैसा दर्ज करने के लिए आमदनी भी जोड़ें।';

  @override
  String get helpShareQ => 'अपना हिसाब कैसे भेजें?';

  @override
  String get helpShareA =>
      'प्रोफ़ाइल, रिपोर्ट खोलें, साल चुनें और हिसाब भेजें दबाएँ। आप PDF या WhatsApp पर भेज सकते हैं, या टेक्स्ट कॉपी कर सकते हैं।';

  @override
  String errorWithRetry(String error) {
    return '$error · फिर कोशिश के लिए दबाएँ';
  }

  @override
  String get noData => 'दिखाने के लिए कुछ नहीं है';

  @override
  String get noDataHint => 'जानकारी आने पर यहाँ दिखेगी।';

  @override
  String get year => 'साल';

  @override
  String get date => 'तारीख';

  @override
  String get all => 'सभी';

  @override
  String get total => 'कुल';

  @override
  String get paid => 'चुकाया';

  @override
  String get unpaid => 'बाकी';

  @override
  String amountUnpaid(String amount) {
    return '$amount बाकी';
  }

  @override
  String get investments => 'लागत';

  @override
  String get profitOrLoss => 'मुनाफ़ा/घाटा';

  @override
  String get profitOrLossPercent => 'मुनाफ़ा/घाटा %';

  @override
  String get quantity => 'मात्रा';

  @override
  String quantityValue(String value) {
    return 'मात्रा $value';
  }

  @override
  String investedAmount(String amount) {
    return 'लागत $amount';
  }

  @override
  String returnsAmount(String amount) {
    return 'आमदनी $amount';
  }

  @override
  String get seasonKharif => 'खरीफ';

  @override
  String get seasonRabi => 'रबी';

  @override
  String get seasonSummer => 'ज़ायद';

  @override
  String get seasonYearly => 'साल भर';

  @override
  String get crop => 'फसल';

  @override
  String get cropYear => 'फसल का साल';

  @override
  String get unknownCrop => 'अज्ञात फसल';

  @override
  String get noCrop => 'कोई फसल नहीं';

  @override
  String get addCrop => 'फसल जोड़ें';

  @override
  String get saveCrop => 'फसल सेव करें';

  @override
  String get removeCrop => 'फसल हटाएँ';

  @override
  String get cropRemoved => 'फसल हटा दी गई';

  @override
  String get cropSaved => 'फसल सेव हो गई';

  @override
  String get cropSavedTooLarge =>
      'फसल सेव हो गई। इस ज़मीन की फसलें अब मिलकर ज़मीन के आकार से ज़्यादा हैं।';

  @override
  String removeCropTitle(String crop) {
    return '$crop हटाएँ?';
  }

  @override
  String removeCropText(String season, String year) {
    return 'यह $season $year से हट जाएगी। इसके लिए दर्ज पैसा आपकी लागत और आमदनी में बना रहेगा।';
  }

  @override
  String noCropsInYear(String year) {
    return '$year में कोई फसल दर्ज नहीं है।';
  }

  @override
  String noSeasonCropsInYear(String season, String year) {
    return '$year में $season की कोई फसल दर्ज नहीं है।';
  }

  @override
  String cropCountAndArea(int count, String acres) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फसलें',
      one: '1 फसल',
    );
    return '$_temp0 · $acres एकड़';
  }

  @override
  String get landNotInList => 'यह ज़मीन अब आपकी सूची में नहीं है';

  @override
  String sownOn(String date) {
    return 'बुआई $date';
  }

  @override
  String alreadyRecorded(String crop, String season, String year) {
    return '$season $year के लिए यहाँ $crop पहले से दर्ज है। सेव करने पर उसका क्षेत्रफल और तारीखें बदल जाएँगी।';
  }

  @override
  String onlyAcresFree(String acres) {
    return 'इस ज़मीन पर सिर्फ़ $acres एकड़ खाली है। अगर आप मिश्रित खेती करते हैं तो आगे बढ़ें।';
  }

  @override
  String get replaceCropTitle => 'इस फसल को बदलें?';

  @override
  String get notEnoughLand => 'पर्याप्त खाली ज़मीन नहीं है';

  @override
  String get replace => 'बदलें';

  @override
  String get saveAnyway => 'फिर भी सेव करें';

  @override
  String get selectLand => 'ज़मीन चुनें';

  @override
  String get chooseCropFirst => 'फसल चुनें';

  @override
  String get harvestAfterSowing => 'कटाई की तारीख बुआई के बाद की होनी चाहिए';

  @override
  String get addLandFirst =>
      'पहले अपनी ज़मीन जोड़ें, फिर उस पर फसलें दर्ज करें।';

  @override
  String get land => 'ज़मीन';

  @override
  String get season => 'मौसम';

  @override
  String get areaInAcres => 'क्षेत्रफल (एकड़ में)';

  @override
  String get sowingDateOptional => 'बुआई की तारीख (वैकल्पिक)';

  @override
  String get harvestDateOptional => 'कटाई, अनुमान (वैकल्पिक)';

  @override
  String get freeLandFailed => 'कितनी ज़मीन खाली है, यह पता नहीं चल सका';

  @override
  String get freeLandChecking => 'खाली ज़मीन देखी जा रही है…';

  @override
  String get landSizeUnknown => 'यह ज़मीन कितने एकड़ है, पता नहीं';

  @override
  String freeLand(String free, String total) {
    return 'इस मौसम में $total में से $free एकड़ खाली';
  }

  @override
  String get chooseCrop => 'फसल चुनें';

  @override
  String get searchCrops => 'फसल खोजें';

  @override
  String get noCropsFound => 'कोई फसल नहीं मिली।';

  @override
  String get addReturn => 'आमदनी जोड़ें';

  @override
  String get saveReturn => 'आमदनी सेव करें';

  @override
  String get returnSaved => 'आमदनी सेव हो गई';

  @override
  String get removeReturn => 'आमदनी हटाएँ';

  @override
  String get removeReturnTitle => 'यह आमदनी हटाएँ?';

  @override
  String removeReturnText(String crop, String amount, String date) {
    return '$crop, $amount, $date: यह आपके रिकॉर्ड से हट जाएगी।';
  }

  @override
  String get returnRemoved => 'आमदनी हटा दी गई';

  @override
  String noReturnsInYear(String year) {
    return '$year में कोई आमदनी दर्ज नहीं है।';
  }

  @override
  String get received => 'मिला';

  @override
  String get returnsByCrop => 'फसल के हिसाब से आमदनी';

  @override
  String get allReturns => 'सारी आमदनी';

  @override
  String get pleaseSelectCrop => 'फसल चुनें';

  @override
  String get amountReceived => 'मिली रकम (₹)';

  @override
  String get enterValidAmount => 'सही रकम डालें';

  @override
  String get quantityOptional => 'मात्रा (वैकल्पिक)';

  @override
  String get enterValidQuantity => 'सही मात्रा डालें';

  @override
  String get noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get addInvestment => 'लागत जोड़ें';

  @override
  String get saveInvestment => 'लागत सेव करें';

  @override
  String get investmentSaved => 'लागत सेव हो गई';

  @override
  String get removeInvestment => 'लागत हटाएँ';

  @override
  String get removeInvestmentTitle => 'यह लागत हटाएँ?';

  @override
  String removeInvestmentText(String description, String amount) {
    return '$description, $amount: यह आपके रिकॉर्ड से हट जाएगी।';
  }

  @override
  String get savedNotReloaded => 'सेव हो गया, लेकिन नई जानकारी लोड नहीं हो सकी';

  @override
  String get markAsPaid => 'चुकाया हुआ मानें';

  @override
  String get markAsUnpaid => 'बाकी मानें';

  @override
  String nothingInYear(String year) {
    return '$year में कुछ दर्ज नहीं है।';
  }

  @override
  String get spendingByCrop => 'फसल के हिसाब से खर्च';

  @override
  String get allInvestments => 'सारी लागत';

  @override
  String get noDescription => 'कोई विवरण नहीं';

  @override
  String get whatFor => 'किस लिए?';

  @override
  String get enterWhatFor => 'किस लिए था, यह लिखें';

  @override
  String get enterTheName => 'नाम डालें';

  @override
  String get expense => 'खर्च';

  @override
  String get worker => 'मज़दूर';

  @override
  String get workers => 'मज़दूर';

  @override
  String workersCount(int count) {
    return 'मज़दूर ($count)';
  }

  @override
  String workerNumber(int number) {
    return 'मज़दूर $number';
  }

  @override
  String removeWorker(int number) {
    return 'मज़दूर $number हटाएँ';
  }

  @override
  String get addWorker => 'मज़दूर जोड़ें';

  @override
  String get amountLabel => 'रकम (₹)';

  @override
  String get alreadyPaid => 'पहले ही चुका दिया';

  @override
  String get wage => 'मज़दूरी ₹';

  @override
  String get work => 'काम';

  @override
  String totalWages(String amount) {
    return 'कुल मज़दूरी $amount';
  }

  @override
  String nothingInYearHint(String year) {
    return '$year में कुछ दर्ज नहीं है। अपना मुनाफ़ा देखने के लिए लागत और आमदनी जोड़ें।';
  }

  @override
  String stillToPay(String amount) {
    return '$amount चुकाना बाकी है';
  }

  @override
  String betterThan(String amount, String year) {
    return '$year से $amount बेहतर';
  }

  @override
  String worseThan(String amount, String year) {
    return '$year से $amount कम';
  }

  @override
  String get allYears => 'सभी साल';

  @override
  String cropsByProfit(String period) {
    return 'मुनाफ़े के हिसाब से फसलें, $period';
  }

  @override
  String bestCrops(String period) {
    return 'सबसे अच्छी फसलें, $period';
  }

  @override
  String lowestCrops(String period) {
    return 'सबसे कम मुनाफ़े वाली फसलें, $period';
  }

  @override
  String get categoryAnnualVegetables => 'एक साल वाली सब्ज़ियाँ';

  @override
  String get categoryCereals => 'अनाज';

  @override
  String get categoryFibre => 'रेशे वाली फसलें';

  @override
  String get categoryFlowers => 'फूलों की फसलें';

  @override
  String get categoryFodder => 'चारा और हरी खाद';

  @override
  String get categoryForestry => 'वन और कृषि वानिकी';

  @override
  String get categoryFruits => 'फल';

  @override
  String get categoryMedicinal => 'औषधीय और सुगंधित पौधे';

  @override
  String get categoryOilSeeds => 'तिलहन';

  @override
  String get categoryCommercial => 'अन्य नकदी फसलें';

  @override
  String get categoryOthers => 'अन्य';

  @override
  String get categoryPerennialVegetables => 'बारहमासी सब्ज़ियाँ';

  @override
  String get categoryPlantation => 'बागान फसलें (फल और सब्ज़ी छोड़कर)';

  @override
  String get categoryPulses => 'दालें';

  @override
  String get categorySpices => 'मसाले';

  @override
  String get categorySugar => 'चीनी वाली फसलें';

  @override
  String get lent => 'दिया';

  @override
  String get debt => 'लिया';

  @override
  String get maturity => 'मियाद';

  @override
  String get addLent => 'दिया हुआ कर्ज़ जोड़ें';

  @override
  String get addOwed => 'लिया हुआ कर्ज़ जोड़ें';

  @override
  String get lentTo => 'किसे दिया';

  @override
  String get borrowedFrom => 'किससे लिया';

  @override
  String get enterRate => '0 से 100 के बीच ब्याज दर डालें';

  @override
  String enterYears(String max) {
    return '1 से $max तक पूरे साल डालें';
  }

  @override
  String get interestPerMonth => 'ब्याज (% हर महीने)';

  @override
  String get startDate => 'शुरू की तारीख';

  @override
  String get endDate => 'खत्म होने की तारीख';

  @override
  String get maturityYearsOptional => 'मियाद, सालों में (वैकल्पिक)';

  @override
  String get maturityYearsHint =>
      'यह मियाद पूरी होने पर बाकी ब्याज मूलधन में जुड़ जाता है।';

  @override
  String get descriptionOptional => 'विवरण (वैकल्पिक)';

  @override
  String get description => 'विवरण';

  @override
  String get saveLoan => 'कर्ज़ सेव करें';

  @override
  String get loanSaved => 'कर्ज़ सेव हो गया';

  @override
  String get loanActive => 'चालू';

  @override
  String get loanClosed => 'बंद';

  @override
  String get maturingSoon => 'मियाद पास है';

  @override
  String get sortMaturity => 'मियाद की तारीख';

  @override
  String get sortNewest => 'नए पहले';

  @override
  String get sortAmount => 'सबसे ज़्यादा रकम';

  @override
  String get sortInterest => 'सबसे ज़्यादा ब्याज';

  @override
  String get sortBy => 'क्रम चुनें';

  @override
  String sortByValue(String value) {
    return 'क्रम: $value';
  }

  @override
  String get noLoansHere => 'यहाँ कोई कर्ज़ नहीं है।';

  @override
  String noLoansMatch(String text) {
    return '\"$text\" नाम का कोई कर्ज़ नहीं मिला।';
  }

  @override
  String get totalLent => 'कुल दिया';

  @override
  String get totalDebt => 'कुल लिया';

  @override
  String get interest => 'ब्याज';

  @override
  String get principal => 'मूलधन';

  @override
  String get activeLoans => 'चालू कर्ज़';

  @override
  String get closedLoans => 'बंद कर्ज़';

  @override
  String get loansNearMaturity => 'मियाद के पास वाले कर्ज़';

  @override
  String get noLentYet => 'आपने अभी कोई दिया हुआ कर्ज़ नहीं जोड़ा है।';

  @override
  String get noDebtYet => 'आपने अभी कोई लिया हुआ कर्ज़ नहीं जोड़ा है।';

  @override
  String get addLoan => 'कर्ज़ जोड़ें';

  @override
  String get addDebt => 'कर्ज़ जोड़ें';

  @override
  String get noneMature =>
      'अगले 30 दिनों में किसी कर्ज़ की मियाद पूरी नहीं हो रही।';

  @override
  String get searchByName => 'नाम से खोजें';

  @override
  String get noOpenLoans =>
      'कोई चालू कर्ज़ नहीं है। दिया हुआ कर्ज़ \"दिया\" पेज में और लिया हुआ \"लिया\" पेज में जोड़ें।';

  @override
  String get loanDistribution => 'कर्ज़ का बँटवारा';

  @override
  String get totalLoans => 'कुल कर्ज़';

  @override
  String get lentBreakdown => 'दिए कर्ज़ का ब्योरा';

  @override
  String get debtBreakdown => 'लिए कर्ज़ का ब्योरा';

  @override
  String settleYouPay(String amount) {
    return 'अगर आज सभी कर्ज़ चुकाए जाएँ, तो आपको मिलने वाली रकम से $amount ज़्यादा देना होगा।';
  }

  @override
  String settleYouGet(String amount) {
    return 'अगर आज सभी कर्ज़ चुकाए जाएँ, तो आपको दी जाने वाली रकम से $amount ज़्यादा मिलेगा।';
  }

  @override
  String get lentLoans => 'दिए हुए कर्ज़';

  @override
  String get debtLoans => 'लिए हुए कर्ज़';

  @override
  String get nearMaturityLoans => 'मियाद के पास';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get interestToReceive => 'मिलने वाला ब्याज';

  @override
  String get interestToPay => 'देने वाला ब्याज';

  @override
  String onlyAmountDue(String amount) {
    return 'सिर्फ़ $amount बाकी है';
  }

  @override
  String get addPayment => 'भुगतान जोड़ें';

  @override
  String get savePayment => 'भुगतान सेव करें';

  @override
  String get paymentSaved => 'भुगतान सेव हो गया';

  @override
  String get paymentSavedClosed =>
      'भुगतान सेव हो गया। कर्ज़ पूरा चुक गया और बंद हो गया।';

  @override
  String paymentDue(String interest, String principal) {
    return '$interest ब्याज और $principal मूलधन बाकी है। पहले ब्याज चुकता होता है।';
  }

  @override
  String fullAmount(String amount) {
    return 'पूरी रकम, $amount';
  }

  @override
  String closedOnDate(String date) {
    return 'बंद हुआ $date';
  }

  @override
  String ratePerMonth(String rate) {
    return '$rate% महीना';
  }

  @override
  String plusInterest(String amount) {
    return '+ $amount ब्याज';
  }

  @override
  String interestAmount(String amount) {
    return 'ब्याज $amount';
  }

  @override
  String maturesOn(String date) {
    return 'मियाद $date';
  }

  @override
  String maturedOn(String date) {
    return 'मियाद पूरी हुई $date';
  }

  @override
  String get maturesToday => 'मियाद आज पूरी';

  @override
  String get maturesTomorrow => 'मियाद कल पूरी';

  @override
  String maturesInDays(String days) {
    return 'मियाद में $days दिन बाकी';
  }

  @override
  String get noName => 'नाम नहीं है';

  @override
  String get closeLoanTitle => 'यह कर्ज़ बंद करें?';

  @override
  String closeLoanText(String amount) {
    return '$amount अभी बाकी है। बंद करने पर भुगतान दर्ज किए बिना ही कर्ज़ चुकता माना जाएगा। इसे दोबारा खोला नहीं जा सकता।';
  }

  @override
  String get closeLoan => 'कर्ज़ बंद करें';

  @override
  String get loanClosedMessage => 'कर्ज़ बंद हो गया';

  @override
  String get loanDetails => 'कर्ज़ की जानकारी';

  @override
  String get paymentHistory => 'भुगतान का इतिहास';

  @override
  String get updatedPrincipal => 'ब्याज जुड़ा मूलधन';

  @override
  String get principalLeft => 'बाकी मूलधन';

  @override
  String get interestOrReturns => 'ब्याज';

  @override
  String get totalAmount => 'कुल रकम';

  @override
  String get interestAtClosing => 'बंद होते समय ब्याज';

  @override
  String get maturityYears => 'मियाद (साल)';

  @override
  String get noPayments => 'अभी कोई भुगतान नहीं है।';

  @override
  String get amountActual => 'मूल रकम';

  @override
  String get amountUpdated => 'नया मूलधन';

  @override
  String get amountReturns => 'ब्याज';

  @override
  String get amountTotal => 'कुल';

  @override
  String get amountActualHint => 'शुरू में दी या ली गई रकम';

  @override
  String get amountUpdatedHint => 'मियाद पूरी होने पर ब्याज जोड़कर मूलधन';

  @override
  String get amountReturnsHint => 'आज तक का बाकी ब्याज';

  @override
  String get amountTotalHint => 'बाकी मूलधन और आज तक का ब्याज';

  @override
  String get statusActive => 'चालू';

  @override
  String get statusClosed => 'बंद';

  @override
  String get statusNearMaturity => 'मियाद पास है';

  @override
  String get maturityProgress => 'मियाद कितनी पूरी हुई';

  @override
  String paymentSplit(String principal, String interest) {
    return 'मूलधन $principal | ब्याज $interest';
  }

  @override
  String get validValues => 'सही जानकारी डालें';

  @override
  String get selectStartDate => 'शुरू की तारीख चुनें';

  @override
  String get selectEndDate => 'आखिरी तारीख चुनें';

  @override
  String get interestCalculatorTitle => 'ब्याज का हिसाब';

  @override
  String get history => 'पुराने हिसाब';

  @override
  String get principalAmount => 'मूलधन';

  @override
  String get interestRate => 'ब्याज दर (%)';

  @override
  String get calculate => 'हिसाब करें';

  @override
  String get simpleInterest => 'साधारण ब्याज';

  @override
  String get compoundInterest => 'चक्रवृद्धि ब्याज';

  @override
  String get calcStartDate => 'शुरू की तारीख';

  @override
  String get calcEndDate => 'आखिरी तारीख';

  @override
  String get select => 'चुनें';

  @override
  String get compoundingFrequency => 'ब्याज मूलधन में कब जुड़े';

  @override
  String get selectFrequency => 'कब जुड़े, चुनें';

  @override
  String get yearly => 'हर साल';

  @override
  String get halfYearly => 'हर छह महीने';

  @override
  String get quarterly => 'हर तीन महीने';

  @override
  String get monthly => 'हर महीने';

  @override
  String get interestEarned => 'ब्याज';

  @override
  String get calcTotalAmount => 'कुल रकम';

  @override
  String get clearHistoryTitle => 'पुराने हिसाब मिटाएँ?';

  @override
  String get clearHistoryText =>
      'ब्याज के सभी हिसाब हमेशा के लिए मिट जाएँगे। इन्हें वापस नहीं लाया जा सकता।';

  @override
  String get clearHistory => 'पुराने हिसाब मिटाएँ';

  @override
  String get calculationHistory => 'पुराने हिसाब';

  @override
  String get historyTips => 'सुझाव';

  @override
  String get swipeToDelete => 'खिसकाकर मिटाएँ';

  @override
  String get swipeToDeleteText =>
      'किसी हिसाब को मिटाने के लिए उसे बाईं ओर खिसकाएँ।';

  @override
  String get keepHistoryClean => 'बेकार हिसाब मिटाएँ';

  @override
  String get keepHistoryCleanText => 'पुराने हिसाब मिटाने से ऐप तेज़ चलता है।';

  @override
  String get gotIt => 'ठीक है';

  @override
  String get confirmButton => 'ठीक है';

  @override
  String get noCalculations => 'अभी कोई हिसाब नहीं है';

  @override
  String get noCalculationsHint => 'आपके ब्याज के हिसाब यहाँ दिखेंगे';

  @override
  String get simple => 'साधारण';

  @override
  String get compound => 'चक्रवृद्धि';

  @override
  String get historyDeleted => 'हिसाब मिटा दिया गया';

  @override
  String get undo => 'वापस लाएँ';

  @override
  String get errorLoanNotFound => 'कर्ज़ नहीं मिला';

  @override
  String get errorLoanClosed => 'यह कर्ज़ पहले ही बंद है';

  @override
  String get errorPaymentBeforeLoan =>
      'भुगतान की तारीख कर्ज़ शुरू होने से पहले की नहीं हो सकती';

  @override
  String get errorPaymentInFuture => 'भुगतान की तारीख आगे की नहीं हो सकती';

  @override
  String get errorPaymentTooHigh => 'भुगतान बाकी रकम से ज़्यादा है';

  @override
  String get errorEndBeforeStart =>
      'आखिरी तारीख शुरू की तारीख के बाद की होनी चाहिए';
}

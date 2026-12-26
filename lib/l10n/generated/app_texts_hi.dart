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
  String get newToApp => 'Agrivo पर नए हैं?';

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
      'फ़ोन की सेटिंग में Agrivo को नोटिफ़िकेशन की अनुमति दें';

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
    return 'Agrivo हिसाब, $year';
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
  String get unlockApp => 'Agrivo अनलॉक करें';

  @override
  String get noScreenLock =>
      'इस फ़ोन में स्क्रीन लॉक नहीं है। लॉक लगाएँ, या लॉगआउट करके फिर लॉगिन करें।';

  @override
  String get appLocked => 'Agrivo लॉक है';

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

  @override
  String get monthlyReturnsExpenses => 'हर महीने की आमदनी और खर्चे (₹)';

  @override
  String get monthlyFuelAcres => 'हर महीने का डीज़ल और एकड़';

  @override
  String get monthlyProfit => 'हर महीने का मुनाफ़ा (₹)';

  @override
  String get fuel => 'डीज़ल';

  @override
  String get acresWorked => 'कितने एकड़ काम';

  @override
  String get filterMonthly => 'महीना';

  @override
  String get filterYearly => 'साल';

  @override
  String get filterAllTime => 'अब तक';

  @override
  String get selectYearTitle => 'साल चुनें';

  @override
  String get selectMonth => 'महीना चुनें';

  @override
  String get viewFilter => 'किस समय का देखना है';

  @override
  String get month => 'महीना';

  @override
  String get applyFilter => 'दिखाएँ';

  @override
  String titleForPeriod(String what, String period) {
    return '$what, $period';
  }

  @override
  String titleAllTime(String what) {
    return '$what, अब तक';
  }

  @override
  String get jobPending => 'करना है';

  @override
  String get jobRunning => 'चल रहा है';

  @override
  String get jobCompleted => 'पूरा हुआ';

  @override
  String get jobCancelled => 'रद्द';

  @override
  String get unknownClient => 'ग्राहक का नाम नहीं';

  @override
  String get othersClient => 'अन्य लोग';

  @override
  String get othersTypeName => 'अन्य (नाम लिखें)';

  @override
  String get tractorActive => 'चालू है';

  @override
  String get tractorInactive => 'बंद है';

  @override
  String get tractorMaintenance => 'मरम्मत में है';

  @override
  String get expenseRepair => 'मरम्मत';

  @override
  String get expenseMaintenance => 'सर्विसिंग';

  @override
  String get expenseOther => 'अन्य';

  @override
  String get workPending => 'बाकी';

  @override
  String get workPartlyPaid => 'कुछ चुकाया';

  @override
  String get workPaid => 'चुकाया';

  @override
  String litresValue(String value) {
    return '$value ली';
  }

  @override
  String get unknownModel => 'मॉडल पता नहीं';

  @override
  String makeAndPower(String make, String hp) {
    return 'कंपनी: $make | पावर: $hp HP';
  }

  @override
  String get statusLabel => 'स्थिति:';

  @override
  String get status => 'स्थिति';

  @override
  String get totalExpenses => 'कुल खर्चे';

  @override
  String get totalReturns => 'कुल आमदनी';

  @override
  String get fuelUsed => 'डीज़ल लगा';

  @override
  String get areaWorked => 'कितनी ज़मीन पर काम';

  @override
  String get netProfit => 'शुद्ध मुनाफ़ा';

  @override
  String get tractorAdded => '✅ ट्रैक्टर जोड़ दिया गया!';

  @override
  String get addTractorTitle => 'ट्रैक्टर जोड़ें';

  @override
  String get addTractor => 'ट्रैक्टर जोड़ें';

  @override
  String get serialNumber => 'सीरियल नंबर';

  @override
  String get enterSerial => 'ट्रैक्टर का सीरियल नंबर लिखें';

  @override
  String get needSerial => 'सीरियल नंबर डालें';

  @override
  String get model => 'मॉडल';

  @override
  String get enterModel => 'ट्रैक्टर का मॉडल लिखें';

  @override
  String get needModel => 'मॉडल डालें';

  @override
  String get capacityHp => 'पावर (HP)';

  @override
  String get enterHp => 'कितने HP है, लिखें';

  @override
  String get needHp => 'पावर (HP) डालें';

  @override
  String get purchaseDate => 'खरीदने की तारीख';

  @override
  String get selectDate => 'तारीख चुनें';

  @override
  String get needDate => 'तारीख चुनें';

  @override
  String get purchaseCost => 'खरीद की कीमत (₹)';

  @override
  String get enterPurchaseCost => 'खरीद की कीमत लिखें';

  @override
  String get needCost => 'कीमत डालें';

  @override
  String get saveTractor => 'ट्रैक्टर सेव करें';

  @override
  String get callFailed => 'कॉल नहीं हो सकी';

  @override
  String get whatsAppNotOpened => 'WhatsApp नहीं खुल सका';

  @override
  String get appFailed => 'ऐप नहीं खुल सका';

  @override
  String helloClient(String name) {
    return 'नमस्ते $name,';
  }

  @override
  String get earned => 'मिला';

  @override
  String get balance => 'बाकी';

  @override
  String get acres => 'एकड़';

  @override
  String get clientWorkActive => 'बाकी';

  @override
  String get partiallyPaid => 'कुछ चुकाया';

  @override
  String get clientWorkCompleted => 'पूरा चुकाया';

  @override
  String get noRecords => 'कोई रिकॉर्ड नहीं मिला';

  @override
  String get clientAdded => '✅ ग्राहक जोड़ दिया गया!';

  @override
  String get addClient => 'ग्राहक जोड़ें';

  @override
  String get personName => 'नाम';

  @override
  String get enterClientName => 'पूरा नाम लिखें';

  @override
  String get needName => 'नाम डालें';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get enterPhoneNumber => 'फ़ोन नंबर लिखें';

  @override
  String get invalidPhone => 'फ़ोन नंबर सही नहीं है';

  @override
  String get addressOptional => 'पता (वैकल्पिक)';

  @override
  String get enterAddress => 'पता लिखें';

  @override
  String get descriptionOptionalTitle => 'विवरण (वैकल्पिक)';

  @override
  String get writeNotes => 'कोई नोट या जानकारी लिखें';

  @override
  String get saveClient => 'ग्राहक सेव करें';

  @override
  String get searchClients => 'ग्राहक खोजें...';

  @override
  String get clients => 'ग्राहक';

  @override
  String get noClients => 'कोई ग्राहक नहीं मिला';

  @override
  String dueAndAcres(String amount, String acres) {
    return '$amount बाकी • $acres एकड़';
  }

  @override
  String get activityDate => 'काम की तारीख';

  @override
  String get amountReceivedLabel => 'मिली रकम';

  @override
  String get remainingAmount => 'बाकी रकम';

  @override
  String get fullyReceived => 'पूरी रकम मिल गई।';

  @override
  String get addPaymentTitle => 'भुगतान जोड़ें';

  @override
  String get enterAmount => 'रकम लिखें';

  @override
  String get closePaymentTitle => 'पूरा भुगतान मिला मानें';

  @override
  String get validAmount => 'सही रकम डालें';

  @override
  String get paymentAdded => 'भुगतान जोड़ दिया गया!';

  @override
  String get closePaymentQ => 'पूरा भुगतान मिल गया?';

  @override
  String closePaymentText(String amount, String name) {
    return '$name से बाकी $amount मिला हुआ दर्ज हो जाएगा।';
  }

  @override
  String get closePayment => 'मिला हुआ मानें';

  @override
  String get paymentClosed => 'पूरा भुगतान दर्ज हो गया!';

  @override
  String get endJob => 'काम खत्म करें';

  @override
  String get startJob => 'काम शुरू करें';

  @override
  String get cancelJob => 'काम रद्द करें';

  @override
  String get endJobQ => 'काम खत्म करें?';

  @override
  String get startJobQ => 'काम शुरू करें?';

  @override
  String get cancelJobQ => 'काम रद्द करें?';

  @override
  String jobFor(String type, String client) {
    return '$client के लिए $type';
  }

  @override
  String jobNow(String status) {
    return 'काम की स्थिति: $status';
  }

  @override
  String get tractorDashboard => 'ट्रैक्टर के काम';

  @override
  String get refresh => 'फिर से लोड करें';

  @override
  String get activeTask => 'अभी चल रहा काम';

  @override
  String get todaySummary => 'आज का सारांश';

  @override
  String get upcomingTasks => 'आने वाले काम';

  @override
  String get quickActions => 'जल्दी करें';

  @override
  String get tractorStatus => 'ट्रैक्टरों की स्थिति';

  @override
  String get noTractorsYet => 'अभी कोई ट्रैक्टर नहीं जोड़ा है';

  @override
  String get performance => 'कमाई';

  @override
  String earnedInWeek(String amount) {
    return 'पिछले 7 दिनों में $amount';
  }

  @override
  String perHour(String amount) {
    return '$amount/घंटा';
  }

  @override
  String fuelToday(String litres) {
    return 'आज $litres ली';
  }

  @override
  String get recentActivity => 'हाल के काम';

  @override
  String get noWorkYet => 'अभी कोई काम नहीं';

  @override
  String get noActiveTask => 'अभी कोई काम नहीं चल रहा';

  @override
  String get noUpcomingTasks => 'कोई आने वाला काम नहीं';

  @override
  String get noJobsYet => 'अभी कोई काम नहीं है';

  @override
  String get schedules => 'कामों की सूची';

  @override
  String clientValue(String name) {
    return 'ग्राहक: $name';
  }

  @override
  String get end => 'खत्म';

  @override
  String hoursValue(String value) {
    return '$value घं';
  }

  @override
  String get hours => 'घंटे';

  @override
  String get earnings => 'कमाई';

  @override
  String acresAndCost(String acres, String amount) {
    return '$acres एकड़ • लगभग $amount';
  }

  @override
  String get today => 'आज';

  @override
  String get add => 'जोड़ें';

  @override
  String get start => 'शुरू';

  @override
  String get noPlannedJob => 'शुरू करने के लिए कोई काम नहीं है';

  @override
  String get needActiveTractor => 'पहले एक चालू ट्रैक्टर जोड़ें';

  @override
  String get expenseAdded => 'खर्च जोड़ दिया गया!';

  @override
  String get addExpenseTitle => 'खर्च जोड़ें';

  @override
  String get addExpense => 'खर्च जोड़ें';

  @override
  String get selectTractorTitle => 'ट्रैक्टर चुनें';

  @override
  String get selectTractor => 'ट्रैक्टर चुनें';

  @override
  String get expenseType => 'खर्च का प्रकार';

  @override
  String get selectExpenseType => 'खर्च का प्रकार चुनें';

  @override
  String get selectType => 'प्रकार चुनें';

  @override
  String get litres => 'कितने लीटर';

  @override
  String get enterLitres => 'लीटर लिखें';

  @override
  String get needLitres => 'लीटर डालें';

  @override
  String get validNumber => 'सही संख्या डालें';

  @override
  String get enterValidNumber => 'सही संख्या डालें';

  @override
  String get enterExpenseAmount => 'खर्च की रकम लिखें';

  @override
  String get needAmount => 'रकम डालें';

  @override
  String get enterShortDescription => 'छोटा सा विवरण लिखें';

  @override
  String get saveExpense => 'खर्च सेव करें';

  @override
  String get pending => 'बाकी';

  @override
  String get filterReturns => 'आमदनी चुनें';

  @override
  String get filterExpenses => 'खर्चे चुनें';

  @override
  String get sortByAmount => 'रकम के हिसाब से क्रम';

  @override
  String get lowToHigh => 'कम से ज़्यादा';

  @override
  String get highToLow => 'ज़्यादा से कम';

  @override
  String get clearSort => 'क्रम हटाएँ';

  @override
  String get sort => 'क्रम';

  @override
  String get filter => 'चुनाव';

  @override
  String get yearlyReturns => 'हर साल की आमदनी (₹)';

  @override
  String get monthlyReturns => 'हर महीने की आमदनी (₹)';

  @override
  String returnsSummary(String year) {
    return 'आमदनी का सारांश, $year';
  }

  @override
  String get noReturnsForFilter => 'इस चुनाव के लिए कोई आमदनी नहीं मिली';

  @override
  String get yearlySummary => 'हर साल का सारांश (₹)';

  @override
  String get areaVsFuel => 'एकड़ और डीज़ल (ली)';

  @override
  String get yearlyProfit => 'हर साल का मुनाफ़ा (₹)';

  @override
  String get allTimeExpenses => 'अब तक के खर्चे';

  @override
  String get noExpensesForFilter => 'इस चुनाव के लिए कोई खर्च नहीं मिला';

  @override
  String get yearlyInvestment => 'हर साल का खर्च (₹)';

  @override
  String get totalYearlyInvestment => 'साल का कुल खर्च';

  @override
  String get monthlyInvestment => 'हर महीने का खर्च (₹)';

  @override
  String get totalMonthlyInvestment => 'महीने का कुल खर्च';

  @override
  String get noNotes => 'कोई नोट नहीं';

  @override
  String get selectClientTitle => 'ग्राहक चुनें';

  @override
  String get selectClient => 'ग्राहक चुनें';

  @override
  String get needStartTime => 'शुरू का समय चुनें';

  @override
  String get needEndTime => 'खत्म होने का समय चुनें';

  @override
  String get needClient => 'ग्राहक चुनें';

  @override
  String get returnAdded => '✅ आमदनी जोड़ दी गई!';

  @override
  String get addReturnTitle => 'आमदनी जोड़ें';

  @override
  String get workedWith => 'किसके लिए काम किया';

  @override
  String get enterName => 'नाम लिखें';

  @override
  String get startTime => 'शुरू का समय';

  @override
  String get endTime => 'खत्म का समय';

  @override
  String get selectStartTime => 'समय चुनें';

  @override
  String get selectEndTime => 'समय चुनें';

  @override
  String get acresTrips => 'एकड़/ट्रिप';

  @override
  String get enterAcresTrips => 'एकड़ या ट्रिप की संख्या लिखें';

  @override
  String get earnedAmount => 'कमाई हुई रकम (₹)';

  @override
  String get enterEarnedAmount => 'कमाई हुई रकम लिखें';

  @override
  String get enterDescription => 'विवरण लिखें';

  @override
  String get saveReturnTitle => 'आमदनी सेव करें';

  @override
  String get totalsFailed => 'कुल रकम लोड नहीं हुई। फिर कोशिश के लिए दबाएँ।';

  @override
  String get profitPercent => 'मुनाफ़ा %';

  @override
  String get unitGuntas => 'गुंठा';

  @override
  String get unitBighas => 'बीघा';

  @override
  String get needTractorClient => 'ट्रैक्टर और ग्राहक चुनें';

  @override
  String get jobAdded => 'काम जोड़ दिया गया';

  @override
  String get addJobTitle => 'काम जोड़ें';

  @override
  String get fillThisIn => 'इसे भरें';

  @override
  String get client => 'ग्राहक';

  @override
  String get clientNameLabel => 'ग्राहक का नाम';

  @override
  String get typeOfWork => 'काम का प्रकार, जैसे जुताई';

  @override
  String get time => 'समय';

  @override
  String get areaUnit => 'माप';

  @override
  String get ratePerAcre => 'प्रति एकड़ दर (₹)';

  @override
  String get notesOptional => 'नोट (वैकल्पिक)';

  @override
  String get saveJob => 'काम सेव करें';

  @override
  String get yourTractors => 'आपके ट्रैक्टर';

  @override
  String get noTractorsAdded => 'अभी कोई ट्रैक्टर नहीं जोड़ा है।';

  @override
  String get unknown => 'पता नहीं';

  @override
  String expensesAndReturns(String expenses, String returns) {
    return 'खर्चे $expenses | आमदनी $returns';
  }

  @override
  String fuelAndArea(String litres, String acres) {
    return 'डीज़ल $litres ली | $acres एकड़';
  }

  @override
  String netAmount(String amount) {
    return 'शुद्ध $amount';
  }

  @override
  String get noChartData => 'दिखाने के लिए कुछ नहीं है';

  @override
  String get invalidData => 'जानकारी सही नहीं है';

  @override
  String get cancelRunningJob => 'रद्द';

  @override
  String get keepJob => 'रहने दें';

  @override
  String get tabMarket => 'ई-मार्केट';

  @override
  String get roleBuyer => 'खरीदार';

  @override
  String get marketBuy => 'खरीदें';

  @override
  String get marketSell => 'बेचें';

  @override
  String get marketOffers => 'ऑफ़र';

  @override
  String get marketOrders => 'ऑर्डर';

  @override
  String get marketOnSale => 'बिक्री पर';

  @override
  String get marketOffersToAnswer => 'जवाब देने वाले ऑफ़र';

  @override
  String get marketOrdersToDo => 'आगे बढ़ाने वाले ऑर्डर';

  @override
  String get marketMoneyComing => 'आपको मिलने वाला पैसा';

  @override
  String quintalsValue(String value) {
    return '$value क्विंटल';
  }

  @override
  String perQuintalValue(String price) {
    return '$price प्रति क्विंटल';
  }

  @override
  String get quintalHint => '1 क्विंटल = 100 किलो';

  @override
  String get marketAllIndia => 'पूरा भारत';

  @override
  String get marketAnyDistrict => 'सभी ज़िले';

  @override
  String get marketChooseRegion => 'क्षेत्र चुनें';

  @override
  String get marketAllCrops => 'सभी फसलें';

  @override
  String get marketCropsOnSale => 'बिक्री पर फसलें';

  @override
  String get marketNothingOnSale =>
      'यहाँ अभी कुछ बिक्री पर नहीं है। बड़ा क्षेत्र चुनें।';

  @override
  String marketFarmersValue(String count) {
    return 'किसान: $count';
  }

  @override
  String marketPriceRange(String low, String high) {
    return '$low से $high प्रति क्विंटल';
  }

  @override
  String marketAverageValue(String price) {
    return 'औसत $price';
  }

  @override
  String get marketFilters => 'फ़िल्टर';

  @override
  String get marketMinGrade => 'न्यूनतम गुणवत्ता';

  @override
  String get marketAnyGrade => 'कोई भी गुणवत्ता';

  @override
  String get marketOrganic => 'जैविक';

  @override
  String get marketOrganicOnly => 'केवल जैविक';

  @override
  String get marketInspected => 'जाँचा हुआ';

  @override
  String get marketInspectedOnly => 'केवल जाँचे हुए';

  @override
  String get marketSortNewest => 'नए पहले';

  @override
  String get marketSortPriceLow => 'कम दाम पहले';

  @override
  String get marketSortPriceHigh => 'ज़्यादा दाम पहले';

  @override
  String get marketSortRating => 'अच्छी रेटिंग पहले';

  @override
  String get marketBulkBuy => 'बड़ी मात्रा खरीदें';

  @override
  String get gradeA => 'ग्रेड A (सबसे अच्छा)';

  @override
  String get gradeB => 'ग्रेड B (अच्छा)';

  @override
  String get gradeC => 'ग्रेड C (साधारण)';

  @override
  String gradeShort(String grade) {
    return 'ग्रेड $grade';
  }

  @override
  String get marketVerified => 'सत्यापित';

  @override
  String get marketNoRating => 'अभी रेटिंग नहीं';

  @override
  String marketRatingValue(String stars, String count) {
    return '$stars ($count)';
  }

  @override
  String get marketSoldOut => 'सब बिक गया';

  @override
  String get marketPaused => 'रोका गया';

  @override
  String get marketClosed => 'बंद';

  @override
  String get marketSellOnlyFarmers => 'केवल किसान फसल बेच सकते हैं';

  @override
  String get marketNoListings =>
      'आपने कुछ बिक्री पर नहीं रखा है। अपनी पहली फसल जोड़ें।';

  @override
  String get marketAddListing => 'फसल बेचें';

  @override
  String get marketEditListing => 'विवरण बदलें';

  @override
  String get marketVariety => 'किस्म (वैकल्पिक)';

  @override
  String get marketQuantityQuintals => 'मात्रा (क्विंटल)';

  @override
  String get marketMinOrder => 'सबसे छोटा ऑर्डर (क्विंटल)';

  @override
  String get marketMinOrderTooHigh => 'मात्रा से ज़्यादा नहीं हो सकता';

  @override
  String get marketPricePerQuintal => 'प्रति क्विंटल दाम (₹)';

  @override
  String get marketNegotiable => 'खरीदार दूसरा दाम बता सकते हैं';

  @override
  String get marketNegotiableShort => 'मोलभाव संभव';

  @override
  String get marketFixedPrice => 'तय दाम';

  @override
  String get marketGrade => 'गुणवत्ता';

  @override
  String get marketMoisture => 'नमी % (वैकल्पिक)';

  @override
  String get marketMoistureLabel => 'नमी';

  @override
  String get marketHarvestDate => 'कटाई की तारीख (वैकल्पिक)';

  @override
  String get marketHarvestLabel => 'कटाई की तारीख';

  @override
  String get marketAvailableFrom => 'उठाने के लिए तैयार';

  @override
  String get marketDescription => 'विवरण (वैकल्पिक)';

  @override
  String get marketCropPlace => 'फसल कहाँ है?';

  @override
  String get marketMyVillage => 'मेरा अपना गाँव';

  @override
  String get marketOtherVillage => 'दूसरा गाँव';

  @override
  String get marketListingSaved =>
      'सेव हो गया। खरीदार देख सकें, इसलिए फोटो जोड़ें।';

  @override
  String marketSuggestedPrice(String price) {
    return 'सुझाया गया दाम: $price';
  }

  @override
  String get marketUsePrice => 'यह दाम रखें';

  @override
  String marketBasisSales(String count) {
    return 'हाल की $count बिक्री से';
  }

  @override
  String marketBasisListings(String count) {
    return 'अभी बिक्री पर $count फसलों से';
  }

  @override
  String get marketBasisMsp => 'सरकारी समर्थन मूल्य';

  @override
  String marketMspValue(String price) {
    return 'समर्थन मूल्य (MSP): $price';
  }

  @override
  String marketBelowMsp(String price) {
    return 'यह समर्थन मूल्य $price से कम है';
  }

  @override
  String get marketPause => 'रोकें';

  @override
  String get marketResume => 'फिर से बेचें';

  @override
  String get marketCloseListing => 'बिक्री बंद करें';

  @override
  String get marketCloseListingQ => 'यह बिक्री बंद करें?';

  @override
  String get marketCloseListingText =>
      'खरीदारों को यह नहीं दिखेगा। इसे दोबारा नहीं खोला जा सकता।';

  @override
  String get marketPhotos => 'फोटो';

  @override
  String get marketAddPhoto => 'फोटो जोड़ें';

  @override
  String get marketCertificates => 'प्रमाणपत्र';

  @override
  String get marketAddCertificate => 'प्रमाणपत्र जोड़ें';

  @override
  String get marketInspectionReport => 'जाँच रिपोर्ट';

  @override
  String get marketRemoveFileQ => 'यह फ़ाइल हटाएँ?';

  @override
  String get marketRemoveFileText => 'खरीदारों को यह नहीं दिखेगी।';

  @override
  String get marketAskInspection => 'जाँच का अनुरोध करें';

  @override
  String get marketInspectionHint =>
      'जाँच में पास होने पर खरीदार गुणवत्ता पर भरोसा करते हैं।';

  @override
  String get marketInspectionRequested => 'जाँच का अनुरोध किया गया';

  @override
  String get marketInspectionPassed => 'जाँच में पास';

  @override
  String get marketInspectionFailed => 'जाँच में पास नहीं';

  @override
  String get marketSeller => 'विक्रेता';

  @override
  String get marketDetails => 'विवरण';

  @override
  String get marketLeft => 'बिक्री के लिए बचा है';

  @override
  String get marketSmallestOrder => 'सबसे छोटा ऑर्डर';

  @override
  String get marketPlace => 'जगह';

  @override
  String get marketReviews => 'खरीदारों की राय';

  @override
  String get marketMakeOffer => 'अपना दाम बताएँ';

  @override
  String get marketYourPrice => 'आपका दाम, प्रति क्विंटल (₹)';

  @override
  String get marketMessage => 'संदेश (वैकल्पिक)';

  @override
  String get marketSendOffer => 'ऑफ़र भेजें';

  @override
  String get marketOfferSent =>
      'ऑफ़र भेज दिया गया। किसान 48 घंटे में जवाब दे सकता है।';

  @override
  String get marketAskSample => 'नमूना माँगें';

  @override
  String get marketAskSampleQ => 'नमूना माँगें?';

  @override
  String get marketAskSampleText =>
      'भेजने के लिए किसान को आपका पता और फोन नंबर दिखेगा।';

  @override
  String get marketSampleAsked => 'किसान को आपका अनुरोध मिल गया';

  @override
  String get marketOrderNow => 'ऑर्डर करें';

  @override
  String get marketHowMuch => 'आपको कितना चाहिए?';

  @override
  String marketQuantityBetween(String low, String high) {
    return '$low से $high क्विंटल के बीच';
  }

  @override
  String get marketDeliveryAddress => 'डिलीवरी का पता';

  @override
  String get marketPlaceOrder => 'ऑर्डर दें';

  @override
  String get marketOrderPlaced =>
      'ऑर्डर दे दिया गया। किसान 48 घंटे में पुष्टि कर सकते हैं।';

  @override
  String get marketOrderHint => 'किसानों की पुष्टि के बाद ही आप भुगतान करेंगे।';

  @override
  String get marketFindFarmers => 'किसान खोजें';

  @override
  String get marketBulkHint =>
      'हम क्षेत्र के सबसे सस्ते किसानों से आपका ऑर्डर पूरा करते हैं। एक ही गाड़ी सब उठाती है।';

  @override
  String marketMissing(String found, String wanted) {
    return 'यहाँ $wanted में से केवल $found क्विंटल बिक्री पर है';
  }

  @override
  String get marketStateNeeded => 'राज्य चुनें';

  @override
  String get marketCropNeeded => 'फसल चुनें';

  @override
  String get marketDistrictNeeded => 'ज़िला चुनें';

  @override
  String get marketDateNeeded => 'तारीख चुनें';

  @override
  String get marketEnterNumber => 'सही संख्या लिखें';

  @override
  String get marketFieldNeeded => 'कृपया इसे भरें';

  @override
  String get marketReceived => 'मिले हुए';

  @override
  String get marketSent => 'भेजे हुए';

  @override
  String get marketSamples => 'नमूने';

  @override
  String get marketNoOffers => 'अभी कोई ऑफ़र नहीं';

  @override
  String get marketNoSamples => 'अभी नमूने का कोई अनुरोध नहीं';

  @override
  String marketOfferFor(String quantity, String price) {
    return '$quantity क्विंटल, दाम $price';
  }

  @override
  String marketListedPrice(String price) {
    return 'माँगा गया दाम $price';
  }

  @override
  String marketCounterValue(String price) {
    return 'किसान का दाम: $price';
  }

  @override
  String get marketAccept => 'स्वीकार करें';

  @override
  String get marketReject => 'अस्वीकार करें';

  @override
  String get marketCounter => 'दूसरा दाम';

  @override
  String get marketWithdraw => 'वापस लें';

  @override
  String get marketAcceptOfferQ => 'यह ऑफ़र स्वीकार करें?';

  @override
  String marketAcceptOfferText(String quantity, String total) {
    return '$quantity क्विंटल, कुल $total। यह ऑर्डर बन जाएगा।';
  }

  @override
  String get marketOfferAccepted =>
      'स्वीकार किया गया। ऑर्डर भुगतान के लिए तैयार है।';

  @override
  String get marketAnswerSent => 'जवाब भेज दिया गया';

  @override
  String marketValidUntil(String date) {
    return '$date तक मान्य';
  }

  @override
  String get offerPending => 'किसान के जवाब का इंतज़ार';

  @override
  String get offerCountered => 'खरीदार के जवाब का इंतज़ार';

  @override
  String get offerAccepted => 'स्वीकार';

  @override
  String get offerRejected => 'अस्वीकार';

  @override
  String get offerWithdrawn => 'वापस लिया गया';

  @override
  String get offerExpired => 'समय समाप्त';

  @override
  String get sampleRequested => 'अनुरोध किया गया';

  @override
  String get sampleSent => 'भेजा गया';

  @override
  String get sampleDeclined => 'मना किया गया';

  @override
  String get marketSampleSentButton => 'मैंने भेज दिया';

  @override
  String get marketDecline => 'मना करें';

  @override
  String get marketSales => 'मेरी बिक्री';

  @override
  String get marketPurchases => 'मेरी खरीद';

  @override
  String get marketNoOrders => 'अभी कोई ऑर्डर नहीं';

  @override
  String marketOrderNumber(String number) {
    return 'ऑर्डर $number';
  }

  @override
  String get orderAwaitingFarmers => 'किसानों की पुष्टि';

  @override
  String get orderAwaitingPayment => 'भुगतान';

  @override
  String get orderPaymentReview => 'भुगतान की जाँच';

  @override
  String get orderPaid => 'भुगतान हुआ, गाड़ी भेजें';

  @override
  String get orderPickupScheduled => 'गाड़ी तय';

  @override
  String get orderInTransit => 'रास्ते में';

  @override
  String get orderCompleted => 'पहुँच गया';

  @override
  String get orderDisputed => 'समस्या की जाँच';

  @override
  String get orderRefunded => 'पैसा वापस';

  @override
  String get orderCancelled => 'रद्द';

  @override
  String get itemPending => 'किसान का इंतज़ार';

  @override
  String get itemAccepted => 'पुष्टि हुई';

  @override
  String get itemDeclined => 'मना किया गया';

  @override
  String get itemHandedOver => 'सौंप दिया';

  @override
  String get itemDelivered => 'पहुँच गया';

  @override
  String get itemCancelled => 'रद्द';

  @override
  String get marketNextStep => 'अगला कदम';

  @override
  String get marketDoFarmersWait =>
      'किसानों की पुष्टि का इंतज़ार है। उसके बाद आप भुगतान करेंगे।';

  @override
  String get marketDoConfirm =>
      'क्या यह फसल अब भी आपके पास है? पुष्टि करें ताकि खरीदार भुगतान कर सके।';

  @override
  String get marketDoOthersConfirm =>
      'आपने पुष्टि कर दी। दूसरे किसानों का इंतज़ार है।';

  @override
  String get marketDoPay =>
      'UPI से कुल राशि भेजें, फिर लेनदेन नंबर यहाँ लिखें।';

  @override
  String get marketDoWaitPay =>
      'खरीदार के भुगतान का इंतज़ार है। फसल रखें, अभी न सौंपें।';

  @override
  String get marketDoReview => 'हम जाँच रहे हैं कि भुगतान पहुँचा या नहीं।';

  @override
  String get marketDoPickup =>
      'आपका पैसा सुरक्षित रखा है। फसल उठाने के लिए गाड़ी भेजें।';

  @override
  String get marketDoWaitPickup =>
      'पैसा सुरक्षित रखा है। खरीदार अब गाड़ी भेजेगा।';

  @override
  String get marketDoHandOver =>
      'गाड़ी का नंबर देखें, फसल सौंपें, फिर यहाँ पुष्टि करें।';

  @override
  String get marketDoWaitHandOver => 'गाड़ी किसानों से फसल उठा रही है।';

  @override
  String get marketDoReceive =>
      'पहुँचने पर फसल जाँचें। सब ठीक हो तभी पुष्टि करें, क्योंकि तब किसानों को पैसा मिलेगा।';

  @override
  String get marketDoWaitReceive =>
      'खरीदार के पास जा रहा है। उसकी पुष्टि के बाद आपको पैसा मिलेगा।';

  @override
  String get marketDoRate =>
      'पहुँच गया। दूसरों की मदद के लिए किसानों को रेटिंग दें।';

  @override
  String get marketDoPaidOut => 'पहुँच गया। आपका पैसा भेजा जा रहा है।';

  @override
  String get marketDoDispute =>
      'समस्या हल होने तक पैसा रोका जाएगा। हम दोनों से संपर्क करेंगे।';

  @override
  String get marketDoCancelled =>
      'यह ऑर्डर रद्द हो गया। कुछ भुगतान नहीं करना है।';

  @override
  String get marketDoRefunded => 'खरीदार को पैसा वापस मिलेगा।';

  @override
  String marketUntil(String date) {
    return '$date तक';
  }

  @override
  String get marketConfirmCrop => 'पुष्टि करें';

  @override
  String get marketDeclineOrderQ => 'यह ऑर्डर मना करें?';

  @override
  String get marketDeclineOrderText =>
      'फसल फिर बिक्री पर आ जाएगी और खरीदार को बताया जाएगा।';

  @override
  String get marketCancelOrder => 'ऑर्डर रद्द करें';

  @override
  String get marketCancelOrderQ => 'यह ऑर्डर रद्द करें?';

  @override
  String get marketCancelOrderText =>
      'अगर आप भुगतान कर चुके हैं तो रद्द न करें।';

  @override
  String get marketKeepOrder => 'रहने दें';

  @override
  String get marketPayTo => 'किसे भुगतान करें';

  @override
  String get marketUpiId => 'UPI ID';

  @override
  String get marketOpenUpi => 'UPI ऐप खोलें';

  @override
  String get marketUpiFailed =>
      'कोई UPI ऐप नहीं मिला। दिखाई गई UPI ID पर भुगतान करें।';

  @override
  String get marketNoPaymentSetup =>
      'भुगतान अभी शुरू नहीं हुआ है। बाद में कोशिश करें।';

  @override
  String get marketReference => 'लेनदेन नंबर (UTR)';

  @override
  String get marketReferenceInvalid => 'केवल अक्षर और अंक, कम से कम 6';

  @override
  String get marketIPaid => 'मैंने भुगतान किया';

  @override
  String get marketPaymentSent => 'धन्यवाद। हम भुगतान की जाँच करेंगे।';

  @override
  String marketPaymentRejected(String note) {
    return 'भुगतान नहीं मिला: $note';
  }

  @override
  String get marketPickup => 'गाड़ी';

  @override
  String get marketSchedulePickup => 'गाड़ी तय करें';

  @override
  String get marketChangePickup => 'गाड़ी बदलें';

  @override
  String get marketPickupDate => 'उठाने की तारीख';

  @override
  String get marketVehicleNumber => 'गाड़ी नंबर';

  @override
  String get marketDriverName => 'ड्राइवर का नाम';

  @override
  String get marketDriverPhone => 'ड्राइवर का फोन नंबर';

  @override
  String get marketPhoneInvalid => '10 अंकों का मोबाइल नंबर लिखें';

  @override
  String get marketPickupSaved => 'गाड़ी तय हो गई। किसानों को बता दिया गया।';

  @override
  String get marketHandOver => 'फसल सौंप दी';

  @override
  String get marketHandOverQ => 'क्या आपने फसल सौंप दी?';

  @override
  String marketHandOverText(String vehicle) {
    return 'गाड़ी $vehicle। लादने के बाद ही पुष्टि करें।';
  }

  @override
  String get marketConfirmDelivery => 'सब ठीक है';

  @override
  String get marketConfirmDeliveryQ => 'क्या सब ठीक है?';

  @override
  String get marketConfirmDeliveryText =>
      'किसानों को अब पैसा मिलेगा। इसके बाद समस्या नहीं बता सकते।';

  @override
  String get marketReportProblem => 'समस्या बताएँ';

  @override
  String get marketProblem => 'समस्या';

  @override
  String get marketProblemWhat => 'क्या गलत है?';

  @override
  String get marketProblemText => 'समस्या बताएँ';

  @override
  String get marketProblemSent => 'धन्यवाद। हल होने तक पैसा रोका गया है।';

  @override
  String get marketPhotoAdded => 'फोटो जोड़ी गई';

  @override
  String get problemQuality => 'गुणवत्ता वादे जैसी नहीं';

  @override
  String get problemQuantity => 'मात्रा सही नहीं';

  @override
  String get problemNotDelivered => 'पहुँचा नहीं';

  @override
  String get problemDamaged => 'खराब हो गया';

  @override
  String get problemOther => 'कुछ और';

  @override
  String marketReportedBy(String name) {
    return 'बताने वाले: $name';
  }

  @override
  String marketRefundValue(String amount) {
    return 'वापसी: $amount';
  }

  @override
  String get marketFarmers => 'किसान';

  @override
  String get marketYourPart => 'आपका हिस्सा';

  @override
  String get marketBuyer => 'खरीदार';

  @override
  String get marketPayouts => 'आपको पैसा';

  @override
  String get marketPayoutDue => 'भेजा जा रहा है';

  @override
  String marketPayoutPaid(String reference) {
    return 'भेजा गया, नंबर $reference';
  }

  @override
  String get marketAddUpi =>
      'हम भुगतान कर सकें, इसलिए अपने मार्केट प्रोफ़ाइल में UPI ID जोड़ें।';

  @override
  String get marketInvoice => 'इनवॉइस (PDF)';

  @override
  String get marketInvoiceTitle => 'इनवॉइस';

  @override
  String get marketRate => 'रेटिंग दें';

  @override
  String marketRateTitle(String name) {
    return '$name की फसल कैसी थी?';
  }

  @override
  String marketStarsLabel(String count) {
    return '$count सितारे';
  }

  @override
  String get marketRated => 'रेटिंग के लिए धन्यवाद';

  @override
  String get marketProfile => 'मार्केट प्रोफ़ाइल';

  @override
  String get marketProfileHint =>
      'खरीदार और विक्रेता आपका नाम देखते हैं। फोन नंबर और पता ऑर्डर के भुगतान के बाद ही दिखता है।';

  @override
  String get marketNameLabel => 'नाम या व्यापार का नाम';

  @override
  String get marketBuyerType => 'मैं खरीदता हूँ';

  @override
  String get marketBuyerTypeOptional => 'खरीदार का प्रकार (वैकल्पिक)';

  @override
  String get buyerTrader => 'व्यापारी';

  @override
  String get buyerMiller => 'मिल मालिक';

  @override
  String get buyerProcessor => 'खाद्य प्रसंस्करण';

  @override
  String get buyerRetailer => 'दुकान';

  @override
  String get buyerExporter => 'निर्यातक';

  @override
  String get buyerCooperative => 'सहकारी समिति या FPO';

  @override
  String get buyerConsumer => 'अपने उपयोग के लिए';

  @override
  String get marketUpiOptional => 'आपको भुगतान की UPI ID (वैकल्पिक)';

  @override
  String get marketUpiInvalid => 'उदाहरण: name@bank';

  @override
  String get marketProfileSaved => 'मार्केट प्रोफ़ाइल सेव हो गई';

  @override
  String get marketVerification => 'सत्यापन';

  @override
  String get verificationNone =>
      'खरीदारों का सत्यापन ज़रूरी है। किसानों को भरोसे का बैज मिलता है।';

  @override
  String get verificationPending => 'हम आपका दस्तावेज़ जाँच रहे हैं';

  @override
  String get verificationDone => 'आपका खाता सत्यापित है';

  @override
  String verificationRejected(String note) {
    return 'स्वीकार नहीं हुआ: $note';
  }

  @override
  String get marketGetVerified => 'सत्यापन कराएँ';

  @override
  String get marketDocumentType => 'दस्तावेज़';

  @override
  String get marketDocumentPhoto => 'दस्तावेज़ की फोटो';

  @override
  String get marketDocumentHint => 'जाँच होते ही फोटो हटा दी जाती है।';

  @override
  String get marketSendDocument => 'जाँच के लिए भेजें';

  @override
  String get documentAadhaar => 'आधार कार्ड';

  @override
  String get documentPan => 'पैन कार्ड';

  @override
  String get documentGst => 'GST प्रमाणपत्र';

  @override
  String get documentTradeLicence => 'व्यापार लाइसेंस';

  @override
  String get documentLandRecord => 'भूमि रिकॉर्ड';

  @override
  String get marketVerifyFirstQ => 'पहले सत्यापन कराएँ';

  @override
  String get marketVerifyFirstText =>
      'किसान केवल सत्यापित खरीदारों को बेचते हैं। प्रोफ़ाइल सेव करें और एक दस्तावेज़ की फोटो भेजें।';

  @override
  String get marketNotifications => 'सूचनाएँ';

  @override
  String get marketNoNotifications => 'कुछ नया नहीं';

  @override
  String get noticeVerified =>
      'आपका खाता सत्यापित हो गया। अब आप खरीद सकते हैं।';

  @override
  String get noticeVerificationRejected =>
      'आपका दस्तावेज़ स्वीकार नहीं हुआ। कृपया दूसरा भेजें।';

  @override
  String noticeInspectionDone(String crop) {
    return '$crop: जाँच पूरी हुई';
  }

  @override
  String noticeOfferReceived(String person, String amount, String crop) {
    return '$person आपके $crop के लिए $amount प्रति क्विंटल दे रहे हैं';
  }

  @override
  String noticeOfferCountered(String person, String amount, String crop) {
    return '$person $crop के लिए $amount प्रति क्विंटल माँग रहे हैं';
  }

  @override
  String noticeOfferAccepted(String person, String crop, String amount) {
    return '$person ने $crop का ऑफ़र स्वीकार किया: $amount';
  }

  @override
  String noticeOfferRejected(String person, String crop) {
    return '$person ने $crop का ऑफ़र अस्वीकार किया';
  }

  @override
  String noticeSampleRequested(String person, String crop) {
    return '$person आपके $crop का नमूना माँग रहे हैं';
  }

  @override
  String noticeSampleSent(String person, String crop) {
    return '$person ने $crop का नमूना भेजा';
  }

  @override
  String noticeSampleDeclined(String person, String crop) {
    return '$person $crop का नमूना नहीं भेज सकते';
  }

  @override
  String noticeOrderReceived(String person, String crop, String amount) {
    return '$person ने $amount में आपका $crop ऑर्डर किया। पुष्टि करें।';
  }

  @override
  String noticeItemDeclined(String person, String crop) {
    return '$person आपका ऑर्डर किया $crop नहीं दे सकते';
  }

  @override
  String noticeReadyToPay(String crop, String amount) {
    return '$crop: किसानों ने पुष्टि की। $amount का भुगतान करें।';
  }

  @override
  String noticeOrderCancelled(String crop) {
    return '$crop का ऑर्डर रद्द हुआ';
  }

  @override
  String noticePaymentConfirmed(String crop, String amount) {
    return '$crop: $amount का भुगतान मिल गया';
  }

  @override
  String noticePaymentRejected(String crop) {
    return '$crop: भुगतान नहीं मिला। कृपया जाँचें।';
  }

  @override
  String noticePickupScheduled(String person, String crop) {
    return '$person ने $crop की गाड़ी तय की';
  }

  @override
  String noticeDispatched(String crop) {
    return 'आपका $crop रास्ते में है';
  }

  @override
  String noticeDelivered(String person, String crop, String amount) {
    return '$person को $crop मिल गया। आपको $amount मिलेंगे।';
  }

  @override
  String noticeDisputeOpened(String person, String crop) {
    return '$person ने $crop के ऑर्डर में समस्या बताई';
  }

  @override
  String noticeDisputeResolved(String crop, String amount) {
    return '$crop की समस्या हल हुई। वापसी: $amount।';
  }

  @override
  String noticePayoutSent(String amount, String crop) {
    return '$crop के लिए आपको $amount भेजे गए';
  }

  @override
  String noticeRated(String person, String crop) {
    return '$person ने आपके $crop को रेटिंग दी';
  }

  @override
  String get adminMarket => 'मार्केट प्रबंधन';

  @override
  String get adminWaiting => 'आपके इंतज़ार में';

  @override
  String get adminVerifications => 'सत्यापन';

  @override
  String get adminPayments => 'जाँचने वाले भुगतान';

  @override
  String get adminPayouts => 'भेजने वाले भुगतान';

  @override
  String get adminDisputes => 'समस्याएँ';

  @override
  String get adminInspections => 'जाँच';

  @override
  String get adminActiveListings => 'बिक्री पर फसलें';

  @override
  String get adminOpenOrders => 'खुले ऑर्डर';

  @override
  String get adminMoneyHeld => 'रोका हुआ पैसा';

  @override
  String get adminSales => 'किसानों को दिया';

  @override
  String get adminTopCrops => 'सबसे ज़्यादा बिकी फसलें';

  @override
  String get adminTopRegions => 'सबसे ज़्यादा ऑर्डर वाले क्षेत्र';

  @override
  String get adminMonths => 'महीने के अनुसार बिक्री';

  @override
  String get adminNothing => 'यहाँ कुछ नहीं है';

  @override
  String get adminApprove => 'मंज़ूर करें';

  @override
  String get adminReason => 'कारण';

  @override
  String get adminPaymentArrived => 'पैसा आ गया';

  @override
  String adminPaymentArrivedQ(String amount) {
    return 'क्या $amount आ गया?';
  }

  @override
  String adminPaymentArrivedText(String reference) {
    return 'पहले बैंक खाते में लेनदेन नंबर $reference देखें।';
  }

  @override
  String get adminNotFound => 'नहीं मिला';

  @override
  String get adminMarkPaid => 'भेजा हुआ लिखें';

  @override
  String get adminNoUpi => 'UPI ID नहीं है। कृपया फोन करें।';

  @override
  String get adminPayoutFarmer => 'किसान को';

  @override
  String get adminPayoutRefund => 'खरीदार को वापसी';

  @override
  String get adminRefundAmount => 'खरीदार को वापसी (₹)';

  @override
  String get adminDecision => 'फ़ैसला';

  @override
  String get adminResolve => 'फ़ैसला सेव करें';

  @override
  String get adminPassed => 'पास';

  @override
  String get adminFailed => 'पास नहीं';

  @override
  String get adminReport => 'रिपोर्ट';

  @override
  String get adminOpenOrder => 'ऑर्डर खोलें';

  @override
  String get errorOrderMoved => 'ऑर्डर आगे बढ़ चुका है। कृपया रीफ़्रेश करें।';

  @override
  String get errorPriceChanged => 'एक दाम बदल गया है। ऑर्डर फिर देखें।';

  @override
  String get errorNotOnSale => 'यह फसल अब बिक्री पर नहीं है';

  @override
  String get errorLessLeft => 'जितना आप चाहते हैं उतना नहीं बचा';

  @override
  String get errorTooSmall => 'किसान इतनी कम मात्रा नहीं बेचता';

  @override
  String get errorOpenOffer => 'इस फसल पर आपका ऑफ़र पहले से है';

  @override
  String get errorOfferDone => 'इस ऑफ़र का जवाब दिया जा चुका है';

  @override
  String get errorOfferExpired => 'इस ऑफ़र का समय समाप्त हो गया';

  @override
  String get errorSampleAsked => 'आप पहले ही नमूना माँग चुके हैं';

  @override
  String get errorReferenceUsed => 'यह लेनदेन नंबर पहले इस्तेमाल हो चुका है';

  @override
  String get errorRefundTooLow =>
      'जो फसल नहीं सौंपी गई, उसकी राशि वापस करनी होगी';

  @override
  String get errorRefundTooHigh => 'वापसी ऑर्डर से ज़्यादा नहीं हो सकती';

  @override
  String get errorNoVillage => 'वह गाँव चुनें जहाँ फसल है';

  @override
  String get errorNoMoreFiles => 'और फ़ाइलें नहीं जोड़ सकते';

  @override
  String get marketApply => 'दिखाएँ';

  @override
  String get marketCheckFields => 'कृपया चिह्नित जानकारी जाँचें';

  @override
  String get marketGradeNeeded => 'गुणवत्ता चुनें';

  @override
  String get tabMandi => 'मंडी भाव';

  @override
  String mandiUpdated(String date) {
    return '$date तक के भाव';
  }

  @override
  String get mandiSearch => 'फसल खोजें';

  @override
  String get mandiFollowed => 'पसंदीदा';

  @override
  String get mandiAll => 'सभी फसलें';

  @override
  String get mandiFollowHint => 'फसल पर तारा दबाएँ, वह यहाँ रहेगी';

  @override
  String get mandiFollow => 'पसंदीदा में जोड़ें';

  @override
  String get mandiUnfollow => 'पसंदीदा से हटाएँ';

  @override
  String get mandiNoPrices => 'अभी कोई भाव नहीं आया। बाद में फिर देखें।';

  @override
  String get mandiNoneHere =>
      'इस क्षेत्र में हाल का भाव नहीं है। बड़ा क्षेत्र चुनें।';

  @override
  String get mandiNotFound => 'इस नाम की कोई फसल नहीं';

  @override
  String mandiMarketsValue(String count) {
    return 'मंडियाँ: $count';
  }

  @override
  String get mandiAverage => 'औसत भाव';

  @override
  String get mandiPerQuintal => '₹ प्रति क्विंटल';

  @override
  String mandiUp(String amount) {
    return '$amount बढ़ा';
  }

  @override
  String mandiDown(String amount) {
    return '$amount घटा';
  }

  @override
  String get mandiSame => 'कोई बदलाव नहीं';

  @override
  String get mandiSupport => 'समर्थन मूल्य (MSP)';

  @override
  String mandiBelowSupport(String amount) {
    return 'औसत भाव समर्थन मूल्य से $amount कम है';
  }

  @override
  String get mandiTrend => 'भाव का रुझान';

  @override
  String get mandiTrendFew => 'दो दिनों के भाव आने पर रुझान दिखेगा';

  @override
  String mandiDaysValue(String days) {
    return '$days दिन';
  }

  @override
  String get mandiMarkets => 'मंडियाँ, सबसे अच्छा भाव पहले';

  @override
  String mandiRange(String low, String high) {
    return '$low से $high';
  }

  @override
  String get mandiAllMarkets => 'सभी मंडियाँ';

  @override
  String get mandiSell => 'ई-मार्केट में बेचें';

  @override
  String get mandiSource => 'स्रोत: AGMARKNET, data.gov.in';

  @override
  String marketBasisMandi(String count) {
    return '$count मंडियों के भाव से';
  }

  @override
  String get tabLoansShort => 'कर्ज़';

  @override
  String get inspectorTab => 'जाँच';

  @override
  String get inspectorHint => 'किसान से मिलें, फसल जाँचें और नतीजा सेव करें';

  @override
  String get inspectorNothing => 'कोई फसल जाँच के इंतज़ार में नहीं है';

  @override
  String get errorOwnInspection => 'आप अपनी ही फसल की जाँच नहीं कर सकते';

  @override
  String get inspectorWaiting => 'जाँच बाकी';

  @override
  String get inspectorDone => 'जाँची गई';

  @override
  String get inspectorDoneNone => 'यहाँ अभी कोई जाँच नहीं है';

  @override
  String get inspectorName => 'जाँच अधिकारी';

  @override
  String get mandiMovers => 'सबसे ज़्यादा बदलाव';

  @override
  String mandiEvery(String count) {
    return 'सभी $count';
  }

  @override
  String mandiRising(String count) {
    return 'बढ़े $count';
  }

  @override
  String mandiFalling(String count) {
    return 'घटे $count';
  }

  @override
  String mandiPerKg(String amount) {
    return '$amount प्रति किलो';
  }

  @override
  String get mandiLowest => 'सबसे कम';

  @override
  String get mandiHighest => 'सबसे ज़्यादा';

  @override
  String get mandiBest => 'सबसे अच्छा भाव';

  @override
  String get mandiMine => 'मेरी फसलें';

  @override
  String mandiSown(String year) {
    return '$year में बोई गई फसलें';
  }

  @override
  String mandiNoneSown(String year) {
    return '$year में बोई गई फसलें जोड़ें, उनके भाव यहाँ दिखेंगे';
  }

  @override
  String get mandiCropNoPrice => 'इस क्षेत्र में हाल का कोई भाव नहीं';

  @override
  String get askTitle => 'अग्रिवो से पूछें';

  @override
  String get askHello => 'अपने खेती के रिकॉर्ड के बारे में पूछें';

  @override
  String get askHow =>
      'AI केवल यह समझता है कि आप क्या पूछ रहे हैं। रकम सीधे आपके रिकॉर्ड से आती है।';

  @override
  String get askHint => 'अपना सवाल लिखें';

  @override
  String get askSend => 'भेजें';

  @override
  String get askThinking => 'आपके रिकॉर्ड में देख रहे हैं…';

  @override
  String get askSlow => 'पहले सवाल में एक मिनट लग सकता है';

  @override
  String get askNotReady =>
      'अभी सवाल लिखने की सुविधा उपलब्ध नहीं है। आप फिर भी नीचे का सवाल दबा सकते हैं।';

  @override
  String get askBusy => 'अभी कई किसान पूछ रहे हैं। थोड़ी देर बाद कोशिश करें।';

  @override
  String get askSummary => 'मेरी खेती कैसी चल रही है?';

  @override
  String get askProfit => 'मेरा मुनाफा कितना है?';

  @override
  String get askCrops => 'कौन सी फसल सबसे अच्छी रही?';

  @override
  String get askUnpaid => 'अभी किसे पैसे देने हैं?';

  @override
  String get askLoansTaken => 'मुझे कितना कर्ज चुकाना है?';

  @override
  String get askLoansGiven => 'मुझे किससे पैसे वापस लेने हैं?';

  @override
  String get askSown => 'मैंने क्या बोया है?';

  @override
  String get askCompare => 'पिछले सालों से तुलना';

  @override
  String get askSaySummary => 'एक नज़र में आपकी खेती';

  @override
  String askSayProfit(String amount) {
    return 'आपको $amount का मुनाफा हुआ';
  }

  @override
  String askSayLoss(String amount) {
    return 'आपको $amount का नुकसान हुआ';
  }

  @override
  String get askSayEven => 'न मुनाफा, न नुकसान';

  @override
  String askSaySpent(String amount) {
    return 'आपने $amount खर्च किए';
  }

  @override
  String askSayEarned(String amount) {
    return 'आपने $amount कमाए';
  }

  @override
  String askSayBest(String crop) {
    return 'सबसे अच्छी फसल: $crop';
  }

  @override
  String get askSayNoMoney => 'कोई खर्च या कमाई दर्ज नहीं है';

  @override
  String askSayUnpaid(String amount) {
    return 'आपको अभी $amount देने हैं';
  }

  @override
  String get askSayAllPaid => 'सब भुगतान हो चुका है';

  @override
  String askSayOwed(String amount) {
    return 'आपको $amount कर्ज चुकाना है';
  }

  @override
  String get askSayNoneOwed => 'आपको कोई कर्ज नहीं चुकाना है';

  @override
  String askSayLent(String amount) {
    return 'आपको $amount वापस मिलने हैं';
  }

  @override
  String get askSayNoneLent => 'किसी को आपके पैसे नहीं लौटाने हैं';

  @override
  String askSaySown(String count) {
    return 'आपकी बोई फसलें: $count';
  }

  @override
  String get askSayNoneSown => 'कोई बोई फसल दर्ज नहीं है';

  @override
  String get askSayYears => 'आपके पिछले साल';

  @override
  String askSayMissing(String crop) {
    return '$crop का आपका कोई रिकॉर्ड नहीं है';
  }

  @override
  String get askSayOther =>
      'मैं केवल आपके अपने रिकॉर्ड के बारे में बता सकता हूँ: मुनाफा, खर्च, फसलें, भुगतान और कर्ज। नीचे का सवाल दबाएँ।';

  @override
  String get askSpent => 'खर्च';

  @override
  String get askStillToPay => 'अभी देना है';

  @override
  String get askToRepay => 'आपको चुकाना है';

  @override
  String get askToGetBack => 'आपको वापस मिलना है';

  @override
  String askOfInterest(String amount) {
    return 'इसमें ब्याज $amount';
  }

  @override
  String get askAllYears => 'सभी साल';

  @override
  String get askWithInterest => 'आज तक के ब्याज सहित';
}

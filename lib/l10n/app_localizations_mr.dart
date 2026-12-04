// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get fileReviewTitle => 'APK आणि फाइल तपासणी';

  @override
  String get fileReviewScope =>
      'फक्त Android मध्ये निवडलेल्या फाइल्स तपासल्या जातात. Cyber Uday काहीही इन्स्टॉल, चालवत किंवा अपलोड करत नाही.';

  @override
  String get fileReviewLimits =>
      'प्रति फाइल 25 MiB आणि प्रति तपासणी 20 फाइल्स किंवा 100 MiB पर्यंत. फोल्डरची खोली आणि आर्काइव्हची सामग्री मर्यादित आहे.';

  @override
  String get fileReviewConsent =>
      'मी निवडलेल्या फाइल्सच्या स्थानिक तपासणीला परवानगी द्या.';

  @override
  String get fileReviewChooseFile => 'फाइल निवडा';

  @override
  String get fileReviewChooseFolder => 'फोल्डर निवडा';

  @override
  String get fileReviewOpening => 'Android च्या फाइल निवडीची वाट पाहत आहे';

  @override
  String get fileReviewProgress => 'तपासलेल्या फाइल्स';

  @override
  String get fileReviewEmpty => 'या निवडीतील कोणतीही फाइल तपासली गेली नाही.';

  @override
  String get fileReviewProcessed => 'प्रक्रिया झालेले घटक';

  @override
  String get fileReviewSkipped => 'वगळलेल्या किंवा न वाचता आलेल्या फाइल्स';

  @override
  String get fileReviewPartialScope =>
      'काही फाइल्स किंवा फोल्डर्स समाविष्ट करता आले नाहीत. निकाल फक्त दाखवलेल्या घटकांसाठी आहेत.';

  @override
  String get fileReviewFailure =>
      'Cyber Uday या निवडीची तपासणी पूर्ण करू शकले नाही.';

  @override
  String get fileReviewCancelled =>
      'तपासणी रद्द झाली. अंशतः निकाल ठेवले नाहीत.';

  @override
  String get fileReviewInspected => 'स्थिर तपासणी पूर्ण';

  @override
  String get fileReviewFingerprint => 'फक्त डिजिटल फिंगरप्रिंट';

  @override
  String get fileReviewPartial => 'तपासणी अपूर्ण';

  @override
  String get fileReviewLimited => 'वगळली: आकार किंवा तपासणीची मर्यादा';

  @override
  String get fileReviewUnavailable => 'ही फाइल वाचता आली नाही';

  @override
  String get fileReviewFile => 'फाइल';

  @override
  String get fileReviewArchive => 'ZIP आर्काइव्ह';

  @override
  String get fileReviewApk => 'Android पॅकेज (APK)';

  @override
  String get fileReviewBytes => 'बाइटमधील आकार';

  @override
  String get fileReviewSignature => 'APK स्वाक्षरी';

  @override
  String get fileReviewVerified => 'पडताळली';

  @override
  String get fileReviewNotVerified => 'पडताळणी अयशस्वी';

  @override
  String get fileReviewVerifyUnavailable => 'पडताळणी उपलब्ध नाही';

  @override
  String get fileReviewSignatureScope =>
      'दाखवलेल्या Android आवृत्तीसाठी पडताळणी अखंडता तपासते. यातून प्रकाशकाचा विश्वास किंवा फाइलची सुरक्षितता सिद्ध होत नाही.';

  @override
  String get fileReviewSignatureFailed =>
      'वैध स्वाक्षरीची खात्री झाली नाही. स्वाक्षरी नसू शकते, अवैध असू शकते किंवा या Android आवृत्तीवर समर्थित नसू शकते.';

  @override
  String get fileReviewPackage => 'पॅकेजचे नाव';

  @override
  String get fileReviewMinSdk => 'किमान Android SDK';

  @override
  String get fileReviewTargetSdk => 'लक्ष्य Android SDK';

  @override
  String get fileReviewRequested =>
      'घोषित परवानग्या, वापराच्या वेळी मिळालेली मंजुरी नाही';

  @override
  String get fileReviewArchiveEntries => 'ZIP नोंदी';

  @override
  String get fileReviewExpandedBytes => 'विस्तारानंतरचे घोषित बाइट';

  @override
  String get fileReviewPreview => 'नोंदींची नावे (पहिली 20)';

  @override
  String get fileReviewObservations => 'तपासणीची निरीक्षणे';

  @override
  String get fileReviewMismatch =>
      'अपेक्षित स्वरूप फाइलशी जुळले नाही. योग्य फाइल निवडली का तपासा.';

  @override
  String get fileReviewIncompleteArchive =>
      'मर्यादेत पॅकेजची संपूर्ण तपासणी झाली नाही. हा सुरक्षिततेचा निकाल नाही.';

  @override
  String get fileReviewNested =>
      'आतील पॅकेजेसची नोंद झाली, ती उघडली नाहीत. आतील सामग्री तपासली नाही.';

  @override
  String get fileReviewExecutables =>
      'काही नावांना चालवता येणारे विस्तार आहेत. फाइल्स उघडल्या किंवा चालवल्या नाहीत.';

  @override
  String get fileReviewRatio =>
      'घोषित संक्षेपण गुणोत्तर तपासणी मर्यादेपेक्षा जास्त आहे. काहीही विस्तारित केले नाही.';

  @override
  String get fileReviewDebuggable =>
      'APK मध्ये डीबगिंग सुरू असल्याचे घोषित आहे. टेस्ट बिल्डमध्ये हे सामान्य आहे आणि मालवेअरचा पुरावा नाही.';

  @override
  String get fileReviewPermissionLimit =>
      'परवानगी यादीचा फक्त मर्यादित भाग दाखवला आहे.';

  @override
  String get fileReviewUnsupportedArchive =>
      'या आर्काइव्ह स्वरूपाची तपासणी झाली नाही. फक्त डिजिटल फिंगरप्रिंट उपलब्ध आहे.';

  @override
  String get fileReviewNotVerdict =>
      'स्थिर निरीक्षणे आणि डिजिटल फिंगरप्रिंट हा मालवेअरचा निकाल किंवा सुरक्षिततेची हमी नाही.';

  @override
  String get securityReviewTitle => 'सुरक्षा निरीक्षणे';

  @override
  String get securityReviewHero =>
      'कोणत्या अ‍ॅप परवानग्या तपासणे उपयुक्त ठरू शकते ते पाहा.';

  @override
  String get securityReviewScope =>
      'तपासणीचे प्राधान्य Android कडून मिळालेल्या माहितीवर आधारित आहे. हा मालवेअरचा निकाल किंवा सुरक्षिततेची हमी नाही.';

  @override
  String get securityReviewAssessed => 'तपासलेली अ‍ॅप्स';

  @override
  String get securityReviewTime => 'मूल्यमापनाची वेळ';

  @override
  String get securityReviewPriority => 'प्राधान्याने तपासा';

  @override
  String get securityReviewReview => 'तपासणी सुचवली';

  @override
  String get securityReviewNone => 'तपासणीसाठी संकेत आढळले नाहीत';

  @override
  String get securityReviewInsufficient => 'अपुरेशी माहिती';

  @override
  String get securityReviewFilter => 'तपासणीचे प्राधान्य';

  @override
  String get securityReviewAll => 'सर्व प्राधान्ये';

  @override
  String get securityReviewStale =>
      'मागील निरीक्षणे दाखवली आहेत. नवीनतम तपासणीचे निकाल पूर्ण नाहीत.';

  @override
  String get securityReviewObserved => 'आढळलेली माहिती';

  @override
  String get securityReviewWhy => 'हे का तपासावे';

  @override
  String get securityReviewLegitimate => 'शक्य असलेला योग्य वापर';

  @override
  String get securityReviewAction => 'तुम्ही काय करू शकता';

  @override
  String get securityReviewLimitations => 'माहिती उपलब्ध नाही';

  @override
  String get securityReviewPartial =>
      'दिसणारी काही अ‍ॅप्स या तपासणीत समाविष्ट नाहीत.';

  @override
  String get securityReviewUnknownSdk => 'Android आवृत्ती मिळाली नाही.';

  @override
  String get securityReviewIncompletePermissions =>
      'उपलब्ध परवानग्यांची यादी अपूर्ण आहे.';

  @override
  String get securityReviewUnknownGrant =>
      'काही परवानग्यांची स्थिती Android कडून मिळाली नाही.';

  @override
  String get securityReviewUnknownInstaller =>
      'Android कडून इन्स्टॉलर पॅकेजची माहिती मिळाली नाही.';

  @override
  String get securityReviewUnknownVersion =>
      'Android कडून अ‍ॅपची आवृत्ती मिळाली नाही.';

  @override
  String get securityReviewNoComparison =>
      'तुलनेसाठी मागील पूर्ण तपासणी उपलब्ध नाही.';

  @override
  String get securityReviewNotMeasured =>
      'प्रत्यक्ष वापर, अ‍ॅपचा हेतू, असुरक्षा आणि प्रतिष्ठा तपासलेली नाही.';

  @override
  String get securityReviewRules => 'नियमांची आवृत्ती';

  @override
  String get securityReviewFindingCount => 'माहितीच्या नोंदी';

  @override
  String get securityReviewBroad => 'अनेक संवेदनशील परवानग्या मंजूर आहेत';

  @override
  String get securityReviewBroadWhy =>
      'Android ने अनेक संवेदनशील सुविधांची मंजुरी नोंदवली. त्या एकत्र तपासा.';

  @override
  String get securityReviewBroadUse =>
      'अनेक सुविधा असलेल्या अ‍ॅप्सना फोटो, नकाशे किंवा कॉलसाठी वेगवेगळ्या परवानग्या लागू शकतात.';

  @override
  String get securityReviewCommunications =>
      'संदेश किंवा कॉल इतिहासाचा प्रवेश मंजूर आहे';

  @override
  String get securityReviewCommunicationsWhy =>
      'या परवानग्यांमुळे खासगी संदेश किंवा कॉल नोंदींचा प्रवेश मिळू शकतो.';

  @override
  String get securityReviewCommunicationsUse =>
      'मेसेजिंग किंवा फोन अ‍ॅपच्या मुख्य सुविधांसाठी याची गरज असू शकते.';

  @override
  String get securityReviewBackground => 'पार्श्वभूमीतील स्थान मंजूर आहे';

  @override
  String get securityReviewBackgroundWhy =>
      'या परवानगीमुळे अ‍ॅप वापरात नसतानाही स्थान मिळू शकते.';

  @override
  String get securityReviewBackgroundUse =>
      'स्थानानुसार स्मरणपत्रे किंवा प्रवास नोंदींसाठी ही परवानगी लागू शकते.';

  @override
  String get securityReviewNew => 'संवेदनशील प्रवेश आता मंजूर दिसतो';

  @override
  String get securityReviewNewWhy =>
      'मागील पूर्ण तपासणीत मंजूर किंवा मागितलेली नसलेली परवानगी आता Android ने नोंदवली.';

  @override
  String get securityReviewNewUse =>
      'एखादी सुविधा वापरताना तुम्ही प्रवेश दिला असू शकतो. बदल कोणी किंवा का केला हे या तपासणीत कळत नाही.';

  @override
  String get securityReviewInstaller =>
      'Android कडून मिळालेली इन्स्टॉलर माहिती';

  @override
  String get securityReviewInstallerWhy =>
      'इन्स्टॉलर ही फक्त संदर्भ माहिती आहे. याने अ‍ॅप किंवा APK च्या स्रोताची खात्री होत नाही.';

  @override
  String get securityReviewInstallerUse =>
      'अ‍ॅप स्टोअर किंवा डिव्हाइस व्यवस्थापन सेवा इन्स्टॉलर म्हणून नोंदलेली असू शकते.';

  @override
  String get securityReviewVersion => 'तपासण्यांदरम्यान अ‍ॅपची आवृत्ती बदलली';

  @override
  String get securityReviewVersionWhy =>
      'आवृत्ती बदलणे हा असुरक्षा किंवा दुर्भावनापूर्ण वर्तनाचा पुरावा नाही.';

  @override
  String get securityReviewVersionUse =>
      'नेहमीचे अपडेट, पुन्हा इन्स्टॉल करणे किंवा जुनी आवृत्ती वापरणे यामुळे आवृत्ती बदलू शकते.';

  @override
  String get securityReviewGap => 'परवानगीची माहिती अपूर्ण आहे';

  @override
  String get securityReviewGapWhy =>
      'माहिती न मिळणे म्हणजे परवानगी मंजूर किंवा नाकारली असे नाही.';

  @override
  String get securityReviewGapUse =>
      'Android इतर अ‍ॅप्सना देत असलेली माहिती मर्यादित करू शकतो.';

  @override
  String get securityReviewReviewAction =>
      'Android सेटिंग्जमध्ये तुम्ही वापरत असलेल्या सुविधांसाठी या परवानग्यांची गरज आहे का ते तपासा.';

  @override
  String get securityReviewInstallerAction =>
      'अ‍ॅप ओळखीचे नसेल तर कृती करण्यापूर्वी ते कुठून इन्स्टॉल केले ते तपासा.';

  @override
  String get securityReviewVersionAction =>
      'बदल समजून घेण्यासाठी अ‍ॅपच्या अपडेट नोंदी तपासा.';

  @override
  String get securityReviewGapAction =>
      'Android सेटिंग्जमध्ये परवानग्या थेट तपासा, नंतर नवीन तपासणी करा.';

  @override
  String get permissionCenterTitle => 'अ‍ॅप परवानगी केंद्र';

  @override
  String get permissionHero =>
      'कोणत्या अ‍ॅप्सना प्रवेश आहे आणि मागील तपासणीपासून काय बदलले ते पाहा.';

  @override
  String get permissionByApp => 'अ‍ॅपनुसार';

  @override
  String get permissionByCategory => 'परवानगीनुसार';

  @override
  String get permissionChanges => 'बदल';

  @override
  String get permissionGrantedCount => 'अ‍ॅप्सच्या मंजूर श्रेण्या';

  @override
  String get permissionAvailable => 'उपलब्ध श्रेण्या';

  @override
  String get permissionUnknownCount => 'परवानगीच्या अज्ञात स्थिती';

  @override
  String get permissionLast => 'मागील तपासणी';

  @override
  String get permissionPartial =>
      'अंशतः निकाल. तुलनेसाठी मागील पूर्ण तपासणी ठेवली आहे.';

  @override
  String get permissionPreserved =>
      'तपासणी पूर्ण झाली नाही. मागील निकाल उपलब्ध आहेत.';

  @override
  String get permissionAllCategories => 'सर्व श्रेण्या';

  @override
  String get permissionAllStatuses => 'सर्व स्थिती';

  @override
  String get permissionAllTypes => 'सर्व अ‍ॅप प्रकार';

  @override
  String get permissionCategory => 'परवानगी श्रेणी';

  @override
  String get permissionSort => 'क्रमवारी';

  @override
  String get permissionName => 'अ‍ॅपचे नाव';

  @override
  String get permissionSortGrants => 'सर्वाधिक मंजूर श्रेण्या';

  @override
  String get permissionSortNote =>
      'प्रत्येक श्रेणीत अ‍ॅप एकदाच मोजले जाते. अधिक परवानग्या म्हणजे अधिक मालवेअर धोका नाही.';

  @override
  String get permissionRequested => 'मागितलेली';

  @override
  String get permissionNotRequested => 'मागितलेली नाही';

  @override
  String get permissionUnsupported => 'या Android आवृत्तीवर उपलब्ध नाही';

  @override
  String get permissionTwoReviews => 'तुलनेसाठी दोन तपासण्या पूर्ण करा.';

  @override
  String get permissionNoChanges =>
      'मागील दोन पूर्ण तपासण्यांमध्ये दिसणारे बदल नाहीत.';

  @override
  String get permissionChangesNote =>
      'फक्त पूर्ण तपासण्यांची तुलना होते. इथे न दिसणारे अ‍ॅप अजूनही इन्स्टॉल असू शकते.';

  @override
  String get permissionNewGrant => 'आता मंजूर दिसते';

  @override
  String get permissionLostGrant => 'आता मंजूर दिसत नाही';

  @override
  String get permissionVisible => 'आता दिसणारे अ‍ॅप';

  @override
  String get permissionInvisible => 'अ‍ॅप आता दिसत नाही';

  @override
  String get permissionVersionChanged => 'अ‍ॅपची आवृत्ती बदलली';

  @override
  String get permissionInfoAvailable => 'अधिक माहिती उपलब्ध';

  @override
  String get permissionSpecial => 'अ‍ॅपचा विशेष प्रवेश';

  @override
  String get permissionSpecialReview => 'Android सेटिंग्जमध्ये तपासा';

  @override
  String get permissionSpecialNote =>
      'विशेष प्रवेश सुरू आहे की नाही हे या तपासणीत कळत नाही. परवानगीची घोषणा हा पुरावा नाही.';

  @override
  String get permissionSpecialList =>
      'सुलभता सेवा, सूचनांचा प्रवेश, इतर अ‍ॅप्सवर दिसणे, डिव्हाइस प्रशासन, अज्ञात अ‍ॅप्स इन्स्टॉल करणे, VPN आणि सर्व फाइल्सचा प्रवेश.';

  @override
  String get permissionSettingsReturn =>
      'सेटिंग्ज बदलल्यानंतर परत या आणि नवीन तपासणी सुरू करा.';

  @override
  String get permissionExplain => 'या परवानगीबद्दल';

  @override
  String get permissionDetails => 'तपासणीचा तपशील';

  @override
  String get permissionCamera => 'कॅमेरा';

  @override
  String get permissionCameraInfo =>
      'फोटो, व्हिडिओ किंवा QR कोडसाठी कॅमेरा वापरता येतो. काहीही टिपण्यासाठी वापरत नसलेल्या अ‍ॅप्सचा प्रवेश तपासा.';

  @override
  String get permissionMicrophone => 'मायक्रोफोन';

  @override
  String get permissionMicrophoneInfo =>
      'कॉल, रेकॉर्डिंग किंवा आवाजाने नियंत्रणासाठी ध्वनी टिपता येतो. ही कामे करत नसल्यास प्रवेश तपासा.';

  @override
  String get permissionLocation => 'वापरताना स्थान';

  @override
  String get permissionLocationInfo =>
      'अंदाजे किंवा अचूक स्थान नकाशे आणि जवळच्या सेवांसाठी उपयोगी आहे. अंदाजे स्थान पुरेसे असू शकते.';

  @override
  String get permissionBackground => 'पार्श्वभूमीतील स्थान';

  @override
  String get permissionBackgroundInfo =>
      'अ‍ॅप वापरात नसतानाही स्थान मिळते, उदा. स्थानानुसार स्मरणपत्रासाठी. याची गरज आहे का ते तपासा.';

  @override
  String get permissionContacts => 'संपर्क';

  @override
  String get permissionContactsInfo =>
      'संपर्क वाचता किंवा बदलता येतात, किंवा डिव्हाइसवरील खाती शोधता येतात. मेसेजिंग अ‍ॅप्सना उपयोग होतो; अनावश्यक प्रवेश तपासा.';

  @override
  String get permissionCalendar => 'कॅलेंडर';

  @override
  String get permissionCalendarInfo =>
      'वेळापत्रक आणि स्मरणपत्रांसाठी कार्यक्रम वाचता किंवा जोडता येतात. खासगी कॅलेंडरचा प्रवेश तपासा.';

  @override
  String get permissionSms => 'SMS';

  @override
  String get permissionSmsInfo =>
      'परवानगीनुसार अ‍ॅप संदेश वाचू, मिळवू किंवा पाठवू शकते. मेसेजिंगशी संबंध नसलेल्या अ‍ॅप्सचा प्रवेश तपासा.';

  @override
  String get permissionPhone => 'फोन';

  @override
  String get permissionPhoneInfo =>
      'कॉलची स्थिती कळू शकते किंवा कॉल करता वा घेता येतो. फोन किंवा सेवा पुरवठादाराच्या अ‍ॅपला याची गरज असू शकते.';

  @override
  String get permissionCallLogs => 'कॉलचा इतिहास';

  @override
  String get permissionCallLogsInfo =>
      'अलीकडील कॉल दाखवण्यासाठी कॉल इतिहास वाचता किंवा बदलता येतो. तो खासगी असू शकतो.';

  @override
  String get permissionMedia => 'मीडिया आणि स्टोरेज';

  @override
  String get permissionMediaInfo =>
      'फोटो, व्हिडिओ आणि ऑडिओ चालवण्यास किंवा संपादित करण्यास मदत. Android प्रवेश निवडक फाइल्सपुरता मर्यादित ठेवू शकते; मंजुरी म्हणजे संपूर्ण प्रवेश नाही.';

  @override
  String get permissionNearby => 'जवळची डिव्हाइस आणि Bluetooth';

  @override
  String get permissionNearbyInfo =>
      'हेडफोनसारखी उपकरणे शोधता किंवा जोडता येतात. जुन्या Android आवृत्त्यांमध्ये Bluetooth मंजुरी वेगळी दिसते.';

  @override
  String get permissionNotifications => 'सूचना';

  @override
  String get permissionNotificationsInfo =>
      'समर्थित Android वर अ‍ॅप सूचना दाखवू शकते. यामुळे इतर अ‍ॅप्सच्या सूचना वाचता येत नाहीत.';

  @override
  String get profEdit => 'प्रोफाइल संपादित करा';

  @override
  String get profDisplay => 'दर्शवले जाणारे नाव';

  @override
  String get profNameRule => '१–४८ वर्णांचे नाव लिहा. नियंत्रण वर्ण वापरू नका.';

  @override
  String get profPreview => 'पूर्वदृश्य';

  @override
  String get profSave => 'बदल जतन करा';

  @override
  String get profSaved => 'प्रोफाइल अपडेट झाले';

  @override
  String get profAvatar => 'फोटो बदला';

  @override
  String get profChoose => 'चित्र निवडा';

  @override
  String get profRemove => 'स्थानिक फोटो काढा';

  @override
  String get profAvatarAbout =>
      'PNG, JPEG किंवा WebP, कमाल २ MB आणि २०४८ × २०४८. फोटो मध्यभागातून कापला जातो व या खात्यासाठी याच उपकरणावर राहतो.';

  @override
  String get profAvatarError =>
      'हे चित्र वापरता आले नाही. मर्यादेत वैध PNG, JPEG किंवा WebP निवडा.';

  @override
  String get profAvatarStorage =>
      'या उपकरणावर फोटो जतन झाला नाही. आधीचा फोटो बदलला नाही.';

  @override
  String get profAvatarSaved => 'स्थानिक फोटो अपडेट झाला';

  @override
  String get profVerified => 'ईमेल पडताळलेला आहे';

  @override
  String get profUnverified => 'ईमेल पडताळलेला नाही';

  @override
  String get profVerifyUnknown => 'ईमेल पडताळणी उपलब्ध नाही';

  @override
  String get profSecurity => 'सुरक्षा आणि गोपनीयता';

  @override
  String get profProvider => 'साइन-इन प्रदाते';

  @override
  String get profPasswordProvider => 'ईमेल आणि पासवर्ड';

  @override
  String get profPassword => 'पासवर्ड बदला';

  @override
  String get profCurrentPass => 'सध्याचा पासवर्ड';

  @override
  String get profNewPass => 'नवीन पासवर्ड';

  @override
  String get profPassRule =>
      'सध्याचा पासवर्ड आणि १२–१२८ वर्णांचा वेगळा नवीन पासवर्ड टाका. तो तंतोतंत पुन्हा लिहा.';

  @override
  String get profPassSaved => 'पासवर्ड बदलला';

  @override
  String get profShowPass => 'पासवर्ड दाखवा';

  @override
  String get profHidePass => 'पासवर्ड लपवा';

  @override
  String get profGoogleSecurity =>
      'पासवर्ड, पुनर्प्राप्ती आणि सुरक्षा तुमच्या Google खात्यात सांभाळा. सायबर उदय तुमचा Google पासवर्ड बदलू शकत नाही.';

  @override
  String get profRecovery => 'खाते पुनर्प्राप्ती';

  @override
  String get profRecoveryHelp =>
      'साइन-इनसाठी वापरलेल्या ईमेल किंवा खात्याचा प्रवेश राखा. ईमेल/पासवर्ड खात्यासाठी साइन-इन पृष्ठावर पासवर्ड विसरलात निवडा.';

  @override
  String get profPrivacy => 'स्थानिक डेटा आणि गोपनीयता';

  @override
  String get profPrivacyHelp =>
      'कस्टम फोटो व पसंती याच उपकरणावर राहतात. या सत्रात ठेवलेले मसुदे क्लाउड बॅकअप नाहीत व पाठवलेले नाहीत. रीफ्रेश किंवा बाहेर जाण्यापूर्वी महत्त्वाचे मसुदे निर्यात करा.';

  @override
  String get profPreferences => 'सेटिंग्ज';

  @override
  String get profAppearance => 'स्वरूप';

  @override
  String get profLight => 'फिकट';

  @override
  String get profDark => 'गडद';

  @override
  String get profSystem => 'सिस्टीम';

  @override
  String get profAccess => 'प्रवेशयोग्यता';

  @override
  String get profMotion => 'हालचाल कमी करा';

  @override
  String get profContrast => 'उच्च कॉन्ट्रास्ट';

  @override
  String get profPrefsNotSaved =>
      'ही सेटिंग सध्या लागू आहे, पण पुढील भेटीसाठी जतन होऊ शकली नाही.';

  @override
  String get profAbout => 'माहिती आणि अपडेट';

  @override
  String get profWebsite => 'अधिकृत संकेतस्थळ';

  @override
  String get profVersion => 'लोड केलेली आवृत्ती';

  @override
  String get profVersionMissing => 'बिल्डची माहिती उपलब्ध नाही';

  @override
  String get profCheckUpdates => 'अपडेट तपासा';

  @override
  String get profUpToDate => 'हा बिल्ड या संकेतस्थळावरील आवृत्तीशी जुळतो.';

  @override
  String get profRemoteOlder =>
      'हे संकेतस्थळ जुना बिल्ड देत आहे. नवीन अपडेट सापडले नाही.';

  @override
  String get profNewBuild => 'या संकेतस्थळावर नवीन बिल्ड उपलब्ध आहे.';

  @override
  String get profCheckFailed =>
      'होस्ट केलेल्या बिल्डची पडताळणी झाली नाही. अपडेटची स्थिती अज्ञात आहे.';

  @override
  String get profNativeUpdate =>
      'ज्या स्टोअर किंवा चॅनेलमधून अॅप स्थापित केले तेथे पाहा. हे अॅप स्टोअर अपडेटची पडताळणी करत नाही.';

  @override
  String get profReload => 'अपडेटसाठी रीफ्रेश करा';

  @override
  String get profReloadWarning =>
      'रीफ्रेश केल्याने सध्याचे सत्र बंद होते. जतन न केलेला तपशील आणि सत्राचे मसुदे कायमचे हरवू शकतात. पुढे जाण्यापूर्वी आवश्यक गोष्टी निर्यात करा.';

  @override
  String get profHelp => 'मदत आणि समर्थन';

  @override
  String get profFaq => 'वारंवार विचारले जाणारे प्रश्न';

  @override
  String get profFaqReports => 'स्थानिक अहवाल पाठवले जातात का?';

  @override
  String get profFaqScans => 'स्कॅनर काय तपासतो?';

  @override
  String get profFaqScanAnswer =>
      'हे तुम्ही निवडलेल्या लिंक्स, संदेश आणि समर्थित फाइल्स तपासते. ते पूर्ण उपकरण स्कॅन करत नाही आणि सुरक्षिततेची हमी देत नाही.';

  @override
  String get profLinkFailed => 'ही लिंक उघडता आली नाही.';

  @override
  String get profUnavailable => 'खात्याची माहिती उपलब्ध नाही.';

  @override
  String get premiumWorkspace => 'नागरिक पोर्टल';

  @override
  String get premiumProtect => 'सुरक्षा तपासणी सुरू करा';

  @override
  String get premiumScannerAction => 'लिंक्स, संदेश आणि समर्थित फाइल्स तपासा.';

  @override
  String get premiumDraftAction =>
      'मार्गदर्शनासह स्थानिक अहवालाचा मसुदा तयार करा.';

  @override
  String get premiumGuest => 'नागरिक';

  @override
  String get premiumSearch => 'साधने आणि सुरक्षा टिपा शोधा';

  @override
  String get premiumSearchEmpty => 'जुळणारे साधन किंवा टिप सापडली नाही.';

  @override
  String get premiumCollapse => 'बाजूचा मेनू लहान करा';

  @override
  String get premiumExpand => 'बाजूचा मेनू उघडा';

  @override
  String get premiumTools => 'जागरूकता आणि साधने';

  @override
  String get premiumEngagement => 'सहभाग';

  @override
  String get premiumAccount => 'खाते आणि मदत';

  @override
  String get premiumSession => 'केवळ या सत्रासाठी';

  @override
  String get premiumLinks => 'तपासलेल्या लिंक्स';

  @override
  String get premiumMessages => 'तपासलेले संदेश';

  @override
  String get premiumFiles => 'तपासलेल्या फाइल्स';

  @override
  String get premiumReports => 'जतन केलेले स्थानिक मसुदे';

  @override
  String get premiumEmpty => 'या सत्रात अजून कोणतीही कृती नोंदलेली नाही.';

  @override
  String get premiumDeviceLimit =>
      'ब्राउझर संपूर्ण उपकरण स्कॅन करू शकत नाही. निवडलेली फाइल तपासा किंवा उपकरणाची सेटिंग्ज स्वतः पहा.';

  @override
  String get premiumDeviceSettings => 'उपकरण सुरक्षा यादी';

  @override
  String get premiumPc => 'संगणक सुरक्षा';

  @override
  String get premiumMobile => 'मोबाइल सुरक्षा';

  @override
  String get premiumPcIntro =>
      'ब्राउझर व ऑपरेटिंग सिस्टीम अपडेट करा, विश्वास नसलेली एक्स्टेन्शन्स काढा आणि डाउनलोड फाइल उघडण्यापूर्वी तपासा.';

  @override
  String get premiumMobileIntro =>
      'सेटिंग्जमध्ये अॅप परवानग्या पाहा आणि अनोळखी अॅप काढा. Android वर Share to Scan उपलब्ध असल्यास फक्त तपासायची सामग्री शेअर करा.';

  @override
  String get premiumCheckFile => 'समर्थित फाइल किंवा APK तपासा';

  @override
  String get premiumChecklist => 'सुरक्षा यादीची प्रगती';

  @override
  String get premiumChecklistHelp =>
      'हे तुम्ही पूर्ण म्हणून निवडलेल्या सवयींवर आधारित आहे; उपकरणाच्या सुरक्षिततेचे मापन नाही.';

  @override
  String get premiumImprove => 'प्रगती वाढवा';

  @override
  String get premiumPasswords => 'प्रत्येक खात्यासाठी वेगळा पासवर्ड वापरा';

  @override
  String get premiumMfa => 'द्वि-घटक प्रमाणीकरण सुरू करा';

  @override
  String get premiumUpdates => 'उपकरण व ब्राउझर अपडेट करा';

  @override
  String get premiumLock => 'स्क्रीन लॉक सुरू करा';

  @override
  String get premiumRecovery => 'खाते पुनर्प्राप्तीचे पर्याय तपासा';

  @override
  String get premiumPhishing => 'संशयास्पद संदेशांवर थांबा आणि तपासा';

  @override
  String get premiumFeatured => 'निवडक सुरक्षा टिप';

  @override
  String get premiumInsights => 'सुरक्षा माहिती';

  @override
  String get premiumLearn => 'अधिक जाणून घ्या';

  @override
  String get premiumPrevious => 'मागील टिप';

  @override
  String get premiumNext => 'पुढील टिप';

  @override
  String get premiumLessons => 'सुरक्षा धडे';

  @override
  String get premiumLessonPhishing => 'फिशिंग ओळखा';

  @override
  String get premiumStartLesson => 'धडा सुरू करा';

  @override
  String get premiumLessonSummary =>
      'सराव करा: संदेश लिंक उघडण्यासाठी दबाव टाकतो तेव्हा काय करावे?';

  @override
  String get premiumLessonDone => 'धडा पूर्ण झाला';

  @override
  String get premiumReview => 'धडा पुन्हा पाहा';

  @override
  String get premiumGood => 'बरोबर. धडा पूर्ण झाला.';

  @override
  String get premiumIncorrect => 'अचूक नाही. टिप वाचा आणि दुसरे उत्तर निवडा.';

  @override
  String get premiumPhishingPrompt =>
      'संदेश सांगतो की लिंक न उघडल्यास खाते १० मिनिटांत बंद होईल. तुम्ही काय कराल?';

  @override
  String get premiumPhishingWrong => 'तपासण्यासाठी लिंक उघडा';

  @override
  String get premiumPhishingRight =>
      'सेवेचे ओळखीचे अॅप किंवा संकेतस्थळ थेट उघडा';

  @override
  String get premiumOtpPrompt =>
      'बँक मदत केंद्राचा असल्याचे सांगणारा कॉलर नुकताच आलेला कोड मागतो. काय कराल?';

  @override
  String get premiumOtpWrong => 'कोड सांगा';

  @override
  String get premiumOtpRight =>
      'कॉल बंद करा आणि बँकेच्या अधिकृत क्रमांकावर संपर्क करा';

  @override
  String get premiumQrPrompt =>
      'अनोळखी व्यक्ती परतावा “मिळवण्यासाठी” QR कोड पाठवते. काय कराल?';

  @override
  String get premiumQrWrong => 'QR कोड स्कॅन करून PIN टाका';

  @override
  String get premiumQrRight => 'स्कॅन करू नका. परतावा अधिकृत अॅपमध्ये तपासा.';

  @override
  String get premiumPoints => 'शिकण्याचे गुण';

  @override
  String get premiumBadge => 'सुरक्षा विद्यार्थी';

  @override
  String get premiumRewardsIntro =>
      'सुरक्षा धडे पूर्ण करून गुण मिळवा. गुणांना आर्थिक मूल्य नाही आणि सत्र संपल्यावर ते रीसेट होतात.';

  @override
  String get premiumBadgeLocked => 'बॅज मिळवण्यासाठी सर्व धडे पूर्ण करा.';

  @override
  String get premiumTipPasswords => 'प्रत्येक खात्यासाठी वेगळा पासवर्ड';

  @override
  String get premiumTipPasswordsBody =>
      'वेगळे पासवर्ड तयार व सुरक्षित ठेवण्यासाठी पासवर्ड व्यवस्थापक वापरा. ईमेल व बँक खात्यांपासून सुरुवात करा. द्वि-घटक प्रमाणीकरण सुरू करा व पुनर्प्राप्ती कोड सुरक्षित ठेवा.';

  @override
  String get premiumTipUpi => 'UPI विनंती मंजूर करण्यापूर्वी थांबा';

  @override
  String get premiumTipUpiBody =>
      'UPI PIN तुमच्या खात्यातून पैसे पाठवण्याची परवानगी देतो. पैसे घेण्यासाठी तो टाकायची गरज नाही. मंजुरीपूर्वी अॅपमध्ये प्राप्तकर्ता व रक्कम तपासा.';

  @override
  String get premiumTipPhishing => 'घाईच्या दबावाला बळी पडू नका';

  @override
  String get premiumTipPhishingBody =>
      'फसवणूक करणारे संदेश तपासण्याआधी कृती करायला लावतात. लिंक उघडू नका. बुकमार्क किंवा अधिकृत अॅपमधून सेवा उघडा आणि दावा तिथे तपासा.';

  @override
  String get premiumTipOtp => 'एकदाच वापरायचे कोड इतरांना देऊ नका';

  @override
  String get premiumTipOtpBody =>
      'कॉलरला OTP सांगू नका किंवा चॅटमध्ये शेअर करू नका. मदत केंद्र असल्याचा दावा केल्यास कॉल बंद करून सेवेच्या अधिकृत क्रमांकावर संपर्क करा.';

  @override
  String get premiumTipQr => 'QR कोड कुठे नेतो ते तपासा';

  @override
  String get premiumTipQrBody =>
      'QR लिंक उघडण्याआधी पत्ता पाहा. पेमेंट अॅपमध्ये व्यापाऱ्याचे नाव व रक्कम तपासा. पैसे मिळवण्यासाठी अनोळखी व्यक्तीचा कोड स्कॅन करू नका.';

  @override
  String get premiumTipRecovery => 'खाते पुनर्प्राप्तीची तयारी करा';

  @override
  String get premiumTipRecoveryBody =>
      'विश्वासार्ह अॅपमध्ये पुनर्प्राप्ती ईमेल व फोन क्रमांक तपासा. नियंत्रणात नसलेले पर्याय काढा. बॅकअप कोड सुरक्षित ठेवा व स्क्रीन लॉक वापरा.';

  @override
  String get premiumComplete => 'विश्लेषण मिळाले';

  @override
  String get premiumPartial => 'अंशतः विश्लेषण';

  @override
  String get premiumUnavailable => 'विश्लेषण उपलब्ध नाही';

  @override
  String get premiumFailed => 'विश्लेषण अयशस्वी';

  @override
  String get premiumTimeout => 'विश्लेषणाची वेळ संपली';

  @override
  String get premiumUnknown => 'धोका अनिश्चित';

  @override
  String get premiumDraftEvent => 'मसुदा स्थानिक आहे · पाठवलेला नाही';

  @override
  String get premiumEmergencyEvent => 'आपत्कालीन मार्गदर्शन उघडले';

  @override
  String get reportUnsaved =>
      'बदल जतन केलेले नाहीत. हे पान सोडण्यापूर्वी मसुदा सध्याच्या सत्रात ठेवा.';

  @override
  String get reportDeleted =>
      'जतन केलेला स्थानिक मसुदा या ब्राउझरमधून पुसला. काहीही पाठवले नाही.';

  @override
  String get reportPdfUnsupported =>
      'PDF निर्यात सध्या फक्त सामान्य लॅटिन अक्षरांना समर्थन देते. तुमचा मसुदा पाठवलेला किंवा पुसलेला नाही; तो ठेवण्यासाठी स्थानिकरीत्या जतन करा.';

  @override
  String get reportTitle => 'तुमचा स्थानिक घटना अहवाल तयार करा';

  @override
  String get reportReplaceConfirm =>
      'या पानावरील बदल जतन केलेल्या स्थानिक मसुद्याने बदलायचे? जतन न केलेले बदल गमावले जातील.';

  @override
  String get reportOpen => 'जतन केलेला मसुदा उघडा';

  @override
  String get reportCreateFromScan => 'या स्कॅनवरून अहवाल तयार करा';

  @override
  String get reportScanEvidence => 'मूळ स्कॅनचे निष्कर्ष आणि मर्यादा';

  @override
  String get reportStorageNotice =>
      'मसुदे फक्त या उघड्या अॅप सत्रात राहतात. ते एन्क्रिप्ट केलेले नाहीत आणि त्यांचा बॅकअप नाही. पान रीफ्रेश किंवा बंद केल्यास ते कायमचे मिटू शकतात. Cyber Uday टीम, पोलीस किंवा कोणत्याही Cyber Cell कडे काहीही पाठवले जात नाही.';

  @override
  String get reportStorageConsent =>
      'हा मसुदा फक्त उघड्या अॅप सत्रात राहील; तो एन्क्रिप्ट किंवा बॅकअप केलेला नाही हे मला समजले आहे.';

  @override
  String get reportStorageFailed =>
      'स्थानिक डेटा वाचता किंवा बदलता आला नाही. जतन झाल्याची पुष्टी नाही. हे पान उघडे ठेवा किंवा PDF निर्यात करा. मर्यादा: 5 मसुदे आणि एकूण 3 MB.';

  @override
  String get reportValidation =>
      'आधी घटनेचे वर्णन करा. प्रत्येक मजकूर क्षेत्र 10,000 अक्षरांपर्यंत ठेवा.';

  @override
  String get reportSavedLocal =>
      'या ब्राउझरवर या खात्यासाठी स्थानिकरीत्या जतन केले. क्लाउडवर जतन किंवा पाठवलेले नाही.';

  @override
  String get reportOpenedLocal =>
      'स्थानिक मसुदा पुन्हा उघडला. पुन्हा जतन करण्यापूर्वी बदल तपासा.';

  @override
  String get reportAttachmentFailed =>
      'फाइल जोडता आली नाही. योग्य PNG, PDF किंवा साधी TXT निवडा, प्रत्येकी कमाल 512 KB. कमाल 2 फाइल्स; TXT मर्यादा 64 KB. असमर्थित किंवा विसंगत फाइल्स जोडल्या जात नाहीत.';

  @override
  String get reportAttachmentHelp =>
      'ऐच्छिक: PNG, PDF किंवा TXT, कमाल 2 फाइल्स, प्रत्येकी 512 KB (TXT: 64 KB). फाइल्स सुरक्षित किंवा मालवेअरमुक्त मानल्या जात नाहीत. येथे PDF उघडली किंवा चालवली जात नाही. PDF निर्यातीत फक्त फाइल तपशील असतात, मजकूर नाही.';

  @override
  String get reportLegacyOpen => 'जुने मसुदे शोधा';

  @override
  String get reportLegacyWarning =>
      'जुने मसुदे या ब्राउझरमध्ये आहेत. ब्राउझर डेटा पुसण्यापूर्वी महत्त्वाचे अहवाल निर्यात करा. जुने मसुदे एन्क्रिप्ट केलेले नाहीत; फक्त विश्वासू डिव्हाइसवर पहा किंवा निर्यात करा. मूळ डेटा बदलला जाणार नाही.';

  @override
  String get reportLegacyItem => 'जुना स्थानिक मसुदा';

  @override
  String get reportLegacyEmpty => 'जुळणारे जुने मसुदे सापडले नाहीत.';

  @override
  String get reportLegacyFailed =>
      'जुना मसुदा सुरक्षितपणे वाचता आला नाही. मूळ ब्राउझर डेटा बदललेला नाही.';

  @override
  String get reportEvidenceDownload => 'पुरावा फाइल डाउनलोड करा';

  @override
  String get reportEvidenceExportFailed =>
      'पुरावा डाउनलोड सुरू करता आला नाही. तुमचा मसुदा आणि फाइल बदललेली नाही.';

  @override
  String get reportPortableUnavailable =>
      'एन्क्रिप्टेड बॅकअप आणि आयात उपलब्ध नाहीत. डाउनलोड केलेल्या PDF आणि पुरावा फाइल्स एन्क्रिप्टेड नाहीत आणि त्यात संवेदनशील माहिती असू शकते.';

  @override
  String get reportEvidenceExported =>
      'पुरावा डाउनलोड सुरू झाले. फाइलमध्ये संवेदनशील माहिती असू शकते आणि ती एन्क्रिप्ट केलेली नाही.';

  @override
  String get reportEvidenceExportWarning =>
      'पुरावा डाउनलोड एन्क्रिप्ट केलेले नसतात आणि त्यात संवेदनशील माहिती असू शकते. फाइल्स स्वतंत्र डाउनलोड होतात; त्या अहवाल PDF मध्ये समाविष्ट नाहीत.';

  @override
  String get reportDetailsStep => '1. घटनेचे वर्णन करा';

  @override
  String get reportDetailsHelp =>
      'काय झाले ते तुमच्या शब्दांत सांगा. स्कॅनचे निष्कर्ष तुमच्या बदलता येणाऱ्या वर्णनापासून वेगळे राहतात.';

  @override
  String get reportEvidenceStep => '2. स्थानिक पुरावे जोडा (ऐच्छिक)';

  @override
  String get reportSaveStep => '3. तुमचा स्थानिक अहवाल ठेवा';

  @override
  String get reportAttach => 'स्थानिक पुरावा जोडा';

  @override
  String get reportRemove => 'फाइल काढा';

  @override
  String get reportPreviewUnavailable =>
      'प्रतिमेचे पूर्वावलोकन उपलब्ध नाही. फाइल तपशील ठेवले आहेत.';

  @override
  String get reportMetadata => 'फाइल तपशील';

  @override
  String get reportSaveLocal => 'मसुदा या सत्रासाठी ठेवा';

  @override
  String get reportSavedDrafts => 'तुमचे स्थानिक मसुदे';

  @override
  String get reportNoDrafts => 'या उघड्या सत्रात कोणताही मसुदा नाही.';

  @override
  String get reportDelete => 'स्थानिक मसुदा पुसा';

  @override
  String get reportDeleteConfirm =>
      'जतन केलेला स्थानिक मसुदा आणि त्याच्या फाइल्स पुसायच्या? हे पूर्ववत करता येत नाही.';

  @override
  String get reportLocalLabel => 'स्थानिक मसुदा — पाठवलेला नाही';

  @override
  String get citizenComingSoon => 'लवकरच उपलब्ध';

  @override
  String get citizenLocalOnly => 'फक्त स्थानिक';

  @override
  String get citizenWebUnavailable => 'वेब बीटामध्ये सध्या उपलब्ध नाही';

  @override
  String get citizenCheckSomething => 'संशयास्पद गोष्ट तपासा';

  @override
  String get citizenSystemScanNotice =>
      'ब्राउझर संपूर्ण फोन किंवा संगणक स्कॅन करू शकत नाही. Threat Scanner मध्ये एखादी फाइल, लिंक किंवा संदेश तपासा. काहीही स्थापित किंवा चालवले जात नाही.';

  @override
  String get citizenRewardsNotice =>
      'शिकण्याचे पुरस्कार तयार होत आहेत. या बीटामध्ये गुण, पुरस्काराचा दावा किंवा प्रीमियम हक्क उपलब्ध नाहीत. संशयास्पद गोष्टी आत्ताही तपासू शकता.';

  @override
  String get citizenBankNotice =>
      'या वेब बीटामध्ये बँक जोडणी आणि मदत विनंत्या उपलब्ध नाहीत. कोणतीही बँक परवानगी जतन केलेली नाही. बँक पासवर्ड, PIN किंवा OTP कधीही शेअर करू नका. तातडीच्या मदतीसाठी आपत्कालीन संपर्क उघडा.';

  @override
  String get citizenSessionsNotice =>
      'भेटी सध्या उपलब्ध नाहीत. कोणताही तज्ज्ञ बुक केलेला नाही आणि पैसे देण्याची गरज नाही. तातडीच्या मदतीसाठी आपत्कालीन संपर्क उघडा.';

  @override
  String get citizenContactNotice =>
      'या बीटामध्ये अॅपमधून मदतीची विनंती पाठवणे उपलब्ध नाही. कोणताही संदेश पाठवलेला नाही. तातडीच्या मदतीसाठी आपत्कालीन संपर्क उघडा किंवा स्थानिक अहवालाचा मसुदा तयार करा.';

  @override
  String get citizenOpenEmergency => 'आपत्कालीन संपर्क उघडा';

  @override
  String get citizenCallUnavailable =>
      'या ब्राउझरमधून कॉल उपलब्ध नाही. दाखवलेल्या क्रमांकावर तुमच्या फोनवरून कॉल करा. कोणताही कॉल केलेला नाही.';

  @override
  String get citizenNewsNotice =>
      'बाह्य बातम्यांच्या लिंक खाली उपलब्ध आहेत. या बीटामध्ये समुदायाच्या बातम्या प्रकाशित करणे उपलब्ध नाही.';

  @override
  String get citizenLocalHelp =>
      'फक्त मार्गदर्शन. कोणतीही सूचना किंवा अहवाल आपोआप पाठवला जात नाही.';

  @override
  String get betaCloudSaveUnavailable =>
      'या बीटामध्ये क्लाउडवर जतन करणे उपलब्ध नाही. तुम्ही स्थानिक मसुदा ठेवू शकता किंवा PDF निर्यात करू शकता.';

  @override
  String get betaSubmissionUnavailable =>
      'या बीटामध्ये ऑनलाइन अहवाल पाठवणे उपलब्ध नाही. तुमचा अहवाल Cyber Uday किंवा कोणत्याही सायबर सेलला पाठवलेला नाही.';

  @override
  String get betaLocalDraftNotice =>
      'तुमचा मसुदा फक्त या उघड्या पानावर राहतो. बाहेर पडण्यापूर्वी किंवा रीफ्रेश करण्यापूर्वी प्रत ठेवण्यासाठी PDF निर्यात करा.';

  @override
  String get betaHistoryUnavailable =>
      'या बीटामध्ये क्लाउड अहवाल इतिहास उपलब्ध नाही. स्थानिक PDF या क्लाउड नोंदी नाहीत.';

  @override
  String get betaExportPdf => 'स्थानिक PDF निर्यात करा';

  @override
  String get betaPdfFailed =>
      'स्थानिक PDF निर्यात करता आला नाही. तुमचा मसुदा क्लाउडवर जतन किंवा पाठवलेला नाही.';

  @override
  String get referralDisabled => 'विश्वसनीय रेफरल API जोडलेले नाही.';

  @override
  String get referralUnauthorized =>
      'सत्यापित संस्थेचे सत्र आवश्यक आहे. रेफरल यशाची पुष्टी झालेली नाही.';

  @override
  String get referralForbidden => 'तुम्हाला या रेफरलची परवानगी नाही.';

  @override
  String get referralConflict =>
      'रेफरल बदलले आहे किंवा विनंतीत संघर्ष आहे. पुढे जाण्यापूर्वी रीफ्रेश करा.';

  @override
  String get referralNetwork =>
      'जोडणी उपलब्ध नाही. रेफरल यशाची पुष्टी झालेली नाही.';

  @override
  String get referralTimeout =>
      'विनंतीची वेळ संपली. निकाल अज्ञात आहे; केवळ तीच विनंती आणि की वापरून पुन्हा प्रयत्न करा.';

  @override
  String get referralInvalidResponse =>
      'रेफरल प्रतिसाद सत्यापित करता आला नाही. यशाची पुष्टी झालेली नाही.';

  @override
  String get cpDemoLogin => 'डेमो सहयोग पुनरावलोकक म्हणून लॉग इन करा';

  @override
  String get cpWorkspace => 'सायबर सेल सहयोग';

  @override
  String get cpIdentity => 'सहयोग पुनरावलोकक — डेमो';

  @override
  String get cpDemoNotice =>
      'डेमो मोड · केवळ काल्पनिक डेटा. केवळ अनुकरण — पाठवलेले नाही. सरकारी संलग्नता नाही.';

  @override
  String get cpSessionNotice =>
      'प्रत्येक पोर्टलसाठी स्वतंत्र डेमो लॉगिन आवश्यक. डेटा रीलोड किंवा डेमो डेटा पुनर्संचयित करेपर्यंत राहतो.';

  @override
  String get cpRefer => 'सायबर सेल रेफरलचे अनुकरण करा';

  @override
  String get cpReferrals => 'डेमो रेफरल इनबॉक्स';

  @override
  String get cpPending => 'पुनरावलोकनाच्या प्रतीक्षेत';

  @override
  String get cpReviewing => 'डेमो पुनरावलोकन सुरू';

  @override
  String get cpInformationRequested => 'अधिक माहिती मागितली — केवळ अनुकरण';

  @override
  String get cpReviewed => 'डेमो पुनरावलोकन पूर्ण';

  @override
  String get cpStartReview => 'डेमो पुनरावलोकन सुरू करा';

  @override
  String get cpRequestInfo => 'माहिती विनंतीचे अनुकरण करा';

  @override
  String get cpCompleteReview => 'डेमो पुनरावलोकन पूर्ण करा';

  @override
  String get cpEmpty =>
      'अद्याप डेमो रेफरल नाहीत. टीम पोर्टलमधून काल्पनिक घटना पाठवा.';

  @override
  String get cpHistory => 'सामायिक रेफरल हालचाली';

  @override
  String get cpSubmittedBy => 'टीम विश्लेषक — डेमो';

  @override
  String get cpReferralsCount => 'एकूण डेमो रेफरल';

  @override
  String get cpActionRejected =>
      'ही डेमो कृती उपलब्ध नाही किंवा स्थिती बदल अवैध आहे.';

  @override
  String get cpBackInbox => 'डेमो इनबॉक्सवर परत जा';

  @override
  String get languageSelectionTitle => 'तुमची भाषा निवडा';

  @override
  String get languageSelectionDescription =>
      'तुम्हाला सर्वात सोयीची वाटणारी भाषा निवडा.';

  @override
  String get languageSelectionContinue => 'पुढे जा';

  @override
  String get languageSelectionSaving => 'जतन करत आहे...';

  @override
  String get languageSelectionMore => '+ अधिक भारतीय भाषा';

  @override
  String get languageSelectionMoreTitle => 'भारतीय भाषा';

  @override
  String get languageSelectionSearchHint => 'भाषा शोधा';

  @override
  String get languageSelectionComingSoon => 'लवकरच उपलब्ध';

  @override
  String get languageSelectionSelected => 'निवडले';

  @override
  String get languageSelectionNotSelected => 'निवडलेले नाही';

  @override
  String get languageSelectionNoResults => 'कोणतीही भाषा सापडली नाही';

  @override
  String get onboardingBrandLine => 'तुमचा डिजिटल बॉडीगार्ड';

  @override
  String get onboardingPage1Title => 'डिजिटल जगात सुरक्षित राहा.';

  @override
  String get onboardingPage1Description =>
      'सायबर उदय तुम्हाला संशयास्पद डिजिटल हालचाली ओळखण्यास आणि पुढचे सुरक्षित पाऊल उचलण्यास मदत करतो.';

  @override
  String get onboardingPage2Title => 'धोके वाढण्यापूर्वी ओळखा.';

  @override
  String get onboardingPage2Description =>
      'संशयास्पद लिंक आणि संदेश तपासा, धोके स्कॅन करा, सायबर गुन्ह्यांची तक्रार करा आणि आपत्कालीन मार्गदर्शन मिळवा.';

  @override
  String get onboardingPage3Title => 'महत्त्वाच्या गोष्टींचे संरक्षण करा.';

  @override
  String get onboardingPage3Description =>
      'सायबर उदय तुमच्या डिजिटल सुरक्षिततेच्या गरजांसोबत वाढण्यासाठी तयार केले आहे—तुमच्यासाठी, कुटुंबासाठी, व्यवसायासाठी आणि आर्थिक बाबींसाठी.';

  @override
  String get onboardingSkip => 'वगळा';

  @override
  String get onboardingContinue => 'पुढे जा';

  @override
  String get onboardingGetStarted => 'सुरुवात करा';

  @override
  String onboardingPageIndicator(int current, int total) {
    return 'पृष्ठ $current / $total';
  }

  @override
  String get onboardingPage1VisualLabel => 'सायबर उदय सुरक्षा चिन्ह';

  @override
  String get onboardingPage2VisualLabel => 'लिंक आणि संदेश सुरक्षा तपासणी';

  @override
  String get onboardingPage3VisualLabel =>
      'लोक, काम आणि आर्थिक बाबींसाठी सुरक्षा';

  @override
  String get authBrandLine => 'तुमचा डिजिटल बॉडीगार्ड';

  @override
  String get authWelcomeBack => 'तुमचे स्वागत आहे';

  @override
  String get authSignInIntro =>
      'डिजिटल धोके, फसवणूक आणि सायबर गुन्ह्यांपासून सुरक्षित राहण्यास मदत मिळवा.';

  @override
  String get authEmailLabel => 'ईमेल पत्ता';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authSignIn => 'साइन इन करा';

  @override
  String get authContinueGoogle => 'Google सह पुढे जा';

  @override
  String get authSecurityNotice =>
      'Firebase साइन-इन प्रयत्नांची गैरवापरासाठी स्वयंचलित तपासणी करते आणि गरज असल्यास अतिरिक्त सुरक्षा तपासणी मागू शकते.';

  @override
  String get authForgotPassword => 'पासवर्ड विसरलात?';

  @override
  String get authNoAccount => 'तुमचे खाते नाही का?';

  @override
  String get authCreateAccount => 'खाते तयार करा';

  @override
  String get authEmailValidation => 'वैध ईमेल पत्ता टाका.';

  @override
  String get authPasswordValidation => 'तुमचा पासवर्ड टाका.';

  @override
  String get authResetEmailPrompt => 'आधी तुमचा ईमेल पत्ता टाका.';

  @override
  String authResetEmailSent(Object email) {
    return 'पासवर्ड रीसेट लिंक $email वर पाठवली आहे.';
  }

  @override
  String get authSignUpTitle => 'तुमचे खाते तयार करा';

  @override
  String get authSignUpIntro =>
      'तुमचा डिजिटल सुरक्षिततेचा प्रवास सुरू ठेवण्यासाठी सायबर उदय खाते तयार करा.';

  @override
  String get authConfirmPassword => 'पासवर्डची पुष्टी करा';

  @override
  String get authCreateAccountAction => 'खाते तयार करा';

  @override
  String get authBackToSignIn => 'साइन इनवर परत जा';

  @override
  String get authPasswordLengthValidation => 'किमान ६ अक्षरांचा पासवर्ड वापरा.';

  @override
  String get authPasswordMismatch => 'पासवर्ड जुळत नाहीत.';

  @override
  String get authErrorIncorrectCredentials =>
      'तुमचा ईमेल किंवा पासवर्ड चुकीचा आहे.';

  @override
  String get authErrorInvalidCredential =>
      'साइन-इन तपशील अवैध किंवा कालबाह्य आहेत.';

  @override
  String get authErrorAccountDifferent =>
      'हा ईमेल आधीच दुसऱ्या साइन-इन पद्धतीशी जोडलेला आहे.';

  @override
  String get authErrorInvalidEmail => 'वैध ईमेल पत्ता टाका.';

  @override
  String get authErrorEmailInUse => 'हा ईमेल आधीच नोंदणीकृत आहे.';

  @override
  String get authErrorWeakPassword => 'किमान ६ अक्षरांचा पासवर्ड वापरा.';

  @override
  String get authErrorNetwork =>
      'तुमचे इंटरनेट कनेक्शन तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get authErrorUserDisabled =>
      'हे खाते बंद केले आहे. मदतीसाठी संपर्क करा.';

  @override
  String get authErrorTooManyRequests =>
      'खूप प्रयत्न झाले. थोड्या वेळाने पुन्हा प्रयत्न करा.';

  @override
  String get authErrorSecurityCheck =>
      'सुरक्षा तपासणी पूर्ण होऊ शकली नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get authErrorPopupBlocked =>
      'Google साइन-इनसाठी पॉप-अपला परवानगी द्या आणि पुन्हा प्रयत्न करा.';

  @override
  String get authErrorOperationDisabled =>
      'ही साइन-इन पद्धत सध्या उपलब्ध नाही.';

  @override
  String get authErrorGoogleCancelled => 'Google साइन-इन रद्द केले.';

  @override
  String get authErrorGoogleFailed =>
      'आत्ता Google द्वारे साइन इन करता आले नाही.';

  @override
  String get authErrorGoogleRedirecting => 'Google साइन-इनकडे वळवत आहे...';

  @override
  String get authErrorWebConfiguration =>
      'Google साइन-इन सध्या येथे उपलब्ध नाही. कृपया ईमेल आणि पासवर्डने पुढे जा.';

  @override
  String get authAttentionTitle => 'साइन-इन पूर्ण होऊ शकले नाही';

  @override
  String get authGoogleUnavailableTitle => 'Google साइन-इन उपलब्ध नाही';

  @override
  String get authContinueEmail => 'ईमेलने पुढे जा';

  @override
  String get authPopupBlockedTitle => 'Google विंडो अवरोधित झाली';

  @override
  String get authGoogleCancelledTitle => 'Google साइन-इन बंद झाले';

  @override
  String get authGoogleClosedHelp =>
      'साइन-इन पूर्ण झाले नाही. तयार झाल्यावर Google साइन-इन पुन्हा उघडा किंवा ईमेल आणि पासवर्ड वापरा.';

  @override
  String get authProviderConflictTitle => 'तुमची मूळ साइन-इन पद्धत वापरा';

  @override
  String get authProviderConflictHelp =>
      'हे खाते वेगळी साइन-इन पद्धत वापरते. खाते तयार करताना वापरलेली पद्धत, जसे ईमेल आणि पासवर्ड, वापरा.';

  @override
  String get authNetworkTitle => 'कनेक्शन खंडित झाले';

  @override
  String get authSecurityTitle => 'खात्याची सुरक्षा';

  @override
  String get authResetDialogTitle => 'पासवर्ड रीसेट';

  @override
  String get authResetDialogMessage =>
      'त्या ईमेलशी खाते जोडलेले असल्यास रीसेट लिंक पाठवली जाईल. इनबॉक्स आणि स्पॅम फोल्डर तपासा.';

  @override
  String get betaCloudUnavailableTitle => 'क्लाउड सेव्ह उपलब्ध नाही';

  @override
  String get reportExportFailedTitle => 'PDF निर्यात उपलब्ध नाही';

  @override
  String get authErrorSignInFailed =>
      'आत्ता साइन इन करता आले नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get authErrorSignUpFailed =>
      'आत्ता खाते तयार करता आले नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get authErrorResetFailed =>
      'आत्ता रीसेट ईमेल पाठवता आले नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get authErrorGeneric =>
      'आत्ता विनंती पूर्ण करता आली नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get authUnavailableTitle => 'साइन-इन तात्पुरते उपलब्ध नाही';

  @override
  String get authUnavailableHelp =>
      'सायबर उदयला साइन-इन सेवेशी जोडता आले नाही. इंटरनेट कनेक्शन तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get authRetry => 'पुन्हा प्रयत्न करा';

  @override
  String get authSignUpBeforeContinue => 'पुढे जाण्यापूर्वी';

  @override
  String get authSignUpNoteEmail => 'तुम्ही वापरू शकता असा ईमेल पत्ता वापरा.';

  @override
  String get authSignUpNoteNext =>
      'खाते तयार केल्यानंतर तुम्ही सायबर उदयवर पुढे जाऊ शकता.';

  @override
  String get authDevAccessDashboard => 'डॅशबोर्ड उघडा';

  @override
  String get authDevPreview => 'डेव्हलपमेंट प्रीव्यू';

  @override
  String get authDemoTitle => 'डेव्हलपमेंट प्रीव्यू';

  @override
  String get authDemoDescription =>
      'हा वेगळा प्रीव्यू नमुना डेटा वापरतो आणि Firebase सत्रात साइन इन करत नाही.';

  @override
  String get authDemoProtectionLabel => 'सुरक्षा स्थिती';

  @override
  String get authDemoProtectionValue => 'तयार';

  @override
  String get authDemoThreatLabel => 'धोका तपासणी';

  @override
  String get authDemoThreatValue => '3 नमुना परिणाम';

  @override
  String get authDemoAlertsLabel => 'अलर्ट';

  @override
  String get authDemoAlertsValue => 'कोणतेही सक्रिय अलर्ट नाहीत';

  @override
  String get authDemoExit => 'प्रीव्यूमधून बाहेर पडा';

  @override
  String get scannerTitle => 'धोका स्कॅनर';

  @override
  String get scannerTagline => 'तपासा. ओळखा. सुरक्षित राहा.';

  @override
  String get scannerIntro => 'संशयास्पद लिंक, फाइल, अॅप आणि स्क्रीनशॉट तपासा.';

  @override
  String get scannerSharedIntro =>
      'उघडण्यापूर्वी तुम्ही शेअर केलेली गोष्ट तपासा.';

  @override
  String get scannerWhatToCheck => 'तुम्हाला काय तपासायचे आहे?';

  @override
  String get scannerInputHelp => 'फाइल निवडा किंवा लिंक अथवा संदेश पेस्ट करा.';

  @override
  String get scannerNothingOpened => 'काहीही इंस्टॉल किंवा उघडले जात नाही.';

  @override
  String get scannerFileIntake => 'फाइल';

  @override
  String get scannerLinkTextIntake => 'लिंक किंवा संदेश';

  @override
  String get scannerOr => 'किंवा';

  @override
  String get scannerInputLabel => 'लिंक किंवा संदेश पेस्ट करा';

  @override
  String get scannerInputHint =>
      'https://example.com/... किंवा संशयास्पद संदेश';

  @override
  String get scannerCheckSafely => 'सुरक्षितपणे तपासा';

  @override
  String get scannerChooseFile => 'फाइल निवडा';

  @override
  String get scannerChooseFileHeading => 'तपासण्यासाठी फाइल निवडा';

  @override
  String get scannerSupportedFileTypes => 'PDF • APK • ZIP • प्रतिमा • दस्तऐवज';

  @override
  String get scannerChooseFileSemantic =>
      'सुरक्षित तपासणीसाठी संशयास्पद फाइल निवडा';

  @override
  String get scannerSelectedFile => 'निवडलेली फाइल';

  @override
  String get scannerFileType => 'फाइल प्रकार';

  @override
  String get scannerFileSize => 'फाइल आकार';

  @override
  String get scannerChangeFile => 'फाइल बदला';

  @override
  String get scannerInputUrl => 'लिंक';

  @override
  String get scannerInputText => 'संदेश';

  @override
  String get scannerInputImage => 'प्रतिमा';

  @override
  String get scannerInputPdf => 'PDF';

  @override
  String get scannerInputApk => 'APK';

  @override
  String get scannerInputZip => 'ZIP';

  @override
  String get scannerInputDocuments => 'दस्तऐवज';

  @override
  String get scannerExamplesTitle => 'तुम्ही या गोष्टी तपासू शकता';

  @override
  String get scannerExampleSuspiciousLink => 'संशयास्पद लिंक';

  @override
  String get scannerExampleUnknownApk => 'अनोळखी APK';

  @override
  String get scannerExamplePdf => 'PDF दस्तऐवज';

  @override
  String get scannerExampleScreenshot => 'स्क्रीनशॉट';

  @override
  String get scannerHowWorks => 'ही तपासणी कशी काम करते';

  @override
  String get scannerHowWorksDescription =>
      'सायबर उदय फाइल इंस्टॉल न करता आणि लिंक न उघडता तपासतो.';

  @override
  String get scannerInputRequired =>
      'आधी संशयास्पद लिंक किंवा संदेश पेस्ट करा.';

  @override
  String get scannerFileChooserError =>
      'सायबर उदय फाइल निवडक उघडू शकला नाही. पुन्हा प्रयत्न करा.';

  @override
  String get scannerSignInToSave =>
      'ही तपासणी जतन करण्यासाठी किंवा रिपोर्ट तयार करण्यासाठी साइन इन करा.';

  @override
  String get scannerReportSaved => 'तुमचा रिपोर्ट जतन केला आहे.';

  @override
  String get scannerResult => 'परिणाम';

  @override
  String get scannerIncomplete => 'अपूर्ण';

  @override
  String get scannerIncompleteDescription =>
      'विश्वासार्ह निकालासाठी पुरेशी माहिती नाही. या गोष्टीबाबत सावध राहा.';

  @override
  String get scannerWhatThisMeans => 'याचा अर्थ काय';

  @override
  String get scannerWhatToDoNow => 'आता काय करावे';

  @override
  String get scannerViewTechnicalDetails => 'तांत्रिक तपशील पहा';

  @override
  String get scannerTechnicalDetails => 'तांत्रिक तपशील';

  @override
  String get scannerAnalysisMethod => 'तपासणी पद्धत';

  @override
  String get scannerDuration => 'लागलेला वेळ';

  @override
  String get scannerIndicators => 'सापडलेली माहिती';

  @override
  String get scannerTryAgain => 'पुन्हा प्रयत्न करा';

  @override
  String get scannerSaveReport => 'रिपोर्ट जतन करा';

  @override
  String get scannerWhyThisResult => 'हा निकाल का?';

  @override
  String get scannerClose => 'बंद करा';

  @override
  String get scannerUnderstood => 'समजले';

  @override
  String get scannerRiskLow => 'कमी धोका';

  @override
  String get scannerRiskCaution => 'सावध रहा';

  @override
  String get scannerRiskHigh => 'उच्च धोका';

  @override
  String get scannerRiskCritical => 'गंभीर धोका';

  @override
  String get scannerRiskUnknown => 'अधिक तपासणी हवी';

  @override
  String get scannerLowSummary =>
      'स्पष्ट चेतावणी चिन्हे सापडली नाहीत. याचा अर्थ गोष्ट पूर्णपणे सुरक्षित आहे असे नाही.';

  @override
  String get scannerCautionSummary =>
      'काही चेतावणी चिन्हे सापडली. उघडण्यापूर्वी, उत्तर देण्यापूर्वी किंवा माहिती शेअर करण्यापूर्वी सावध रहा.';

  @override
  String get scannerHighSummary =>
      'तीव्र चेतावणी चिन्हे सापडली. गोष्ट उघडू नका आणि वैयक्तिक, बँकिंग किंवा OTP माहिती देऊ नका.';

  @override
  String get scannerCriticalSummary =>
      'ही गोष्ट अत्यंत धोकादायक वाटते. ती उघडू नका, उत्तर देऊ नका किंवा कोणतीही माहिती देऊ नका.';

  @override
  String get scannerUnknownSummary =>
      'सायबर उदय विश्वासार्ह तपासणी पूर्ण करू शकला नाही. या गोष्टीबाबत सावध रहा.';

  @override
  String get scannerLowRiskAction =>
      'पुढे जाण्यापूर्वी पाठवणाऱ्याची स्वतंत्रपणे खात्री करा.';

  @override
  String get scannerCautionAction =>
      'पासवर्ड, OTP किंवा बँकिंग माहिती देऊ नका. आधी पाठवणाऱ्याची खात्री करा.';

  @override
  String get scannerHighRiskAction =>
      'गोष्ट उघडू नका. विश्वासार्ह पद्धतीने पाठवणाऱ्याची खात्री करा आणि गरज असल्यास रिपोर्ट करा.';

  @override
  String get scannerProgressTitle => 'सुरक्षित तपासणी सुरू आहे';

  @override
  String get scannerStageSecuringInput => 'तुमची गोष्ट तयार होत आहे';

  @override
  String get scannerStageIdentifyingType =>
      'फाइल किंवा संदेशाचा प्रकार तपासला जात आहे';

  @override
  String get scannerStageInspecting => 'चेतावणी चिन्हे पाहिली जात आहेत';

  @override
  String get scannerStageChecking => 'उपलब्ध माहिती तपासली जात आहे';

  @override
  String get scannerStageCalculating => 'धोका निकाल तयार होत आहे';

  @override
  String get scannerStagePreparing => 'तुमचा निकाल तयार होत आहे';

  @override
  String get scannerProgressReassurance =>
      'अपूर्ण तपासणी कधीही सुरक्षित म्हणून दाखवली जात नाही.';

  @override
  String get scannerTypeImage => 'प्रतिमा';

  @override
  String get scannerTypePdf => 'PDF';

  @override
  String get scannerTypeDocument => 'दस्तऐवज';

  @override
  String get scannerTypeLink => 'लिंक';

  @override
  String get scannerTypeMessage => 'संदेश';

  @override
  String get scannerTypeApk => 'APK';

  @override
  String get scannerTypeArchive => 'संग्रह फाइल';

  @override
  String get scannerTypeAudio => 'ऑडिओ';

  @override
  String get scannerTypeVideo => 'व्हिडिओ';

  @override
  String get scannerTypeExecutable => 'चालणारी फाइल';

  @override
  String get scannerTypeScript => 'स्क्रिप्ट फाइल';

  @override
  String get scannerTypeUnsupported => 'असमर्थित फाइल';

  @override
  String get shareNotNow => 'आता नाही';

  @override
  String get shareHeading => 'उघडण्यापूर्वी हे तपासा.';

  @override
  String get shareSelectedFromDevice => 'डिव्हाइसवरून निवडले';

  @override
  String get shareReceived => 'Share मधून मिळाले';

  @override
  String get shareItemsReceived => 'वस्तू मिळाल्या';

  @override
  String get shareItemReceived => 'वस्तू मिळाली';

  @override
  String get shareType => 'प्रकार';

  @override
  String get shareFileUnavailable =>
      'सायबर उदयला या शेअर केलेल्या फाइलपर्यंत पोहोचता आले नाही. कृपया ती पुन्हा शेअर करा.';

  @override
  String get shareCheckHelp =>
      'ही तपासणी शेअर केलेल्या लिंक किंवा फाइल आपोआप उघडत नाही.';

  @override
  String get scannerRequestId => 'विनंती आयडी';

  @override
  String get scannerSha256 => 'SHA-256';

  @override
  String get scannerNotAvailable => 'उपलब्ध नाही';

  @override
  String get portalGateway => 'पोर्टल प्रवेश';

  @override
  String get portalChoose => 'तुमचे Cyber Uday पोर्टल निवडा';

  @override
  String get portalCitizen => 'नागरिक पोर्टल';

  @override
  String get portalCitizenDescription =>
      'तुमची सुरक्षा साधने, तपासण्या आणि मदत.';

  @override
  String get portalTeam => 'टीम पोर्टल';

  @override
  String get portalTeamDescription =>
      'नमुना घटना यादी आणि टीमचे कार्यक्षेत्र पाहा.';

  @override
  String get portalCell => 'सायबर सेल सहकार्य';

  @override
  String get portalCellDescription =>
      'प्रस्तावित संदर्भ आणि प्रकरण आढावा कार्यक्षेत्र पाहा.';

  @override
  String get portalOpenCitizen => 'नागरिक पोर्टलवर जा';

  @override
  String get portalOpenDemo => 'प्रात्यक्षिक पाहा';

  @override
  String get portalOpenProposal => 'प्रस्ताव पाहा';

  @override
  String get portalDemo => 'डेमो · काल्पनिक माहिती';

  @override
  String get portalProposed => 'प्रस्तावित · जोडलेले नाही';

  @override
  String get portalRestriction =>
      'प्रत्यक्ष कामासाठी प्रवेश उपलब्ध नाही. कर्मचारी किंवा प्रकरणावरील कृती सुरू करण्यापूर्वी सर्व्हरवर परवानगी तपासणे आवश्यक आहे.';

  @override
  String get portalNoAffiliation =>
      'Cyber Uday कोणत्याही शासकीय संस्थेशी संलग्न नाही. हा प्रस्ताव पोलीस प्रवेश किंवा अधिकृत तक्रार नोंदणी देत नाही.';

  @override
  String get portalDemoNotice =>
      'खालील सर्व नोंदी काल्पनिक आहेत. वास्तविक घटना, कामाचे वाटप, संदर्भ किंवा स्थिती बदल उपलब्ध नाहीत.';

  @override
  String get portalBack => 'पोर्टल प्रवेशावर परत जा';

  @override
  String get portalOverview => 'आढावा';

  @override
  String get portalQueue => 'घटना यादी';

  @override
  String get portalActivity => 'टीमच्या घडामोडी';

  @override
  String get portalReferrals => 'संदर्भ यादी';

  @override
  String get portalEvidence => 'पुराव्यांचे संदर्भ';

  @override
  String get portalReview => 'प्रकरणांच्या परीक्षणाचा आढावा';

  @override
  String get portalRestricted => 'प्रत्यक्ष कामासाठी प्रवेश प्रतिबंधित';

  @override
  String get portalSampleCount => 'नमुना नोंदी';

  @override
  String get portalConnections => 'सक्रिय जोडण्या';

  @override
  String get portalPending => 'परीक्षणाची प्रतीक्षा';

  @override
  String get portalInReview => 'परीक्षण सुरू';

  @override
  String get portalUnassigned => 'वाटप केलेले नाही';

  @override
  String get portalReviewer => 'डेमो परीक्षक A';

  @override
  String get portalPhishing => 'संशयास्पद संदेश';

  @override
  String get portalAccount => 'खात्यातील प्रवेशाबाबत चिंता';

  @override
  String get portalAssignment => 'कामाचे वाटप';

  @override
  String get portalStatus => 'स्थिती';

  @override
  String get portalDetails => 'नमुन्याचे तपशील पाहा';

  @override
  String get portalAssign => 'वाटप उपलब्ध नाही';

  @override
  String get portalRefer => 'संदर्भ पाठवणे उपलब्ध नाही';

  @override
  String get portalEvidenceNotice =>
      'केवळ संदर्भ लेबले. फाइल, वैयक्तिक माहिती किंवा बाह्य पुरावा दुवे साठवले किंवा उघडले जात नाहीत.';

  @override
  String get portalActivityFirst => 'प्रात्यक्षिक यादीत नमुना घटना जोडली';

  @override
  String get portalActivitySecond => 'डेमो परीक्षक A साठी नमुना परीक्षण दाखवले';

  @override
  String get portalClose => 'बंद करा';

  @override
  String get portalTeamLogin => 'Cyber Uday टीममध्ये लॉग इन करा';

  @override
  String get portalCellLogin => 'सायबर सेलमध्ये लॉग इन करा';

  @override
  String get portalBackCitizen => 'Cyber Uday वर परत जा';

  @override
  String get portalSignedInRestricted =>
      'तुम्ही साइन इन आहात, परंतु सर्व्हरवर भूमिकेची पडताळणी जोडली जाईपर्यंत टीम आणि सहकार्यासाठी प्रवेश उपलब्ध नाही. कोणतीही संरक्षित माहिती किंवा कृती उपलब्ध नाही.';

  @override
  String get teamWorkspace => 'Cyber Uday टीम कार्यक्षेत्र';

  @override
  String get teamIdentity => 'टीम विश्लेषक — डेमो';

  @override
  String get teamDemoContinue => 'डेमो टीम विश्लेषक म्हणून लॉग इन करा';

  @override
  String get teamDemoMode => 'डेमो मोड';

  @override
  String get teamDemoNotice =>
      'स्थानिक प्रात्यक्षिक · फक्त काल्पनिक माहिती · काहीही बाहेर पाठवले किंवा साठवले जात नाही.';

  @override
  String get teamMyAssignments => 'माझ्याकडील कामे';

  @override
  String get teamAnalytics => 'आकडेवारी';

  @override
  String get teamMembers => 'टीम सदस्य';

  @override
  String get teamSignOut => 'डेमोमधून साइन आउट करा';

  @override
  String get teamReset => 'डेमो माहिती पूर्ववत करा';

  @override
  String get teamResetConfirm =>
      'स्थानिक बदल काढून मूळ काल्पनिक प्रकरणे पुन्हा आणायची?';

  @override
  String get teamTotal => 'डेमो घटना';

  @override
  String get teamTriage => 'प्राथमिक परीक्षण बाकी';

  @override
  String get teamReview => 'परीक्षण सुरू';

  @override
  String get teamHighPriority => 'उच्च प्राधान्याची प्रकरणे';

  @override
  String get teamAssigned => 'वाटप केलेली प्रकरणे';

  @override
  String get teamResolved => 'डेमोमध्ये सोडवलेली';

  @override
  String get teamRecent => 'अलीकडील घडामोडी';

  @override
  String get teamCategories => 'घटनांचे प्रकार';

  @override
  String get teamWorkload => 'विश्लेषकांचा कार्यभार';

  @override
  String get teamSearch => 'डेमो क्रमांक किंवा शीर्षक शोधा';

  @override
  String get teamAny => 'सर्व';

  @override
  String get teamSeverity => 'विश्लेषणाची तीव्रता';

  @override
  String get teamPriority => 'कामाचे प्राधान्य';

  @override
  String get teamNewest => 'नवीन आधी';

  @override
  String get teamOldest => 'जुनी आधी';

  @override
  String get teamPrioritySort => 'प्राधान्यानुसार';

  @override
  String get teamEmpty => 'या गाळण्यांनुसार डेमो प्रकरणे मिळाली नाहीत.';

  @override
  String get teamBackQueue => 'घटना यादीत परत जा';

  @override
  String get teamAnalysis => 'विश्लेषणाचा निष्कर्ष';

  @override
  String get teamCreated => 'तयार केले';

  @override
  String get teamUpdated => 'बदलले';

  @override
  String get teamUncertainty =>
      'अपूर्ण किंवा अज्ञात विश्लेषण म्हणजे सुरक्षित निष्कर्ष नाही. प्रकरणाच्या स्थितीने विश्लेषणाचा निष्कर्ष बदलत नाही.';

  @override
  String get teamSyntheticAnalysis =>
      'काल्पनिक विश्लेषणाचा नमुना; नवीन तपासणी किंवा प्रतिष्ठा शोध झालेला नाही.';

  @override
  String get teamApply => 'डेमो बदल लागू करा';

  @override
  String get teamMoreInfo => 'अधिक माहिती आवश्यक';

  @override
  String get teamEscalate => 'अंतर्गत वरिष्ठ परीक्षणाचे अनुकरण';

  @override
  String get teamNotTransmitted =>
      'फक्त अनुकरण — पाठवलेले नाही. सायबर सेल संदर्भ किंवा अधिकृत तक्रार तयार होत नाही.';

  @override
  String get teamNotes => 'स्थानिक डेमो टिपणे';

  @override
  String get teamNoteHint =>
      'फक्त काल्पनिक टिपणे. वैयक्तिक किंवा गुप्त माहिती लिहू नका.';

  @override
  String get teamAddNote => 'डेमो टिपण जोडा';

  @override
  String get teamInvalidNote =>
      '1–280 अक्षरांचा काल्पनिक मजकूर लिहा; संपर्क, दुवे, क्रमांक किंवा गुप्त माहिती नको.';

  @override
  String get teamInvalidTransition =>
      'हा बदल उपलब्ध नाही. माहिती मागण्यापूर्वी किंवा सोडवण्यापूर्वी विश्लेषक नेमून परीक्षण सुरू करा.';

  @override
  String get teamSaved => 'डेमोमध्ये स्थानिक बदल केला.';

  @override
  String get teamUnchanged => 'लागू करण्यासाठी डेमो बदल नाहीत.';

  @override
  String get teamUnavailable => 'डेमो सत्र उपलब्ध नाही. टीम लॉगिनवर परत जा.';

  @override
  String get teamNotifications => 'डेमो सूचना';

  @override
  String get teamNoActivity => 'स्थानिक घडामोडी नाहीत.';

  @override
  String get teamRoleNotice =>
      'भूमिका लेबले प्रात्यक्षिक आहेत, सर्व्हरच्या परवानग्या नाहीत. वास्तविक कर्मचारी प्रवेश उपलब्ध नाही.';

  @override
  String get teamAnalyst => 'डेमो विश्लेषक A';

  @override
  String get teamLead => 'डेमो प्रमुख B';

  @override
  String get teamAdmin => 'डेमो प्रशासक C';

  @override
  String get teamRoleAnalyst => 'टीम विश्लेषक';

  @override
  String get teamRoleLead => 'टीम प्रमुख';

  @override
  String get teamRoleAdmin => 'अधिकृत प्रशासक (प्रस्तावित)';

  @override
  String get teamAvailable => 'उपलब्ध · डेमो';

  @override
  String get teamRoutine => 'सामान्य';

  @override
  String get teamPriorityHigh => 'उच्च';

  @override
  String get teamUrgent => 'तातडीचे';

  @override
  String get teamNeedsInfo => 'अधिक माहिती आवश्यक';

  @override
  String get teamComplete => 'पूर्ण';

  @override
  String get teamPartial => 'अंशतः';

  @override
  String get teamUnknown => 'अज्ञात';

  @override
  String get teamError => 'त्रुटी';

  @override
  String get teamTimeout => 'वेळ संपली';

  @override
  String get teamNotConfigured => 'संयोजित नाही';

  @override
  String get teamLow => 'कमी';

  @override
  String get teamMedium => 'मध्यम';

  @override
  String get teamCritical => 'अतिगंभीर';

  @override
  String get teamFinancial => 'आर्थिक';

  @override
  String get teamPersonal => 'वैयक्तिक / सामाजिक';

  @override
  String get teamTechnical => 'तांत्रिक';

  @override
  String get teamPrivacy => 'गोपनीयता';

  @override
  String get teamOther => 'इतर';

  @override
  String get teamManualSource => 'काल्पनिक स्वनोंदवलेली घटना';

  @override
  String get teamCasePayment => 'संशयास्पद देयक संदेश';

  @override
  String get teamCaseAccount => 'खात्यातील प्रवेशाबाबत चिंता';

  @override
  String get teamCaseDocument => 'अप्रमाणित दस्तऐवज जोडणी';

  @override
  String get teamCaseApplication => 'अज्ञात अ‍ॅप संच';

  @override
  String get teamCasePrivacy => 'संभाव्य माहिती उघड होणे';

  @override
  String get teamCaseLink => 'अधिक तपासणीच्या प्रतीक्षेतील दुवा';

  @override
  String get teamCaseImpersonation => 'तोतयागिरीबाबत चिंता';

  @override
  String get teamEventCreated => 'काल्पनिक घटना आणली';

  @override
  String get teamEventWorkflow => 'डेमो वाटप / कार्यप्रवाह बदलला';

  @override
  String get teamEventNote => 'स्थानिक डेमो टिपण जोडले';

  @override
  String get teamEventEscalation => 'अंतर्गत वरिष्ठ परीक्षणाचे अनुकरण';

  @override
  String get teamStatusDistribution => 'प्रकरणांच्या स्थितीचे वितरण';

  @override
  String get teamSeverityDistribution => 'विश्लेषणाच्या तीव्रतेचे वितरण';

  @override
  String get teamOpenCase => 'डेमो प्रकरण उघडा';

  @override
  String get teamResetAction => 'पूर्ववत करा';

  @override
  String get teamDemoCaption => 'डेव्हलपर प्रात्यक्षिक — फक्त काल्पनिक माहिती.';

  @override
  String get teamDemoRefresh =>
      'रीफ्रेश केल्यावर डेमो सत्र संपते. पुन्हा प्रवेश करण्यासाठी डेमो लॉगिन बटण वापरा.';

  @override
  String get teamStaffRestricted => 'वास्तविक कर्मचारी प्रवेश — उपलब्ध नाही';

  @override
  String get phoneContinue => 'मोबाइल क्रमांकाने पुढे जा';

  @override
  String get phoneNumber => 'मोबाइल क्रमांक';

  @override
  String get phoneCountry => 'देशाचा कोड';

  @override
  String get phonePrivacy =>
      'Firebase प्रमाणीकरण आणि गैरवापर रोखण्यासाठी तुमचा फोन क्रमांक वापरतो.';

  @override
  String get phoneLocal =>
      'फक्त स्थानिक चाचणी. Firebase एम्युलेटर कोड तयार करतो; SMS पाठवला जात नाही.';

  @override
  String get phoneConsent => 'हा क्रमांक SMS द्वारे पडताळण्यास माझी संमती आहे.';

  @override
  String get phoneSend => 'पडताळणी कोड पाठवा';

  @override
  String get phoneInvalidNumber => 'निवडलेल्या देशाचा वैध मोबाइल क्रमांक टाका.';

  @override
  String get phoneEnterCode => 'पडताळणी कोड टाका';

  @override
  String get phoneCodeSent => 'यासाठी पडताळणी कोड मागवला:';

  @override
  String get phoneCodeLabel => 'सहा अंकी कोड';

  @override
  String get phoneCodeRequired => 'सर्व सहा अंक टाका.';

  @override
  String get phoneVerify => 'पडताळून पुढे जा';

  @override
  String get phoneResend => 'कोड पुन्हा पाठवा';

  @override
  String phoneRetryIn(int seconds) {
    return '$seconds सेकंदांनंतर पुन्हा पाठवा';
  }

  @override
  String get phoneChange => 'मोबाइल क्रमांक बदला';

  @override
  String get phoneAdd => 'मोबाइल क्रमांक जोडा आणि पडताळा';

  @override
  String get phoneProvider => 'मोबाइल क्रमांक';

  @override
  String get phoneVerifiedLabel => 'पडताळलेला मोबाइल क्रमांक';

  @override
  String get phoneWorking => 'पडताळणी सुरू आहे';

  @override
  String get phoneErrorTitle => 'मोबाइल पडताळणी पुढे जाऊ शकली नाही';

  @override
  String get phoneInvalidCode =>
      'हा कोड चुकीचा आहे. सर्वांत नवीन कोड टाकून पुन्हा प्रयत्न करा.';

  @override
  String get phoneExpired => 'या कोडची मुदत संपली आहे. नवीन कोड मागवा.';

  @override
  String get phoneRateLimit =>
      'खूप विनंत्या झाल्या किंवा SMS मर्यादा पूर्ण झाली. नंतर पुन्हा प्रयत्न करा किंवा दुसरी साइन-इन पद्धत वापरा.';

  @override
  String get phoneUnavailable =>
      'येथे मोबाइल साइन-इन उपलब्ध नाही. दुसरी साइन-इन पद्धत वापरा.';

  @override
  String get phoneAppCheck =>
      'Firebase ला हे अॅप किंवा ब्राउझर पडताळता आला नाही. समर्थित ब्राउझर किंवा दुसरी साइन-इन पद्धत वापरा.';

  @override
  String get phoneConflict =>
      'हा क्रमांक या खात्याशी जोडता येत नाही. कोणतीही खाती एकत्र केली नाहीत. दुसरा क्रमांक वापरा.';

  @override
  String get phoneRecentLogin =>
      'या खात्यात बदल करण्यापूर्वी साइन आउट करा आणि सध्याच्या पद्धतीने पुन्हा साइन इन करा.';

  @override
  String get phoneAlreadyLinked =>
      'हा क्रमांक तुमच्या खात्यावर आधीच पडताळला आहे.';

  @override
  String get phoneGenericError =>
      'क्रमांक पडताळता आला नाही. पुन्हा प्रयत्न करा किंवा दुसरी साइन-इन पद्धत वापरा.';

  @override
  String get deviceReviewTitle => 'इन्स्टॉल केलेल्या अॅप्सचे पुनरावलोकन';

  @override
  String get deviceReviewScope =>
      'Android ने दाखवलेल्या लाँचर अॅप्सचे पुनरावलोकन करा. लपवलेली, कार्य प्रोफाइलमधील किंवा लाँचर नसलेली अॅप्स दिसणार नाहीत. हे मालवेअर स्कॅन नाही.';

  @override
  String get deviceReviewPrivacy =>
      'अॅपला काय प्रवेश आहे हे पाहण्यासाठी Cyber Uday अॅपची नावे, चिन्हे, इन्स्टॉल तपशील आणि परवानगीची स्थिती वाचतो. पुनरावलोकनादरम्यान निकाल याच उपकरणावर राहतात. यादी अपलोड होत नाही आणि संदेश, फोटो, संपर्क किंवा सेन्सरमधील माहिती वाचली जात नाही.';

  @override
  String get deviceReviewConsent =>
      'दिसणाऱ्या अॅप्सच्या या स्थानिक पुनरावलोकनाला परवानगी द्या.';

  @override
  String get deviceReviewStart => 'सुरक्षा पुनरावलोकन सुरू करा';

  @override
  String get deviceReviewFinding => 'दिसणारी अॅप्स शोधत आहोत…';

  @override
  String deviceReviewProgress(int done, int total) {
    return 'दिसणाऱ्या $total पैकी $done अॅप्स तपासली';
  }

  @override
  String deviceReviewInspected(int count) {
    return 'तपासलेली अॅप्स: $count';
  }

  @override
  String deviceReviewSkipped(int count) {
    return 'तपासता न आलेली दिसणारी अॅप्स: $count';
  }

  @override
  String get deviceReviewCapped =>
      'हे पुनरावलोकन दिसणाऱ्या पहिल्या 500 अॅप्सपुरते मर्यादित होते.';

  @override
  String get deviceReviewFailed =>
      'Android हे पुनरावलोकन पूर्ण करू शकला नाही. कोणताही निकाल ठेवलेला नाही.';

  @override
  String get deviceReviewAgain => 'नवीन पुनरावलोकन सुरू करा';

  @override
  String get deviceReviewSearch => 'नाव किंवा पॅकेजनुसार शोधा';

  @override
  String get deviceReviewFilter => 'परवानगीची स्थिती';

  @override
  String get deviceReviewFilterAll => 'सर्व अॅप्स';

  @override
  String get deviceReviewGranted => 'परवानगी मिळाली';

  @override
  String get deviceReviewNotGranted => 'परवानगी मिळाली नाही';

  @override
  String get deviceReviewUnknown => 'अज्ञात';

  @override
  String get deviceReviewEmpty => 'दिसणारे कोणतेही अॅप तपासता आले नाही.';

  @override
  String get deviceReviewNoMatch =>
      'या शोध आणि फिल्टरशी कोणतेही अॅप जुळले नाही.';

  @override
  String get deviceReviewDetails => 'अॅपचा तपशील';

  @override
  String get deviceReviewVersion => 'आवृत्ती';

  @override
  String get deviceReviewKind => 'अॅपचा प्रकार';

  @override
  String get deviceReviewSystem => 'सिस्टम अॅप';

  @override
  String get deviceReviewUser => 'वापरकर्त्याने इन्स्टॉल केलेले अॅप';

  @override
  String get deviceReviewInstaller => 'इन्स्टॉलर पॅकेज';

  @override
  String get deviceReviewInstalled => 'पहिल्यांदा इन्स्टॉल';

  @override
  String get deviceReviewUpdated => 'शेवटचे अपडेट';

  @override
  String get deviceReviewManage =>
      'Android सेटिंग्जमध्ये परवानग्या व्यवस्थापित करा';

  @override
  String get deviceReviewSettingsFailed =>
      'अॅपची सेटिंग्ज उघडता आली नाहीत. Android सेटिंग्ज → अॅप्समध्ये हे अॅप शोधा.';

  @override
  String get deviceReviewRequested => 'मागितलेल्या परवानग्या';

  @override
  String get deviceReviewGrantNote =>
      'परवानगीची स्थिती या पुनरावलोकनाच्या वेळी Android ने दिली आहे. परवानगी मिळाली म्हणजे अॅपने ती वापरली असे नाही. बदलांनंतर नवीन पुनरावलोकन सुरू करा.';

  @override
  String get deviceReviewNoPermissions =>
      'Android ने मागितलेली कोणतीही परवानगी नोंदवली नाही.';

  @override
  String get deviceReviewUnavailable =>
      'इन्स्टॉल केलेल्या अॅप्सचे पुनरावलोकन फक्त Android अॅपमध्ये उपलब्ध आहे. समर्थित फाइल, लिंक किंवा संदेश तपासण्यासाठी Threat Scanner उघडा.';

  @override
  String get rewardTitle => 'सुरक्षा आव्हाने';

  @override
  String get rewardSubtitle =>
      'सुरक्षेचे एक कौशल्य शिका, स्वतःच्या सेटिंग्जमध्ये वापरून पाहा आणि मग प्रश्न सोडवा.';

  @override
  String get rewardLoading => 'नाणी लोड होत आहेत…';

  @override
  String get rewardWalletUnavailable =>
      'तुमची स्थानिक नाणी लोड करता आली नाहीत.';

  @override
  String rewardBalance(int count) {
    return '$count नाणी';
  }

  @override
  String rewardProgress(int done, int total) {
    return '$total पैकी $done आव्हाने पूर्ण';
  }

  @override
  String get rewardLocal =>
      'नाणी फक्त या उपकरणावर या खात्यासाठी जतन केली जातात.';

  @override
  String get rewardGuest => 'सराव मोड: सत्र संपल्यावर नाणी रीसेट होतात.';

  @override
  String get rewardCashUnavailable =>
      'शिकण्याच्या नाण्यांना रोख मूल्य नाही. त्यांचे पैशांत रूपांतर किंवा पैसे काढण्याची सुविधा उपलब्ध नाही.';

  @override
  String get rewardSaveFailed =>
      'तुम्ही उत्तीर्ण झालात, पण या उपकरणावर नाणी जतन करता आली नाहीत.';

  @override
  String get rewardRetry => 'पुन्हा प्रयत्न करा';

  @override
  String get rewardAgeTitle => 'तुमचा वयोगट निवडा';

  @override
  String get rewardAgePrivacy =>
      'यामुळे फक्त सरावाची उदाहरणे बदलतात. जन्मतारीख घेतली जात नाही आणि निवड जतन होत नाही.';

  @override
  String get rewardAgeChild => '१३ वर्षांखालील';

  @override
  String get rewardAgeTeen => '१३–१७ वर्षे';

  @override
  String get rewardAgeAdult => '१८ वर्षे आणि अधिक';

  @override
  String get rewardChallengeList => 'आव्हानांची यादी';

  @override
  String get rewardPickAge => 'आव्हाने पाहण्यासाठी वयोगट निवडा.';

  @override
  String get rewardQuickPractice => 'झटपट सराव · फक्त या सत्रात';

  @override
  String get rewardCompleted => 'पूर्ण';

  @override
  String get rewardReviewChallenge => 'आव्हान पुन्हा पाहा';

  @override
  String get rewardOpenChallenge => 'आव्हान उघडा';

  @override
  String get rewardStudy => 'कौशल्य शिका';

  @override
  String get rewardPractice => 'स्वतः करून पाहा';

  @override
  String get rewardPracticed => 'मी ही पायरी करून पाहिली';

  @override
  String get rewardPracticeNotVerified =>
      'ऐच्छिक आणि स्वतः नोंदवलेले. येथे पासवर्ड किंवा कोड कधीही देऊ नका.';

  @override
  String get rewardStartAssessment => 'मूल्यमापन सुरू करा';

  @override
  String rewardQuestionProgress(int current, int total) {
    return 'प्रश्न $current / $total';
  }

  @override
  String get rewardCorrect => 'बरोबर';

  @override
  String get rewardIncorrect =>
      'हे बरोबर नाही. स्पष्टीकरण वाचा आणि दुसरे उत्तर निवडा.';

  @override
  String get rewardFinish => 'आव्हान पूर्ण करा';

  @override
  String get rewardCheckAnswer => 'उत्तर तपासा';

  @override
  String get rewardTwoFactor => 'द्वि-घटक प्रमाणीकरण सुरू करा';

  @override
  String get rewardTwoFactorGuide =>
      '2FA पासवर्डनंतर दुसरी पडताळणी जोडते. उपलब्ध असल्यास पासकी, सुरक्षा की किंवा ऑथेंटिकेटर अॅप वापरा. मदतीचा दावा करणाऱ्या कोणालाही एकदाच वापरायचा कोड पाठवू नका.';

  @override
  String get rewardTwoFactorPractice =>
      'अधिकृत अॅप किंवा साइट थेट उघडा. खाते सुरक्षेत दोन-टप्प्यांची पडताळणी शोधा व सेटअप पूर्ण करा. रिकव्हरी कोड खाजगी ठेवा. Cyber Uday तुमच्या सेटिंग्ज तपासू शकत नाही.';

  @override
  String get rewardTwoFactorChildPractice =>
      'विश्वासू प्रौढ व्यक्तीला अधिकृत अॅपमध्ये दोन-टप्प्यांची पडताळणी दाखवायला सांगा. खात्याच्या सेटिंग्ज स्वतः शेअर किंवा बदलू नका.';

  @override
  String get rewardTwoFactorChildScenario =>
      'गेममध्ये कोणी बक्षिसासाठी तुमचा साइन-इन कोड मागतो. तुम्ही काय कराल?';

  @override
  String get rewardTwoFactorTeenScenario =>
      'वर्गाच्या चॅटमधील संदेश तांत्रिक मदतीचा दावा करून साइन-इन कोड मागतो. तुम्ही काय कराल?';

  @override
  String get rewardTwoFactorAdultScenario =>
      'बँकेतून बोलत असल्याचा दावा करणारी व्यक्ती पेमेंट थांबवण्यासाठी पडताळणी कोड मागते. तुम्ही काय कराल?';

  @override
  String get rewardShareCode => 'त्यांना कोड द्या';

  @override
  String get rewardKeepCode => 'कोड खाजगी ठेवा आणि स्वतंत्रपणे पडताळा';

  @override
  String get rewardReplyWithPassword => 'त्याऐवजी पासवर्ड पाठवा';

  @override
  String get rewardCodeExplanation =>
      'कोड साइन-इन किंवा संवेदनशील कृती मंजूर करू शकतो. तो शेअर करू नका. विश्वासू प्रौढ व्यक्तीची मदत घ्या किंवा अधिकृत अॅप किंवा मदत केंद्र वापरा.';

  @override
  String get rewardRecoveryQuestion => 'खात्याचे रिकव्हरी कोड कुठे ठेवावेत?';

  @override
  String get rewardPublicCodes => 'सार्वजनिक पोस्टमध्ये';

  @override
  String get rewardInboxCodes => 'गटाच्या चॅटमध्ये';

  @override
  String get rewardPrivateCodes =>
      'तुम्हाला वापरता येईल अशा खाजगी, सुरक्षित ठिकाणी';

  @override
  String get rewardRecoveryExplanation =>
      'रिकव्हरी कोड खाते उघडू शकतात. ते वेगळे सुरक्षित ठेवा, जेणेकरून दुसरी पद्धत हरवली तरी साइन इन करता येईल.';

  @override
  String get rewardPhishing => 'फिशिंग संदेश ओळखा';

  @override
  String get rewardPhishingGuide =>
      'ओळखीचे चिन्ह किंवा नाव हा पुरावा नाही. फसवणूक करणारे घाई करायला लावतात आणि खाजगी माहिती मागतात. संदेशातील लिंकऐवजी ओळखीचे अॅप किंवा पत्ता वापरा.';

  @override
  String get rewardPhishingPractice =>
      'तुम्ही वापरता त्या सेवेचे अधिकृत अॅप किंवा जतन केलेला पत्ता ओळखा, जेणेकरून संदेशातील लिंकवर अवलंबून राहावे लागणार नाही.';

  @override
  String get rewardPhishingChildScenario =>
      'गेमच्या चॅटमध्ये आज लिंकने साइन इन केल्यास मोफत वस्तू देण्याचे सांगतात. आधी काय कराल?';

  @override
  String get rewardPhishingTeenScenario =>
      'शाळेचा संदेश सांगतो की लिंकवरून साइन इन केले नाही तर विद्यार्थी खाते आज बंद होईल. आधी काय कराल?';

  @override
  String get rewardPhishingAdultScenario =>
      'डिलिव्हरी संदेश सांगतो की लिंकवरून छोटी फी भरली नाही तर पार्सल मिळणार नाही. आधी काय कराल?';

  @override
  String get rewardDirectCheck => 'अधिकृत अॅप किंवा वेबसाइट स्वतः उघडा';

  @override
  String get rewardClickMessage => 'तपासण्यासाठी संदेशातील लिंक उघडा';

  @override
  String get rewardForwardMessage => 'लिंक गटात पाठवा';

  @override
  String get rewardDirectExplanation =>
      'स्वतंत्रपणे तपासल्याने नकली साइटवर खाजगी माहिती देणे टळते. शंका असल्यास कृतीपूर्वी विश्वासू व्यक्तीला विचारा.';

  @override
  String get rewardScamClue =>
      'कोणती गोष्ट एकटी पुरावा नाही, पण धोक्याची खूण आहे?';

  @override
  String get rewardClueLogo => 'ओळखीचे चिन्ह';

  @override
  String get rewardClueUrgency =>
      'तात्काळ कृती करण्याचा व गोष्ट गुप्त ठेवण्याचा दबाव';

  @override
  String get rewardClueGreeting => 'नम्र अभिवादन';

  @override
  String get rewardClueExplanation =>
      'घाई आणि गुप्ततेचा दबाव असल्याने पडताळणी करणे कठीण जाते. थांबा आणि कृतीपूर्वी सेवेशी स्वतंत्रपणे संपर्क करा.';

  @override
  String get rewardPasswords => 'सुरक्षित पासवर्डच्या सवयी लावा';

  @override
  String get rewardPasswordsGuide =>
      'प्रत्येक खात्यासाठी लांब, वेगळा पासवर्ड वापरा. विश्वासार्ह पासवर्ड व्यवस्थापक तो तयार व जतन करू शकतो, त्यामुळे एका साइटच्या गळतीने तोच पासवर्ड सर्वत्र उघड होणार नाही.';

  @override
  String get rewardPasswordsPractice =>
      'पुन्हा वापरलेला पासवर्ड असलेले एक खाते निवडा. त्याच्या अधिकृत सुरक्षा सेटिंग्जमध्ये जाऊन वेगळा पासवर्ड ठेवा. तो येथे टाकू नका.';

  @override
  String get rewardPasswordsChildPractice =>
      'तुमची खाती वेगळी कशी ठेवता येतील हे विश्वासू प्रौढ व्यक्तीला विचारा. या अॅपला पासवर्ड दाखवू नका किंवा सामायिक खाते स्वतः बदलू नका.';

  @override
  String get rewardPasswordsChildScenario =>
      'तुम्ही नवीन गेम खाते तयार करत आहात. कोणता पासवर्ड निवडाल?';

  @override
  String get rewardPasswordsTeenScenario =>
      'शाळेचा पासवर्ड उघड झाला असण्याची शक्यता आहे आणि तोच इतर खात्यांवर वापरता. ते बदलताना काय निवडाल?';

  @override
  String get rewardPasswordsAdultScenario =>
      'जुन्या खरेदी साइटवर डेटा गळती झाली आणि तुम्ही तोच पासवर्ड पुन्हा वापरला होता. प्रभावित खात्यांसाठी काय निवडाल?';

  @override
  String get rewardReuse => 'सर्वत्र तोच पासवर्ड वापरा';

  @override
  String get rewardSmallVariation => 'जुन्या पासवर्डचे एक अक्षर बदला';

  @override
  String get rewardUnique => 'प्रत्येक खात्यासाठी लांब, वेगळा पासवर्ड वापरा';

  @override
  String get rewardReuseExplanation =>
      'वेगळे पासवर्ड ठेवल्याने गळतीचा परिणाम कमी खात्यांवर होतो. उघड झालेल्या पासवर्डमधले छोटे बदल ओळखणे सोपे असते.';

  @override
  String get rewardManagerQuestion =>
      'विश्वासार्ह पासवर्ड व्यवस्थापक कोणत्या कामात मदत करू शकतो?';

  @override
  String get rewardManagerGenerate =>
      'वेगवेगळे मजबूत पासवर्ड तयार करा आणि जतन करा';

  @override
  String get rewardManagerShare => 'सर्व पासवर्ड सार्वजनिक यादीत टाका';

  @override
  String get rewardManagerSame => 'सर्व पासवर्ड एकसारखे करा';

  @override
  String get rewardManagerExplanation =>
      'पासवर्ड व्यवस्थापकामुळे सर्व पासवर्ड लक्षात न ठेवता वेगवेगळे पासवर्ड वापरता येतात. व्यवस्थापकालाही मजबूत साइन-इन पद्धतीने सुरक्षित ठेवा.';
}

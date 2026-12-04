// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get fileReviewTitle => 'APK और फ़ाइल समीक्षा';

  @override
  String get fileReviewScope =>
      'केवल Android में चुनी गई फ़ाइलों की समीक्षा होती है। Cyber Uday कुछ भी इंस्टॉल, चलाता या अपलोड नहीं करता।';

  @override
  String get fileReviewLimits =>
      'हर फ़ाइल 25 MiB तक और हर समीक्षा में 20 फ़ाइलें या 100 MiB तक। फ़ोल्डर की गहराई और आर्काइव सामग्री सीमित है।';

  @override
  String get fileReviewConsent =>
      'मेरी चुनी हुई फ़ाइलों की स्थानीय समीक्षा की अनुमति दें।';

  @override
  String get fileReviewChooseFile => 'फ़ाइल चुनें';

  @override
  String get fileReviewChooseFolder => 'फ़ोल्डर चुनें';

  @override
  String get fileReviewOpening => 'Android के फ़ाइल चयन की प्रतीक्षा';

  @override
  String get fileReviewProgress => 'समीक्षा की गई फ़ाइलें';

  @override
  String get fileReviewEmpty => 'इस चयन में किसी फ़ाइल की जाँच नहीं हुई।';

  @override
  String get fileReviewProcessed => 'प्रसंस्कृत आइटम';

  @override
  String get fileReviewSkipped => 'छोड़ी गई या पढ़ी न जा सकी फ़ाइलें';

  @override
  String get fileReviewPartialScope =>
      'कुछ फ़ाइलें या फ़ोल्डर शामिल नहीं हो सके। परिणाम केवल दिखाए गए आइटम के लिए हैं।';

  @override
  String get fileReviewFailure =>
      'Cyber Uday इस चयन की समीक्षा पूरी नहीं कर सका।';

  @override
  String get fileReviewCancelled =>
      'समीक्षा रद्द हुई। आंशिक परिणाम नहीं रखे गए।';

  @override
  String get fileReviewInspected => 'स्थिर जाँच पूरी हुई';

  @override
  String get fileReviewFingerprint => 'केवल डिजिटल फ़िंगरप्रिंट';

  @override
  String get fileReviewPartial => 'जाँच अधूरी है';

  @override
  String get fileReviewLimited => 'छोड़ी गई: आकार या समीक्षा सीमा';

  @override
  String get fileReviewUnavailable => 'इस फ़ाइल को पढ़ा नहीं जा सका';

  @override
  String get fileReviewFile => 'फ़ाइल';

  @override
  String get fileReviewArchive => 'ZIP आर्काइव';

  @override
  String get fileReviewApk => 'Android पैकेज (APK)';

  @override
  String get fileReviewBytes => 'बाइट में आकार';

  @override
  String get fileReviewSignature => 'APK हस्ताक्षर';

  @override
  String get fileReviewVerified => 'सत्यापित';

  @override
  String get fileReviewNotVerified => 'सत्यापन विफल';

  @override
  String get fileReviewVerifyUnavailable => 'सत्यापन उपलब्ध नहीं';

  @override
  String get fileReviewSignatureScope =>
      'सत्यापन दिखाए गए Android संस्करण के लिए अखंडता जाँचता है। इससे प्रकाशक की विश्वसनीयता या फ़ाइल की सुरक्षा सिद्ध नहीं होती।';

  @override
  String get fileReviewSignatureFailed =>
      'वैध हस्ताक्षर की पुष्टि नहीं हुई। हस्ताक्षर ग़ायब, अमान्य या इस Android संस्करण में असमर्थित हो सकता है।';

  @override
  String get fileReviewPackage => 'पैकेज का नाम';

  @override
  String get fileReviewMinSdk => 'न्यूनतम Android SDK';

  @override
  String get fileReviewTargetSdk => 'लक्ष्य Android SDK';

  @override
  String get fileReviewRequested => 'घोषित अनुमतियाँ, रनटाइम मंज़ूरी नहीं';

  @override
  String get fileReviewArchiveEntries => 'ZIP प्रविष्टियाँ';

  @override
  String get fileReviewExpandedBytes => 'विस्तार के बाद घोषित बाइट';

  @override
  String get fileReviewPreview => 'प्रविष्टियों के नाम (पहले 20)';

  @override
  String get fileReviewObservations => 'समीक्षा के अवलोकन';

  @override
  String get fileReviewMismatch =>
      'अपेक्षित फ़ॉर्मैट फ़ाइल से मेल नहीं खाता। जाँचें कि आपने सही फ़ाइल चुनी है।';

  @override
  String get fileReviewIncompleteArchive =>
      'पैकेज की पूरी जाँच सीमाओं के भीतर नहीं हो सकी। यह सुरक्षा का निष्कर्ष नहीं है।';

  @override
  String get fileReviewNested =>
      'भीतर के पैकेज सूचीबद्ध हैं, खोले नहीं गए। उनकी सामग्री की समीक्षा नहीं हुई।';

  @override
  String get fileReviewExecutables =>
      'कुछ नामों में चलने वाली फ़ाइलों के एक्सटेंशन हैं। फ़ाइलें खोली या चलाई नहीं गईं।';

  @override
  String get fileReviewRatio =>
      'घोषित कंप्रेशन अनुपात समीक्षा सीमा से ज़्यादा है। कुछ भी निकाला नहीं गया।';

  @override
  String get fileReviewDebuggable =>
      'APK में डीबगिंग चालू है। यह परीक्षण बिल्ड में सामान्य है और मैलवेयर का प्रमाण नहीं है।';

  @override
  String get fileReviewPermissionLimit =>
      'अनुमति सूची का केवल सीमित हिस्सा दिखाया गया है।';

  @override
  String get fileReviewUnsupportedArchive =>
      'इस आर्काइव फ़ॉर्मैट की जाँच नहीं हुई। केवल उसका डिजिटल फ़िंगरप्रिंट उपलब्ध है।';

  @override
  String get fileReviewNotVerdict =>
      'स्थिर अवलोकन और डिजिटल फ़िंगरप्रिंट मैलवेयर का निष्कर्ष या सुरक्षा की गारंटी नहीं हैं।';

  @override
  String get securityReviewTitle => 'सुरक्षा निष्कर्ष';

  @override
  String get securityReviewHero =>
      'देखें किन ऐप अनुमतियों की समीक्षा करना उपयोगी हो सकता है।';

  @override
  String get securityReviewScope =>
      'समीक्षा की प्राथमिकता Android से मिली जानकारी पर आधारित है। यह मैलवेयर का निष्कर्ष या सुरक्षा की गारंटी नहीं है।';

  @override
  String get securityReviewAssessed => 'जाँचे गए ऐप्स';

  @override
  String get securityReviewTime => 'आकलन का समय';

  @override
  String get securityReviewPriority => 'प्राथमिकता से समीक्षा';

  @override
  String get securityReviewReview => 'समीक्षा सुझाई गई';

  @override
  String get securityReviewNone => 'समीक्षा योग्य संकेत नहीं मिले';

  @override
  String get securityReviewInsufficient => 'अपर्याप्त जानकारी';

  @override
  String get securityReviewFilter => 'समीक्षा की प्राथमिकता';

  @override
  String get securityReviewAll => 'सभी प्राथमिकताएँ';

  @override
  String get securityReviewStale =>
      'पिछले निष्कर्ष दिख रहे हैं। नवीनतम समीक्षा के परिणाम पूरे नहीं हैं।';

  @override
  String get securityReviewObserved => 'देखी गई जानकारी';

  @override
  String get securityReviewWhy => 'इसकी समीक्षा क्यों करें';

  @override
  String get securityReviewLegitimate => 'संभावित उचित उपयोग';

  @override
  String get securityReviewAction => 'आप क्या कर सकते हैं';

  @override
  String get securityReviewLimitations => 'अनुपलब्ध जानकारी';

  @override
  String get securityReviewPartial =>
      'कुछ दिखाई देने वाले ऐप्स इस समीक्षा में शामिल नहीं थे।';

  @override
  String get securityReviewUnknownSdk => 'Android का संस्करण नहीं मिला।';

  @override
  String get securityReviewIncompletePermissions =>
      'उपलब्ध अनुमति सूची अधूरी है।';

  @override
  String get securityReviewUnknownGrant =>
      'Android से कुछ अनुमतियों की स्थिति नहीं मिली।';

  @override
  String get securityReviewUnknownInstaller =>
      'Android ने इंस्टॉल करने वाले पैकेज की जानकारी नहीं दी।';

  @override
  String get securityReviewUnknownVersion =>
      'Android ने ऐप का संस्करण नहीं बताया।';

  @override
  String get securityReviewNoComparison =>
      'तुलना के लिए कोई पिछली पूरी समीक्षा उपलब्ध नहीं है।';

  @override
  String get securityReviewNotMeasured =>
      'वास्तविक उपयोग, ऐप का उद्देश्य, कमज़ोरियाँ और प्रतिष्ठा नहीं जाँची गईं।';

  @override
  String get securityReviewRules => 'नियम संस्करण';

  @override
  String get securityReviewFindingCount => 'जानकारी के बिंदु';

  @override
  String get securityReviewBroad => 'कई संवेदनशील अनुमतियाँ मंज़ूर हैं';

  @override
  String get securityReviewBroadWhy =>
      'Android ने कई संवेदनशील सुविधाओं की मंज़ूरी दिखाई। उनकी साथ में समीक्षा करें।';

  @override
  String get securityReviewBroadUse =>
      'कई सुविधाओं वाले ऐप्स को फ़ोटो, नक्शे या कॉल के लिए अलग-अलग अनुमतियाँ चाहिए हो सकती हैं।';

  @override
  String get securityReviewCommunications =>
      'संदेश या कॉल इतिहास की पहुँच मंज़ूर है';

  @override
  String get securityReviewCommunicationsWhy =>
      'इन अनुमतियों से निजी संदेशों या कॉल रिकॉर्ड तक पहुँच मिल सकती है।';

  @override
  String get securityReviewCommunicationsUse =>
      'मैसेजिंग या फ़ोन ऐप की मुख्य सुविधाओं को इसकी ज़रूरत हो सकती है।';

  @override
  String get securityReviewBackground => 'बैकग्राउंड लोकेशन मंज़ूर है';

  @override
  String get securityReviewBackgroundWhy =>
      'इस अनुमति से ऐप इस्तेमाल में न होने पर भी लोकेशन पा सकता है।';

  @override
  String get securityReviewBackgroundUse =>
      'लोकेशन वाले रिमाइंडर या यात्रा ट्रैकिंग को इस अनुमति की ज़रूरत हो सकती है।';

  @override
  String get securityReviewNew => 'संवेदनशील पहुँच अब मंज़ूर दिख रही है';

  @override
  String get securityReviewNewWhy =>
      'Android ने इस समीक्षा में ऐसी मंज़ूरी दिखाई जो पिछली पूरी समीक्षा में मंज़ूर या माँगी नहीं गई थी।';

  @override
  String get securityReviewNewUse =>
      'किसी सुविधा का इस्तेमाल करते समय आपने पहुँच दी हो सकती है। समीक्षा से पता नहीं चलता कि बदलाव किसने या क्यों किया।';

  @override
  String get securityReviewInstaller => 'Android से मिली इंस्टॉलर जानकारी';

  @override
  String get securityReviewInstallerWhy =>
      'इंस्टॉलर की जानकारी सिर्फ़ संदर्भ है। इससे ऐप या APK के स्रोत की पुष्टि नहीं होती।';

  @override
  String get securityReviewInstallerUse =>
      'ऐप स्टोर या डिवाइस प्रबंधन सेवा इंस्टॉलर के रूप में दिख सकती है।';

  @override
  String get securityReviewVersion => 'समीक्षाओं के बीच ऐप का संस्करण बदला';

  @override
  String get securityReviewVersionWhy =>
      'संस्करण बदलना किसी कमज़ोरी या दुर्भावनापूर्ण व्यवहार का प्रमाण नहीं है।';

  @override
  String get securityReviewVersionUse =>
      'सामान्य अपडेट, दोबारा इंस्टॉल या पुराने संस्करण पर लौटने से दर्ज संस्करण बदल सकता है।';

  @override
  String get securityReviewGap => 'अनुमति की जानकारी अधूरी है';

  @override
  String get securityReviewGapWhy =>
      'जानकारी न मिलने का मतलब अनुमति मंज़ूर या अस्वीकृत होना नहीं है।';

  @override
  String get securityReviewGapUse =>
      'Android दूसरे ऐप्स को दी जाने वाली जानकारी सीमित कर सकता है।';

  @override
  String get securityReviewReviewAction =>
      'Android सेटिंग्स में देखें कि इस्तेमाल की जाने वाली सुविधाओं के लिए ऐप को इन अनुमतियों की ज़रूरत है या नहीं।';

  @override
  String get securityReviewInstallerAction =>
      'अगर ऐप पहचान में नहीं आता, तो कोई कदम उठाने से पहले जाँचें कि उसे कहाँ से इंस्टॉल किया था।';

  @override
  String get securityReviewVersionAction =>
      'बदल समझने के लिए ऐप के अपडेट नोट्स देखें।';

  @override
  String get securityReviewGapAction =>
      'Android सेटिंग्स में अनुमतियाँ सीधे देखें, फिर नई समीक्षा करें।';

  @override
  String get permissionCenterTitle => 'ऐप अनुमति केंद्र';

  @override
  String get permissionHero =>
      'देखें किन ऐप्स के पास पहुँच है और पिछली समीक्षा से क्या बदला।';

  @override
  String get permissionByApp => 'ऐप के अनुसार';

  @override
  String get permissionByCategory => 'अनुमति के अनुसार';

  @override
  String get permissionChanges => 'बदलाव';

  @override
  String get permissionGrantedCount => 'ऐप्स की मंज़ूर श्रेणियाँ';

  @override
  String get permissionAvailable => 'उपलब्ध श्रेणियाँ';

  @override
  String get permissionUnknownCount => 'अनुमति की अज्ञात स्थितियाँ';

  @override
  String get permissionLast => 'पिछली समीक्षा';

  @override
  String get permissionPartial =>
      'आंशिक परिणाम। तुलना के लिए पिछली पूरी समीक्षा रखी गई है।';

  @override
  String get permissionPreserved =>
      'समीक्षा पूरी नहीं हुई। पिछले परिणाम उपलब्ध हैं।';

  @override
  String get permissionAllCategories => 'सभी श्रेणियाँ';

  @override
  String get permissionAllStatuses => 'सभी स्थितियाँ';

  @override
  String get permissionAllTypes => 'सभी ऐप प्रकार';

  @override
  String get permissionCategory => 'अनुमति श्रेणी';

  @override
  String get permissionSort => 'क्रम';

  @override
  String get permissionName => 'ऐप का नाम';

  @override
  String get permissionSortGrants => 'सबसे ज़्यादा मंज़ूर श्रेणियाँ';

  @override
  String get permissionSortNote =>
      'हर श्रेणी में ऐप एक बार गिना जाता है। ज़्यादा अनुमतियों का मतलब ज़्यादा मैलवेयर जोखिम नहीं है।';

  @override
  String get permissionRequested => 'माँगी गई';

  @override
  String get permissionNotRequested => 'नहीं माँगी गई';

  @override
  String get permissionUnsupported => 'इस Android संस्करण पर उपलब्ध नहीं';

  @override
  String get permissionTwoReviews => 'तुलना के लिए दो समीक्षाएँ पूरी करें।';

  @override
  String get permissionNoChanges =>
      'पिछली दो पूरी समीक्षाओं के बीच कोई दिखने वाला बदलाव नहीं।';

  @override
  String get permissionChangesNote =>
      'केवल पूरी समीक्षाओं की तुलना होती है। यहाँ न दिखने वाला ऐप अभी भी इंस्टॉल हो सकता है।';

  @override
  String get permissionNewGrant => 'अब मंज़ूर दिख रही है';

  @override
  String get permissionLostGrant => 'अब मंज़ूर नहीं दिख रही है';

  @override
  String get permissionVisible => 'अब दिखाई देने वाला ऐप';

  @override
  String get permissionInvisible => 'ऐप अब दिखाई नहीं देता';

  @override
  String get permissionVersionChanged => 'ऐप का संस्करण बदला';

  @override
  String get permissionInfoAvailable => 'अधिक जानकारी उपलब्ध';

  @override
  String get permissionSpecial => 'ऐप की विशेष पहुँच';

  @override
  String get permissionSpecialReview => 'Android सेटिंग्स में जाँचें';

  @override
  String get permissionSpecialNote =>
      'यह समीक्षा विशेष पहुँच चालू होने की पुष्टि नहीं कर सकती। अनुमति की घोषणा इसका प्रमाण नहीं है।';

  @override
  String get permissionSpecialList =>
      'सुलभता सेवाएँ, सूचनाओं तक पहुँच, अन्य ऐप्स के ऊपर दिखना, डिवाइस प्रशासन, अज्ञात ऐप्स इंस्टॉल करना, VPN और सभी फ़ाइलों तक पहुँच।';

  @override
  String get permissionSettingsReturn =>
      'सेटिंग्स बदलने के बाद लौटें और नई समीक्षा शुरू करें।';

  @override
  String get permissionExplain => 'इस अनुमति के बारे में';

  @override
  String get permissionDetails => 'समीक्षा का विवरण';

  @override
  String get permissionCamera => 'कैमरा';

  @override
  String get permissionCameraInfo =>
      'फ़ोटो, वीडियो या QR कोड के लिए कैमरा इस्तेमाल करने देता है। ऐसे ऐप्स की पहुँच जाँचें जिनसे आप कुछ कैप्चर नहीं करते।';

  @override
  String get permissionMicrophone => 'माइक्रोफ़ोन';

  @override
  String get permissionMicrophoneInfo =>
      'कॉल, रिकॉर्डिंग या आवाज़ से नियंत्रण के लिए ध्वनि कैप्चर करने देता है। ये सुविधाएँ न इस्तेमाल करते हों तो पहुँच जाँचें।';

  @override
  String get permissionLocation => 'इस्तेमाल के समय लोकेशन';

  @override
  String get permissionLocationInfo =>
      'अनुमानित या सटीक लोकेशन नक्शों और आसपास की सेवाओं में काम आती है। अनुमानित लोकेशन काफ़ी हो सकती है।';

  @override
  String get permissionBackground => 'बैकग्राउंड लोकेशन';

  @override
  String get permissionBackgroundInfo =>
      'ऐप इस्तेमाल में न हो तब भी लोकेशन देता है, जैसे जगह के हिसाब से रिमाइंडर के लिए। देखें कि इसकी ज़रूरत है या नहीं।';

  @override
  String get permissionContacts => 'संपर्क';

  @override
  String get permissionContactsInfo =>
      'संपर्क पढ़ने, बदलने या डिवाइस खातों को ढूँढ़ने देता है। मैसेजिंग ऐप्स इसका इस्तेमाल कर सकते हैं; गैरज़रूरी पहुँच जाँचें।';

  @override
  String get permissionCalendar => 'कैलेंडर';

  @override
  String get permissionCalendarInfo =>
      'शेड्यूल और रिमाइंडर के लिए इवेंट पढ़ने या जोड़ने देता है। निजी कैलेंडर की पहुँच जाँचें।';

  @override
  String get permissionSms => 'SMS';

  @override
  String get permissionSmsInfo =>
      'मंज़ूरी के अनुसार ऐप संदेश पढ़, पा या भेज सकता है। मैसेजिंग से असंबंधित ऐप्स की पहुँच जाँचें।';

  @override
  String get permissionPhone => 'फ़ोन';

  @override
  String get permissionPhoneInfo =>
      'कॉल की स्थिति बता सकता है या कॉल करने और उठाने देता है। फ़ोन या नेटवर्क सेवा के ऐप्स को इसकी ज़रूरत हो सकती है।';

  @override
  String get permissionCallLogs => 'कॉल इतिहास';

  @override
  String get permissionCallLogsInfo =>
      'कॉल इतिहास पढ़ने या बदलने देता है, जैसे हाल की कॉल दिखाने के लिए। रिकॉर्ड निजी हो सकते हैं।';

  @override
  String get permissionMedia => 'मीडिया और स्टोरेज';

  @override
  String get permissionMediaInfo =>
      'फ़ोटो, वीडियो और ऑडियो चलाने या संपादित करने में मदद। Android पहुँच चुनी हुई फ़ाइलों तक सीमित कर सकता है; मंज़ूरी पूरी पहुँच का प्रमाण नहीं।';

  @override
  String get permissionNearby => 'आसपास के डिवाइस और Bluetooth';

  @override
  String get permissionNearbyInfo =>
      'हेडफ़ोन जैसे उपकरण ढूँढ़ने या जोड़ने देता है। पुराने Android संस्करण Bluetooth मंज़ूरी अलग तरह दिखाते हैं।';

  @override
  String get permissionNotifications => 'सूचनाएँ';

  @override
  String get permissionNotificationsInfo =>
      'समर्थित Android पर ऐप सूचनाएँ दिखा सकते हैं। इससे दूसरे ऐप्स की सूचनाएँ पढ़ने की अनुमति नहीं मिलती।';

  @override
  String get profEdit => 'प्रोफ़ाइल संपादित करें';

  @override
  String get profDisplay => 'प्रदर्शित नाम';

  @override
  String get profNameRule =>
      '1–48 वर्णों का नाम लिखें। नियंत्रण वर्ण न जोड़ें।';

  @override
  String get profPreview => 'पूर्वावलोकन';

  @override
  String get profSave => 'बदलाव सहेजें';

  @override
  String get profSaved => 'प्रोफ़ाइल अपडेट हुई';

  @override
  String get profAvatar => 'फ़ोटो बदलें';

  @override
  String get profChoose => 'चित्र चुनें';

  @override
  String get profRemove => 'स्थानीय फ़ोटो हटाएँ';

  @override
  String get profAvatarAbout =>
      'PNG, JPEG या WebP, अधिकतम 2 MB और 2048 × 2048। फ़ोटो बीच से काटी जाती है और इस खाते के लिए इसी डिवाइस पर रहती है।';

  @override
  String get profAvatarError =>
      'इस चित्र का उपयोग नहीं हो सका। सीमा के भीतर मान्य PNG, JPEG या WebP चुनें।';

  @override
  String get profAvatarStorage =>
      'इस डिवाइस पर फ़ोटो सहेजी नहीं जा सकी। पिछली फ़ोटो नहीं बदली गई।';

  @override
  String get profAvatarSaved => 'स्थानीय फ़ोटो अपडेट हुई';

  @override
  String get profVerified => 'ईमेल सत्यापित';

  @override
  String get profUnverified => 'ईमेल सत्यापित नहीं है';

  @override
  String get profVerifyUnknown => 'ईमेल सत्यापन उपलब्ध नहीं';

  @override
  String get profSecurity => 'सुरक्षा और गोपनीयता';

  @override
  String get profProvider => 'साइन-इन प्रदाता';

  @override
  String get profPasswordProvider => 'ईमेल और पासवर्ड';

  @override
  String get profPassword => 'पासवर्ड बदलें';

  @override
  String get profCurrentPass => 'मौजूदा पासवर्ड';

  @override
  String get profNewPass => 'नया पासवर्ड';

  @override
  String get profPassRule =>
      'मौजूदा पासवर्ड और 12–128 वर्णों का अलग नया पासवर्ड डालें। उसे ठीक वैसे ही दोबारा लिखें।';

  @override
  String get profPassSaved => 'पासवर्ड बदला गया';

  @override
  String get profShowPass => 'पासवर्ड दिखाएँ';

  @override
  String get profHidePass => 'पासवर्ड छिपाएँ';

  @override
  String get profGoogleSecurity =>
      'पासवर्ड, रिकवरी और सुरक्षा अपने Google खाते में संभालें। साइबर उदय आपका Google पासवर्ड नहीं बदल सकता।';

  @override
  String get profRecovery => 'खाता रिकवरी';

  @override
  String get profRecoveryHelp =>
      'साइन-इन के लिए इस्तेमाल किए गए ईमेल या खाते तक पहुँच बनाए रखें। ईमेल/पासवर्ड खाते के लिए साइन-इन पृष्ठ पर पासवर्ड भूल गए चुनें।';

  @override
  String get profPrivacy => 'स्थानीय डेटा और गोपनीयता';

  @override
  String get profPrivacyHelp =>
      'कस्टम फ़ोटो और प्राथमिकताएँ इस डिवाइस पर रहती हैं। इस सत्र के मसौदे क्लाउड बैकअप नहीं हैं और भेजे नहीं गए हैं। रीफ़्रेश करने या जाने से पहले ज़रूरी मसौदे निर्यात करें।';

  @override
  String get profPreferences => 'सेटिंग';

  @override
  String get profAppearance => 'दिखावट';

  @override
  String get profLight => 'हल्का';

  @override
  String get profDark => 'गहरा';

  @override
  String get profSystem => 'सिस्टम';

  @override
  String get profAccess => 'सुलभता';

  @override
  String get profMotion => 'एनीमेशन कम करें';

  @override
  String get profContrast => 'उच्च कंट्रास्ट';

  @override
  String get profPrefsNotSaved =>
      'यह सेटिंग अभी लागू है, लेकिन अगले दौरे के लिए सहेजी नहीं जा सकी।';

  @override
  String get profAbout => 'परिचय और अपडेट';

  @override
  String get profWebsite => 'आधिकारिक वेबसाइट';

  @override
  String get profVersion => 'लोड किया गया संस्करण';

  @override
  String get profVersionMissing => 'बिल्ड की जानकारी उपलब्ध नहीं';

  @override
  String get profCheckUpdates => 'अपडेट जाँचें';

  @override
  String get profUpToDate => 'यह बिल्ड इस वेबसाइट के संस्करण से मेल खाता है।';

  @override
  String get profRemoteOlder =>
      'यह वेबसाइट पुराना बिल्ड दिखा रही है। कोई नया अपडेट नहीं मिला।';

  @override
  String get profNewBuild => 'इस वेबसाइट पर नया बिल्ड उपलब्ध है।';

  @override
  String get profCheckFailed =>
      'होस्ट किए गए बिल्ड की पुष्टि नहीं हो सकी। अपडेट की स्थिति अज्ञात है।';

  @override
  String get profNativeUpdate =>
      'जिस स्टोर या चैनल से ऐप इंस्टॉल किया, वहाँ देखें। यह ऐप स्टोर अपडेट की पुष्टि नहीं करता।';

  @override
  String get profReload => 'अपडेट के लिए रीफ़्रेश करें';

  @override
  String get profReloadWarning =>
      'रीफ़्रेश करने पर यह सत्र बंद होगा। असहेजे विवरण और सत्र के मसौदे हमेशा के लिए खो सकते हैं। जारी रखने से पहले ज़रूरी चीज़ें निर्यात करें।';

  @override
  String get profHelp => 'मदद और सहायता';

  @override
  String get profFaq => 'अक्सर पूछे जाने वाले सवाल';

  @override
  String get profFaqReports => 'क्या स्थानीय रिपोर्ट भेजी जाती हैं?';

  @override
  String get profFaqScans => 'स्कैनर क्या जाँचता है?';

  @override
  String get profFaqScanAnswer =>
      'यह आपके चुने हुए लिंक, संदेश और समर्थित फ़ाइलें जाँचता है। यह पूरे डिवाइस को स्कैन नहीं करता और सुरक्षा की गारंटी नहीं देता।';

  @override
  String get profLinkFailed => 'यह लिंक नहीं खुल सका।';

  @override
  String get profUnavailable => 'खाते की जानकारी उपलब्ध नहीं है।';

  @override
  String get premiumWorkspace => 'नागरिक पोर्टल';

  @override
  String get premiumProtect => 'सुरक्षा जाँच शुरू करें';

  @override
  String get premiumScannerAction => 'लिंक, संदेश और समर्थित फ़ाइलें जाँचें।';

  @override
  String get premiumDraftAction =>
      'मार्गदर्शन के साथ स्थानीय रिपोर्ट का मसौदा बनाएँ।';

  @override
  String get premiumGuest => 'नागरिक';

  @override
  String get premiumSearch => 'टूल और सुरक्षा सुझाव खोजें';

  @override
  String get premiumSearchEmpty => 'कोई मेल खाता टूल या सुझाव नहीं मिला।';

  @override
  String get premiumCollapse => 'साइडबार छोटा करें';

  @override
  String get premiumExpand => 'साइडबार खोलें';

  @override
  String get premiumTools => 'जागरूकता और टूल';

  @override
  String get premiumEngagement => 'सहभागिता';

  @override
  String get premiumAccount => 'खाता और सहायता';

  @override
  String get premiumSession => 'केवल इस सत्र के लिए';

  @override
  String get premiumLinks => 'जाँचे गए लिंक';

  @override
  String get premiumMessages => 'जाँचे गए संदेश';

  @override
  String get premiumFiles => 'जाँची गई फ़ाइलें';

  @override
  String get premiumReports => 'स्थानीय मसौदे रखे गए';

  @override
  String get premiumEmpty => 'इस सत्र में अभी कोई गतिविधि दर्ज नहीं है।';

  @override
  String get premiumDeviceLimit =>
      'ब्राउज़र पूरे डिवाइस को स्कैन नहीं कर सकता। चुनी हुई फ़ाइल जाँचें या डिवाइस सेटिंग खुद देखें।';

  @override
  String get premiumDeviceSettings => 'डिवाइस सुरक्षा सूची';

  @override
  String get premiumPc => 'कंप्यूटर सुरक्षा';

  @override
  String get premiumMobile => 'मोबाइल सुरक्षा';

  @override
  String get premiumPcIntro =>
      'ब्राउज़र और सिस्टम अपडेट करें, अविश्वसनीय एक्सटेंशन हटाएँ और डाउनलोड की गई फ़ाइलें खोलने से पहले जाँचें।';

  @override
  String get premiumMobileIntro =>
      'सेटिंग में ऐप अनुमतियाँ देखें और अनजान ऐप हटाएँ। Android में Share to Scan उपलब्ध हो तो सिर्फ चुनी हुई सामग्री साझा करें।';

  @override
  String get premiumCheckFile => 'समर्थित फ़ाइल या APK जाँचें';

  @override
  String get premiumChecklist => 'सुरक्षा सूची की प्रगति';

  @override
  String get premiumChecklistHelp =>
      'यह आपके चुने गए सुरक्षा उपायों पर आधारित है, डिवाइस की सुरक्षा रेटिंग नहीं है।';

  @override
  String get premiumImprove => 'प्रगति बढ़ाएँ';

  @override
  String get premiumPasswords => 'हर खाते का अलग पासवर्ड रखें';

  @override
  String get premiumMfa => 'दो-चरणीय प्रमाणीकरण चालू करें';

  @override
  String get premiumUpdates => 'डिवाइस और ब्राउज़र अपडेट लगाएँ';

  @override
  String get premiumLock => 'स्क्रीन लॉक चालू करें';

  @override
  String get premiumRecovery => 'खाता रिकवरी विकल्प जाँचें';

  @override
  String get premiumPhishing => 'संदिग्ध संदेश पढ़कर रुकें और जाँचें';

  @override
  String get premiumFeatured => 'प्रमुख सुरक्षा सुझाव';

  @override
  String get premiumInsights => 'सुरक्षा जानकारी';

  @override
  String get premiumLearn => 'और जानें';

  @override
  String get premiumPrevious => 'पिछला सुझाव';

  @override
  String get premiumNext => 'अगला सुझाव';

  @override
  String get premiumLessons => 'सुरक्षा पाठ';

  @override
  String get premiumLessonPhishing => 'फ़िशिंग पहचानें';

  @override
  String get premiumStartLesson => 'पाठ शुरू करें';

  @override
  String get premiumLessonSummary =>
      'अभ्यास करें: जब कोई संदेश लिंक खोलने का दबाव डाले, तब क्या करें?';

  @override
  String get premiumLessonDone => 'पाठ पूरा हुआ';

  @override
  String get premiumReview => 'पाठ दोबारा देखें';

  @override
  String get premiumGood => 'सही। पाठ पूरा हुआ।';

  @override
  String get premiumIncorrect => 'सही नहीं। सुझाव पढ़कर दूसरा उत्तर चुनें।';

  @override
  String get premiumPhishingPrompt =>
      'संदेश कहता है कि लिंक न खोलने पर आपका खाता 10 मिनट में बंद हो जाएगा। आप क्या करेंगे?';

  @override
  String get premiumPhishingWrong => 'जाँचने के लिए लिंक खोलें';

  @override
  String get premiumPhishingRight => 'सेवा का जाना-पहचाना ऐप या पता सीधे खोलें';

  @override
  String get premiumOtpPrompt =>
      'बैंक सहायता बताने वाला कॉलर अभी मिला कोड माँगता है। आप क्या करेंगे?';

  @override
  String get premiumOtpWrong => 'कोड बता दें';

  @override
  String get premiumOtpRight =>
      'कॉल बंद करें और बैंक के आधिकारिक नंबर पर संपर्क करें';

  @override
  String get premiumQrPrompt =>
      'एक अनजान व्यक्ति रिफंड “पाने” के लिए QR कोड भेजता है। आप क्या करेंगे?';

  @override
  String get premiumQrWrong => 'QR कोड स्कैन करके PIN डालें';

  @override
  String get premiumQrRight => 'स्कैन न करें। रिफंड आधिकारिक ऐप में देखें।';

  @override
  String get premiumPoints => 'सीखने के अंक';

  @override
  String get premiumBadge => 'सुरक्षा शिक्षार्थी';

  @override
  String get premiumRewardsIntro =>
      'सुरक्षा पाठ पूरे करके अंक पाएँ। इनका नकद मूल्य नहीं है और सत्र समाप्त होने पर ये मिट जाते हैं।';

  @override
  String get premiumBadgeLocked => 'बैज पाने के लिए सभी पाठ पूरे करें।';

  @override
  String get premiumTipPasswords => 'हर खाते के लिए अलग पासवर्ड';

  @override
  String get premiumTipPasswordsBody =>
      'अलग पासवर्ड बनाने और रखने के लिए पासवर्ड मैनेजर उपयोग करें। ईमेल और बैंक खातों से शुरू करें। दो-चरणीय प्रमाणीकरण चालू करें और रिकवरी कोड सुरक्षित रखें।';

  @override
  String get premiumTipUpi => 'UPI अनुरोध मंज़ूर करने से पहले रुकें';

  @override
  String get premiumTipUpiBody =>
      'UPI PIN खाते से भुगतान की अनुमति देता है। पैसे पाने के लिए इसकी ज़रूरत नहीं होती। मंज़ूरी से पहले ऐप में पाने वाले और राशि की जाँच करें।';

  @override
  String get premiumTipPhishing => 'जल्दबाज़ी के दबाव में न आएँ';

  @override
  String get premiumTipPhishingBody =>
      'धोखाधड़ी वाले संदेश आपको जाँच से पहले कार्रवाई करने को कहते हैं। लिंक न खोलें। बुकमार्क या आधिकारिक ऐप से सेवा खोलें और दावे की वहीं जाँच करें।';

  @override
  String get premiumTipOtp => 'एक बार वाले कोड किसी को न दें';

  @override
  String get premiumTipOtpBody =>
      'कॉलर को OTP न बताएँ और चैट में भी साझा न करें। कोई सहायता का दावा करे तो कॉल बंद कर सेवा के आधिकारिक नंबर पर संपर्क करें।';

  @override
  String get premiumTipQr => 'QR कोड कहाँ ले जाता है, जाँचें';

  @override
  String get premiumTipQrBody =>
      'QR लिंक खोलने से पहले पता देखें। भुगतान ऐप में व्यापारी का नाम और राशि जाँचें। पैसे पाने के लिए अनजान व्यक्ति का कोड स्कैन न करें।';

  @override
  String get premiumTipRecovery => 'खाता रिकवरी की तैयारी करें';

  @override
  String get premiumTipRecoveryBody =>
      'भरोसेमंद ऐप में रिकवरी ईमेल और फ़ोन नंबर जाँचें। जो आपके नियंत्रण में नहीं हैं, उन्हें हटाएँ। बैकअप कोड सुरक्षित रखें और स्क्रीन लॉक चालू रखें।';

  @override
  String get premiumComplete => 'विश्लेषण मिला';

  @override
  String get premiumPartial => 'आंशिक विश्लेषण';

  @override
  String get premiumUnavailable => 'विश्लेषण उपलब्ध नहीं';

  @override
  String get premiumFailed => 'विश्लेषण विफल';

  @override
  String get premiumTimeout => 'विश्लेषण का समय समाप्त';

  @override
  String get premiumUnknown => 'जोखिम अनिश्चित';

  @override
  String get premiumDraftEvent => 'मसौदा स्थानीय है · भेजा नहीं गया';

  @override
  String get premiumEmergencyEvent => 'आपातकालीन मार्गदर्शन खोला';

  @override
  String get reportUnsaved =>
      'बदलाव सहेजे नहीं गए हैं। इस पेज से जाने से पहले ड्राफ्ट को इस सत्र में रखें।';

  @override
  String get reportDeleted =>
      'सहेजा स्थानीय ड्राफ्ट इस ब्राउज़र से मिटा दिया गया। कुछ भी भेजा नहीं गया।';

  @override
  String get reportPdfUnsupported =>
      'PDF निर्यात अभी केवल सामान्य लैटिन अक्षरों का समर्थन करता है। आपका ड्राफ्ट भेजा या मिटाया नहीं गया है; उसे रखने के लिए स्थानीय रूप से सहेजें।';

  @override
  String get reportTitle => 'अपनी स्थानीय घटना रिपोर्ट बनाएँ';

  @override
  String get reportReplaceConfirm =>
      'इस पेज के बदलाव सहेजे हुए स्थानीय ड्राफ्ट से बदलें? बिना सहेजे बदलाव खो जाएँगे।';

  @override
  String get reportOpen => 'सहेजा ड्राफ्ट खोलें';

  @override
  String get reportCreateFromScan => 'इस स्कैन से रिपोर्ट बनाएँ';

  @override
  String get reportScanEvidence => 'मूल स्कैन के निष्कर्ष और सीमाएँ';

  @override
  String get reportStorageNotice =>
      'ड्राफ्ट केवल इस खुले ऐप सत्र में रहते हैं। वे एन्क्रिप्टेड नहीं हैं और उनका बैकअप नहीं है। पेज रीफ़्रेश या बंद करने पर वे हमेशा के लिए मिट सकते हैं। Cyber Uday टीम, पुलिस या किसी Cyber Cell को कुछ नहीं भेजा जाता।';

  @override
  String get reportStorageConsent =>
      'मैं समझता/समझती हूँ कि यह ड्राफ्ट केवल खुले ऐप सत्र में रहेगा; यह एन्क्रिप्ट या बैकअप नहीं है।';

  @override
  String get reportStorageFailed =>
      'स्थानीय डेटा पढ़ा या बदला नहीं जा सका। सहेजने की पुष्टि नहीं हुई है। यह पेज खुला रखें या PDF निर्यात करें। सीमा: 5 ड्राफ्ट और कुल 3 MB।';

  @override
  String get reportValidation =>
      'पहले घटना का विवरण दें। हर टेक्स्ट फ़ील्ड 10,000 अक्षरों तक रखें।';

  @override
  String get reportSavedLocal =>
      'इस ब्राउज़र पर इस खाते के लिए स्थानीय रूप से सहेजा गया। क्लाउड पर सहेजा या भेजा नहीं गया।';

  @override
  String get reportOpenedLocal =>
      'स्थानीय ड्राफ्ट फिर खुल गया। दोबारा सहेजने से पहले बदलाव जाँचें।';

  @override
  String get reportAttachmentFailed =>
      'फ़ाइल नहीं जोड़ी जा सकी। सही PNG, PDF या सादा TXT चुनें, प्रत्येक अधिकतम 512 KB। अधिकतम 2 फ़ाइलें; TXT सीमा 64 KB। असमर्थित या बेमेल फ़ाइलें नहीं जोड़ी जातीं।';

  @override
  String get reportAttachmentHelp =>
      'वैकल्पिक: PNG, PDF या TXT, अधिकतम 2 फ़ाइलें, प्रत्येक 512 KB (TXT: 64 KB)। फ़ाइलों को सुरक्षित या मालवेयर-मुक्त नहीं माना जाता। यहाँ PDF खोली या चलाई नहीं जाती। PDF निर्यात में केवल फ़ाइल विवरण होता है, सामग्री नहीं।';

  @override
  String get reportLegacyOpen => 'पुराने ड्राफ्ट खोजें';

  @override
  String get reportLegacyWarning =>
      'पुराने ड्राफ्ट इस ब्राउज़र में हैं। ब्राउज़र डेटा मिटाने से पहले ज़रूरी रिपोर्ट निर्यात करें। पुराने ड्राफ्ट एन्क्रिप्टेड नहीं हैं; केवल भरोसेमंद डिवाइस पर देखें या निर्यात करें। मूल डेटा नहीं बदलेगा।';

  @override
  String get reportLegacyItem => 'पुराना स्थानीय ड्राफ्ट';

  @override
  String get reportLegacyEmpty => 'कोई संगत पुराना ड्राफ्ट नहीं मिला।';

  @override
  String get reportLegacyFailed =>
      'पुराना ड्राफ्ट सुरक्षित रूप से नहीं पढ़ा जा सका। मूल ब्राउज़र डेटा अपरिवर्तित है।';

  @override
  String get reportEvidenceDownload => 'साक्ष्य फ़ाइल डाउनलोड करें';

  @override
  String get reportEvidenceExportFailed =>
      'साक्ष्य डाउनलोड शुरू नहीं हो सका। आपका ड्राफ्ट और फ़ाइल नहीं बदले हैं।';

  @override
  String get reportPortableUnavailable =>
      'एन्क्रिप्टेड बैकअप और आयात उपलब्ध नहीं हैं। डाउनलोड की गई PDF और साक्ष्य फ़ाइलें एन्क्रिप्टेड नहीं हैं और उनमें संवेदनशील जानकारी हो सकती है।';

  @override
  String get reportEvidenceExported =>
      'साक्ष्य डाउनलोड शुरू हुआ। फ़ाइल में संवेदनशील जानकारी हो सकती है और यह एन्क्रिप्टेड नहीं है।';

  @override
  String get reportEvidenceExportWarning =>
      'साक्ष्य डाउनलोड एन्क्रिप्टेड नहीं हैं और उनमें संवेदनशील जानकारी हो सकती है। फ़ाइलें अलग डाउनलोड होती हैं; रिपोर्ट PDF में शामिल नहीं हैं।';

  @override
  String get reportDetailsStep => '1. घटना का विवरण दें';

  @override
  String get reportDetailsHelp =>
      'अपने शब्दों में बताएँ कि क्या हुआ। स्कैन के निष्कर्ष आपके संपादन योग्य विवरण से अलग रहते हैं।';

  @override
  String get reportEvidenceStep => '2. स्थानीय प्रमाण जोड़ें (वैकल्पिक)';

  @override
  String get reportSaveStep => '3. अपनी स्थानीय रिपोर्ट रखें';

  @override
  String get reportAttach => 'स्थानीय प्रमाण जोड़ें';

  @override
  String get reportRemove => 'फ़ाइल हटाएँ';

  @override
  String get reportPreviewUnavailable =>
      'चित्र का पूर्वावलोकन उपलब्ध नहीं है। फ़ाइल विवरण रखा गया है।';

  @override
  String get reportMetadata => 'फ़ाइल विवरण';

  @override
  String get reportSaveLocal => 'ड्राफ्ट इस सत्र में रखें';

  @override
  String get reportSavedDrafts => 'आपके स्थानीय ड्राफ्ट';

  @override
  String get reportNoDrafts => 'इस खुले सत्र में कोई ड्राफ्ट नहीं है।';

  @override
  String get reportDelete => 'स्थानीय ड्राफ्ट मिटाएँ';

  @override
  String get reportDeleteConfirm =>
      'सहेजा गया स्थानीय ड्राफ्ट और उसकी फ़ाइलें मिटाएँ? इसे वापस नहीं लिया जा सकता।';

  @override
  String get reportLocalLabel => 'स्थानीय ड्राफ्ट — भेजा नहीं गया';

  @override
  String get citizenComingSoon => 'जल्द उपलब्ध होगा';

  @override
  String get citizenLocalOnly => 'केवल स्थानीय';

  @override
  String get citizenWebUnavailable => 'वेब बीटा में अभी उपलब्ध नहीं है';

  @override
  String get citizenCheckSomething => 'संदिग्ध चीज़ की जाँच करें';

  @override
  String get citizenSystemScanNotice =>
      'ब्राउज़र पूरे फ़ोन या कंप्यूटर को स्कैन नहीं कर सकता। Threat Scanner में किसी फ़ाइल, लिंक या संदेश की जाँच करें। कुछ भी इंस्टॉल या चलाया नहीं जाता।';

  @override
  String get citizenRewardsNotice =>
      'सीखने के पुरस्कार तैयार किए जा रहे हैं। इस बीटा में अंक, पुरस्कार का दावा या प्रीमियम सुविधा उपलब्ध नहीं है। संदिग्ध चीज़ों की जाँच अभी कर सकते हैं।';

  @override
  String get citizenBankNotice =>
      'इस वेब बीटा में बैंक कनेक्शन और सहायता अनुरोध उपलब्ध नहीं हैं। कोई बैंक अनुमति सहेजी नहीं गई है। बैंक पासवर्ड, PIN या OTP कभी साझा न करें। तत्काल मदद के लिए आपातकालीन संपर्क खोलें।';

  @override
  String get citizenSessionsNotice =>
      'अपॉइंटमेंट अभी उपलब्ध नहीं हैं। कोई विशेषज्ञ बुक नहीं हुआ है और भुगतान की आवश्यकता नहीं है। तत्काल मदद के लिए आपातकालीन संपर्क खोलें।';

  @override
  String get citizenContactNotice =>
      'इस बीटा में ऐप से सहायता अनुरोध भेजना उपलब्ध नहीं है। कोई संदेश नहीं भेजा गया है। तत्काल मदद के लिए आपातकालीन संपर्क खोलें या स्थानीय रिपोर्ट का ड्राफ्ट तैयार करें।';

  @override
  String get citizenOpenEmergency => 'आपातकालीन संपर्क खोलें';

  @override
  String get citizenCallUnavailable =>
      'इस ब्राउज़र से कॉल उपलब्ध नहीं है। दिखाए गए नंबर पर अपने फ़ोन से कॉल करें। कोई कॉल नहीं की गई है।';

  @override
  String get citizenNewsNotice =>
      'बाहरी समाचार लिंक नीचे उपलब्ध हैं। इस बीटा में सामुदायिक समाचार प्रकाशित करना उपलब्ध नहीं है।';

  @override
  String get citizenLocalHelp =>
      'केवल मार्गदर्शन। कोई अलर्ट या रिपोर्ट अपने आप नहीं भेजी जाती।';

  @override
  String get betaCloudSaveUnavailable =>
      'इस बीटा में क्लाउड पर सहेजना उपलब्ध नहीं है। आप स्थानीय ड्राफ्ट रख सकते हैं या PDF निर्यात कर सकते हैं।';

  @override
  String get betaSubmissionUnavailable =>
      'इस बीटा में ऑनलाइन रिपोर्ट भेजना उपलब्ध नहीं है। आपकी रिपोर्ट Cyber Uday या किसी साइबर सेल को नहीं भेजी गई है।';

  @override
  String get betaLocalDraftNotice =>
      'आपका ड्राफ्ट केवल इस खुले पेज पर रहता है। जाने या रीफ्रेश करने से पहले प्रति रखने के लिए PDF निर्यात करें।';

  @override
  String get betaHistoryUnavailable =>
      'इस बीटा में क्लाउड रिपोर्ट इतिहास उपलब्ध नहीं है। स्थानीय PDF क्लाउड रिकॉर्ड नहीं हैं।';

  @override
  String get betaExportPdf => 'स्थानीय PDF निर्यात करें';

  @override
  String get betaPdfFailed =>
      'स्थानीय PDF निर्यात नहीं हो सका। आपका ड्राफ्ट क्लाउड पर सहेजा या भेजा नहीं गया है।';

  @override
  String get referralDisabled => 'विश्वसनीय रेफरल API जुड़ा नहीं है।';

  @override
  String get referralUnauthorized =>
      'सत्यापित संगठन सत्र आवश्यक है। रेफरल की सफलता की पुष्टि नहीं हुई।';

  @override
  String get referralForbidden => 'आपको इस रेफरल की अनुमति नहीं है।';

  @override
  String get referralConflict =>
      'रेफरल बदल गया या अनुरोध में विरोध है। आगे बढ़ने से पहले रीफ्रेश करें।';

  @override
  String get referralNetwork =>
      'कनेक्शन उपलब्ध नहीं है। रेफरल की सफलता की पुष्टि नहीं हुई।';

  @override
  String get referralTimeout =>
      'अनुरोध का समय समाप्त हुआ। परिणाम अज्ञात है; केवल उसी अनुरोध और कुंजी से पुनः प्रयास करें।';

  @override
  String get referralInvalidResponse =>
      'रेफरल प्रतिक्रिया सत्यापित नहीं हो सकी। सफलता की पुष्टि नहीं हुई।';

  @override
  String get cpDemoLogin => 'डेमो सहयोग समीक्षक के रूप में लॉग इन करें';

  @override
  String get cpWorkspace => 'साइबर सेल सहयोग';

  @override
  String get cpIdentity => 'सहयोग समीक्षक — डेमो';

  @override
  String get cpDemoNotice =>
      'डेमो मोड · केवल काल्पनिक डेटा। केवल अनुकरण — भेजा नहीं गया। कोई सरकारी संबद्धता नहीं।';

  @override
  String get cpSessionNotice =>
      'हर पोर्टल में अलग डेमो लॉगिन आवश्यक है। डेटा रीलोड या डेमो डेटा बहाल करने तक रहता है।';

  @override
  String get cpRefer => 'साइबर सेल रेफरल का अनुकरण करें';

  @override
  String get cpReferrals => 'डेमो रेफरल इनबॉक्स';

  @override
  String get cpPending => 'समीक्षा की प्रतीक्षा';

  @override
  String get cpReviewing => 'डेमो समीक्षा जारी';

  @override
  String get cpInformationRequested => 'अधिक जानकारी मांगी गई — केवल अनुकरण';

  @override
  String get cpReviewed => 'डेमो समीक्षा पूर्ण';

  @override
  String get cpStartReview => 'डेमो समीक्षा शुरू करें';

  @override
  String get cpRequestInfo => 'जानकारी अनुरोध का अनुकरण करें';

  @override
  String get cpCompleteReview => 'डेमो समीक्षा पूर्ण करें';

  @override
  String get cpEmpty =>
      'अभी कोई डेमो रेफरल नहीं। टीम पोर्टल से काल्पनिक घटना भेजें।';

  @override
  String get cpHistory => 'साझा रेफरल गतिविधि';

  @override
  String get cpSubmittedBy => 'टीम विश्लेषक — डेमो';

  @override
  String get cpReferralsCount => 'कुल डेमो रेफरल';

  @override
  String get cpActionRejected =>
      'यह डेमो कार्रवाई उपलब्ध नहीं है या स्थिति परिवर्तन अमान्य है।';

  @override
  String get cpBackInbox => 'डेमो इनबॉक्स पर वापस जाएं';

  @override
  String get languageSelectionTitle => 'अपनी भाषा चुनें';

  @override
  String get languageSelectionDescription =>
      'वह भाषा चुनें जिसमें आप सबसे सहज महसूस करते हैं।';

  @override
  String get languageSelectionContinue => 'आगे बढ़ें';

  @override
  String get languageSelectionSaving => 'सहेजा जा रहा है...';

  @override
  String get languageSelectionMore => '+ अधिक भारतीय भाषाएँ';

  @override
  String get languageSelectionMoreTitle => 'भारतीय भाषाएँ';

  @override
  String get languageSelectionSearchHint => 'भाषाएँ खोजें';

  @override
  String get languageSelectionComingSoon => 'जल्द आ रहा है';

  @override
  String get languageSelectionSelected => 'चयनित';

  @override
  String get languageSelectionNotSelected => 'चयनित नहीं';

  @override
  String get languageSelectionNoResults => 'कोई भाषा नहीं मिली';

  @override
  String get onboardingBrandLine => 'आपका डिजिटल बॉडीगार्ड';

  @override
  String get onboardingPage1Title => 'डिजिटल दुनिया में सुरक्षित रहें।';

  @override
  String get onboardingPage1Description =>
      'साइबर उदय आपको संदिग्ध डिजिटल गतिविधि पहचानने और अगला सुरक्षित कदम उठाने में मदद करता है।';

  @override
  String get onboardingPage2Title => 'खतरों को बढ़ने से पहले पहचानें।';

  @override
  String get onboardingPage2Description =>
      'संदिग्ध लिंक और संदेश जाँचें, खतरों को स्कैन करें, साइबर अपराध की रिपोर्ट करें और आपातकालीन मार्गदर्शन पाएँ।';

  @override
  String get onboardingPage3Title => 'जो मायने रखता है उसकी रक्षा करें।';

  @override
  String get onboardingPage3Description =>
      'साइबर उदय आपकी डिजिटल सुरक्षा की ज़रूरतों के साथ आगे बढ़ने के लिए बनाया गया है—आपके, परिवार, व्यवसाय और वित्त के लिए।';

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get onboardingContinue => 'आगे बढ़ें';

  @override
  String get onboardingGetStarted => 'शुरू करें';

  @override
  String onboardingPageIndicator(int current, int total) {
    return 'पृष्ठ $current / $total';
  }

  @override
  String get onboardingPage1VisualLabel => 'साइबर उदय सुरक्षा चिह्न';

  @override
  String get onboardingPage2VisualLabel => 'लिंक और संदेश सुरक्षा जाँच';

  @override
  String get onboardingPage3VisualLabel => 'लोगों, काम और वित्त के लिए सुरक्षा';

  @override
  String get authBrandLine => 'आपका डिजिटल बॉडीगार्ड';

  @override
  String get authWelcomeBack => 'वापसी पर स्वागत है';

  @override
  String get authSignInIntro =>
      'डिजिटल खतरों, धोखाधड़ी और साइबर अपराध से सुरक्षित रहने में मदद पाएँ।';

  @override
  String get authEmailLabel => 'ईमेल पता';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authSignIn => 'साइन इन करें';

  @override
  String get authContinueGoogle => 'Google के साथ जारी रखें';

  @override
  String get authSecurityNotice =>
      'Firebase साइन-इन प्रयासों में दुरुपयोग की स्वचालित जाँच करता है और ज़रूरत पड़ने पर अतिरिक्त सुरक्षा जाँच माँग सकता है।';

  @override
  String get authForgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get authNoAccount => 'क्या आपका खाता नहीं है?';

  @override
  String get authCreateAccount => 'खाता बनाएँ';

  @override
  String get authEmailValidation => 'मान्य ईमेल पता दर्ज करें।';

  @override
  String get authPasswordValidation => 'अपना पासवर्ड दर्ज करें।';

  @override
  String get authResetEmailPrompt => 'पहले अपना ईमेल पता दर्ज करें।';

  @override
  String authResetEmailSent(Object email) {
    return 'पासवर्ड रीसेट लिंक $email पर भेज दिया गया है।';
  }

  @override
  String get authSignUpTitle => 'अपना खाता बनाएँ';

  @override
  String get authSignUpIntro =>
      'अपनी डिजिटल सुरक्षा यात्रा जारी रखने के लिए साइबर उदय खाता बनाएँ।';

  @override
  String get authConfirmPassword => 'पासवर्ड की पुष्टि करें';

  @override
  String get authCreateAccountAction => 'खाता बनाएँ';

  @override
  String get authBackToSignIn => 'साइन इन पर वापस जाएँ';

  @override
  String get authPasswordLengthValidation =>
      'कम से कम 6 अक्षरों का पासवर्ड इस्तेमाल करें।';

  @override
  String get authPasswordMismatch => 'पासवर्ड मेल नहीं खाते।';

  @override
  String get authErrorIncorrectCredentials =>
      'आपका ईमेल या पासवर्ड सही नहीं है।';

  @override
  String get authErrorInvalidCredential =>
      'साइन-इन विवरण अमान्य या समाप्त हो चुके हैं।';

  @override
  String get authErrorAccountDifferent =>
      'यह ईमेल पहले से किसी अन्य साइन-इन तरीके से जुड़ा है।';

  @override
  String get authErrorInvalidEmail => 'मान्य ईमेल पता दर्ज करें।';

  @override
  String get authErrorEmailInUse => 'यह ईमेल पहले से पंजीकृत है।';

  @override
  String get authErrorWeakPassword =>
      'कम से कम 6 अक्षरों का पासवर्ड इस्तेमाल करें।';

  @override
  String get authErrorNetwork =>
      'अपना इंटरनेट कनेक्शन जाँचें और फिर प्रयास करें।';

  @override
  String get authErrorUserDisabled =>
      'यह खाता बंद कर दिया गया है। सहायता से संपर्क करें।';

  @override
  String get authErrorTooManyRequests =>
      'बहुत अधिक प्रयास हुए हैं। कुछ देर बाद फिर प्रयास करें।';

  @override
  String get authErrorSecurityCheck =>
      'सुरक्षा जाँच पूरी नहीं हो सकी। कृपया फिर प्रयास करें।';

  @override
  String get authErrorPopupBlocked =>
      'Google साइन-इन के लिए पॉप-अप की अनुमति दें और फिर प्रयास करें।';

  @override
  String get authErrorOperationDisabled =>
      'यह साइन-इन तरीका अभी उपलब्ध नहीं है।';

  @override
  String get authErrorGoogleCancelled => 'Google साइन-इन रद्द कर दिया गया।';

  @override
  String get authErrorGoogleFailed => 'अभी Google से साइन इन नहीं हो सका।';

  @override
  String get authErrorGoogleRedirecting =>
      'Google साइन-इन पर ले जाया जा रहा है...';

  @override
  String get authErrorWebConfiguration =>
      'Google साइन-इन अभी यहाँ उपलब्ध नहीं है। कृपया ईमेल और पासवर्ड से जारी रखें।';

  @override
  String get authAttentionTitle => 'साइन-इन पूरा नहीं हो सका';

  @override
  String get authGoogleUnavailableTitle => 'Google साइन-इन उपलब्ध नहीं है';

  @override
  String get authContinueEmail => 'ईमेल से जारी रखें';

  @override
  String get authPopupBlockedTitle => 'Google विंडो ब्लॉक हुई';

  @override
  String get authGoogleCancelledTitle => 'Google साइन-इन बंद हुआ';

  @override
  String get authGoogleClosedHelp =>
      'साइन-इन पूरा नहीं हुआ। तैयार होने पर Google साइन-इन फिर खोलें, या ईमेल और पासवर्ड का उपयोग करें।';

  @override
  String get authProviderConflictTitle =>
      'अपना मूल साइन-इन तरीका इस्तेमाल करें';

  @override
  String get authProviderConflictHelp =>
      'यह खाता अलग साइन-इन तरीका इस्तेमाल करता है। जिस तरीके से आपने खाता बनाया था, जैसे ईमेल और पासवर्ड, उसी से साइन इन करें।';

  @override
  String get authNetworkTitle => 'कनेक्शन टूट गया';

  @override
  String get authSecurityTitle => 'खाते की सुरक्षा';

  @override
  String get authResetDialogTitle => 'पासवर्ड रीसेट';

  @override
  String get authResetDialogMessage =>
      'अगर उस ईमेल से कोई खाता जुड़ा है, तो रीसेट लिंक भेजा जाएगा। अपना इनबॉक्स और स्पैम फ़ोल्डर देखें।';

  @override
  String get betaCloudUnavailableTitle => 'क्लाउड सेव उपलब्ध नहीं है';

  @override
  String get reportExportFailedTitle => 'PDF निर्यात उपलब्ध नहीं है';

  @override
  String get authErrorSignInFailed =>
      'अभी साइन इन नहीं हो सका। कृपया फिर प्रयास करें।';

  @override
  String get authErrorSignUpFailed =>
      'अभी खाता नहीं बनाया जा सका। कृपया फिर प्रयास करें।';

  @override
  String get authErrorResetFailed =>
      'अभी रीसेट ईमेल नहीं भेजा जा सका। कृपया फिर प्रयास करें।';

  @override
  String get authErrorGeneric =>
      'अभी यह अनुरोध पूरा नहीं हो सका। कृपया फिर प्रयास करें।';

  @override
  String get authUnavailableTitle => 'साइन-इन अस्थायी रूप से उपलब्ध नहीं है';

  @override
  String get authUnavailableHelp =>
      'साइबर उदय साइन-इन सेवा से नहीं जुड़ सका। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get authRetry => 'फिर कोशिश करें';

  @override
  String get authSignUpBeforeContinue => 'आगे बढ़ने से पहले';

  @override
  String get authSignUpNoteEmail =>
      'ऐसा ईमेल पता इस्तेमाल करें जिसे आप खोल सकें।';

  @override
  String get authSignUpNoteNext =>
      'खाता बनाने के बाद आप साइबर उदय पर आगे बढ़ सकते हैं।';

  @override
  String get authDevAccessDashboard => 'डैशबोर्ड खोलें';

  @override
  String get authDevPreview => 'डेवलपमेंट प्रीव्यू';

  @override
  String get authDemoTitle => 'डेवलपमेंट प्रीव्यू';

  @override
  String get authDemoDescription =>
      'यह अलग प्रीव्यू नमूना डेटा का उपयोग करता है और Firebase सत्र में साइन इन नहीं करता।';

  @override
  String get authDemoProtectionLabel => 'सुरक्षा स्थिति';

  @override
  String get authDemoProtectionValue => 'तैयार';

  @override
  String get authDemoThreatLabel => 'खतरे की जाँच';

  @override
  String get authDemoThreatValue => '3 नमूना परिणाम';

  @override
  String get authDemoAlertsLabel => 'अलर्ट';

  @override
  String get authDemoAlertsValue => 'कोई सक्रिय अलर्ट नहीं';

  @override
  String get authDemoExit => 'प्रीव्यू से बाहर निकलें';

  @override
  String get scannerTitle => 'खतरा स्कैनर';

  @override
  String get scannerTagline => 'जाँचें। पहचानें। सुरक्षित रहें।';

  @override
  String get scannerIntro => 'संदिग्ध लिंक, फ़ाइल, ऐप और स्क्रीनशॉट जाँचें।';

  @override
  String get scannerSharedIntro =>
      'खोलने से पहले आपके द्वारा साझा की गई चीज़ जाँचें।';

  @override
  String get scannerWhatToCheck => 'आप क्या जाँचना चाहते हैं?';

  @override
  String get scannerInputHelp => 'फ़ाइल चुनें या लिंक अथवा संदेश चिपकाएँ।';

  @override
  String get scannerNothingOpened => 'कुछ भी इंस्टॉल या खोला नहीं जाता।';

  @override
  String get scannerFileIntake => 'फ़ाइल';

  @override
  String get scannerLinkTextIntake => 'लिंक या संदेश';

  @override
  String get scannerOr => 'या';

  @override
  String get scannerInputLabel => 'लिंक या संदेश चिपकाएँ';

  @override
  String get scannerInputHint => 'https://example.com/... या संदिग्ध संदेश';

  @override
  String get scannerCheckSafely => 'सुरक्षित जाँचें';

  @override
  String get scannerChooseFile => 'फ़ाइल चुनें';

  @override
  String get scannerChooseFileHeading => 'जाँचने के लिए फ़ाइल चुनें';

  @override
  String get scannerSupportedFileTypes => 'PDF • APK • ZIP • चित्र • दस्तावेज़';

  @override
  String get scannerChooseFileSemantic =>
      'सुरक्षित जाँच के लिए संदिग्ध फ़ाइल चुनें';

  @override
  String get scannerSelectedFile => 'चुनी गई फ़ाइल';

  @override
  String get scannerFileType => 'फ़ाइल प्रकार';

  @override
  String get scannerFileSize => 'फ़ाइल आकार';

  @override
  String get scannerChangeFile => 'फ़ाइल बदलें';

  @override
  String get scannerInputUrl => 'लिंक';

  @override
  String get scannerInputText => 'संदेश';

  @override
  String get scannerInputImage => 'चित्र';

  @override
  String get scannerInputPdf => 'PDF';

  @override
  String get scannerInputApk => 'APK';

  @override
  String get scannerInputZip => 'ZIP';

  @override
  String get scannerInputDocuments => 'दस्तावेज़';

  @override
  String get scannerExamplesTitle => 'आप इन चीज़ों की जाँच कर सकते हैं';

  @override
  String get scannerExampleSuspiciousLink => 'संदिग्ध लिंक';

  @override
  String get scannerExampleUnknownApk => 'अनजान APK';

  @override
  String get scannerExamplePdf => 'PDF दस्तावेज़';

  @override
  String get scannerExampleScreenshot => 'स्क्रीनशॉट';

  @override
  String get scannerHowWorks => 'यह जाँच कैसे काम करती है';

  @override
  String get scannerHowWorksDescription =>
      'साइबर उदय फ़ाइल को इंस्टॉल किए बिना और लिंक खोले बिना जाँचता है।';

  @override
  String get scannerInputRequired => 'पहले संदिग्ध लिंक या संदेश चिपकाएँ।';

  @override
  String get scannerFileChooserError =>
      'साइबर उदय फ़ाइल चयनकर्ता नहीं खोल सका। फिर प्रयास करें।';

  @override
  String get scannerSignInToSave =>
      'इस जाँच को सहेजने या रिपोर्ट बनाने के लिए साइन इन करें।';

  @override
  String get scannerReportSaved => 'आपकी रिपोर्ट सहेज ली गई है।';

  @override
  String get scannerResult => 'परिणाम';

  @override
  String get scannerIncomplete => 'अपूर्ण';

  @override
  String get scannerIncompleteDescription =>
      'विश्वसनीय परिणाम के लिए पर्याप्त जानकारी नहीं है। इस चीज़ को सावधानी से लें।';

  @override
  String get scannerWhatThisMeans => 'इसका क्या मतलब है';

  @override
  String get scannerWhatToDoNow => 'अब क्या करें';

  @override
  String get scannerViewTechnicalDetails => 'तकनीकी विवरण देखें';

  @override
  String get scannerTechnicalDetails => 'तकनीकी विवरण';

  @override
  String get scannerAnalysisMethod => 'जाँच का तरीका';

  @override
  String get scannerDuration => 'लगा समय';

  @override
  String get scannerIndicators => 'मिली जानकारी';

  @override
  String get scannerTryAgain => 'फिर प्रयास करें';

  @override
  String get scannerSaveReport => 'रिपोर्ट सहेजें';

  @override
  String get scannerWhyThisResult => 'यह परिणाम क्यों?';

  @override
  String get scannerClose => 'बंद करें';

  @override
  String get scannerUnderstood => 'समझ गया';

  @override
  String get scannerRiskLow => 'कम जोखिम';

  @override
  String get scannerRiskCaution => 'सावधानी रखें';

  @override
  String get scannerRiskHigh => 'उच्च जोखिम';

  @override
  String get scannerRiskCritical => 'गंभीर जोखिम';

  @override
  String get scannerRiskUnknown => 'और जाँच चाहिए';

  @override
  String get scannerLowSummary =>
      'कोई स्पष्ट चेतावनी नहीं मिली। इसका मतलब यह नहीं कि चीज़ पूरी तरह सुरक्षित है।';

  @override
  String get scannerCautionSummary =>
      'कुछ चेतावनी संकेत मिले। खोलने, जवाब देने या जानकारी साझा करने से पहले सावधान रहें।';

  @override
  String get scannerHighSummary =>
      'मजबूत चेतावनी संकेत मिले। चीज़ न खोलें और निजी, बैंकिंग या OTP जानकारी न दें।';

  @override
  String get scannerCriticalSummary =>
      'यह चीज़ बहुत खतरनाक लगती है। इसे न खोलें, जवाब न दें और कोई जानकारी न दें।';

  @override
  String get scannerUnknownSummary =>
      'साइबर उदय विश्वसनीय जाँच पूरी नहीं कर सका। इस चीज़ को सावधानी से लें।';

  @override
  String get scannerLowRiskAction =>
      'आगे बढ़ने से पहले भेजने वाले की स्वतंत्र रूप से पुष्टि करें।';

  @override
  String get scannerCautionAction =>
      'पासवर्ड, OTP या बैंकिंग जानकारी न दें। पहले भेजने वाले की पुष्टि करें।';

  @override
  String get scannerHighRiskAction =>
      'चीज़ न खोलें। भरोसेमंद तरीके से भेजने वाले की पुष्टि करें और ज़रूरत हो तो रिपोर्ट करें।';

  @override
  String get scannerProgressTitle => 'सुरक्षित जाँच जारी है';

  @override
  String get scannerStageSecuringInput => 'आपकी चीज़ तैयार की जा रही है';

  @override
  String get scannerStageIdentifyingType =>
      'फ़ाइल या संदेश का प्रकार जाँचा जा रहा है';

  @override
  String get scannerStageInspecting => 'चेतावनी संकेत देखे जा रहे हैं';

  @override
  String get scannerStageChecking => 'उपलब्ध जानकारी जाँची जा रही है';

  @override
  String get scannerStageCalculating => 'जोखिम परिणाम तैयार किया जा रहा है';

  @override
  String get scannerStagePreparing => 'आपका परिणाम तैयार किया जा रहा है';

  @override
  String get scannerProgressReassurance =>
      'अपूर्ण जाँच को कभी सुरक्षित नहीं दिखाया जाता।';

  @override
  String get scannerTypeImage => 'चित्र';

  @override
  String get scannerTypePdf => 'PDF';

  @override
  String get scannerTypeDocument => 'दस्तावेज़';

  @override
  String get scannerTypeLink => 'लिंक';

  @override
  String get scannerTypeMessage => 'संदेश';

  @override
  String get scannerTypeApk => 'APK';

  @override
  String get scannerTypeArchive => 'संग्रह फ़ाइल';

  @override
  String get scannerTypeAudio => 'ऑडियो';

  @override
  String get scannerTypeVideo => 'वीडियो';

  @override
  String get scannerTypeExecutable => 'चलने वाली फ़ाइल';

  @override
  String get scannerTypeScript => 'स्क्रिप्ट फ़ाइल';

  @override
  String get scannerTypeUnsupported => 'असमर्थित फ़ाइल';

  @override
  String get shareNotNow => 'अभी नहीं';

  @override
  String get shareHeading => 'खोलने से पहले इसे जाँचें।';

  @override
  String get shareSelectedFromDevice => 'डिवाइस से चुना गया';

  @override
  String get shareReceived => 'Share से मिला';

  @override
  String get shareItemsReceived => 'चीज़ें मिलीं';

  @override
  String get shareItemReceived => 'चीज़ मिली';

  @override
  String get shareType => 'प्रकार';

  @override
  String get shareFileUnavailable =>
      'साइबर उदय इस साझा फ़ाइल तक नहीं पहुँच सका। कृपया इसे फिर से साझा करें।';

  @override
  String get shareCheckHelp =>
      'यह जाँच साझा किए गए लिंक या फ़ाइल अपने-आप नहीं खोलती।';

  @override
  String get scannerRequestId => 'अनुरोध आईडी';

  @override
  String get scannerSha256 => 'SHA-256';

  @override
  String get scannerNotAvailable => 'उपलब्ध नहीं';

  @override
  String get portalGateway => 'पोर्टल प्रवेश';

  @override
  String get portalChoose => 'अपना Cyber Uday पोर्टल चुनें';

  @override
  String get portalCitizen => 'नागरिक पोर्टल';

  @override
  String get portalCitizenDescription => 'आपके सुरक्षा साधन, जाँच और सहायता।';

  @override
  String get portalTeam => 'टीम पोर्टल';

  @override
  String get portalTeamDescription =>
      'नमूना घटना सूची और टीम कार्यक्षेत्र देखें।';

  @override
  String get portalCell => 'साइबर सेल सहयोग';

  @override
  String get portalCellDescription =>
      'प्रस्तावित संदर्भ और मामले की समीक्षा का कार्यक्षेत्र देखें।';

  @override
  String get portalOpenCitizen => 'नागरिक पोर्टल पर जाएँ';

  @override
  String get portalOpenDemo => 'प्रदर्शन देखें';

  @override
  String get portalOpenProposal => 'प्रस्ताव देखें';

  @override
  String get portalDemo => 'डेमो · काल्पनिक डेटा';

  @override
  String get portalProposed => 'प्रस्तावित · जुड़ा नहीं है';

  @override
  String get portalRestriction =>
      'वास्तविक कार्यों की पहुँच उपलब्ध नहीं है। कर्मचारी या मामले से जुड़े कार्य शुरू करने से पहले सर्वर पर अनुमति जाँच आवश्यक है।';

  @override
  String get portalNoAffiliation =>
      'Cyber Uday किसी सरकारी संस्था से संबद्ध नहीं है। यह प्रस्ताव पुलिस पहुँच या आधिकारिक रिपोर्टिंग प्रदान नहीं करता।';

  @override
  String get portalDemoNotice =>
      'नीचे सभी रिकॉर्ड काल्पनिक हैं। वास्तविक घटनाएँ, कार्य आवंटन, संदर्भ या स्थिति परिवर्तन उपलब्ध नहीं हैं।';

  @override
  String get portalBack => 'पोर्टल प्रवेश पर लौटें';

  @override
  String get portalOverview => 'अवलोकन';

  @override
  String get portalQueue => 'घटना सूची';

  @override
  String get portalActivity => 'टीम की गतिविधि';

  @override
  String get portalReferrals => 'संदर्भ सूची';

  @override
  String get portalEvidence => 'साक्ष्य संदर्भ';

  @override
  String get portalReview => 'मामले की समीक्षा का अवलोकन';

  @override
  String get portalRestricted => 'वास्तविक कार्यों की पहुँच प्रतिबंधित';

  @override
  String get portalSampleCount => 'नमूना रिकॉर्ड';

  @override
  String get portalConnections => 'सक्रिय कनेक्शन';

  @override
  String get portalPending => 'समीक्षा की प्रतीक्षा';

  @override
  String get portalInReview => 'समीक्षा जारी';

  @override
  String get portalUnassigned => 'आवंटित नहीं';

  @override
  String get portalReviewer => 'डेमो समीक्षक A';

  @override
  String get portalPhishing => 'संदिग्ध संदेश';

  @override
  String get portalAccount => 'खाते की पहुँच संबंधी चिंता';

  @override
  String get portalAssignment => 'कार्य आवंटन';

  @override
  String get portalStatus => 'स्थिति';

  @override
  String get portalDetails => 'नमूने का विवरण देखें';

  @override
  String get portalAssign => 'आवंटन उपलब्ध नहीं';

  @override
  String get portalRefer => 'संदर्भ भेजना उपलब्ध नहीं';

  @override
  String get portalEvidenceNotice =>
      'केवल संदर्भ लेबल। कोई फ़ाइल, व्यक्तिगत डेटा या बाहरी साक्ष्य लिंक संग्रहीत या खोला नहीं जाता।';

  @override
  String get portalActivityFirst => 'प्रदर्शन सूची में नमूना घटना जोड़ी गई';

  @override
  String get portalActivitySecond =>
      'डेमो समीक्षक A के लिए नमूना समीक्षा दिखाई गई';

  @override
  String get portalClose => 'बंद करें';

  @override
  String get portalTeamLogin => 'Cyber Uday टीम में लॉग इन करें';

  @override
  String get portalCellLogin => 'साइबर सेल में लॉग इन करें';

  @override
  String get portalBackCitizen => 'Cyber Uday पर वापस जाएँ';

  @override
  String get portalSignedInRestricted =>
      'आप साइन इन हैं, लेकिन सर्वर पर भूमिका की जाँच जुड़ने तक टीम और सहयोग की पहुँच उपलब्ध नहीं है। कोई सुरक्षित डेटा या कार्य उपलब्ध नहीं है।';

  @override
  String get teamWorkspace => 'Cyber Uday टीम कार्यक्षेत्र';

  @override
  String get teamIdentity => 'टीम विश्लेषक — डेमो';

  @override
  String get teamDemoContinue => 'डेमो टीम विश्लेषक के रूप में लॉग इन करें';

  @override
  String get teamDemoMode => 'डेमो मोड';

  @override
  String get teamDemoNotice =>
      'स्थानीय प्रदर्शन · केवल काल्पनिक डेटा · कुछ भी दूर भेजा या सहेजा नहीं जाता।';

  @override
  String get teamMyAssignments => 'मेरे कार्य';

  @override
  String get teamAnalytics => 'विश्लेषण';

  @override
  String get teamMembers => 'टीम सदस्य';

  @override
  String get teamSignOut => 'डेमो से साइन आउट करें';

  @override
  String get teamReset => 'डेमो डेटा बहाल करें';

  @override
  String get teamResetConfirm =>
      'स्थानीय बदलाव हटाकर मूल काल्पनिक मामले बहाल करें?';

  @override
  String get teamTotal => 'डेमो घटनाएँ';

  @override
  String get teamTriage => 'प्रारंभिक समीक्षा बाकी';

  @override
  String get teamReview => 'समीक्षा जारी';

  @override
  String get teamHighPriority => 'उच्च प्राथमिकता के मामले';

  @override
  String get teamAssigned => 'आवंटित मामले';

  @override
  String get teamResolved => 'डेमो में निपटाए गए';

  @override
  String get teamRecent => 'हाल की गतिविधि';

  @override
  String get teamCategories => 'घटनाओं की श्रेणियाँ';

  @override
  String get teamWorkload => 'विश्लेषक का कार्यभार';

  @override
  String get teamSearch => 'डेमो आईडी या शीर्षक खोजें';

  @override
  String get teamAny => 'सभी';

  @override
  String get teamSeverity => 'विश्लेषण की गंभीरता';

  @override
  String get teamPriority => 'कार्य की प्राथमिकता';

  @override
  String get teamNewest => 'नवीनतम पहले';

  @override
  String get teamOldest => 'पुराने पहले';

  @override
  String get teamPrioritySort => 'प्राथमिकता के अनुसार';

  @override
  String get teamEmpty => 'इन फ़िल्टर से कोई डेमो मामला नहीं मिला।';

  @override
  String get teamBackQueue => 'घटना सूची पर लौटें';

  @override
  String get teamAnalysis => 'विश्लेषण का परिणाम';

  @override
  String get teamCreated => 'बनाया गया';

  @override
  String get teamUpdated => 'बदला गया';

  @override
  String get teamUncertainty =>
      'अधूरा या अज्ञात विश्लेषण सुरक्षित परिणाम नहीं है। मामले की स्थिति से विश्लेषण का निष्कर्ष नहीं बदलता।';

  @override
  String get teamSyntheticAnalysis =>
      'काल्पनिक विश्लेषण का नमूना; कोई नई जाँच या प्रतिष्ठा खोज नहीं हुई है।';

  @override
  String get teamApply => 'डेमो बदलाव लागू करें';

  @override
  String get teamMoreInfo => 'अधिक जानकारी आवश्यक';

  @override
  String get teamEscalate => 'आंतरिक समीक्षा बढ़ाने का अनुकरण';

  @override
  String get teamNotTransmitted =>
      'केवल अनुकरण — भेजा नहीं गया। कोई साइबर सेल संदर्भ या आधिकारिक रिपोर्ट नहीं बनती।';

  @override
  String get teamNotes => 'स्थानीय डेमो नोट्स';

  @override
  String get teamNoteHint =>
      'केवल काल्पनिक नोट्स। व्यक्तिगत डेटा या गोपनीय जानकारी न डालें।';

  @override
  String get teamAddNote => 'डेमो नोट जोड़ें';

  @override
  String get teamInvalidNote =>
      '1–280 अक्षरों का काल्पनिक पाठ लिखें; संपर्क, लिंक, संख्याएँ या गोपनीय जानकारी न डालें।';

  @override
  String get teamInvalidTransition =>
      'यह बदलाव उपलब्ध नहीं है। अधिक जानकारी माँगने या निपटाने से पहले विश्लेषक आवंटित करके समीक्षा शुरू करें।';

  @override
  String get teamSaved => 'डेमो स्थानीय रूप से बदला गया।';

  @override
  String get teamUnchanged => 'लागू करने के लिए कोई डेमो बदलाव नहीं।';

  @override
  String get teamUnavailable => 'डेमो सत्र उपलब्ध नहीं। टीम लॉगिन पर लौटें।';

  @override
  String get teamNotifications => 'डेमो सूचनाएँ';

  @override
  String get teamNoActivity => 'कोई स्थानीय गतिविधि नहीं।';

  @override
  String get teamRoleNotice =>
      'भूमिका लेबल प्रदर्शन हैं, सर्वर की अनुमतियाँ नहीं। वास्तविक कर्मचारी पहुँच उपलब्ध नहीं है।';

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
  String get teamUrgent => 'तत्काल';

  @override
  String get teamNeedsInfo => 'अधिक जानकारी आवश्यक';

  @override
  String get teamComplete => 'पूर्ण';

  @override
  String get teamPartial => 'आंशिक';

  @override
  String get teamUnknown => 'अज्ञात';

  @override
  String get teamError => 'त्रुटि';

  @override
  String get teamTimeout => 'समय समाप्त';

  @override
  String get teamNotConfigured => 'कॉन्फ़िगर नहीं';

  @override
  String get teamLow => 'कम';

  @override
  String get teamMedium => 'मध्यम';

  @override
  String get teamCritical => 'अत्यंत गंभीर';

  @override
  String get teamFinancial => 'वित्तीय';

  @override
  String get teamPersonal => 'व्यक्तिगत / सामाजिक';

  @override
  String get teamTechnical => 'तकनीकी';

  @override
  String get teamPrivacy => 'गोपनीयता';

  @override
  String get teamOther => 'अन्य';

  @override
  String get teamManualSource => 'काल्पनिक मैनुअल रिपोर्ट';

  @override
  String get teamCasePayment => 'संदिग्ध भुगतान संदेश';

  @override
  String get teamCaseAccount => 'खाते की पहुँच संबंधी चिंता';

  @override
  String get teamCaseDocument => 'अपुष्ट दस्तावेज़ संलग्नक';

  @override
  String get teamCaseApplication => 'अज्ञात ऐप पैकेज';

  @override
  String get teamCasePrivacy => 'संभावित डेटा खुलासा';

  @override
  String get teamCaseLink => 'अतिरिक्त जाँच की प्रतीक्षा में लिंक';

  @override
  String get teamCaseImpersonation => 'पहचान की नकल की चिंता';

  @override
  String get teamEventCreated => 'काल्पनिक घटना लोड हुई';

  @override
  String get teamEventWorkflow => 'डेमो आवंटन / कार्यप्रवाह बदला';

  @override
  String get teamEventNote => 'स्थानीय डेमो नोट जोड़ा';

  @override
  String get teamEventEscalation => 'आंतरिक वरिष्ठ समीक्षा का अनुकरण';

  @override
  String get teamStatusDistribution => 'मामलों की स्थिति का वितरण';

  @override
  String get teamSeverityDistribution => 'विश्लेषण की गंभीरता का वितरण';

  @override
  String get teamOpenCase => 'डेमो मामला खोलें';

  @override
  String get teamResetAction => 'बहाल करें';

  @override
  String get teamDemoCaption => 'डेवलपर प्रदर्शन — केवल काल्पनिक डेटा।';

  @override
  String get teamDemoRefresh =>
      'रीफ़्रेश करने पर डेमो सत्र हट जाता है। फिर प्रवेश करने के लिए डेमो लॉगिन बटन दबाएँ।';

  @override
  String get teamStaffRestricted => 'वास्तविक कर्मचारी पहुँच — उपलब्ध नहीं';

  @override
  String get phoneContinue => 'मोबाइल नंबर से जारी रखें';

  @override
  String get phoneNumber => 'मोबाइल नंबर';

  @override
  String get phoneCountry => 'देश का कोड';

  @override
  String get phonePrivacy =>
      'Firebase प्रमाणीकरण और दुरुपयोग की रोकथाम के लिए आपका फ़ोन नंबर संसाधित करता है।';

  @override
  String get phoneLocal =>
      'केवल स्थानीय परीक्षण। Firebase एमुलेटर कोड बनाता है; कोई SMS नहीं भेजा जाता।';

  @override
  String get phoneConsent =>
      'मैं इस नंबर को SMS से सत्यापित करने के लिए सहमत हूँ।';

  @override
  String get phoneSend => 'सत्यापन कोड भेजें';

  @override
  String get phoneInvalidNumber => 'चुने गए देश का मान्य मोबाइल नंबर डालें।';

  @override
  String get phoneEnterCode => 'सत्यापन कोड डालें';

  @override
  String get phoneCodeSent => 'इसके लिए सत्यापन कोड माँगा गया:';

  @override
  String get phoneCodeLabel => 'छह अंकों का कोड';

  @override
  String get phoneCodeRequired => 'सभी छह अंक डालें।';

  @override
  String get phoneVerify => 'सत्यापित करके जारी रखें';

  @override
  String get phoneResend => 'कोड फिर भेजें';

  @override
  String phoneRetryIn(int seconds) {
    return '$seconds सेकंड में फिर भेजें';
  }

  @override
  String get phoneChange => 'मोबाइल नंबर बदलें';

  @override
  String get phoneAdd => 'मोबाइल नंबर जोड़ें और सत्यापित करें';

  @override
  String get phoneProvider => 'मोबाइल नंबर';

  @override
  String get phoneVerifiedLabel => 'सत्यापित मोबाइल नंबर';

  @override
  String get phoneWorking => 'सत्यापन जारी है';

  @override
  String get phoneErrorTitle => 'मोबाइल सत्यापन जारी नहीं रह सका';

  @override
  String get phoneInvalidCode =>
      'यह कोड गलत है। सबसे नया कोड डालकर फिर कोशिश करें।';

  @override
  String get phoneExpired =>
      'इस कोड की समय-सीमा समाप्त हो गई है। नया कोड माँगें।';

  @override
  String get phoneRateLimit =>
      'बहुत ज़्यादा अनुरोध हुए हैं या SMS सीमा पूरी हो गई है। बाद में कोशिश करें या दूसरा साइन-इन तरीका चुनें।';

  @override
  String get phoneUnavailable =>
      'इस साइट पर मोबाइल साइन-इन उपलब्ध नहीं है। दूसरा साइन-इन तरीका चुनें।';

  @override
  String get phoneAppCheck =>
      'Firebase इस ऐप या ब्राउज़र का सत्यापन नहीं कर सका। समर्थित ब्राउज़र या दूसरा साइन-इन तरीका आज़माएँ।';

  @override
  String get phoneConflict =>
      'यह नंबर इस खाते से नहीं जोड़ा जा सका। कोई खाते मर्ज नहीं हुए। दूसरा नंबर आज़माएँ।';

  @override
  String get phoneRecentLogin =>
      'इस खाते में बदलाव करने से पहले साइन आउट करें और अपने मौजूदा तरीके से फिर साइन इन करें।';

  @override
  String get phoneAlreadyLinked => 'यह नंबर आपके खाते पर पहले से सत्यापित है।';

  @override
  String get phoneGenericError =>
      'नंबर सत्यापित नहीं हो सका। फिर कोशिश करें या दूसरा साइन-इन तरीका चुनें।';

  @override
  String get deviceReviewTitle => 'इंस्टॉल किए गए ऐप की समीक्षा';

  @override
  String get deviceReviewScope =>
      'Android जिन लॉन्चर ऐप को दिखाता है, उनकी समीक्षा करें। छिपे हुए, कार्य प्रोफ़ाइल वाले या बिना लॉन्चर वाले ऐप छूट सकते हैं। यह मैलवेयर स्कैन नहीं है।';

  @override
  String get deviceReviewPrivacy =>
      'ऐप की पहुँच समझने के लिए Cyber Uday ऐप का नाम, आइकन, इंस्टॉल विवरण और अनुमति की स्थिति पढ़ता है। परिणाम समीक्षा के दौरान इसी डिवाइस पर रहते हैं। कोई सूची अपलोड नहीं होती और संदेश, फ़ोटो, संपर्क या सेंसर की सामग्री नहीं पढ़ी जाती।';

  @override
  String get deviceReviewConsent =>
      'दिखाई देने वाले ऐप की इस स्थानीय समीक्षा की अनुमति दें।';

  @override
  String get deviceReviewStart => 'सुरक्षा समीक्षा शुरू करें';

  @override
  String get deviceReviewFinding => 'दिखाई देने वाले ऐप खोज रहे हैं…';

  @override
  String deviceReviewProgress(int done, int total) {
    return 'दिखाई देने वाले $total में से $done ऐप जाँचे';
  }

  @override
  String deviceReviewInspected(int count) {
    return 'जाँचे गए ऐप: $count';
  }

  @override
  String deviceReviewSkipped(int count) {
    return 'जिन दिखाई देने वाले ऐप की जाँच नहीं हो सकी: $count';
  }

  @override
  String get deviceReviewCapped =>
      'यह समीक्षा दिखने वाले शुरुआती 500 ऐप तक सीमित थी।';

  @override
  String get deviceReviewFailed =>
      'Android यह समीक्षा पूरी नहीं कर सका। कोई परिणाम नहीं रखा गया।';

  @override
  String get deviceReviewAgain => 'नई समीक्षा शुरू करें';

  @override
  String get deviceReviewSearch => 'नाम या पैकेज से खोजें';

  @override
  String get deviceReviewFilter => 'अनुमति की स्थिति';

  @override
  String get deviceReviewFilterAll => 'सभी ऐप';

  @override
  String get deviceReviewGranted => 'अनुमति मिली';

  @override
  String get deviceReviewNotGranted => 'अनुमति नहीं मिली';

  @override
  String get deviceReviewUnknown => 'अज्ञात';

  @override
  String get deviceReviewEmpty =>
      'दिखाई देने वाले किसी ऐप की जाँच नहीं हो सकी।';

  @override
  String get deviceReviewNoMatch => 'इस खोज और फ़िल्टर से कोई ऐप नहीं मिला।';

  @override
  String get deviceReviewDetails => 'ऐप का विवरण';

  @override
  String get deviceReviewVersion => 'संस्करण';

  @override
  String get deviceReviewKind => 'ऐप का प्रकार';

  @override
  String get deviceReviewSystem => 'सिस्टम ऐप';

  @override
  String get deviceReviewUser => 'यूज़र ने इंस्टॉल किया गया ऐप';

  @override
  String get deviceReviewInstaller => 'इंस्टॉलर पैकेज';

  @override
  String get deviceReviewInstalled => 'पहली बार इंस्टॉल';

  @override
  String get deviceReviewUpdated => 'आखिरी अपडेट';

  @override
  String get deviceReviewManage => 'Android सेटिंग में अनुमतियाँ प्रबंधित करें';

  @override
  String get deviceReviewSettingsFailed =>
      'ऐप की सेटिंग नहीं खुल सकी। Android सेटिंग → ऐप में इसे ढूँढें।';

  @override
  String get deviceReviewRequested => 'माँगी गई अनुमतियाँ';

  @override
  String get deviceReviewGrantNote =>
      'अनुमति की स्थिति इस समीक्षा के दौरान Android ने बताई है। अनुमति मिलने का मतलब यह नहीं है कि ऐप ने उसका उपयोग किया। बदलाव के बाद नई समीक्षा शुरू करें।';

  @override
  String get deviceReviewNoPermissions =>
      'Android ने कोई माँगी गई अनुमति नहीं बताई।';

  @override
  String get deviceReviewUnavailable =>
      'इंस्टॉल किए गए ऐप की समीक्षा केवल Android ऐप में उपलब्ध है। समर्थित फ़ाइल, लिंक या संदेश जाँचने के लिए Threat Scanner खोलें।';

  @override
  String get rewardTitle => 'सुरक्षा चुनौतियाँ';

  @override
  String get rewardSubtitle =>
      'सुरक्षा का एक कौशल सीखें, अपनी सेटिंग में आज़माएँ और फिर सवालों के जवाब दें।';

  @override
  String get rewardLoading => 'कॉइन लोड हो रहे हैं…';

  @override
  String get rewardWalletUnavailable => 'आपके स्थानीय कॉइन लोड नहीं हो सके।';

  @override
  String rewardBalance(int count) {
    return '$count कॉइन';
  }

  @override
  String rewardProgress(int done, int total) {
    return '$total में से $done चुनौतियाँ पूरी';
  }

  @override
  String get rewardLocal =>
      'कॉइन केवल इस डिवाइस पर इस खाते के लिए सहेजे जाते हैं।';

  @override
  String get rewardGuest =>
      'अभ्यास मोड: सत्र समाप्त होने पर कॉइन रीसेट हो जाते हैं।';

  @override
  String get rewardCashUnavailable =>
      'सीखने के कॉइन का कोई नकद मूल्य नहीं है। उन्हें पैसे में बदलना या निकालना उपलब्ध नहीं है।';

  @override
  String get rewardSaveFailed =>
      'आप पास हुए, लेकिन इस डिवाइस पर कॉइन सहेजे नहीं जा सके।';

  @override
  String get rewardRetry => 'फिर कोशिश करें';

  @override
  String get rewardAgeTitle => 'अपना आयु वर्ग चुनें';

  @override
  String get rewardAgePrivacy =>
      'इससे केवल अभ्यास के उदाहरण बदलते हैं। जन्मतिथि नहीं माँगी जाती और आपका चुनाव सहेजा नहीं जाता।';

  @override
  String get rewardAgeChild => '13 वर्ष से कम';

  @override
  String get rewardAgeTeen => '13–17 वर्ष';

  @override
  String get rewardAgeAdult => '18 वर्ष या अधिक';

  @override
  String get rewardChallengeList => 'चुनौतियों की सूची';

  @override
  String get rewardPickAge => 'चुनौतियाँ देखने के लिए आयु वर्ग चुनें।';

  @override
  String get rewardQuickPractice => 'त्वरित अभ्यास · केवल इस सत्र में';

  @override
  String get rewardCompleted => 'पूरा हुआ';

  @override
  String get rewardReviewChallenge => 'चुनौती दोहराएँ';

  @override
  String get rewardOpenChallenge => 'चुनौती खोलें';

  @override
  String get rewardStudy => 'कौशल सीखें';

  @override
  String get rewardPractice => 'खुद आज़माएँ';

  @override
  String get rewardPracticed => 'मैंने यह कदम आज़माया';

  @override
  String get rewardPracticeNotVerified =>
      'वैकल्पिक है और आपके बताए अनुसार दर्ज है। यहाँ पासवर्ड या कोड कभी न दें।';

  @override
  String get rewardStartAssessment => 'मूल्यांकन शुरू करें';

  @override
  String rewardQuestionProgress(int current, int total) {
    return 'सवाल $current / $total';
  }

  @override
  String get rewardCorrect => 'सही';

  @override
  String get rewardIncorrect =>
      'यह सही नहीं है। कारण पढ़ें और दूसरा जवाब चुनें।';

  @override
  String get rewardFinish => 'चुनौती पूरी करें';

  @override
  String get rewardCheckAnswer => 'जवाब जाँचें';

  @override
  String get rewardTwoFactor => 'दो-कारक प्रमाणीकरण चालू करें';

  @override
  String get rewardTwoFactorGuide =>
      '2FA पासवर्ड के बाद एक और जाँच जोड़ता है। उपलब्ध हो तो पासकी, सुरक्षा कुंजी या ऑथेंटिकेटर ऐप का उपयोग करें। सहायता का दावा करने वाले किसी व्यक्ति को एक बार का कोड कभी न भेजें।';

  @override
  String get rewardTwoFactorPractice =>
      'आधिकारिक ऐप या साइट सीधे खोलें। खाते की सुरक्षा में दो-कदम सत्यापन खोजें और सेटअप पूरा करें। रिकवरी कोड निजी रखें। Cyber Uday आपकी सेटिंग नहीं जाँच सकता।';

  @override
  String get rewardTwoFactorChildPractice =>
      'किसी भरोसेमंद वयस्क से आधिकारिक ऐप में दो-कदम सत्यापन दिखाने को कहें। खुद से खाते की सेटिंग साझा या बदलें नहीं।';

  @override
  String get rewardTwoFactorChildScenario =>
      'गेम में कोई इनाम देने के लिए आपका साइन-इन कोड माँगता है। आप क्या करेंगे?';

  @override
  String get rewardTwoFactorTeenScenario =>
      'कक्षा चैट का संदेश तकनीकी सहायता होने का दावा करके आपका साइन-इन कोड माँगता है। आप क्या करेंगे?';

  @override
  String get rewardTwoFactorAdultScenario =>
      'बैंक से होने का दावा करने वाला कॉलर भुगतान रोकने के लिए सत्यापन कोड माँगता है। आप क्या करेंगे?';

  @override
  String get rewardShareCode => 'उन्हें कोड दें';

  @override
  String get rewardKeepCode => 'कोड निजी रखें और अलग से सत्यापन करें';

  @override
  String get rewardReplyWithPassword => 'इसके बजाय अपना पासवर्ड भेजें';

  @override
  String get rewardCodeExplanation =>
      'कोड साइन-इन या किसी संवेदनशील कार्रवाई को मंज़ूरी दे सकता है। उसे साझा न करें। भरोसेमंद वयस्क या आधिकारिक ऐप या सहायता चैनल का उपयोग करें।';

  @override
  String get rewardRecoveryQuestion => 'खाते के रिकवरी कोड कहाँ रखने चाहिए?';

  @override
  String get rewardPublicCodes => 'सार्वजनिक पोस्ट में';

  @override
  String get rewardInboxCodes => 'समूह चैट में';

  @override
  String get rewardPrivateCodes => 'ऐसी निजी, सुरक्षित जगह जहाँ आपकी पहुँच हो';

  @override
  String get rewardRecoveryExplanation =>
      'रिकवरी कोड खाता खोल सकते हैं। उन्हें अलग से सुरक्षित रखें ताकि दूसरा तरीका खोने पर भी साइन इन कर सकें।';

  @override
  String get rewardPhishing => 'फ़िशिंग संदेश पहचानें';

  @override
  String get rewardPhishingGuide =>
      'जाना-पहचाना लोगो या भेजने वाले का नाम प्रमाण नहीं है। ठग अक्सर जल्दबाज़ी करवाकर निजी जानकारी माँगते हैं। संदेश की लिंक की बजाय भरोसेमंद ऐप या पता इस्तेमाल करें।';

  @override
  String get rewardPhishingPractice =>
      'किसी उपयोग की जाने वाली सेवा के आधिकारिक ऐप या सहेजे गए पते को पहचानें ताकि संदेश की लिंक की ज़रूरत न पड़े।';

  @override
  String get rewardPhishingChildScenario =>
      'गेम चैट आज लिंक से साइन इन करने पर मुफ्त चीज़ें देने का वादा करती है। पहले क्या करना चाहिए?';

  @override
  String get rewardPhishingTeenScenario =>
      'स्कूल का संदेश कहता है कि लिंक से साइन इन न करने पर छात्र खाता आज बंद हो जाएगा। पहले क्या करना चाहिए?';

  @override
  String get rewardPhishingAdultScenario =>
      'डिलीवरी संदेश कहता है कि लिंक से छोटी फीस नहीं दी तो पार्सल नहीं मिलेगा। पहले क्या करना चाहिए?';

  @override
  String get rewardDirectCheck => 'आधिकारिक ऐप या वेबसाइट खुद खोलें';

  @override
  String get rewardClickMessage => 'जाँचने के लिए संदेश की लिंक खोलें';

  @override
  String get rewardForwardMessage => 'लिंक समूह में भेजें';

  @override
  String get rewardDirectExplanation =>
      'अलग से जाँचने पर नकली साइट पर निजी जानकारी डालने से बचते हैं। संदेह हो तो कार्रवाई से पहले भरोसेमंद व्यक्ति से पूछें।';

  @override
  String get rewardScamClue =>
      'कौन-सी बात अकेले प्रमाण नहीं, लेकिन ख़तरे का संकेत है?';

  @override
  String get rewardClueLogo => 'जाना-पहचाना लोगो';

  @override
  String get rewardClueUrgency =>
      'तुरंत कार्रवाई करने और बात गुप्त रखने का दबाव';

  @override
  String get rewardClueGreeting => 'विनम्र अभिवादन';

  @override
  String get rewardClueExplanation =>
      'जल्दबाज़ी और गोपनीयता के दबाव से सत्यापन करना कठिन होता है। रुकें और कार्रवाई से पहले सेवा से अलग से संपर्क करें।';

  @override
  String get rewardPasswords => 'मजबूत पासवर्ड की आदतें बनाएँ';

  @override
  String get rewardPasswordsGuide =>
      'हर खाते के लिए लंबा और अलग पासवर्ड रखें। भरोसेमंद पासवर्ड मैनेजर उन्हें बना और सहेज सकता है, ताकि एक साइट की सेंध से वही पासवर्ड हर जगह न खुले।';

  @override
  String get rewardPasswordsPractice =>
      'दोबारा इस्तेमाल किए गए पासवर्ड वाला एक खाता चुनें। उसकी आधिकारिक सुरक्षा सेटिंग में जाकर अलग पासवर्ड रखें। उसे यहाँ न लिखें।';

  @override
  String get rewardPasswordsChildPractice =>
      'भरोसेमंद वयस्क से पूछें कि अपने खाते अलग कैसे रख सकते हैं। इस ऐप को पासवर्ड न दिखाएँ और साझा खाता खुद न बदलें।';

  @override
  String get rewardPasswordsChildScenario =>
      'आप नया गेम खाता बना रहे हैं। कौन-सा पासवर्ड चुनना चाहिए?';

  @override
  String get rewardPasswordsTeenScenario =>
      'स्कूल का पासवर्ड लीक हो सकता है और आप उसे दूसरे खातों में भी इस्तेमाल करते हैं। उन्हें बदलते समय क्या चुनेंगे?';

  @override
  String get rewardPasswordsAdultScenario =>
      'पुरानी खरीदारी साइट में सेंध लगी और आपने उसका पासवर्ड फिर इस्तेमाल किया था। प्रभावित खातों के लिए क्या चुनेंगे?';

  @override
  String get rewardReuse => 'हर जगह वही पासवर्ड रखें';

  @override
  String get rewardSmallVariation => 'पुराने पासवर्ड में एक अक्षर बदलें';

  @override
  String get rewardUnique => 'हर खाते के लिए लंबा, अलग पासवर्ड रखें';

  @override
  String get rewardReuseExplanation =>
      'अलग पासवर्ड रखने से सेंध का असर कम खातों तक रहता है। खुले पासवर्ड में छोटे बदलाव का अंदाज़ा लगाना आसान है।';

  @override
  String get rewardManagerQuestion =>
      'भरोसेमंद पासवर्ड मैनेजर किस काम में मदद कर सकता है?';

  @override
  String get rewardManagerGenerate => 'अलग-अलग मजबूत पासवर्ड बनाएँ और सहेजें';

  @override
  String get rewardManagerShare => 'सभी पासवर्ड सार्वजनिक सूची में डालें';

  @override
  String get rewardManagerSame => 'सभी पासवर्ड एक जैसे कर दें';

  @override
  String get rewardManagerExplanation =>
      'पासवर्ड मैनेजर से सभी पासवर्ड याद किए बिना अलग-अलग पासवर्ड इस्तेमाल कर सकते हैं। मैनेजर को भी मजबूत साइन-इन तरीके से सुरक्षित रखें।';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'नमाज़';

  @override
  String get navQuran => 'क़ुरआन';

  @override
  String get navAthkar => 'अज़कार';

  @override
  String get navAlarms => 'अलार्म';

  @override
  String get navSettings => 'सेटिंग';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'फ़ज्र';

  @override
  String get sunrise => 'सूर्योदय';

  @override
  String get dhuhr => 'ज़ुहर';

  @override
  String get asr => 'अस्र';

  @override
  String get maghrib => 'मग़रिब';

  @override
  String get isha => 'इशा';

  @override
  String get jumuah => 'जुमा';

  @override
  String get midnight => 'आधी रात';

  @override
  String get lastThird => 'रात का आख़िरी तिहाई हिस्सा';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनट',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे',
      one: '$count घंटा',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेकंड',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'अगली:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer $duration में, $time बजे';
  }

  @override
  String atTimeOf(String name) {
    return '$name के समय';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$name से $offset पहले';
  }

  @override
  String afterTime(String offset, String name) {
    return '$name के $offset बाद';
  }

  @override
  String prayerNow(String prayer) {
    return '$prayer का समय हो गया';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year हि.';
  }

  @override
  String get hijriMonth1 => 'मुहर्रम';

  @override
  String get hijriMonth2 => 'सफ़र';

  @override
  String get hijriMonth3 => 'रबीउल अव्वल';

  @override
  String get hijriMonth4 => 'रबीउल आख़िर';

  @override
  String get hijriMonth5 => 'जुमादल ऊला';

  @override
  String get hijriMonth6 => 'जुमादल आख़िरा';

  @override
  String get hijriMonth7 => 'रजब';

  @override
  String get hijriMonth8 => 'शाबान';

  @override
  String get hijriMonth9 => 'रमज़ान';

  @override
  String get hijriMonth10 => 'शव्वाल';

  @override
  String get hijriMonth11 => 'ज़िल-क़ादा';

  @override
  String get hijriMonth12 => 'ज़िल-हिज्जा';

  @override
  String get eventNewYear => 'इस्लामी नया साल';

  @override
  String get eventAshura => 'आशूरा का दिन';

  @override
  String get eventRamadan => 'रमज़ान की शुरुआत';

  @override
  String get eventArafah => 'अरफ़ा का दिन';

  @override
  String get eventEidFitr => 'ईद-उल-फ़ित्र';

  @override
  String get eventEidAdha => 'ईद-उल-अज़हा';

  @override
  String get eventWhiteDay => 'अय्याम-ए-बीज़';

  @override
  String get today => 'आज';

  @override
  String get day => 'दिन';

  @override
  String get previousDay => 'पिछला दिन';

  @override
  String get nextDay => 'अगला दिन';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String get monthTable => 'पूरा महीना देखें';

  @override
  String get wholeDay => 'पूरा दिन देखें';

  @override
  String get onlyPrayers => 'सिर्फ़ नमाज़ें';

  @override
  String get otherTimesHint =>
      'सूर्योदय, चाश्त, आधी रात और रात का आख़िरी तिहाई हिस्सा, पूरे दिन के पृष्ठ पर।';

  @override
  String get allTimesInSky => 'आसमान में सभी समय';

  @override
  String get allTimesInSkyHint =>
      'होम के ऊपर सूरज के रास्ते पर सूर्योदय, चाश्त, आधी रात और आख़िरी तिहाई।';

  @override
  String get remindersStay => 'इनके रिमाइंडर आते रहेंगे';

  @override
  String get doneToday => 'आज का पूरा हुआ';

  @override
  String get calendar => 'कैलेंडर';

  @override
  String get chooseLocation => 'जगह चुनें';

  @override
  String get locationNeeded => 'नमाज़ का समय देखने के लिए अपनी जगह चुनें।';

  @override
  String get timesUnavailable =>
      'इस दिन के लिए यहाँ नमाज़ का समय नहीं निकाला जा सकता।';

  @override
  String untilTime(String time) {
    return '$time तक';
  }

  @override
  String iqamaAt(String time) {
    return 'इक़ामत $time';
  }

  @override
  String movedTo(String place) {
    return 'लगता है आप $place में हैं।';
  }

  @override
  String get update => 'यह जगह इस्तेमाल करें';

  @override
  String get qibla => 'क़िबला';

  @override
  String degreesFromNorth(int degrees) {
    return 'उत्तर से $degrees°';
  }

  @override
  String get noCompass =>
      'इस फ़ोन में कंपास नहीं है। उत्तर से कोण का इस्तेमाल करें।';

  @override
  String get facingQibla => 'आप क़िबला की ओर हैं।';

  @override
  String get compassHint => 'फ़ोन को सीधा लिटाकर पकड़ें, धातु और चुंबक से दूर।';

  @override
  String get newAlarm => 'नया अलार्म';

  @override
  String get noAlarms =>
      'नमाज़ के हिसाब से अलार्म लगाएँ, जैसे फ़ज्र से 30 मिनट पहले। यह हर दिन नमाज़ के समय के साथ बदलता है।';

  @override
  String get alarmDeleted => 'अलार्म हटाया गया';

  @override
  String get undo => 'वापस लाएँ';

  @override
  String get once => 'एक बार';

  @override
  String get everyDay => 'हर दिन';

  @override
  String get ringsOnce => 'कोई दिन नहीं चुना, इसलिए एक बार बजेगा।';

  @override
  String nextRings(String date, String time) {
    return 'अगली बार बजेगा: $date, $time';
  }

  @override
  String get noNextRing => 'कब बजेगा, यह देखने के लिए अपनी जगह चुनें।';

  @override
  String get anchor => 'कब';

  @override
  String get before => 'पहले';

  @override
  String get after => 'बाद';

  @override
  String get offset => 'कितना समय';

  @override
  String get repeat => 'दोहराएँ';

  @override
  String get label => 'नाम';

  @override
  String get vibrate => 'कंपन';

  @override
  String get snooze => 'स्नूज़';

  @override
  String get dismiss => 'बंद करें';

  @override
  String get stop => 'रोकें';

  @override
  String get snoozeLength => 'स्नूज़ की अवधि';

  @override
  String get snoozeLimit => 'कितनी बार स्नूज़';

  @override
  String get challenge => 'चुनौती';

  @override
  String get challengeNone => 'बटन दबाएँ';

  @override
  String get challengeShake => 'फ़ोन हिलाएँ';

  @override
  String get challengeMath => 'सवाल हल करें';

  @override
  String get challengeAndroidOnly =>
      'iPhone के अलार्म हमेशा सिस्टम का रोकें बटन दिखाते हैं, इसलिए यह केवल Android पर लागू है।';

  @override
  String get shakeToDismiss => 'बंद करने के लिए फ़ोन हिलाएँ';

  @override
  String get solveToDismiss => 'बंद करने के लिए इसे हल करें';

  @override
  String get missedAlarm => 'छूटा हुआ अलार्म';

  @override
  String get save => 'सेव करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get choose => 'यह आवाज़ इस्तेमाल करें';

  @override
  String get sound => 'आवाज़';

  @override
  String get soundChime => 'घंटी';

  @override
  String get soundSoft => 'हल्की';

  @override
  String get soundDawn => 'सुबह';

  @override
  String get pickAudio => 'इस डिवाइस से ऑडियो जोड़ें';

  @override
  String get iosSoundLimit => 'iPhone 30 सेकंड तक की सूचना ध्वनि बजाता है।';

  @override
  String increase(String label) {
    return '$label बढ़ाएँ';
  }

  @override
  String decrease(String label) {
    return '$label घटाएँ';
  }

  @override
  String get morningAthkar => 'सुबह के अज़कार';

  @override
  String get eveningAthkar => 'शाम के अज़कार';

  @override
  String get afterPrayerAthkar => 'नमाज़ के बाद के अज़कार';

  @override
  String get athkarReminderBody => 'Ascend खोलकर पढ़ने के लिए टैप करें।';

  @override
  String get searchAthkar => 'अज़कार खोजें';

  @override
  String get allAthkar => 'सभी अज़कार';

  @override
  String get timeForThis => 'अभी इनका समय है';

  @override
  String get noResults => 'कुछ नहीं मिला';

  @override
  String get textSize => 'टेक्स्ट का आकार';

  @override
  String get startAgain => 'फिर से शुरू करें';

  @override
  String get progress => 'प्रगति';

  @override
  String get sessionDone => 'सब पूरा हुआ। अल्लाह क़बूल करे।';

  @override
  String get countRepetition => 'एक बार गिनें';

  @override
  String get searchQuran => 'सूरह और आयत खोजें';

  @override
  String get surahs => 'सूरह';

  @override
  String get juz => 'जुज़';

  @override
  String get bookmarks => 'बुकमार्क';

  @override
  String get meccan => 'मक्की';

  @override
  String get medinan => 'मदनी';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आयतें',
      one: '$count आयत',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'जुज़ $number';
  }

  @override
  String hizbNumber(int number) {
    return 'हिज़्ब $number';
  }

  @override
  String pageNumber(int number) {
    return 'पृष्ठ $number';
  }

  @override
  String get noBookmarks => 'बुकमार्क करने के लिए पढ़ते समय आयत पर टैप करें।';

  @override
  String get addBookmark => 'बुकमार्क जोड़ें';

  @override
  String get removeBookmark => 'बुकमार्क हटाएँ';

  @override
  String get searchSettings => 'सेटिंग खोजें';

  @override
  String get location => 'जगह';

  @override
  String get useGps => 'मेरी मौजूदा जगह इस्तेमाल करें';

  @override
  String get locating => 'आपकी जगह खोजी जा रही है…';

  @override
  String get searchCity => 'शहर खोजें';

  @override
  String get coordinates => 'निर्देशांक';

  @override
  String get enterCoordinates => 'निर्देशांक डालें';

  @override
  String get useCoordinates => 'ये निर्देशांक इस्तेमाल करें';

  @override
  String get latitude => 'अक्षांश';

  @override
  String get longitude => 'देशांतर';

  @override
  String get timeZone => 'समय क्षेत्र';

  @override
  String get invalidCoordinates =>
      'अक्षांश −90 से 90 और देशांतर −180 से 180 के बीच होना चाहिए।';

  @override
  String get locationDenied =>
      'Ascend के लिए लोकेशन की अनुमति बंद है। अपना शहर खोजें या सेटिंग में अनुमति दें।';

  @override
  String get locationOff =>
      'इस फ़ोन पर लोकेशन बंद है। इसे चालू करें या अपना शहर खोजें।';

  @override
  String get locationFailed =>
      'आपकी जगह नहीं मिली। खुले में कोशिश करें या अपना शहर खोजें।';

  @override
  String get openSettings => 'सेटिंग खोलें';

  @override
  String get autoUpdateLocation => 'सफ़र में अपडेट करें';

  @override
  String get autoUpdateLocationHint =>
      'जब आप किसी और जगह Ascend खोलते हैं, वह पहले पूछता है।';

  @override
  String get checkMethod =>
      'आप दूसरे देश में हैं। सेटिंग में गणना की विधि जाँच लें।';

  @override
  String get calculation => 'नमाज़ के समय की विधि';

  @override
  String get method => 'विधि';

  @override
  String get ownAngles => 'अपने कोण';

  @override
  String get ownAnglesHint =>
      'सूरज क्षितिज से कितना नीचे है। आपकी मस्जिद अपने कोण बता सकती है।';

  @override
  String get fajrAngle => 'फ़ज्र का कोण';

  @override
  String get ishaAngle => 'इशा का कोण';

  @override
  String get madhab => 'अस्र का समय';

  @override
  String get madhabShafi => 'मानक (शाफ़ई, मालिकी, हंबली)';

  @override
  String get madhabHanafi => 'हनफ़ी (देर से)';

  @override
  String get highLatitude => 'छोटी रातों में फ़ज्र और इशा';

  @override
  String get automatic => 'अपने आप (सुझाया गया)';

  @override
  String get middleOfNight => 'रात के मध्य तक';

  @override
  String get seventhOfNight => 'रात के पहले और आख़िरी सातवें हिस्से में';

  @override
  String get twilightAngle => 'विधि के कोण के हिसाब से';

  @override
  String get useSuggested => 'मेरे देश की आम विधि इस्तेमाल करें';

  @override
  String get adjustments => 'समय में बदलाव (मिनट)';

  @override
  String get iqama => 'इक़ामत';

  @override
  String get iqamaHint =>
      'होम पेज पर हर नमाज़ के नीचे आपकी मस्जिद की इक़ामत दिखाता है, अज़ान से गिनकर। यह याद नहीं दिलाता।';

  @override
  String sermonAt(String time) {
    return 'ख़ुत्बा $time';
  }

  @override
  String get hasJumuah => 'शुक्रवार को जुमा';

  @override
  String get hasJumuahHint =>
      'शुक्रवार को ज़ुहर की जगह जुमा होता है, अपने रिमाइंडर के साथ। घर पर ज़ुहर पढ़ते हों तो इसे बंद करें।';

  @override
  String get sermonFixed => 'ख़ुत्बा तय समय पर';

  @override
  String get dhuhrFixed => 'ज़ुहर की इक़ामत तय समय पर';

  @override
  String get fixedTime => 'तय समय';

  @override
  String get fixedTimeHint =>
      'पहले और बाद के रिमाइंडर इसी से गिने जाते हैं। नमाज़ के समय वाला ज़ुहर शुरू होने पर ही आता है।';

  @override
  String get dhuhrFixedHint =>
      'जिन दिनों ज़ुहर इसके बाद शुरू होता है, यह इस्तेमाल नहीं होता।';

  @override
  String get off => 'बंद';

  @override
  String get display => 'भाषा और डिस्प्ले';

  @override
  String get language => 'भाषा';

  @override
  String get clockFormat => 'समय का फ़ॉर्मैट';

  @override
  String get use12Hour => '12 घंटे की घड़ी (AM/PM)';

  @override
  String get use24Hour => '24 घंटे की घड़ी';

  @override
  String get arabicDigits => 'अरबी-भारतीय अंक';

  @override
  String get firstWeekday => 'सप्ताह का पहला दिन';

  @override
  String get appearance => 'रूप-रंग';

  @override
  String get theme => 'थीम';

  @override
  String get themeSystem => 'फ़ोन जैसी';

  @override
  String get themeLight => 'हल्की';

  @override
  String get themeDark => 'गहरी';

  @override
  String get pureBlack => 'पूरा काला';

  @override
  String get pureBlackHint =>
      'गहरी थीम के लिए। OLED स्क्रीन पर बैटरी बचा सकता है।';

  @override
  String get dynamicColor => 'वॉलपेपर के रंग';

  @override
  String get dynamicColorHint =>
      'नीचे के मुख्य रंग की जगह आपके वॉलपेपर के रंग लेता है।';

  @override
  String get accentColor => 'मुख्य रंग';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get allowReminders => 'रिमाइंडर';

  @override
  String get persistentNotification => 'काउंटडाउन सूचना';

  @override
  String get persistentAndroidHint =>
      'अगली नमाज़ दिखाने वाली एक शांत सूचना जो बनी रहती है। हटाने पर, चालू रहने तक वापस आ जाती है।';

  @override
  String get persistentIosHint =>
      'iPhone स्थायी सूचना की अनुमति नहीं देता। Ascend इसकी जगह लाइव ऐक्टिविटी इस्तेमाल करता है। iOS इसे लगभग 8 घंटे बाद बंद कर देता है और Ascend खोलने पर यह लौटती है। विजेट हमेशा ताज़ा रहते हैं।';

  @override
  String get showPersistent => 'अगली नमाज़ दिखाएँ';

  @override
  String get showLiveActivity => 'लाइव ऐक्टिविटी दिखाएँ';

  @override
  String get showAllPrayers => 'फैलाने पर सभी नमाज़ें दिखाएँ';

  @override
  String get showOnLockScreen => 'लॉक स्क्रीन पर दिखाएँ';

  @override
  String get reminders => 'रिमाइंडर';

  @override
  String get defaultForAll => 'सभी नमाज़ें';

  @override
  String usesRuleOf(String name) {
    return '“$name” जैसा';
  }

  @override
  String useRuleOf(String name) {
    return '“$name” की सेटिंग इस्तेमाल करें';
  }

  @override
  String get enabled => 'याद दिलाएँ';

  @override
  String get atTime => 'नमाज़ के समय';

  @override
  String get delivery => 'सूचना देने का तरीका';

  @override
  String get deliverySilent => 'मौन';

  @override
  String get deliveryStandard => 'आवाज़';

  @override
  String get deliveryAdhan => 'पूरी अज़ान';

  @override
  String get adhanPlaceholderHint =>
      'आवाज़ में अपनी रिकॉर्डिंग चुनें। तब तक एक छोटी धुन बजती है।';

  @override
  String get quietHours => 'शांत समय';

  @override
  String get quietHoursHint =>
      'इन घंटों में रिमाइंडर बिना आवाज़ और कंपन के आते हैं, फ़ज्र भी अगर इनमें पड़े। अलार्म फिर भी बजते हैं।';

  @override
  String get from => 'शुरू';

  @override
  String get to => 'ख़त्म';

  @override
  String get silenceAdhan => 'अज़ान मौन करें';

  @override
  String get silenceAdhanHint =>
      'आपकी रिकॉर्डिंग नहीं बजती। रिमाइंडर बिना आवाज़ आता है।';

  @override
  String get alarmDefaultsHint => 'नए अलार्म इन्हीं से शुरू होते हैं।';

  @override
  String get volumeRamp => 'धीमी शुरुआत';

  @override
  String get morningEnds => 'सुबह की समाप्ति';

  @override
  String get eveningStarts => 'शाम की शुरुआत';

  @override
  String get eveningEnds => 'शाम की समाप्ति';

  @override
  String get counter => 'काउंटर';

  @override
  String get haptics => 'गिनते समय कंपन';

  @override
  String get dailyReset => 'हर दिन फिर से शुरू';

  @override
  String get dailyResetHint =>
      'सभी अज़कार की गिनती फ़ज्र पर मिट जाती है, और नमाज़ के बाद वालों की हर नमाज़ पर।';

  @override
  String get font => 'फ़ॉन्ट';

  @override
  String get keepAwake => 'पढ़ते समय स्क्रीन चालू रखें';

  @override
  String get hijriCalendar => 'हिजरी कैलेंडर';

  @override
  String get maghribRule =>
      'हिजरी दिन मग़रिब से शुरू होता है और तारीख़ तभी बदलती है।';

  @override
  String get calendarSystem => 'कैलेंडर';

  @override
  String get ummAlQura => 'उम्म अल-क़ुरा (सऊदी अरब)';

  @override
  String get tabular => 'निश्चित क्रम';

  @override
  String get dayAdjustment => 'दिनों में बदलाव';

  @override
  String get dayAdjustmentHint =>
      'अगर आपके यहाँ महीना किसी और दिन शुरू हुआ हो तो इस्तेमाल करें। रमज़ान, अय्याम-ए-बीज़ और हिजरी अलार्म भी साथ बदलते हैं।';

  @override
  String get reliability => 'अलार्म बजना पक्का करें';

  @override
  String get reliabilityAndroid =>
      'कुछ फ़ोन बिजली बचाने के लिए रिमाइंडर और अलार्म रोक लेते हैं। यहाँ सब कुछ की अनुमति दें ताकि वे समय पर आएँ।';

  @override
  String get reliabilityIos =>
      'iPhone 64 तक आगामी सूचनाएँ रखता है। Ascend खुलने पर और iOS की अनुमति मिलने पर इन्हें भरता है, इसलिए हर कुछ दिन में ऐप खोलें।';

  @override
  String get permissions => 'अनुमतियाँ';

  @override
  String get permissionNotifications => 'सूचनाएँ';

  @override
  String get permissionNotificationsWhy =>
      'इसके बिना कोई रिमाइंडर, काउंटडाउन या अलार्म स्क्रीन नहीं दिख सकती।';

  @override
  String get permissionExact => 'सटीक अलार्म';

  @override
  String get permissionExactWhy =>
      'इसके बिना रिमाइंडर और अलार्म देर से आ सकते हैं।';

  @override
  String get permissionFullScreen => 'पूरी स्क्रीन के अलार्म';

  @override
  String get permissionFullScreenWhy =>
      'बजता हुआ अलार्म लॉक स्क्रीन के ऊपर दिखाता है।';

  @override
  String get permissionSystemAlarms => 'सिस्टम अलार्म';

  @override
  String get permissionSystemAlarmsWhy =>
      'iOS 26 और बाद में अलार्म मौन मोड में भी बजते हैं। पुराने संस्करण बार-बार सूचना भेजते हैं।';

  @override
  String get battery => 'बिना रोक बैटरी';

  @override
  String get batteryWhy =>
      'बिजली बचाने के लिए फ़ोन को रिमाइंडर टालने से रोकता है।';

  @override
  String get backgroundRefresh => 'बैकग्राउंड रीफ़्रेश';

  @override
  String get backgroundRefreshWhy => 'ताकि iOS आगामी रिमाइंडर भर सके।';

  @override
  String makerSettings(String maker) {
    return '$maker की बैकग्राउंड सेटिंग';
  }

  @override
  String get makerSettingsWhy =>
      'यह फ़ोन बैकग्राउंड में ऐप रोक सकता है। Ascend को अपने आप शुरू होने दें।';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get allowed => 'अनुमति है';

  @override
  String get open => 'खोलें';

  @override
  String get rescheduleNow => 'सब कुछ फिर से सेट करें';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders रिमाइंडर और $alarms अलार्म सेट हैं';
  }

  @override
  String get diagnostics => 'आगे';

  @override
  String scheduledCount(int count) {
    return 'इस फ़ोन पर $count सेट हैं';
  }

  @override
  String get fastingToday => 'आज रोज़ा है?';

  @override
  String get yes => 'हाँ';

  @override
  String get no => 'नहीं';

  @override
  String get fasting => 'रोज़ा है';

  @override
  String get changeAnswer => 'जवाब बदलें';

  @override
  String get northShort => 'उ';

  @override
  String get preview => 'झलक';

  @override
  String get notificationTextHint =>
      'सूचनाओं का टेक्स्ट आपके फ़ोन के फ़ॉन्ट आकार के अनुसार होता है।';

  @override
  String get notificationIcon => 'सूचना का आइकन';

  @override
  String get iconMoon => 'आज रात का चाँद';

  @override
  String get iconPrayer => 'अगली नमाज़';

  @override
  String get iconSymbol => 'Ascend चिह्न';

  @override
  String get appIcon => 'ऐप आइकन';

  @override
  String get iconGraphite => 'ग्रेफ़ाइट';

  @override
  String get iconCobalt => 'कोबाल्ट';

  @override
  String get iconNavy => 'नेवी';

  @override
  String get iconWhite => 'सफ़ेद';

  @override
  String get iconBlack => 'काला';

  @override
  String get iconEmerald => 'पन्ना हरा';

  @override
  String get iconDome => 'गुंबद';

  @override
  String get iconCrescent => 'चाँद';

  @override
  String get iconGateway => 'द्वार';

  @override
  String get iconStar => 'तारा';

  @override
  String get appIconHint =>
      'ऐप से बाहर निकलने के थोड़ी देर बाद नया आइकन दिखता है।';

  @override
  String get notificationColor => 'सूचना का रंग';

  @override
  String get iftarCountdown => 'इफ़्तार का काउंटडाउन';

  @override
  String get iftarCountdownHint => 'रोज़े के दिनों में, फ़ज्र से मग़रिब तक।';

  @override
  String get showMoon => 'तारीख़ के साथ चाँद';

  @override
  String get reminderLook => 'रिमाइंडर में क्या दिखे';

  @override
  String get reminderCountdownHint =>
      'पहले आने वाले रिमाइंडर में, नमाज़ तक बचा समय।';

  @override
  String get popUp => 'स्क्रीन पर उभरे';

  @override
  String get popUpHint =>
      'बंद होने पर रिमाइंडर सीधे सूचना पैनल में जाते हैं। पूरी अज़ान और अलार्म हमेशा उभरते हैं ताकि आप उन्हें रोक सकें।';

  @override
  String get removeAfter => 'इतने समय बाद हटाएँ';

  @override
  String get keepUntilDismissed => 'हटाए जाने तक';

  @override
  String get colorAmber => 'अंबर';

  @override
  String get colorNeutral => 'सामान्य';

  @override
  String get tryNotification => 'सूचना आज़माएँ';

  @override
  String get notificationsBlocked =>
      'Ascend की सूचनाएँ बंद हैं। फ़ोन की सेटिंग में चालू करें।';

  @override
  String get phoneNotificationSettings => 'फ़ोन की सूचना सेटिंग';

  @override
  String get phoneNotificationSettingsHint =>
      'आपका फ़ोन भी हर तरह की सूचना को मौन कर या छिपा सकता है।';

  @override
  String get shownDetails => 'विजेट क्या दिखाते हैं';

  @override
  String get showHijriDate => 'हिजरी तारीख़';

  @override
  String get showCity => 'शहर';

  @override
  String get showSunrise => 'सूची में सूर्योदय शामिल करें';

  @override
  String get showCountdown => 'बचा हुआ समय';

  @override
  String get showPrayerList => 'सभी नमाज़ों का समय';

  @override
  String get showPrayerListHint => 'चौड़ा विजेट चाहिए, लगभग 4 कॉलम।';

  @override
  String get homeWidget => 'होम स्क्रीन विजेट';

  @override
  String get addWidget => 'होम स्क्रीन पर जोड़ें';

  @override
  String get addWidgetFailed =>
      'आपकी होम स्क्रीन यहाँ से नहीं जोड़ सकती। होम स्क्रीन को दबाकर रखें और विजेट चुनें।';

  @override
  String get background => 'पृष्ठभूमि';

  @override
  String get opacity => 'पृष्ठभूमि की अपारदर्शिता';

  @override
  String get askOnHome => 'पूछें कि मेरा रोज़ा है या नहीं';

  @override
  String get askOnHomeHint =>
      'योजना से बाहर के दिनों में होम पेज आपसे पूछता है। हाँ कहने पर वह इफ़्तार तक गिनता है।';

  @override
  String get fastingRemindersHint =>
      'ये आपकी योजना के दिनों में आते हैं। इफ़्तार वाले तब भी आते हैं जब आप होम पेज पर बताएँ कि आपका रोज़ा है।';

  @override
  String get suhoorReminder => 'सहरी ख़त्म होने से पहले';

  @override
  String get iftarReminder => 'इफ़्तार से पहले';

  @override
  String get iftarNowReminder => 'इफ़्तार के समय';

  @override
  String get fastingDays => 'रोज़ों की योजना';

  @override
  String get fastingDaysHint =>
      'इन दिनों Ascend आपको रोज़े से मानता है, जब तक आप होम स्क्रीन पर नहीं न कहें। ईद और तशरीक़ के दिन कभी शामिल नहीं होते।';

  @override
  String get fastMondayThursday => 'सोमवार और गुरुवार';

  @override
  String get fastWhiteDays => 'अय्याम-ए-बीज़';

  @override
  String get suhoor => 'सहरी';

  @override
  String get iftar => 'इफ़्तार';

  @override
  String suhoorEndsIn(String time) {
    return 'सहरी ख़त्म होने में $time';
  }

  @override
  String iftarIn(String time) {
    return 'इफ़्तार में $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'दिन ख़त्म होने में $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'रात ख़त्म होने में $time';
  }

  @override
  String get breakFast => 'इफ़्तार का समय हो गया';

  @override
  String get remindersOff =>
      'सूचना सेटिंग में रिमाइंडर बंद हैं, इसलिए ये नहीं आएँगे।';

  @override
  String get fastCompleted => 'रोज़ा पूरा हुआ';

  @override
  String get notFasting => 'रोज़ा नहीं';

  @override
  String get nextHolidays => 'अगले इस्लामी दिन';

  @override
  String get holidaysHint =>
      'तारीख़ें गणना से हैं। स्थानीय चाँद दिखने पर एक-दो दिन का फ़र्क़ हो सकता है।';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन बाद',
      one: 'कल',
      zero: 'आज',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'काउंटडाउन अगली नमाज़ पर जाता है';

  @override
  String get nothingScheduled => 'कुछ सेट नहीं है।';

  @override
  String get data => 'आपका डेटा';

  @override
  String get exportSettings => 'बैकअप लें';

  @override
  String get exportHint =>
      'आपका सब कुछ एक फ़ाइल में सेव करता है: सेटिंग, जगह, अलार्म, रोज़ों की योजना, बुकमार्क, पढ़ने की प्रगति, गिनती, आपकी जोड़ी आवाज़ें और ऐप आइकन।';

  @override
  String get exported => 'बैकअप सेव हुआ';

  @override
  String get importSettings => 'बैकअप बहाल करें';

  @override
  String get imported => 'बैकअप बहाल हुआ';

  @override
  String get importFailed =>
      'यह फ़ाइल बहाल नहीं की जा सकती। “बैकअप लें” से बनी फ़ाइल चुनें। अगर वह नए Ascend की है तो पहले ऐप अपडेट करें।';

  @override
  String get resetSettings => 'सेटिंग रीसेट करें';

  @override
  String get resetHint =>
      'आपकी रोज़े की योजना, समय के सुधार, रिमाइंडर और बाक़ी सारी सेटिंग मिटाता है। जगह, भाषा, अलार्म और बुकमार्क बने रहते हैं।';

  @override
  String get about => 'परिचय';

  @override
  String get support => 'विकास में सहयोग करें';

  @override
  String get supportHint => 'स्वैच्छिक योगदान · patreon.com खुलता है';

  @override
  String get supportMission =>
      'Ascend सबके लिए मुफ़्त है, बिना विज्ञापन और बिना खाते के। यदि यह आपके काम आता है, तो आप इसके विकास के खर्च में सहयोग कर सकते हैं।';

  @override
  String get supportFree =>
      'सभी सुविधाएँ मुफ़्त हैं। योगदान स्वैच्छिक है और इससे ऐप में कुछ अतिरिक्त नहीं खुलता।';

  @override
  String get openPatreon => 'Patreon खोलें';

  @override
  String get supportThanks => 'खुशी है कि आज यह काम आया';

  @override
  String get supportAsk =>
      'Ascend सबके लिए मुफ़्त है। चाहें तो इसे ऐसा ही बनाए रखने में मदद कर सकते हैं।';

  @override
  String get maybeLater => 'शायद बाद में';

  @override
  String get supportLater =>
      'हम दोबारा नहीं पूछेंगे। यह आपको सेटिंग में हमेशा मिलेगा।';

  @override
  String get version => 'संस्करण';

  @override
  String get licenses => 'लाइसेंस';

  @override
  String get credits => 'आभार';

  @override
  String get offlinePromise =>
      'Ascend पूरी तरह आपके फ़ोन पर चलता है। यह कभी इंटरनेट से नहीं जुड़ता।';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get privacyPolicyHint => 'अंग्रेज़ी में · ब्राउज़र में खुलती है';

  @override
  String get welcome => 'Ascend में आपका स्वागत है';

  @override
  String get whereAreYou => 'आप कहाँ हैं?';

  @override
  String get locationReason =>
      'नमाज़ का समय आपकी जगह पर निर्भर है। यह जानकारी इसी फ़ोन पर रहती है।';

  @override
  String get howCalculated => 'समय कैसे निकाला जाए?';

  @override
  String get methodReason =>
      'आपके क्षेत्र में यही विधि आम है। अपनी मस्जिद से मिलाएँ और ज़रूरत हो तो बदलें।';

  @override
  String get stayOnTime => 'समय पर रहें';

  @override
  String get permissionsReason =>
      'इसकी अनुमति दें ताकि रिमाइंडर और अलार्म देर से न आएँ। बाद में सेटिंग में बदल सकते हैं।';

  @override
  String get back => 'वापस';

  @override
  String get start => 'शुरू करें';

  @override
  String get channelReminders => 'रिमाइंडर';

  @override
  String get channelSilent => 'मौन रिमाइंडर';

  @override
  String get channelAdhan => 'पूरी अज़ान';

  @override
  String get repeatWeekly => 'साप्ताहिक';

  @override
  String get repeatInterval => 'हर कुछ दिन';

  @override
  String get repeatMonthly => 'मासिक';

  @override
  String get repeatDates => 'चुनी हुई तारीख़ें';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count हफ़्ते में',
      one: 'हर हफ़्ते',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count दिन में',
      one: 'हर दिन',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'कितनी बार';

  @override
  String get startingOn => 'शुरुआत';

  @override
  String monthlyOn(String days) {
    return 'हर महीने: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'हर हिजरी महीने: $days';
  }

  @override
  String get hijriMonths => 'हिजरी महीने इस्तेमाल करें';

  @override
  String get monthDayHint =>
      'जिन महीनों में चुना हुआ दिन नहीं है, वे छोड़ दिए जाते हैं।';

  @override
  String get addDate => 'तारीख़ जोड़ें';

  @override
  String get removeDate => 'यह तारीख़ हटाएँ';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count तारीख़ें',
      one: '$count तारीख़',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'हर दिन के लिए अलग समय';

  @override
  String get noUpcoming => 'कोई आगामी दिन नहीं। कम से कम एक चुनें।';

  @override
  String get clockTime => 'घड़ी का समय';

  @override
  String get ringAt => 'बजने का समय';

  @override
  String get duha => 'चाश्त';

  @override
  String get fajrEnded => 'फ़ज्र का समय ख़त्म हो गया';

  @override
  String get otherTimes => 'दूसरे समय';

  @override
  String get duhaHint =>
      'चाश्त सूर्योदय के लगभग 15 मिनट बाद शुरू होती है और सूरज के सबसे ऊँचे बिंदु से गुज़रने से लगभग 10 मिनट पहले ख़त्म होती है।';

  @override
  String get monochrome => 'एकरंगी';

  @override
  String get tasbeeh => 'ज़िक्र काउंटर';

  @override
  String get tasbeehHint => 'ज़िक्र गिनें, स्रोत के साथ';

  @override
  String get beforeSleep => 'सोने से पहले';

  @override
  String get goal => 'मेरा लक्ष्य';

  @override
  String get noGoal => 'कोई लक्ष्य नहीं';

  @override
  String get noNarratedCount =>
      'इसके लिए कोई संख्या वर्णित नहीं है, इसलिए लक्ष्य आपका अपना चुनाव है।';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दौर पूरे',
      one: '$count दौर पूरा',
      zero: 'अभी कोई दौर नहीं',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'आज: $count';
  }

  @override
  String get undoCount => 'एक वापस लें';

  @override
  String get moon => 'चाँद';

  @override
  String get moonNew => 'अमावस्या';

  @override
  String get moonWaxingCrescent => 'बढ़ता हिलाल';

  @override
  String get moonFirstQuarter => 'पहली चौथाई';

  @override
  String get moonWaxingGibbous => 'बढ़ता चाँद';

  @override
  String get moonFull => 'पूर्णिमा';

  @override
  String get moonWaningGibbous => 'घटता चाँद';

  @override
  String get moonLastQuarter => 'आख़िरी चौथाई';

  @override
  String get moonWaningCrescent => 'घटता हिलाल';

  @override
  String moonLit(String percent) {
    return '$percent रोशन';
  }

  @override
  String get nextPhases => 'अगली कलाएँ';

  @override
  String get moonHint =>
      'आपके समय क्षेत्र के लिए गणना। हिजरी महीना नए हिलाल से शुरू होता है, अमावस्या के एक या अधिक दिन बाद, इसलिए तारीख़ें थोड़ी अलग होती हैं।';

  @override
  String get chooseDhikr => 'दूसरा ज़िक्र चुनें';

  @override
  String get hapticStrength => 'कंपन की ताक़त';

  @override
  String get hapticMilestones => 'केवल गिनती पूरी होने पर';

  @override
  String get hapticMilestonesHint =>
      'हर गिनती पर नहीं, बल्कि वाक्य या दौर पूरा होने पर कंपन करता है।';

  @override
  String get hapticHint => 'मौन मोड में कंपन नहीं होता।';

  @override
  String get hapticUnsupported => 'यह डिवाइस कंपन नहीं कर सकता।';

  @override
  String resetToDefault(String label) {
    return '$label रीसेट करें';
  }

  @override
  String get motionAndProgress => 'ऐनिमेशन और प्रगति';

  @override
  String get animationSpeed => 'ऐनिमेशन की गति';

  @override
  String get progressThickness => 'प्रगति पट्टी की मोटाई';

  @override
  String get tapToTry => 'आज़माने के लिए संख्या पर टैप करें';

  @override
  String get alarmVolume => 'अलार्म की आवाज़';

  @override
  String get adhanVolume => 'आपकी अपनी आवाज़ों का वॉल्यूम';

  @override
  String get volumeHint => '100% यानी फ़ोन के अलार्म वॉल्यूम जितनी तेज़।';

  @override
  String get listen => 'सुनें';

  @override
  String get custom => 'अपना मान';

  @override
  String numberRange(String min, String max) {
    return '$min से $max तक';
  }

  @override
  String get arabicFont => 'अरबी फ़ॉन्ट';

  @override
  String get interfaceFont => 'ऐप का फ़ॉन्ट';

  @override
  String get phoneFont => 'फ़ोन का फ़ॉन्ट';

  @override
  String get defaultLabel => 'डिफ़ॉल्ट';

  @override
  String get fontSample => 'सबसे अच्छी बात अल्लाह का ज़िक्र है।';

  @override
  String get interfaceFontHint =>
      'मेन्यू, शीर्षक और अनुवाद के लिए। जिन फ़ॉन्ट में ये अक्षर नहीं हैं, वे फ़ोन का फ़ॉन्ट इस्तेमाल करते हैं।';

  @override
  String get quranFontHint =>
      'केवल वे फ़ॉन्ट दिखते हैं जिनमें उस्मानी लिपि के सभी चिह्न हैं।';

  @override
  String get minutesUnit => 'मिनट';

  @override
  String get hapticFollow => 'फ़ोन के टच कंपन के अनुसार';

  @override
  String get hapticFollowHint =>
      'फ़ोन की सेटिंग में टच कंपन बंद हो तो गिनते समय भी कंपन नहीं होता।';

  @override
  String get deliveryVibrate => 'केवल कंपन';

  @override
  String get vibration => 'कंपन';

  @override
  String get vibrationBrief => 'छोटा';

  @override
  String get vibrationNormal => 'सामान्य';

  @override
  String get vibrationLong => 'लंबा';

  @override
  String get vibrationPulsing => 'रुक-रुक कर';

  @override
  String get dnd => 'नमाज़ के दौरान ख़ामोशी';

  @override
  String get dndSwitch => 'नमाज़ के समय फ़ोन मौन करें';

  @override
  String get dndHint =>
      'हर नमाज़ पर परेशान न करें चालू करता है, फिर बंद कर देता है। आपने ख़ुद चालू किया हो तो चालू रहता है।';

  @override
  String get dndPrayers => 'नमाज़ें';

  @override
  String get dndStart => 'अज़ान के कितनी देर बाद';

  @override
  String get dndLength => 'कितनी देर';

  @override
  String dndFromAdhan(String length) {
    return 'अज़ान से, $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return 'अज़ान के $minutes बाद, $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'इक़ामत से, $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'ख़ुत्बे से, $length';
  }

  @override
  String get dndTarawih => 'तरावीह के साथ इशा की अवधि';

  @override
  String get dndTarawihHint => 'केवल रमज़ान में। बंद हो तो बाकी दिनों जितना।';

  @override
  String get dndTimesHint =>
      'इक़ामत का समय तय हो तो तभी शुरू होता है। किसी नमाज़ पर टैप करके उसे अपना समय दें।';

  @override
  String get dndAllows => 'फिर भी क्या आए';

  @override
  String get dndPriority => 'जो मेरा फ़ोन अनुमति दे';

  @override
  String get dndAlarmsOnly => 'केवल अलार्म';

  @override
  String get dndAllowsHint =>
      'फ़ोन की परेशान न करें सेटिंग में लोग और ऐप चुनें। इस दौरान Ascend के रिमाइंडर मौन रहते हैं।';

  @override
  String get permissionDnd => 'परेशान न करें की अनुमति';

  @override
  String get permissionDndWhy =>
      'ताकि Ascend परेशान न करें को चालू और बंद कर सके।';

  @override
  String get dndTurnsOn => 'परेशान न करें चालू होता है';

  @override
  String get dndTurnsOff => 'परेशान न करें बंद होता है';

  @override
  String get readingLayout => 'लेआउट';

  @override
  String get layoutFlowing => 'लगातार टेक्स्ट';

  @override
  String get pageColor => 'पृष्ठ का रंग';

  @override
  String get pageApp => 'ऐप जैसा';

  @override
  String get pageSepia => 'सेपिया';

  @override
  String get pageNight => 'गर्म गहरा';

  @override
  String get goTo => 'यहाँ जाएँ';

  @override
  String get page => 'पृष्ठ';

  @override
  String get textAndPage => 'टेक्स्ट और पृष्ठ';

  @override
  String get copyVerse => 'आयत कॉपी करें';

  @override
  String get copied => 'कॉपी हुआ';

  @override
  String get highLatitudeHint =>
      'छोटी रातों के लिए कोई दूसरा विकल्प मदद कर सकता है।';

  @override
  String get openCalculation => 'नमाज़ के समय की विधि खोलें';

  @override
  String hoursShort(int count) {
    return '$count घं';
  }

  @override
  String minutesShort(int count) {
    return '$count मि';
  }

  @override
  String secondsShort(int count) {
    return '$count से';
  }

  @override
  String get firstReading => 'मेरा पाठ';

  @override
  String get readings => 'पाठ';

  @override
  String get readingsHint =>
      'होम से क़ुरआन खोलने पर आपकी जगह याद रहती है और लक्ष्य में गिना जाता है। कोई सूरह, बुकमार्क या खोज परिणाम खोलने से कुछ नहीं बदलता।';

  @override
  String get newReading => 'नया पाठ';

  @override
  String get editReading => 'पाठ बदलें';

  @override
  String get readingName => 'नाम';

  @override
  String get readingNameHint => 'जैसे, याद करना';

  @override
  String get startsAt => 'यहाँ से शुरू';

  @override
  String get lastVerseRead => 'आख़िरी पढ़ी गई आयत';

  @override
  String get surah => 'सूरह';

  @override
  String get verse => 'आयत';

  @override
  String get deleteReading => 'पाठ हटाएँ';

  @override
  String get deleteReadingHint =>
      'इसकी जगह और प्रगति हटा दी जाएगी। आपका लक्ष्य और सिलसिला बना रहेगा।';

  @override
  String yourPlace(String place) {
    return 'आपकी जगह: $place';
  }

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get startReading => 'पढ़ना शुरू करें';

  @override
  String quartersOf(String juz) {
    return '$juz के चौथाई हिस्से';
  }

  @override
  String get bookmarkRemoved => 'बुकमार्क हटाया गया';

  @override
  String get accuracyHigh => 'ज़्यादा सटीक';

  @override
  String get accuracyMedium => 'मध्यम सटीक';

  @override
  String get accuracyLow => 'कम सटीक';

  @override
  String get accuracyUnknown => 'यह फ़ोन अपनी सटीकता नहीं बताता';

  @override
  String accuracyWithin(String degrees) {
    return 'लगभग $degrees° के भीतर';
  }

  @override
  String get calibrateHint =>
      'बेहतर होने तक फ़ोन को कुछ बार आठ के आकार में घुमाएँ।';

  @override
  String get magnetNearby =>
      'पास में शायद कुछ चुंबकीय है। धातु और स्पीकर से दूर हों और चुंबकीय कवर हटाएँ। फिर फ़ोन को आठ के आकार में घुमाएँ।';

  @override
  String get compassUnreliable => 'अभी कंपास पर भरोसा न करें।';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return '$duration में बजेगा';
  }

  @override
  String get vibrateOnlyHint =>
      'रिमाइंडर आवाज़ या अज़ान की जगह कंपन करते हैं। अलार्म फिर भी बजते हैं।';

  @override
  String get layoutVerses => 'आयतों की सूची';

  @override
  String get layoutAyah => 'एक-एक आयत';

  @override
  String get dailyGoal => 'रोज़ का लक्ष्य';

  @override
  String get dailyGoalHint =>
      'होम से क़ुरआन खोलकर पढ़ी गई आयतें गिनी जाती हैं, हर आयत दिन में एक बार। यह केवल आपको दिखता है।';

  @override
  String versesToday(String count, String goal) {
    return 'आज $goal में से $count आयतें';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'लगातार $count दिन',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'आज का लक्ष्य पूरा हुआ';

  @override
  String surahFinished(String surah) {
    return '$surah पूरी हुई';
  }

  @override
  String get quranFinished => 'आपने पूरा क़ुरआन पढ़ लिया';

  @override
  String get quranFinishedDetail => 'आपका अगला पाठ अब शुरू होता है।';

  @override
  String get toYourRight => 'आपके दाएँ';

  @override
  String get toYourLeft => 'आपके बाएँ';

  @override
  String get backToTop => 'ऊपर जाएँ';

  @override
  String get returnToVerse => 'लौटें';

  @override
  String get gregorian => 'ग्रेगोरियन';

  @override
  String get hijri => 'हिजरी';

  @override
  String get monthTitle => 'महीने का समय';

  @override
  String get downloadTimes => 'नमाज़ के समय डाउनलोड करें';

  @override
  String get ownPeriod => 'दूसरी अवधि';

  @override
  String get filePdf => 'प्रिंट के लिए PDF';

  @override
  String get fileCalendar => 'कैलेंडर ऐप';

  @override
  String get fileCalendarHint =>
      'हर नमाज़ को आपके कैलेंडर में जोड़ता है। यहाँ जगह या तरीका बदलने पर वे नहीं बदलतीं।';

  @override
  String get importHint =>
      'इस फ़ोन की सेटिंग, अलार्म, बुकमार्क और प्रगति को बदल देता है।';

  @override
  String get prayerTimes => 'नमाज़ का समय';

  @override
  String get saveAthkar => 'ये अज़कार सहेजें';

  @override
  String get saved => 'सेव किए हुए';

  @override
  String get share => 'शेयर करें';

  @override
  String get asImage => 'चित्र के रूप में साझा करें या सहेजें';

  @override
  String get imageSquare => 'वर्गाकार';

  @override
  String get imagePortrait => 'खड़ा';

  @override
  String get imageStory => 'स्टोरी';

  @override
  String get translation => 'अनुवाद';

  @override
  String get translationHint =>
      'अंग्रेज़ी में, क़ुरआन, अज़कार और काउंटर के अरबी पाठ के नीचे।';

  @override
  String get translationByTap =>
      'लगातार टेक्स्ट में पढ़ने के लिए आयत पर टैप करें।';

  @override
  String get transliteration => 'लिप्यंतरण';

  @override
  String get reward => 'फ़ज़ीलत';

  @override
  String get transliterationHint =>
      'अरबी का उच्चारण लातिन अक्षरों में: काउंटर और सुबह, शाम व नमाज़ के बाद के अज़कार के लिए।';

  @override
  String get belowArabic => 'अरबी पाठ के नीचे';

  @override
  String get sizeBelowArabic => 'अरबी पाठ के नीचे का आकार';

  @override
  String get rewardHint => 'हदीस में बताई गई फ़ज़ीलत, या उस पर एक टिप्पणी।';

  @override
  String get meaningAndTafsir => 'अर्थ और तफ़सीर';

  @override
  String get textColor => 'टेक्स्ट का रंग';

  @override
  String get alignLeft => 'बाएँ संरेखित करें';

  @override
  String get alignCenter => 'बीच में';

  @override
  String get alignRight => 'दाएँ संरेखित करें';

  @override
  String get fileFailed => 'यह नहीं हो सका। शायद फ़ोन भर गया है।';

  @override
  String get gradeSahih => 'सहीह (प्रामाणिक)';

  @override
  String get gradeHasan => 'हसन (अच्छी)';

  @override
  String get companionWords => 'एक सहाबी के शब्द';

  @override
  String get openSource => 'स्रोत ब्राउज़र में खोलें';

  @override
  String get noBrowser => 'इस फ़ोन का कोई ऐप यह लिंक नहीं खोल सकता।';

  @override
  String get narratedIn => 'कहाँ वर्णित है';

  @override
  String get suggestions => 'सुझाव';

  @override
  String get topicDaily => 'रोज़मर्रा';

  @override
  String get topicFood => 'खाना और रोज़ा';

  @override
  String get topicHajj => 'हज और क़ुर्बानी';

  @override
  String get topicHardship => 'चिंता और हिफ़ाज़त';

  @override
  String get topicIllness => 'बीमारी और मौत';

  @override
  String get topicPeople => 'लोग और महफ़िलें';

  @override
  String get topicPraise => 'माफ़ी और तारीफ़';

  @override
  String get topicPrayer => 'नमाज़ और मस्जिद';

  @override
  String get topicSleep => 'सोना और जागना';

  @override
  String get topicTravel => 'सफ़र';

  @override
  String get topicWeather => 'मौसम और नया चाँद';

  @override
  String get unsaveAthkar => 'सेव से हटाएँ';

  @override
  String untilNext(String prayer) {
    return '$prayer तक';
  }

  @override
  String get widgetNextHint => 'अगली नमाज़, उसका समय और कितना समय बाकी है।';

  @override
  String get widgetDay => 'आज की नमाज़ें';

  @override
  String get widgetDayHint =>
      'पाँचों नमाज़ों का समय, अगली नमाज़ अलग से दिखती है।';

  @override
  String get timesNeedUpdate => 'समय अपडेट करना होगा';

  @override
  String get tapToOpen => 'Ascend खोलने के लिए टैप करें';

  @override
  String get chooseCity => 'अपना शहर चुनें';

  @override
  String get deleteAlarm => 'अलार्म हटाएँ';

  @override
  String get sortAlarms => 'अलार्म क्रम में लगाएँ';

  @override
  String get sortNextRing => 'अगला बजने वाला';

  @override
  String get sortTimeOfDay => 'दिन का समय';

  @override
  String get sortName => 'नाम';

  @override
  String get sortAdded => 'जोड़ने की तारीख';

  @override
  String get soonestFirst => 'सबसे नज़दीकी पहले';

  @override
  String get latestFirst => 'सबसे देर वाला पहले';

  @override
  String get earliestFirst => 'सबसे जल्दी वाला पहले';

  @override
  String get nameUp => 'A से Z';

  @override
  String get nameDown => 'Z से A';

  @override
  String get oldestFirst => 'सबसे पुराना पहले';

  @override
  String get newestFirst => 'सबसे नया पहले';

  @override
  String get testAlarm => 'अलार्म जाँचें';

  @override
  String get testAlarmHint =>
      'ऊपर की ध्वनि और विकल्पों के साथ, आपके अलार्म की तरह ही एक बार बजता है। आपके अलार्म वैसे ही रहते हैं। लॉक स्क्रीन देखने के लिए फ़ोन लॉक करें।';

  @override
  String get testDelay => 'कितनी देर बाद बजे';

  @override
  String get startTest => 'जाँच शुरू करें';

  @override
  String get cancelTest => 'जाँच रद्द करें';

  @override
  String get alarmProblems => 'अलार्म को क्या रोक सकता है';

  @override
  String get noAlarmProblems => 'अलार्म को रोकने वाली कोई चीज़ नहीं मिली।';

  @override
  String get alarmVolumeLow => 'अलार्म की आवाज़ सबसे कम है';

  @override
  String get alarmVolumeLowWhy =>
      'हो सकता है अलार्म सुनाई न दे। इसे फ़ोन की ध्वनि सेटिंग में बढ़ाएँ।';

  @override
  String get alarmsSilenced => 'परेशान न करें अलार्म रोक रहा है';

  @override
  String get alarmsSilencedWhy =>
      'जब तक यह ऐसे चालू है, अलार्म चुप रहेंगे। इसकी सेटिंग में अलार्म की अनुमति दें।';

  @override
  String get alarmScreenBlocked => 'अलार्म की सूचनाएँ सीमित हैं';

  @override
  String get alarmScreenBlockedWhy => 'बजता अलार्म शायद लॉक स्क्रीन पर न दिखे।';

  @override
  String get sharedWithMorning => 'यह सुबह के अज़कार में भी गिना जाता है।';

  @override
  String get compassName => 'कंपास';

  @override
  String metersShort(String number) {
    return '$number मी॰';
  }

  @override
  String kilometersShort(String number) {
    return '$number कि॰मी॰';
  }

  @override
  String get qiblaTooClose => 'काबा के बहुत पास: इससे दिशा तय नहीं हो सकती।';

  @override
  String fastNext(String date) {
    return 'अगला रोज़ा: $date';
  }

  @override
  String get fastNone => 'कोई दिन तय नहीं';

  @override
  String get repeatYearly => 'सालाना';

  @override
  String get fastDawud => 'दाऊद का रोज़ा';

  @override
  String get fastDawudHint => 'एक दिन रोज़ा, अगले दिन नहीं';

  @override
  String get fastWhiteDaysHint => 'हिजरी महीने की 13, 14 और 15';

  @override
  String get fastShawwal => 'शव्वाल के छह दिन';

  @override
  String get fastShawwalHint =>
      '2 से 7 तारीख़ तक तय हैं। आप इन्हें नीचे बदल सकते हैं।';

  @override
  String get fastAshura => 'आशूरा और उससे एक दिन पहले';

  @override
  String get fastDayByDay => 'दिन-ब-दिन';

  @override
  String get fastDayByDayHint =>
      'आपकी योजना के दिन चिह्नित हैं। जोड़ने या हटाने के लिए दिन पर टैप करें।';

  @override
  String get fastUndoDays => 'अलग-अलग दिनों के बदलाव हटाएँ';

  @override
  String get fastFridayHint =>
      'शुक्रवार का रोज़ा उससे पहले या बाद के दिन के साथ रखा जाता है।';

  @override
  String get noFastingDay => 'इस दिन रोज़ा नहीं रखा जाता';

  @override
  String get fastBeforeRamadanHint =>
      'रमज़ान से एक-दो दिन पहले रोज़ा नहीं रखा जाता, सिवाय उसके जो आम तौर पर उस दिन रोज़ा रखता हो।';

  @override
  String get fastEveryDayHint =>
      'हर दिन रोज़ा रखना पसंद नहीं किया गया। सबसे अच्छा रोज़ा एक दिन छोड़कर एक दिन का है।';

  @override
  String get fastArafahHint => 'उनके लिए जो हज पर नहीं हैं';

  @override
  String get sunset => 'सूर्यास्त';

  @override
  String get sunHighest => 'सूरज सबसे ऊपर';

  @override
  String get afterFajrPrayer => 'फ़ज्र की नमाज़ के बाद';

  @override
  String get afterAsrPrayer => 'अस्र की नमाज़ के बाद';

  @override
  String get forbiddenTimes => 'नमाज़ के मना वक़्त';

  @override
  String noVoluntaryUntil(String time) {
    return '$time तक नफ़्ल नमाज़ नहीं';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return '$prayer के बाद $time तक नफ़्ल नहीं';
  }

  @override
  String get forbiddenTimesHint =>
      'यह नफ़्ल नमाज़ों के बारे में है। ज़्यादातर उलमा के अनुसार छूटी हुई फ़र्ज़ नमाज़ तब भी पढ़ी जाती है। किसी वजह वाली नमाज़ों पर, जैसे तहिय्यतुल मस्जिद, उनकी राय अलग है।';

  @override
  String get forbiddenMinutesHint =>
      'सूर्योदय, दोपहर और सूर्यास्त के मिनट अनुमानित हैं।';

  @override
  String get whichPrayersAllowed => 'कौन सी नमाज़ें जायज़ हैं?';

  @override
  String get isAllowed => 'जायज़';

  @override
  String get isNotAllowed => 'जायज़ नहीं';

  @override
  String get notAtThreeTimes => 'सूर्योदय, दोपहर और सूर्यास्त के समय नहीं';

  @override
  String get allFourSchools => 'चारों मसलक';

  @override
  String get schoolsButHanafi => 'मालिकी, शाफ़िई और हंबली मसलक';

  @override
  String get schoolHanafi => 'हनफ़ी मसलक';

  @override
  String get schoolsButShafii => 'हनफ़ी, मालिकी और हंबली मसलक';

  @override
  String get shafiiAndOthers =>
      'शाफ़िई मसलक, और इब्न तैमिया, इब्न अल-क़य्यिम, इब्न बाज़ और इब्न उसैमीन';

  @override
  String get todaysAsr => 'आज की अस्र, सूरज डूबते समय भी';

  @override
  String get todaysAsrNote =>
      'जो सूर्यास्त से पहले इसकी एक रकअत पा ले, उसने अस्र पा ली। इतनी देर न करें।';

  @override
  String get funeralAfterFajrAsr => 'फ़ज्र और अस्र के बाद जनाज़े की नमाज़';

  @override
  String get funeralNote =>
      'सूर्योदय, दोपहर और सूर्यास्त के समय मसलकों में मतभेद है।';

  @override
  String get missedPrayer => 'छूटी हुई फ़र्ज़ नमाज़';

  @override
  String get missedPrayerNote => 'जो नमाज़ भूल जाए, वह याद आते ही पढ़े।';

  @override
  String get prayerWithReason => 'किसी वजह वाली नफ़्ल नमाज़';

  @override
  String get prayerWithReasonNote =>
      'जैसे मस्जिद में दाख़िल होने पर दो रकअत, या ग्रहण की नमाज़।';

  @override
  String get otherVoluntary => 'कोई और नफ़्ल नमाज़';

  @override
  String get otherVoluntaryNote => 'इसे इन वक़्तों से पहले या बाद में पढ़ें।';

  @override
  String get forbiddenExceptions => 'अपवाद';

  @override
  String get middayMaliki =>
      'मालिकी मसलक में दोपहर मना वक़्त नहीं है। शाफ़िई मसलक में जुमे के दिन नहीं है।';

  @override
  String get meccaExceptions =>
      'मक्का में शाफ़िई मसलक हर वक़्त नमाज़ जायज़ कहता है। हंबली मसलक तवाफ़ के बाद की दो रकअत जायज़ कहता है।';

  @override
  String get whyForbidden => 'ये वक़्त क्यों?';

  @override
  String get whyForbiddenText =>
      'सूरज निकलते और डूबते समय उसे पूजने वाले उसे सजदा करते हैं। दोपहर को जहन्नम भड़काई जाती है। नबी ﷺ ने यही बताया।';

  @override
  String get forbiddenSummaryNote =>
      'कुवैती फ़िक़्ह विश्वकोश (खंड 7) और dorar.net के फ़िक़्ह विश्वकोश का छोटा सार। किसी आलिम ने यह पन्ना नहीं जाँचा। अपने मसलक पर चलें या किसी जानकार से पूछें।';

  @override
  String exportedWithout(String names) {
    return 'बैकअप सेव हुआ। बहुत बड़ी होने से शामिल नहीं: $names';
  }

  @override
  String get month => 'महीना';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint =>
      'जिन वर्षों में इस महीने में यह दिन नहीं होता, वे छोड़ दिए जाते हैं।';

  @override
  String get tryAgain => 'फिर कोशिश करें';

  @override
  String get settingsLostTitle => 'कुछ सेटिंग्स खराब हो गई थीं';

  @override
  String get settingsLostBody =>
      'उन्हें पढ़ा नहीं जा सका और वे डिफ़ॉल्ट पर लौट आई हैं। आपके अलार्म, बुकमार्क और पढ़ने की प्रगति नहीं बदली है। कृपया अपना शहर और रिमाइंडर जाँच लें।';

  @override
  String get damagedAlarms =>
      'कुछ सहेजे गए अलार्म खराब हैं और नहीं बजेंगे। उन्हें हटाकर फिर से लगाएँ।';

  @override
  String get deleteDamagedAlarms => 'खराब अलार्म हटाएँ';

  @override
  String get alarmsNotLoaded =>
      'आपके अलार्म लोड नहीं हो सके। Ascend को बंद करके फिर खोलें।';

  @override
  String get planFailed => 'रिमाइंडर और अलार्म अपडेट नहीं हो सके';

  @override
  String get planFailedHint =>
      'पहले से लगे हुए फिर भी बजेंगे। दोबारा कोशिश के लिए टैप करें।';

  @override
  String get errorLog => 'त्रुटि लॉग साझा करें';

  @override
  String get errorLogHint =>
      'समस्या ढूँढने में मदद करता है। जब तक आप साझा न करें, यह इसी फ़ोन पर रहता है।';

  @override
  String get startFailed => 'Ascend शुरू नहीं हो सका';

  @override
  String get startFailedHint =>
      'कुछ भी हटाया नहीं गया है। फिर कोशिश करें या फ़ोन रीस्टार्ट करें।';

  @override
  String get exportFailed => 'बैकअप सहेजा नहीं जा सका।';

  @override
  String get soundFailed =>
      'यह फ़ाइल जोड़ी नहीं जा सकी। कोई दूसरी ऑडियो फ़ाइल आज़माएँ।';

  @override
  String deleteSound(String name) {
    return '$name हटाएँ?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'इसका उपयोग करने वाले रिमाइंडर और अलार्म इसकी जगह “$sound” बजाएँगे।';
  }

  @override
  String get deleteLabel => 'हटाएँ';

  @override
  String get remindersAreOff => 'रिमाइंडर बंद हैं';

  @override
  String get turnOn => 'चालू करें';

  @override
  String get bellOneDay =>
      'सिर्फ़ इस दिन के लिए। इसके बाद फिर आपकी सेटिंग लागू होगी।';

  @override
  String get restore => 'बहाल करें';

  @override
  String backupFrom(String date) {
    return 'यह बैकअप $date का है।';
  }

  @override
  String get undoForDays => 'आप इसे 7 दिन तक यहाँ से वापस ला सकते हैं।';

  @override
  String get resetConfirm =>
      'आपकी रोज़े की योजना, समय के सुधार, इक़ामत के समय, रिमाइंडर, ऐप का रूप और बाकी सभी सेटिंग शुरुआती हाल पर लौट जाएँगी। आपकी जगह, भाषा, अलार्म, बुकमार्क, पढ़ने की प्रगति और गिनती बनी रहेंगी।';

  @override
  String get undoReplace => 'बहाली या रीसेट वापस लें';

  @override
  String backFrom(String date) {
    return 'सब कुछ वैसा हो जाएगा जैसा $date को था।';
  }

  @override
  String get undone => 'सब कुछ पहले जैसा हो गया';

  @override
  String get backupPrivate =>
      'जिसके पास यह फ़ाइल है, वह इसे पढ़ सकता है, आपकी जगह भी।';

  @override
  String get notSaved => 'बदलाव सहेजे नहीं गए';

  @override
  String get keepEditing => 'बदलना जारी रखें';

  @override
  String get notLoaded => 'यह लोड नहीं हो सका।';

  @override
  String get timeZoneUnknown => 'सूची में से समय क्षेत्र चुनें।';

  @override
  String get startAgainHint => 'इन अज़कार की सारी गिनती मिट जाएगी।';

  @override
  String get wrongAnswer => 'सही नहीं है। फिर कोशिश करें।';

  @override
  String get colorGreen => 'हरा';

  @override
  String get colorBlue => 'नीला';

  @override
  String get colorPurple => 'बैंगनी';

  @override
  String get colorRed => 'लाल';

  @override
  String get colorOrange => 'नारंगी';

  @override
  String get colorOlive => 'ज़ैतूनी';

  @override
  String get ownColor => 'अपना रंग';

  @override
  String get ownPicture => 'अपनी तस्वीर';

  @override
  String get pictureFailed => 'यह तस्वीर नहीं खुल सकी। कोई दूसरी आज़माएँ।';

  @override
  String get accentShades =>
      'ऐप इसी से अपने हल्के और गहरे रंग बनाता है, ताकि टेक्स्ट पढ़ना आसान रहे।';

  @override
  String get colorTeal => 'फ़िरोज़ी';

  @override
  String get colorPink => 'गुलाबी';

  @override
  String get colorYellow => 'पीला';

  @override
  String get colorBrown => 'भूरा';

  @override
  String compassOffBy(String degrees) {
    return 'दिशा केवल अनुमानित है: $degrees° तक ग़लत हो सकती है।';
  }

  @override
  String get qiblaAhead => 'क़िबला लगभग आपके सामने है।';

  @override
  String searchLimited(String count) {
    return 'सिर्फ़ पहली $count आयतें दिखाई गई हैं। कम नतीजों के लिए एक शब्द और जोड़ें।';
  }

  @override
  String get fastDaysUndone => 'अलग-अलग दिनों के बदलाव हटा दिए गए';

  @override
  String get settingsReset => 'सेटिंग शुरुआती हाल पर लौट गई';

  @override
  String get resetPage => 'यह पृष्ठ रीसेट करें';

  @override
  String get pageReset => 'यह पृष्ठ शुरुआती हाल पर लौट गया';

  @override
  String get remindersOnHint => 'नमाज़, अज़कार, रोज़े और दूसरे समय के लिए।';

  @override
  String get remindersOffHint =>
      'कोई रिमाइंडर नहीं आता। अलार्म फिर भी बजते हैं और काउंटडाउन बना रहता है।';

  @override
  String offsetBefore(String offset) {
    return '$offset पहले';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset बाद';
  }

  @override
  String get silentHint => 'बिना आवाज़ और कंपन के आता है।';

  @override
  String get soundHint =>
      'फ़ोन साइलेंट या परेशान न करें पर हो तो आवाज़ नहीं आती।';

  @override
  String get adhanHint =>
      'नमाज़ के समय आपकी पूरी रिकॉर्डिंग बजती है। इसे सूचना से रोका जा सकता है।';

  @override
  String get addAdhanHint =>
      'अज़ान सुनने के लिए आवाज़ में अपनी रिकॉर्डिंग जोड़ें।';

  @override
  String get ownSoundsHint =>
      'अज़ान और आपकी जोड़ी हुई दूसरी आवाज़ों के लिए। 100% यानी फ़ोन की रिंगटोन जितनी तेज़।';

  @override
  String get timeLeftHint => 'बंद होने पर केवल नमाज़ का समय दिखता है।';

  @override
  String get expandHint =>
      'इन्हें देखने के लिए सूचना पर नीचे की ओर स्वाइप करें।';

  @override
  String get removeAfterHint =>
      'पहले से आए रिमाइंडर समय होने पर भी हट जाते हैं।';

  @override
  String changeTo(String mode) {
    return 'बदलकर करें: $mode';
  }

  @override
  String get methodHint =>
      'इससे मुख्य रूप से फ़ज्र और इशा बदलते हैं। वही चुनें जो आपकी मस्जिद इस्तेमाल करती है।';

  @override
  String get madhabHint =>
      'अस्र कब शुरू होता है, इस पर मसलकों में फ़र्क़ है। हनफ़ी में यह देर से होता है।';

  @override
  String get shortNightsHint =>
      'भूमध्य रेखा से दूर की जगहों के लिए ज़रूरी, जहाँ गर्मियों में शायद पूरा अँधेरा न हो।';

  @override
  String get adjustmentsHint =>
      'ऐसी मस्जिद के लिए जो हमेशा कुछ मिनट पहले या बाद में हो। रिमाइंडर और अलार्म भी साथ बदलते हैं।';

  @override
  String get gpsHint => 'आपकी जगह इसी फ़ोन पर रहती है।';

  @override
  String get travelOnHint =>
      'जब आप किसी और जगह Ascend खोलते हैं, समय अपने आप बदल जाते हैं।';

  @override
  String get travelNeedsGps =>
      '“मेरी मौजूदा जगह इस्तेमाल करें” पर टैप करने के बाद काम करता है।';

  @override
  String zoneOf(String city) {
    return '$city का समय';
  }

  @override
  String get coordinatesHint =>
      'उन जगहों के लिए जो सूची में नहीं हैं। दक्षिण और पश्चिम ऋणात्मक होते हैं।';

  @override
  String get alarmDefaultsShared =>
      'वॉल्यूम और धीमी शुरुआत सभी अलार्म पर लागू होते हैं।';

  @override
  String get volumeRampHint =>
      'अलार्म पूरी आवाज़ से शुरू होने के बजाय इतने समय में तेज़ होता है।';

  @override
  String get challengeHint =>
      'आधी नींद में यह मुश्किल होता है। स्नूज़ के लिए इसकी ज़रूरत नहीं।';

  @override
  String get anchorHint => 'दिन-ब-दिन इस समय के साथ बदलता है।';

  @override
  String get labelHint => 'बजते समय दिखता है।';

  @override
  String get noSnoozeHint => 'अलार्म में स्नूज़ बटन नहीं होता।';

  @override
  String get snoozeLimitHint =>
      'जिस अलार्म को 10 मिनट तक कोई बंद न करे, वह ख़ुद स्नूज़ होता है, जब तक ये बार ख़त्म न हों।';

  @override
  String get hijriMonthsHint => 'आपकी हिजरी कैलेंडर सेटिंग के अनुसार चलता है।';

  @override
  String get widgetLook => 'दोनों विजेट का रूप-रंग';

  @override
  String opacityHint(String percent) {
    return '$percent पर आपका वॉलपेपर आर-पार दिखता है।';
  }

  @override
  String get morningEndsHint =>
      'होम पेज फ़ज्र से तब तक सुबह के अज़कार दिखाता है।';

  @override
  String get eveningHint => 'होम पेज इन समयों के बीच शाम के अज़कार दिखाता है।';

  @override
  String arrivesAfter(String prayer) {
    return '$prayer के बाद आता है।';
  }

  @override
  String get tapOpensAthkar => 'टैप करने पर अज़कार खुलते हैं।';

  @override
  String get athkarSoundHint =>
      'आवाज़ और कंपन सूचना सेटिंग की “सभी नमाज़ें” वाले होते हैं।';

  @override
  String get dailyResetOffHint =>
      'गिनती तब तक रहती है जब तक आप “फिर से शुरू करें” न चुनें। ज़िक्र काउंटर फिर भी फ़ज्र पर मिटता है।';

  @override
  String get counterSettings => 'काउंटर की सेटिंग';

  @override
  String get keepAwakeHint => 'बैटरी ज़्यादा ख़र्च होती है।';

  @override
  String get goToPageOrJuz => 'किसी पृष्ठ या जुज़ पर जाएँ';

  @override
  String get languageHint => 'ऐप, सूचनाओं और विजेट के लिए।';

  @override
  String showsTime(String time) {
    return '$time दिखाता है।';
  }

  @override
  String get firstWeekdayHint => 'कैलेंडर और दिनों की सूची के लिए।';

  @override
  String get thicknessHint => 'अज़कार और क़ुरआन की पट्टियों और छल्लों के लिए।';

  @override
  String get animationSpeedHint =>
      'ज़्यादा यानी तेज़। फ़ोन में गति कम करने का विकल्प चालू हो तो एनिमेशन नहीं होता।';

  @override
  String get calendarSystemHint => 'इनमें एक-दो दिन का फ़र्क़ हो सकता है।';

  @override
  String get rescheduleHint =>
      'अगर कुछ नहीं आया तो इसे आज़माएँ। आपकी सेटिंग वैसी ही रहती हैं।';

  @override
  String get nothingReplaced =>
      'कुछ नहीं बदला गया, क्योंकि वापस लौटने की प्रति सहेजी नहीं जा सकी। थोड़ी जगह ख़ाली करें और फिर कोशिश करें।';

  @override
  String get undoFailed => 'इसे वापस नहीं लाया जा सका।';

  @override
  String get qiblaNeedsPlace => 'क़िबला देखने के लिए अपनी जगह चुनें।';

  @override
  String get satellites => 'सैटेलाइट';

  @override
  String get satellitesSearching => 'खोज जारी';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return '$distance के भीतर · $inView में से $used उपयोग में';
  }

  @override
  String satellitesWithin(String distance) {
    return '$distance के भीतर। यह फ़ोन नहीं बताता कि वह कितने सैटेलाइट उपयोग करता है।';
  }

  @override
  String satellitesInView(String inView) {
    return 'दिखाई दे रहे: $inView। बाहर या खिड़की के पास सबसे अच्छा काम करता है।';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'पिछली स्थिति के बाद का समय: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'इनके बिना यहाँ क़िबला $degrees° तक हट सकता है।';
  }

  @override
  String get satellitesNotAllowed =>
      'सैटेलाइट के लिए अपनी सटीक लोकेशन की अनुमति दें। यह इसी फ़ोन पर रहती है।';

  @override
  String get satellitesOff =>
      'इस फ़ोन पर लोकेशन बंद है। चालू करने के लिए टैप करें।';

  @override
  String get satellitesUnavailable =>
      'यह फ़ोन सैटेलाइट नहीं पकड़ सकता। आपकी चुनी हुई जगह उपयोग होती है।';

  @override
  String get memorize => 'याद करें';

  @override
  String get memorizeIntro =>
      'कुछ आयतें याद करें, और भूलने से पहले Ascend उन्हें फिर सामने लाता है।';

  @override
  String get memorizeTeacher =>
      'Ascend आपको सुन नहीं सकता। उच्चारण किसी उस्ताद से सीखें।';

  @override
  String get memorizeChoose => 'चुनें कि क्या याद करना है';

  @override
  String get memorizeNone => 'किसी छोटी सूरह से शुरू करें';

  @override
  String ofVerses(String count, String total) {
    return '$total में से $count आयतें';
  }

  @override
  String get addVerses => 'आयतें जोड़ें';

  @override
  String get someVerses => 'आयतें';

  @override
  String get fromVerse => 'आयत से';

  @override
  String get toVerse => 'आयत तक';

  @override
  String get knowAlready => 'ये मुझे पहले से याद हैं';

  @override
  String knowAlreadyHint(int count) {
    return 'ये अगले $count दिनों में दोहराने के लिए आएँगी।';
  }

  @override
  String get memorizeFromHere => 'यहाँ से याद करें';

  @override
  String get alreadyOnList => 'ये आयतें पहले से आपकी सूची में हैं।';

  @override
  String versesAdded(String place) {
    return '$place आपकी सूची में है';
  }

  @override
  String get stopReviewing => 'दोहराना बंद करें';

  @override
  String stopReviewingAsk(String place) {
    return '$place को दोहराना बंद करें? इसकी प्रगति मिट जाएगी।';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place अब नहीं दोहराई जाएगी';
  }

  @override
  String get learnRead => 'आयत को कुछ बार पढ़ें, हो सके तो आवाज़ से।';

  @override
  String get learnEveryOther => 'हर दूसरा शब्द ढका है। पूरी आयत बोलें।';

  @override
  String get learnFirstWord => 'केवल पहला शब्द दिखता है।';

  @override
  String get learnMemory => 'अब याद से।';

  @override
  String get learnJoined => 'अब इससे पहले वाली आयत के साथ।';

  @override
  String get nextStep => 'आगे';

  @override
  String get again => 'फिर से';

  @override
  String get skip => 'छोड़ें';

  @override
  String get sayThenUncover => 'आयत बोलें, फिर उसे खोलें।';

  @override
  String get showNextWord => 'अगला शब्द दिखाएँ';

  @override
  String get showVerse => 'आयत दिखाएँ';

  @override
  String get howDidItGo => 'कैसा रहा?';

  @override
  String get neededHelp => 'मदद लगी';

  @override
  String get hesitated => 'रुक-रुक कर';

  @override
  String get knewIt => 'याद थी';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन में फिर आएगी',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'कल फिर आएगी';

  @override
  String verseOf(String count, String total) {
    return '$total में से आयत $count';
  }

  @override
  String get answersSaved => 'अब तक के आपके जवाब सहेजे गए हैं।';

  @override
  String get coveredWord => 'ढका शब्द';

  @override
  String coveredVerse(String verse) {
    return 'आयत $verse, ढकी हुई';
  }

  @override
  String get doneForToday => 'आज का पूरा हुआ';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आयतें दोहराईं',
      one: '$count आयत दोहराई',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आयतें याद कीं',
      one: '$count आयत याद की',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अगला: $place, $count दिन में',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'अगला: $place, कल';
  }

  @override
  String surahFirm(String surah) {
    return '$surah पक्की हुई';
  }

  @override
  String get close => 'बंद करें';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आयतें दोहराएँ',
      one: '$count आयत दोहराएँ',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नई आयतें याद करें',
      one: '$count नई आयत याद करें',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue =>
      'आज दोहराने को कुछ नहीं। आप कुछ नया याद कर सकते हैं।';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कल $count आयतें दोहरानी हैं।',
      one: 'कल $count आयत दोहरानी है।',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'लगभग $count मिनट',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'शुरू नहीं हुई';

  @override
  String get hifzLearning => 'याद हो रही है';

  @override
  String get hifzNeedsReview => 'दोहराने की ज़रूरत';

  @override
  String get hifzFirm => 'पक्की';

  @override
  String get hifzFirmMeaning => 'पक्की: हर आयत दो हफ़्ते आपको याद रही।';

  @override
  String get timePerDay => 'रोज़ का समय';

  @override
  String get timePerDayHint =>
      'जब दोहराने में यह समय पूरा हो जाए, तो नई आयतें रुकती हैं।';

  @override
  String reviewEvery(int count) {
    return 'सब कुछ कम से कम हर $count दिन में दोहराएँ';
  }

  @override
  String get helpedBefore => 'रेखांकित शब्दों में पहले मदद लगी थी।';

  @override
  String get hadithAscend =>
      'क़ुरआन वाले से कहा जाएगा: “पढ़ो और चढ़ते जाओ, और ठहर-ठहर कर पढ़ो जैसे तुम दुनिया में पढ़ते थे।”';

  @override
  String get hadithAscendSource => 'तिर्मिज़ी 2914';

  @override
  String get hadithConstant =>
      'अल्लाह को सबसे प्यारे अमल वे हैं जो सबसे पाबंदी से किए जाएँ, चाहे थोड़े हों।';

  @override
  String get hadithConstantSource => 'बुख़ारी 6464';

  @override
  String get hadithKeepGoing =>
      'क़ुरआन को बराबर दोहराते रहो। उसकी क़सम जिसके हाथ में मेरी जान है, यह ऊँटों के अपनी रस्सियों से छूटने से भी तेज़ निकल जाता है।';

  @override
  String get hadithKeepGoingSource => 'बुख़ारी 5033';

  @override
  String get zad => 'ज़ाद';

  @override
  String get zadLine => 'जो आप पढ़ते, याद करते और कहते हैं';

  @override
  String get zadMeaning =>
      'ज़ाद का अर्थ है सफ़र का सामान। क़ुरआन में है कि सबसे अच्छा सामान तक़वा है (अल-बक़रह 197)।';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आयतें पढ़ें',
      one: '$count आयत पढ़ें',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'ज़िक्र का एक दौर या आपके अज़कार';

  @override
  String get carryOn => 'जहाँ रुके थे, वहीं से आगे बढ़ें।';

  @override
  String progressOf(String count, String total) {
    return '$total में से $count';
  }

  @override
  String get yourSurahs => 'आपकी 114 सूरतें';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आयतें पढ़ीं',
      one: 'आयत पढ़ी',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आयतें याद',
      one: 'आयत याद',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'पिछले 5 हफ़्ते';

  @override
  String get restDayHint =>
      'हफ़्ते में एक दिन छूटने से आपके लगातार दिन नहीं टूटते।';

  @override
  String get showZad => 'ज़ाद दिखाएँ';

  @override
  String get zadHidden => 'हर जगह छिपा है। आपकी प्रगति बनी रहती है।';

  @override
  String get dhikrThird => 'ज़िक्र तीसरा क़दम';

  @override
  String stepsDoneToday(String done, String total) {
    return 'आज $total में से $done क़दम पूरे';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'होम पर दिखाएँ';

  @override
  String get showOnHomeHint => 'आज का पूरा होने पर यह पंक्ति हट जाती है।';

  @override
  String get pause => 'विराम';

  @override
  String get pauseHint =>
      'दोहराना रुका रहता है और कोई रिमाइंडर नहीं आता। आपके दिन बने रहते हैं।';

  @override
  String get pauseOpen => 'जब तक मैं जारी न रखूँ';

  @override
  String get pauseUntilDate => 'किसी तारीख तक';

  @override
  String get paused => 'विराम पर। आपके दिन जैसे हैं वैसे ही रहते हैं।';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'वापसी पर स्वागत है। आज $count आयतों से शुरुआत है।',
      one: 'वापसी पर स्वागत है। आज 1 आयत से शुरुआत है।',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'जब बंदा बीमार होता है या सफ़र करता है, तो उसके लिए वही लिखा जाता है जो वह घर पर और सेहत में किया करता था।';

  @override
  String get hadithAwaySource => 'बुख़ारी 2996';

  @override
  String get remindMe => 'मुझे याद दिलाएँ';

  @override
  String get remindAfterPrayer => 'किसी नमाज़ के बाद';

  @override
  String get remindAtTime => 'किसी तय समय पर';

  @override
  String get remindOnce =>
      'दिन में ज़्यादा से ज़्यादा एक बार, और पूरा कर लेने पर नहीं।';

  @override
  String get remindQuiet =>
      'यह आपके शांत समय में आता है, इसलिए कोई रिमाइंडर नहीं आएगा।';

  @override
  String dueForReview(String place) {
    return '$place दोहराने का समय है';
  }

  @override
  String readyToLearn(String place) {
    return '$place याद करने के लिए तैयार है';
  }

  @override
  String get narrated => 'रिवायत से';

  @override
  String get yourOwnGoal => 'आपका अपना लक्ष्य';

  @override
  String get challengeKahf => 'अल-कह्फ़ की दस आयतें';

  @override
  String get challengeKahfTask => 'पहली दस याद करें।';

  @override
  String get challengeBaqara => 'अल-बक़रा का आख़िर';

  @override
  String get challengeBaqaraTask => 'आख़िरी दो आयतें याद करें।';

  @override
  String get challengeMulk => 'अल-मुल्क';

  @override
  String get challengeMulkTask => 'इसकी 30 आयतें याद करें, रोज़ एक।';

  @override
  String get challengeJuzAmma => 'पारा अम्म';

  @override
  String get challengeJuzAmmaTask => 'इसकी 37 सूरतें इत्मीनान से याद करें।';

  @override
  String get challengeMonth => 'एक महीने में क़ुरआन';

  @override
  String get challengeMonthTask => 'रोज़ लगभग 20 पन्ने।';

  @override
  String get challengeRamadan => 'रमज़ान में क़ुरआन';

  @override
  String get challengeRamadanTask => 'इस महीने पूरा पढ़ें।';

  @override
  String get challengeSteady => 'थोड़ा मगर लगातार';

  @override
  String get challengeSteadyTask => '30 दिनों में एक-एक कदम।';

  @override
  String get challengeFirm => 'फिर से पक्का';

  @override
  String get challengeFirmTask => 'जिसे ज़रूरत है, वह सब दोहराएँ।';

  @override
  String get challengeMornings => 'सुबह का एक हफ़्ता';

  @override
  String get challengeMorningsTask => '7 दिन आपके सुबह के अज़कार।';

  @override
  String get challengeLengthHint =>
      'दिनों की संख्या एक सुझाव है। आप इसे बदल सकते हैं।';

  @override
  String get stopChallenge => 'चुनौती बंद करें';

  @override
  String challengeProgress(int done, int total) {
    return '$total में से $done';
  }

  @override
  String get challengeOver =>
      'दिन पूरे हो गए, और आपका किया हुआ बना रहता है। जारी रखें?';

  @override
  String get carryOnButton => 'जारी रखें';

  @override
  String get finishHere => 'यहीं समाप्त करें';

  @override
  String challengeComplete(String name) {
    return 'चुनौती पूरी हुई: $name';
  }

  @override
  String get inviteToChallenge => 'किसी को इस चुनौती में बुलाएँ';

  @override
  String inviteMessage(String name, String link) {
    return '$name, Ascend में: $link';
  }

  @override
  String get inviteHint => 'लिंक में सिर्फ़ चुनौती का नाम होता है।';

  @override
  String get unknownChallenge =>
      'यह चुनौती आपके Ascend में नहीं है। अपडेट से मदद मिल सकती है।';

  @override
  String get milestones => 'पड़ाव';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सूरतें ज़बानी',
      one: 'पहली सूरत ज़बानी',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'पारा अम्म ज़बानी';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पारे ज़बानी',
      one: '1 पारा ज़बानी',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'पूरा क़ुरआन ज़बानी';

  @override
  String get milestoneTeacher =>
      'इसे किसी ऐसे उस्ताद को सुनाएँ जो तस्दीक़ कर सके।';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपने पूरा क़ुरआन $count बार पढ़ा',
      one: 'आपने पूरा क़ुरआन पढ़ा',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'पहला आपकी पहली सूरत के साथ आता है।';

  @override
  String get hadithLastTwo =>
      'जो रात में सूरह अल-बक़रा की आख़िरी दो आयतें पढ़े, वे उसके लिए काफ़ी हैं।';

  @override
  String get hadithLastTwoSource => 'बुख़ारी 5009, मुस्लिम 807';

  @override
  String get hadithKahf =>
      'जो सूरह अल-कह्फ़ की शुरुआत की दस आयतें याद करे, वह दज्जाल से बचाया जाएगा।';

  @override
  String get hadithKahfSource => 'मुस्लिम 809';

  @override
  String get hadithMulk =>
      'क़ुरआन की तीस आयतों वाली एक सूरत ने एक आदमी के लिए सिफ़ारिश की, यहाँ तक कि उसे बख़्श दिया गया। वह सूरह अल-मुल्क है।';

  @override
  String get hadithMulkSource => 'तिर्मिज़ी 2891';

  @override
  String get hadithMonth =>
      'नबी ﷺ ने अब्दुल्लाह बिन अम्र से एक महीने में क़ुरआन पढ़ने को कहा। जब उन्होंने कहा कि वे इससे ज़्यादा कर सकते हैं, तो आपने सात दिन में पढ़ने को कहा, और उससे कम में नहीं।';

  @override
  String get hadithMonthSource => 'बुख़ारी 5054';

  @override
  String get hadithRamadan =>
      'जिब्रील रमज़ान की हर रात नबी ﷺ से मिलते और उनके साथ क़ुरआन का दौर करते थे।';

  @override
  String get hadithRamadanSource => 'बुख़ारी 1902, मुस्लिम 2308';

  @override
  String get challengeLength => 'अवधि';

  @override
  String get challengeRamadanLater => 'इसे रमज़ान में शुरू किया जा सकता है।';

  @override
  String get challengeNothingToReview =>
      'अभी किसी चीज़ को दोहराने की ज़रूरत नहीं।';

  @override
  String get editAlarm => 'अलार्म बदलें';

  @override
  String get wakeForFajr => 'फ़ज्र के लिए जागना चाहते हैं?';

  @override
  String get wakeForFajrReason =>
      'अलार्म तब तक बजता है जब तक आप उसे बंद न करें। होम पेज की घंटियाँ केवल सूचना भेजती हैं।';

  @override
  String get wakeForFajrHint => 'इसे बाद में “अलार्म” में बदल सकते हैं।';

  @override
  String get countAnywhere => 'गिनने के लिए कहीं भी टैप करें।';

  @override
  String get done => 'हो गया';

  @override
  String get showNames => 'नाम दिखाएँ';

  @override
  String get showStars => 'तारे दिखाएँ';

  @override
  String get on => 'चालू';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अज़कार',
      one: '$count ज़िक्र',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'ठीक समय पर';

  @override
  String get more => 'और';

  @override
  String get chooseDays => 'दिन चुनें';

  @override
  String get wholeMonth => 'पूरा महीना';

  @override
  String get firstTenDays => 'पहले 10 दिन';

  @override
  String get lastTenDays => 'आख़िरी 10 दिन';

  @override
  String firstTenDaysOf(String month) {
    return '$month के पहले 10 दिन';
  }

  @override
  String lastTenDaysOf(String month) {
    return '$month के आख़िरी 10 दिन';
  }

  @override
  String get arrangeHome => 'होम व्यवस्थित करें';

  @override
  String get arrangeHomeHint =>
      'होम के किसी कार्ड को दबाए रखकर उसे दूसरी जगह ले जाएँ।';

  @override
  String hideCard(String name) {
    return '$name छिपाएँ';
  }

  @override
  String get halfWidth => 'आधी चौड़ाई';

  @override
  String get fullWidth => 'पूरी चौड़ाई';

  @override
  String get hiddenCards => 'छिपे हुए कार्ड';
}

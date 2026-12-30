// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'নামাজ';

  @override
  String get navQuran => 'কুরআন';

  @override
  String get navAthkar => 'জিকির';

  @override
  String get navAlarms => 'অ্যালার্ম';

  @override
  String get navSettings => 'সেটিংস';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'ফজর';

  @override
  String get sunrise => 'সূর্যোদয়';

  @override
  String get dhuhr => 'যোহর';

  @override
  String get asr => 'আসর';

  @override
  String get maghrib => 'মাগরিব';

  @override
  String get isha => 'এশা';

  @override
  String get jumuah => 'জুমা';

  @override
  String get midnight => 'মধ্যরাত';

  @override
  String get lastThird => 'রাতের শেষ তৃতীয়াংশ';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count মিনিট',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ঘণ্টা',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count সেকেন্ড',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'পরবর্তী:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer $duration পর, $time';
  }

  @override
  String atTimeOf(String name) {
    return '$name-এর সময়';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$name-এর $offset আগে';
  }

  @override
  String afterTime(String offset, String name) {
    return '$name-এর $offset পরে';
  }

  @override
  String prayerNow(String prayer) {
    return '$prayer-এর সময় হয়েছে';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year হি.';
  }

  @override
  String get hijriMonth1 => 'মুহাররম';

  @override
  String get hijriMonth2 => 'সফর';

  @override
  String get hijriMonth3 => 'রবিউল আউয়াল';

  @override
  String get hijriMonth4 => 'রবিউস সানি';

  @override
  String get hijriMonth5 => 'জুমাদাল উলা';

  @override
  String get hijriMonth6 => 'জুমাদাস সানি';

  @override
  String get hijriMonth7 => 'রজব';

  @override
  String get hijriMonth8 => 'শাবান';

  @override
  String get hijriMonth9 => 'রমজান';

  @override
  String get hijriMonth10 => 'শাওয়াল';

  @override
  String get hijriMonth11 => 'জিলকদ';

  @override
  String get hijriMonth12 => 'জিলহজ';

  @override
  String get eventNewYear => 'ইসলামি নববর্ষ';

  @override
  String get eventAshura => 'আশুরার দিন';

  @override
  String get eventRamadan => 'রমজান শুরু';

  @override
  String get eventArafah => 'আরাফার দিন';

  @override
  String get eventEidFitr => 'ঈদুল ফিতর';

  @override
  String get eventEidAdha => 'ঈদুল আজহা';

  @override
  String get eventWhiteDay => 'আইয়ামে বীজ';

  @override
  String get today => 'আজ';

  @override
  String get day => 'দিন';

  @override
  String get previousDay => 'আগের দিন';

  @override
  String get nextDay => 'পরের দিন';

  @override
  String get previousMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String get monthTable => 'পুরো মাস দেখুন';

  @override
  String get wholeDay => 'পুরো দিন দেখুন';

  @override
  String get onlyPrayers => 'শুধু নামাজগুলো';

  @override
  String get otherTimesHint =>
      'সূর্যোদয়, চাশত, মধ্যরাত ও রাতের শেষ তৃতীয়াংশ, পুরো দিনের পৃষ্ঠায়।';

  @override
  String get allTimesInSky => 'আকাশে সব সময়';

  @override
  String get allTimesInSkyHint =>
      'হোমের উপরে সূর্যের পথে সূর্যোদয়, চাশত, মধ্যরাত ও শেষ তৃতীয়াংশ।';

  @override
  String get remindersStay => 'এগুলোর রিমাইন্ডার আসতে থাকবে';

  @override
  String get doneToday => 'আজকের পড়া শেষ';

  @override
  String get calendar => 'ক্যালেন্ডার';

  @override
  String get chooseLocation => 'অবস্থান বেছে নিন';

  @override
  String get locationNeeded => 'নামাজের সময় দেখতে আপনার অবস্থান বেছে নিন।';

  @override
  String get timesUnavailable =>
      'এই দিনের নামাজের সময় এখানে হিসাব করা যাচ্ছে না।';

  @override
  String untilTime(String time) {
    return '$time পর্যন্ত';
  }

  @override
  String iqamaAt(String time) {
    return 'ইকামত $time';
  }

  @override
  String movedTo(String place) {
    return 'মনে হচ্ছে আপনি $place-এ আছেন।';
  }

  @override
  String get update => 'এই জায়গা ব্যবহার করুন';

  @override
  String get qibla => 'কিবলা';

  @override
  String degreesFromNorth(int degrees) {
    return 'উত্তর থেকে $degrees°';
  }

  @override
  String get noCompass => 'এই ফোনে কম্পাস নেই। উত্তর থেকে কোণ ব্যবহার করুন।';

  @override
  String get facingQibla => 'আপনি কিবলামুখী।';

  @override
  String get compassHint => 'ফোনটি সমতলে ধরুন, ধাতু ও চুম্বক থেকে দূরে।';

  @override
  String get newAlarm => 'নতুন অ্যালার্ম';

  @override
  String get noAlarms =>
      'নামাজের সময় ধরে অ্যালার্ম দিন, যেমন ফজরের 30 মিনিট আগে। এটি প্রতিদিন নামাজের সময়ের সঙ্গে বদলায়।';

  @override
  String get alarmDeleted => 'অ্যালার্ম মুছে ফেলা হয়েছে';

  @override
  String get undo => 'ফিরিয়ে আনুন';

  @override
  String get once => 'একবার';

  @override
  String get everyDay => 'প্রতিদিন';

  @override
  String get ringsOnce => 'কোনো দিন বাছা হয়নি, তাই একবার বাজবে।';

  @override
  String nextRings(String date, String time) {
    return 'পরের বার বাজবে: $date, $time';
  }

  @override
  String get noNextRing => 'কখন বাজবে দেখতে আপনার অবস্থান বেছে নিন।';

  @override
  String get anchor => 'কখন';

  @override
  String get before => 'আগে';

  @override
  String get after => 'পরে';

  @override
  String get offset => 'কত সময়';

  @override
  String get repeat => 'পুনরাবৃত্তি';

  @override
  String get label => 'নাম';

  @override
  String get vibrate => 'কম্পন';

  @override
  String get snooze => 'স্নুজ';

  @override
  String get dismiss => 'বন্ধ করুন';

  @override
  String get stop => 'থামান';

  @override
  String get snoozeLength => 'স্নুজের সময়';

  @override
  String get snoozeLimit => 'কতবার স্নুজ';

  @override
  String get challenge => 'চ্যালেঞ্জ';

  @override
  String get challengeNone => 'বোতামে চাপুন';

  @override
  String get challengeShake => 'ফোন ঝাঁকান';

  @override
  String get challengeMath => 'অঙ্ক কষুন';

  @override
  String get challengeAndroidOnly =>
      'iPhone-এর অ্যালার্মে সব সময় সিস্টেমের থামান বোতাম থাকে, তাই এটি শুধু Android-এ কাজ করে।';

  @override
  String get shakeToDismiss => 'বন্ধ করতে ফোন ঝাঁকান';

  @override
  String get solveToDismiss => 'বন্ধ করতে এটি সমাধান করুন';

  @override
  String get missedAlarm => 'মিস হওয়া অ্যালার্ম';

  @override
  String get save => 'সেভ করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get choose => 'এই শব্দ ব্যবহার করুন';

  @override
  String get sound => 'শব্দ';

  @override
  String get soundChime => 'ঘণ্টা';

  @override
  String get soundSoft => 'মৃদু';

  @override
  String get soundDawn => 'ভোর';

  @override
  String get pickAudio => 'এই ডিভাইস থেকে অডিও যোগ করুন';

  @override
  String get iosSoundLimit =>
      'iPhone সর্বোচ্চ 30 সেকেন্ডের বিজ্ঞপ্তি শব্দ বাজায়।';

  @override
  String increase(String label) {
    return '$label বাড়ান';
  }

  @override
  String decrease(String label) {
    return '$label কমান';
  }

  @override
  String get morningAthkar => 'সকালের জিকির';

  @override
  String get eveningAthkar => 'সন্ধ্যার জিকির';

  @override
  String get afterPrayerAthkar => 'নামাজের পরের জিকির';

  @override
  String get athkarReminderBody => 'Ascend খুলে পড়তে ট্যাপ করুন।';

  @override
  String get searchAthkar => 'জিকির খুঁজুন';

  @override
  String get allAthkar => 'সব জিকির';

  @override
  String get timeForThis => 'এখন এগুলোর সময়';

  @override
  String get noResults => 'কিছু পাওয়া যায়নি';

  @override
  String get textSize => 'লেখার আকার';

  @override
  String get startAgain => 'আবার শুরু করুন';

  @override
  String get progress => 'অগ্রগতি';

  @override
  String get sessionDone => 'সব শেষ। আল্লাহ কবুল করুন।';

  @override
  String get countRepetition => 'একবার গুনুন';

  @override
  String get searchQuran => 'সূরা ও আয়াত খুঁজুন';

  @override
  String get surahs => 'সূরা';

  @override
  String get juz => 'পারা';

  @override
  String get bookmarks => 'বুকমার্ক';

  @override
  String get meccan => 'মাক্কি';

  @override
  String get medinan => 'মাদানি';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count আয়াত',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'পারা $number';
  }

  @override
  String hizbNumber(int number) {
    return 'হিজব $number';
  }

  @override
  String pageNumber(int number) {
    return 'পৃষ্ঠা $number';
  }

  @override
  String get noBookmarks => 'বুকমার্ক করতে পড়ার সময় কোনো আয়াতে ট্যাপ করুন।';

  @override
  String get addBookmark => 'বুকমার্ক যোগ করুন';

  @override
  String get removeBookmark => 'বুকমার্ক সরান';

  @override
  String get searchSettings => 'সেটিংসে খুঁজুন';

  @override
  String get location => 'অবস্থান';

  @override
  String get useGps => 'আমার অবস্থান ব্যবহার করুন';

  @override
  String get locating => 'আপনার অবস্থান খোঁজা হচ্ছে…';

  @override
  String get searchCity => 'শহর খুঁজুন';

  @override
  String get coordinates => 'স্থানাঙ্ক';

  @override
  String get enterCoordinates => 'স্থানাঙ্ক লিখুন';

  @override
  String get useCoordinates => 'এই স্থানাঙ্ক ব্যবহার করুন';

  @override
  String get latitude => 'অক্ষাংশ';

  @override
  String get longitude => 'দ্রাঘিমাংশ';

  @override
  String get timeZone => 'টাইম জোন';

  @override
  String get invalidCoordinates =>
      'অক্ষাংশ −90 থেকে 90 এবং দ্রাঘিমাংশ −180 থেকে 180-এর মধ্যে হতে হবে।';

  @override
  String get locationDenied =>
      'Ascend-এর অবস্থানের অনুমতি বন্ধ। আপনার শহর খুঁজুন বা সেটিংসে অনুমতি দিন।';

  @override
  String get locationOff =>
      'এই ফোনে লোকেশন বন্ধ। চালু করুন বা আপনার শহর খুঁজুন।';

  @override
  String get locationFailed =>
      'আপনার অবস্থান পাওয়া যায়নি। খোলা জায়গায় চেষ্টা করুন বা শহর খুঁজুন।';

  @override
  String get openSettings => 'সেটিংস খুলুন';

  @override
  String get autoUpdateLocation => 'ভ্রমণে আপডেট করুন';

  @override
  String get autoUpdateLocationHint =>
      'অন্য জায়গায় Ascend খুললে আগে জিজ্ঞেস করে।';

  @override
  String get checkMethod =>
      'আপনি অন্য দেশে এসেছেন। সেটিংসে হিসাবের পদ্ধতি দেখে নিন।';

  @override
  String get calculation => 'নামাজের সময়ের পদ্ধতি';

  @override
  String get method => 'পদ্ধতি';

  @override
  String get ownAngles => 'নিজস্ব কোণ';

  @override
  String get ownAnglesHint =>
      'সূর্য দিগন্তের কত নিচে। আপনার মসজিদ তাদের কোণ জানাতে পারে।';

  @override
  String get fajrAngle => 'ফজরের কোণ';

  @override
  String get ishaAngle => 'এশার কোণ';

  @override
  String get madhab => 'আসরের সময়';

  @override
  String get madhabShafi => 'সাধারণ (শাফেয়ি, মালিকি, হাম্বলি)';

  @override
  String get madhabHanafi => 'হানাফি (পরে)';

  @override
  String get highLatitude => 'ছোট রাতে ফজর ও এশা';

  @override
  String get automatic => 'স্বয়ংক্রিয় (প্রস্তাবিত)';

  @override
  String get middleOfNight => 'রাতের মধ্যভাগ পর্যন্ত';

  @override
  String get seventhOfNight => 'রাতের প্রথম ও শেষ এক-সপ্তমাংশের মধ্যে';

  @override
  String get twilightAngle => 'পদ্ধতির কোণ অনুযায়ী';

  @override
  String get useSuggested => 'আমার দেশের প্রচলিত পদ্ধতি ব্যবহার করুন';

  @override
  String get adjustments => 'সময় সমন্বয় (মিনিট)';

  @override
  String get iqama => 'ইকামত';

  @override
  String get iqamaHint =>
      'হোম পেজে প্রতিটি নামাজের নিচে আপনার মসজিদের ইকামত দেখায়, আজান থেকে গুনে। এটি মনে করিয়ে দেয় না।';

  @override
  String sermonAt(String time) {
    return 'খুতবা $time';
  }

  @override
  String get hasJumuah => 'শুক্রবারে জুমা';

  @override
  String get hasJumuahHint =>
      'শুক্রবার যোহরের জায়গায় জুমা থাকে, নিজের রিমাইন্ডারসহ। ঘরে যোহর পড়লে এটি বন্ধ করুন।';

  @override
  String get sermonFixed => 'খুতবা নির্দিষ্ট সময়ে';

  @override
  String get dhuhrFixed => 'যোহরের ইকামত নির্দিষ্ট সময়ে';

  @override
  String get fixedTime => 'নির্দিষ্ট সময়';

  @override
  String get fixedTimeHint =>
      'আগের ও পরের রিমাইন্ডার এখান থেকে গোনা হয়। নামাজের সময়ের রিমাইন্ডার যোহর শুরু হলেই আসে।';

  @override
  String get dhuhrFixedHint =>
      'যেদিন যোহর এর পরে শুরু হয়, সেদিন এটি ব্যবহার হয় না।';

  @override
  String get off => 'বন্ধ';

  @override
  String get display => 'ভাষা ও প্রদর্শন';

  @override
  String get language => 'ভাষা';

  @override
  String get clockFormat => 'সময়ের ফরম্যাট';

  @override
  String get use12Hour => '12 ঘণ্টার ঘড়ি (AM/PM)';

  @override
  String get use24Hour => '24 ঘণ্টার ঘড়ি';

  @override
  String get arabicDigits => 'আরবি-ভারতীয় সংখ্যা';

  @override
  String get firstWeekday => 'সপ্তাহের প্রথম দিন';

  @override
  String get appearance => 'চেহারা';

  @override
  String get theme => 'থিম';

  @override
  String get themeSystem => 'ফোনের মতো';

  @override
  String get themeLight => 'হালকা';

  @override
  String get themeDark => 'গাঢ়';

  @override
  String get pureBlack => 'পুরো কালো';

  @override
  String get pureBlackHint =>
      'গাঢ় থিমের জন্য। OLED পর্দায় ব্যাটারি বাঁচাতে পারে।';

  @override
  String get dynamicColor => 'ওয়ালপেপারের রং';

  @override
  String get dynamicColorHint =>
      'নিচের মূল রঙের বদলে আপনার ওয়ালপেপারের রং নেয়।';

  @override
  String get accentColor => 'মূল রং';

  @override
  String get notifications => 'বিজ্ঞপ্তি';

  @override
  String get allowReminders => 'রিমাইন্ডার';

  @override
  String get persistentNotification => 'কাউন্টডাউন বিজ্ঞপ্তি';

  @override
  String get persistentAndroidHint =>
      'পরের নামাজসহ একটি নীরব বিজ্ঞপ্তি যা থেকে যায়। সরিয়ে দিলেও এটি চালু থাকলে আবার ফিরে আসে।';

  @override
  String get persistentIosHint =>
      'iPhone স্থায়ী বিজ্ঞপ্তি দেয় না। Ascend এর বদলে লাইভ অ্যাক্টিভিটি ব্যবহার করে। iOS প্রায় 8 ঘণ্টা পর তা শেষ করে, Ascend খুললে ফিরে আসে। উইজেট সব সময় হালনাগাদ থাকে।';

  @override
  String get showPersistent => 'পরের নামাজ দেখান';

  @override
  String get showLiveActivity => 'লাইভ অ্যাক্টিভিটি দেখান';

  @override
  String get showAllPrayers => 'বড় করলে সব নামাজ দেখান';

  @override
  String get showOnLockScreen => 'লক স্ক্রিনে দেখান';

  @override
  String get reminders => 'রিমাইন্ডার';

  @override
  String get defaultForAll => 'সব নামাজ';

  @override
  String usesRuleOf(String name) {
    return '“$name”-এর মতো';
  }

  @override
  String useRuleOf(String name) {
    return '“$name”-এর সেটিংস ব্যবহার করুন';
  }

  @override
  String get enabled => 'মনে করিয়ে দিন';

  @override
  String get atTime => 'নামাজের সময়ে';

  @override
  String get delivery => 'যেভাবে জানায়';

  @override
  String get deliverySilent => 'নীরব';

  @override
  String get deliveryStandard => 'শব্দ';

  @override
  String get deliveryAdhan => 'পূর্ণ আজান';

  @override
  String get adhanPlaceholderHint =>
      'শব্দ অংশে আপনার রেকর্ডিং বেছে নিন। ততক্ষণ একটি ছোট সুর বাজে।';

  @override
  String get quietHours => 'নীরব সময়';

  @override
  String get quietHoursHint =>
      'এই সময়ে রিমাইন্ডার শব্দ ও কম্পন ছাড়া আসে, ফজর এর মধ্যে পড়লে সেটিও। অ্যালার্ম তবু বাজে।';

  @override
  String get from => 'শুরু';

  @override
  String get to => 'শেষ';

  @override
  String get silenceAdhan => 'আজান নীরব রাখুন';

  @override
  String get silenceAdhanHint =>
      'আপনার রেকর্ডিং বাজে না। রিমাইন্ডার শব্দ ছাড়া আসে।';

  @override
  String get alarmDefaultsHint => 'নতুন অ্যালার্ম এগুলো দিয়ে শুরু হয়।';

  @override
  String get volumeRamp => 'ধীরে শুরু';

  @override
  String get morningEnds => 'সকাল শেষ হয়';

  @override
  String get eveningStarts => 'সন্ধ্যা শুরু হয়';

  @override
  String get eveningEnds => 'সন্ধ্যা শেষ হয়';

  @override
  String get counter => 'কাউন্টার';

  @override
  String get haptics => 'গোনার সময় কম্পন';

  @override
  String get dailyReset => 'প্রতিদিন নতুন করে শুরু';

  @override
  String get dailyResetHint =>
      'সব জিকিরের গণনা ফজরে মুছে যায়, আর নামাজের পরের জিকিরের গণনা প্রতি নামাজে।';

  @override
  String get font => 'ফন্ট';

  @override
  String get keepAwake => 'পড়ার সময় স্ক্রিন চালু রাখুন';

  @override
  String get hijriCalendar => 'হিজরি ক্যালেন্ডার';

  @override
  String get maghribRule => 'হিজরি দিন মাগরিবে শুরু হয়, তখনই তারিখ বদলায়।';

  @override
  String get calendarSystem => 'ক্যালেন্ডার';

  @override
  String get ummAlQura => 'উম্মুল কুরা (সৌদি আরব)';

  @override
  String get tabular => 'নির্দিষ্ট ধারা';

  @override
  String get dayAdjustment => 'দিন সমন্বয়';

  @override
  String get dayAdjustmentHint =>
      'আপনার এলাকায় মাস অন্য দিনে শুরু হলে এটি ব্যবহার করুন। রমজান, আইয়ামে বীজ ও হিজরি অ্যালার্মও সরে যায়।';

  @override
  String get reliability => 'অ্যালার্ম বাজা নিশ্চিত করুন';

  @override
  String get reliabilityAndroid =>
      'কিছু ফোন চার্জ বাঁচাতে রিমাইন্ডার ও অ্যালার্ম আটকে রাখে। এগুলো সময়মতো আসতে এখানে সবকিছুর অনুমতি দিন।';

  @override
  String get reliabilityIos =>
      'iPhone সর্বোচ্চ 64টি আসন্ন বিজ্ঞপ্তি রাখে। Ascend খুললে ও iOS অনুমতি দিলে তা পূরণ হয়, তাই কয়েক দিন পরপর অ্যাপটি খুলুন।';

  @override
  String get permissions => 'অনুমতি';

  @override
  String get permissionNotifications => 'বিজ্ঞপ্তি';

  @override
  String get permissionNotificationsWhy =>
      'এটি ছাড়া রিমাইন্ডার, কাউন্টডাউন বা অ্যালার্মের পর্দা দেখা যাবে না।';

  @override
  String get permissionExact => 'নির্ভুল অ্যালার্ম';

  @override
  String get permissionExactWhy =>
      'এটি ছাড়া রিমাইন্ডার ও অ্যালার্ম দেরিতে আসতে পারে।';

  @override
  String get permissionFullScreen => 'পুরো স্ক্রিনের অ্যালার্ম';

  @override
  String get permissionFullScreenWhy =>
      'বাজতে থাকা অ্যালার্ম লক স্ক্রিনের ওপর দেখায়।';

  @override
  String get permissionSystemAlarms => 'সিস্টেম অ্যালার্ম';

  @override
  String get permissionSystemAlarmsWhy =>
      'iOS 26 ও পরের সংস্করণে নীরব মোডেও অ্যালার্ম বাজে। আগের সংস্করণ বারবার সতর্কতা পাঠায়।';

  @override
  String get battery => 'সীমাহীন ব্যাটারি';

  @override
  String get batteryWhy => 'শক্তি বাঁচাতে ফোন যেন রিমাইন্ডার দেরি না করায়।';

  @override
  String get backgroundRefresh => 'ব্যাকগ্রাউন্ড রিফ্রেশ';

  @override
  String get backgroundRefreshWhy =>
      'যাতে iOS আসন্ন রিমাইন্ডার পূরণ করতে পারে।';

  @override
  String makerSettings(String maker) {
    return '$maker-এর ব্যাকগ্রাউন্ড সেটিংস';
  }

  @override
  String get makerSettingsWhy =>
      'এই ফোন ব্যাকগ্রাউন্ডে অ্যাপ থামাতে পারে। Ascend-কে নিজে থেকে চালু হতে দিন।';

  @override
  String get allow => 'অনুমতি দিন';

  @override
  String get allowed => 'অনুমতি আছে';

  @override
  String get open => 'খুলুন';

  @override
  String get rescheduleNow => 'সব আবার সেট করুন';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$remindersটি রিমাইন্ডার ও $alarmsটি অ্যালার্ম সেট আছে';
  }

  @override
  String get diagnostics => 'এরপর';

  @override
  String scheduledCount(int count) {
    return 'এই ফোনে $countটি সেট আছে';
  }

  @override
  String get fastingToday => 'আজ রোজা আছেন?';

  @override
  String get yes => 'হ্যাঁ';

  @override
  String get no => 'না';

  @override
  String get fasting => 'রোজা আছি';

  @override
  String get changeAnswer => 'উত্তর বদলান';

  @override
  String get northShort => 'উ';

  @override
  String get preview => 'প্রিভিউ';

  @override
  String get notificationTextHint =>
      'বিজ্ঞপ্তির লেখা আপনার ফোনের ফন্টের আকার অনুসরণ করে।';

  @override
  String get notificationIcon => 'বিজ্ঞপ্তির আইকন';

  @override
  String get iconMoon => 'আজ রাতের চাঁদ';

  @override
  String get iconPrayer => 'পরের নামাজ';

  @override
  String get iconSymbol => 'Ascend প্রতীক';

  @override
  String get appIcon => 'অ্যাপ আইকন';

  @override
  String get iconGraphite => 'গ্রাফাইট';

  @override
  String get iconCobalt => 'কোবাল্ট';

  @override
  String get iconNavy => 'নেভি';

  @override
  String get iconWhite => 'সাদা';

  @override
  String get iconBlack => 'কালো';

  @override
  String get iconEmerald => 'পান্না সবুজ';

  @override
  String get iconDome => 'গম্বুজ';

  @override
  String get iconCrescent => 'চাঁদ';

  @override
  String get iconGateway => 'তোরণ';

  @override
  String get iconStar => 'তারা';

  @override
  String get appIconHint =>
      'অ্যাপ থেকে বের হওয়ার কিছুক্ষণ পর নতুন আইকন দেখা যায়।';

  @override
  String get notificationColor => 'বিজ্ঞপ্তির রং';

  @override
  String get iftarCountdown => 'ইফতারের কাউন্টডাউন';

  @override
  String get iftarCountdownHint => 'রোজার দিনে, ফজর থেকে মাগরিব পর্যন্ত।';

  @override
  String get showMoon => 'তারিখের পাশে চাঁদ';

  @override
  String get reminderLook => 'রিমাইন্ডারে যা দেখাবে';

  @override
  String get reminderCountdownHint =>
      'আগাম রিমাইন্ডারে, নামাজ পর্যন্ত বাকি সময়।';

  @override
  String get popUp => 'স্ক্রিনে ভেসে উঠুক';

  @override
  String get popUpHint =>
      'বন্ধ থাকলে রিমাইন্ডার সরাসরি বিজ্ঞপ্তি প্যানেলে যায়। পূর্ণ আজান ও অ্যালার্ম সব সময় ভেসে ওঠে, যাতে থামানো যায়।';

  @override
  String get removeAfter => 'সরিয়ে দিন এতক্ষণ পরে';

  @override
  String get keepUntilDismissed => 'না সরানো পর্যন্ত';

  @override
  String get colorAmber => 'অ্যাম্বার';

  @override
  String get colorNeutral => 'নিরপেক্ষ';

  @override
  String get tryNotification => 'একটি বিজ্ঞপ্তি দেখুন';

  @override
  String get notificationsBlocked =>
      'Ascend-এর বিজ্ঞপ্তি বন্ধ। ফোনের সেটিংসে চালু করুন।';

  @override
  String get phoneNotificationSettings => 'ফোনের বিজ্ঞপ্তি সেটিংস';

  @override
  String get phoneNotificationSettingsHint =>
      'আপনার ফোনও প্রতিটি ধরনের নোটিফিকেশন নীরব বা আড়াল করতে পারে।';

  @override
  String get shownDetails => 'উইজেটে যা দেখা যায়';

  @override
  String get showHijriDate => 'হিজরি তারিখ';

  @override
  String get showCity => 'শহর';

  @override
  String get showSunrise => 'তালিকায় সূর্যোদয় রাখুন';

  @override
  String get showCountdown => 'বাকি সময়';

  @override
  String get showPrayerList => 'সব নামাজের সময়';

  @override
  String get showPrayerListHint => 'চওড়া উইজেট লাগবে, প্রায় 4 কলাম।';

  @override
  String get homeWidget => 'হোম স্ক্রিন উইজেট';

  @override
  String get addWidget => 'হোম স্ক্রিনে যোগ করুন';

  @override
  String get addWidgetFailed =>
      'আপনার হোম স্ক্রিন এখান থেকে যোগ করতে পারে না। হোম স্ক্রিন চেপে ধরে উইজেট বেছে নিন।';

  @override
  String get background => 'পটভূমি';

  @override
  String get opacity => 'পটভূমির অস্বচ্ছতা';

  @override
  String get askOnHome => 'রোজা রেখেছি কি না জিজ্ঞেস করুন';

  @override
  String get askOnHomeHint =>
      'পরিকল্পনার বাইরের দিনে হোম পেজ জিজ্ঞেস করে। হ্যাঁ বললে ইফতার পর্যন্ত কাউন্টডাউন চলে।';

  @override
  String get fastingRemindersHint =>
      'এগুলো আপনার পরিকল্পনার দিনে আসে। হোম পেজে রোজা রেখেছেন জানালে ইফতারের রিমাইন্ডারও আসে।';

  @override
  String get suhoorReminder => 'সাহরি শেষের আগে';

  @override
  String get iftarReminder => 'ইফতারের আগে';

  @override
  String get iftarNowReminder => 'ইফতারের সময়';

  @override
  String get fastingDays => 'রোজার পরিকল্পনা';

  @override
  String get fastingDaysHint =>
      'এসব দিনে Ascend আপনাকে রোজাদার ধরে নেয়, যদি না হোম স্ক্রিনে না বলেন। ঈদ ও তাশরিকের দিন কখনো ধরা হয় না।';

  @override
  String get fastMondayThursday => 'সোম ও বৃহস্পতিবার';

  @override
  String get fastWhiteDays => 'আইয়ামে বীজ';

  @override
  String get suhoor => 'সাহরি';

  @override
  String get iftar => 'ইফতার';

  @override
  String suhoorEndsIn(String time) {
    return 'সাহরি শেষ হতে $time';
  }

  @override
  String iftarIn(String time) {
    return 'ইফতারের বাকি $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'দিন শেষ হতে বাকি $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'রাত শেষ হতে বাকি $time';
  }

  @override
  String get breakFast => 'ইফতারের সময় হয়েছে';

  @override
  String get remindersOff =>
      'নোটিফিকেশন সেটিংসে রিমাইন্ডার বন্ধ, তাই এগুলো আসবে না।';

  @override
  String get fastCompleted => 'রোজা সম্পূর্ণ';

  @override
  String get notFasting => 'রোজা নেই';

  @override
  String get nextHolidays => 'পরবর্তী বিশেষ দিন';

  @override
  String get holidaysHint =>
      'তারিখগুলো হিসাব করা। স্থানীয় চাঁদ দেখায় এক-দুই দিন কমবেশি হতে পারে।';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days দিন পর',
      one: 'আগামীকাল',
      zero: 'আজ',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'কাউন্টডাউন পরের নামাজে যায়';

  @override
  String get nothingScheduled => 'কিছুই সেট নেই।';

  @override
  String get data => 'আপনার তথ্য';

  @override
  String get exportSettings => 'ব্যাকআপ নিন';

  @override
  String get exportHint =>
      'আপনার সবকিছু একটি ফাইলে সেভ করে: সেটিংস, অবস্থান, অ্যালার্ম, রোজার পরিকল্পনা, বুকমার্ক, পড়ার অগ্রগতি, গণনা, আপনার যোগ করা শব্দ ও অ্যাপের আইকন।';

  @override
  String get exported => 'ব্যাকআপ সেভ হয়েছে';

  @override
  String get importSettings => 'ব্যাকআপ ফিরিয়ে আনুন';

  @override
  String get imported => 'ব্যাকআপ ফিরিয়ে আনা হয়েছে';

  @override
  String get importFailed =>
      'এই ফাইল ফিরিয়ে আনা যাবে না। “ব্যাকআপ নিন” দিয়ে তৈরি একটি ফাইল বেছে নিন। এটি নতুন Ascend-এর হলে আগে অ্যাপ আপডেট করুন।';

  @override
  String get resetSettings => 'সেটিংস রিসেট করুন';

  @override
  String get resetHint =>
      'আপনার রোজার পরিকল্পনা, সময়ের সংশোধন, রিমাইন্ডার ও বাকি সব সেটিংস মুছে দেয়। অবস্থান, ভাষা, অ্যালার্ম ও বুকমার্ক থাকে।';

  @override
  String get about => 'পরিচিতি';

  @override
  String get support => 'উন্নয়নে সহায়তা করুন';

  @override
  String get supportHint => 'স্বেচ্ছায় অবদান · patreon.com খোলে';

  @override
  String get supportMission =>
      'Ascend সবার জন্য বিনামূল্যে, বিজ্ঞাপন ও অ্যাকাউন্ট ছাড়া। এটি আপনার কাজে লাগলে এর উন্নয়নের খরচে সহায়তা করতে পারেন।';

  @override
  String get supportFree =>
      'সব সুবিধা বিনামূল্যে। অবদান সম্পূর্ণ স্বেচ্ছায়, এতে অ্যাপে বাড়তি কিছু খোলে না।';

  @override
  String get openPatreon => 'Patreon খুলুন';

  @override
  String get supportThanks => 'আজ এটি কাজে লেগেছে জেনে ভালো লাগল';

  @override
  String get supportAsk =>
      'Ascend সবার জন্য বিনামূল্যে। চাইলে এটিকে এভাবেই রাখতে সাহায্য করতে পারেন।';

  @override
  String get maybeLater => 'হয়তো পরে';

  @override
  String get supportLater => 'আর জিজ্ঞেস করা হবে না। সেটিংসে এটি সবসময় পাবেন।';

  @override
  String get version => 'সংস্করণ';

  @override
  String get licenses => 'লাইসেন্স';

  @override
  String get credits => 'কৃতজ্ঞতা';

  @override
  String get offlinePromise =>
      'Ascend পুরোপুরি আপনার ফোনেই চলে। এটি কখনো ইন্টারনেটে যুক্ত হয় না।';

  @override
  String get privacyPolicy => 'গোপনীয়তা নীতি';

  @override
  String get privacyPolicyHint => 'ইংরেজিতে · ব্রাউজারে খোলে';

  @override
  String get welcome => 'Ascend-এ স্বাগতম';

  @override
  String get whereAreYou => 'আপনি কোথায় আছেন?';

  @override
  String get locationReason =>
      'নামাজের সময় আপনার অবস্থানের ওপর নির্ভর করে। এই তথ্য ফোনেই থাকে।';

  @override
  String get howCalculated => 'সময় কীভাবে হিসাব হবে?';

  @override
  String get methodReason =>
      'আপনার অঞ্চলে এই পদ্ধতিই প্রচলিত। আপনার মসজিদের সঙ্গে মিলিয়ে দেখুন, দরকার হলে বদলান।';

  @override
  String get stayOnTime => 'সময়মতো থাকুন';

  @override
  String get permissionsReason =>
      'রিমাইন্ডার ও অ্যালার্ম যেন দেরি না করে, সে জন্য অনুমতি দিন। পরে সেটিংসে বদলানো যাবে।';

  @override
  String get back => 'পেছনে';

  @override
  String get start => 'শুরু করুন';

  @override
  String get channelReminders => 'রিমাইন্ডার';

  @override
  String get channelSilent => 'নীরব রিমাইন্ডার';

  @override
  String get channelAdhan => 'পূর্ণ আজান';

  @override
  String get repeatWeekly => 'সাপ্তাহিক';

  @override
  String get repeatInterval => 'কয়েক দিন পরপর';

  @override
  String get repeatMonthly => 'মাসিক';

  @override
  String get repeatDates => 'বাছাই করা তারিখ';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'প্রতি $count সপ্তাহে',
      one: 'প্রতি সপ্তাহে',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'প্রতি $count দিনে',
      one: 'প্রতিদিন',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'কত ঘন ঘন';

  @override
  String get startingOn => 'শুরু';

  @override
  String monthlyOn(String days) {
    return 'প্রতি মাসে: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'প্রতি হিজরি মাসে: $days';
  }

  @override
  String get hijriMonths => 'হিজরি মাস ব্যবহার করুন';

  @override
  String get monthDayHint => 'যে মাসে বাছাই করা দিন নেই, তা বাদ যায়।';

  @override
  String get addDate => 'তারিখ যোগ করুন';

  @override
  String get removeDate => 'এই তারিখ সরান';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি তারিখ',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'প্রতিদিনের জন্য আলাদা সময়';

  @override
  String get noUpcoming => 'সামনে কোনো দিন নেই। অন্তত একটি বেছে নিন।';

  @override
  String get clockTime => 'ঘড়ির সময়';

  @override
  String get ringAt => 'বাজবে';

  @override
  String get duha => 'চাশত';

  @override
  String get fajrEnded => 'ফজরের সময় শেষ হয়েছে';

  @override
  String get otherTimes => 'অন্যান্য সময়';

  @override
  String get duhaHint =>
      'চাশত সূর্যোদয়ের প্রায় 15 মিনিট পর শুরু হয় এবং সূর্য সর্বোচ্চ বিন্দু পার হওয়ার প্রায় 10 মিনিট আগে শেষ হয়।';

  @override
  String get monochrome => 'একরঙা';

  @override
  String get tasbeeh => 'জিকির কাউন্টার';

  @override
  String get tasbeehHint => 'সূত্রসহ জিকির গুনুন';

  @override
  String get beforeSleep => 'ঘুমের আগে';

  @override
  String get goal => 'আমার লক্ষ্য';

  @override
  String get noGoal => 'লক্ষ্য নেই';

  @override
  String get noNarratedCount =>
      'এর জন্য কোনো সংখ্যা বর্ণিত নেই, তাই লক্ষ্য আপনার নিজের পছন্দ।';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দফা সম্পূর্ণ',
      zero: 'এখনো কোনো দফা নেই',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'আজ: $count';
  }

  @override
  String get undoCount => 'একটি ফেরান';

  @override
  String get moon => 'চাঁদ';

  @override
  String get moonNew => 'অমাবস্যা';

  @override
  String get moonWaxingCrescent => 'বাড়ন্ত হিলাল';

  @override
  String get moonFirstQuarter => 'প্রথম চতুর্থাংশ';

  @override
  String get moonWaxingGibbous => 'বাড়ন্ত চাঁদ';

  @override
  String get moonFull => 'পূর্ণিমা';

  @override
  String get moonWaningGibbous => 'কমতি চাঁদ';

  @override
  String get moonLastQuarter => 'শেষ চতুর্থাংশ';

  @override
  String get moonWaningCrescent => 'কমতি হিলাল';

  @override
  String moonLit(String percent) {
    return '$percent আলোকিত';
  }

  @override
  String get nextPhases => 'পরবর্তী দশা';

  @override
  String get moonHint =>
      'আপনার টাইম জোনে হিসাব করা। হিজরি মাস শুরু হয় নতুন হিলালে, অমাবস্যার এক বা একাধিক দিন পর, তাই তারিখ কিছুটা আলাদা।';

  @override
  String get chooseDhikr => 'অন্য জিকির বেছে নিন';

  @override
  String get hapticStrength => 'কম্পনের শক্তি';

  @override
  String get hapticMilestones => 'শুধু গণনা পূর্ণ হলে';

  @override
  String get hapticMilestonesHint =>
      'প্রতি গণনায় নয়, একটি বাক্য বা দফা শেষ হলে কম্পন হয়।';

  @override
  String get hapticHint => 'নীরব মোডে কম্পন হয় না।';

  @override
  String get hapticUnsupported => 'এই ডিভাইসে কম্পন হয় না।';

  @override
  String resetToDefault(String label) {
    return '$label রিসেট করুন';
  }

  @override
  String get motionAndProgress => 'অ্যানিমেশন ও অগ্রগতি';

  @override
  String get animationSpeed => 'অ্যানিমেশনের গতি';

  @override
  String get progressThickness => 'অগ্রগতি বারের পুরুত্ব';

  @override
  String get tapToTry => 'পরখ করতে সংখ্যায় ট্যাপ করুন';

  @override
  String get alarmVolume => 'অ্যালার্মের ভলিউম';

  @override
  String get adhanVolume => 'আপনার নিজের শব্দের ভলিউম';

  @override
  String get volumeHint => '100% মানে ফোনের অ্যালার্ম ভলিউমের সমান জোরে।';

  @override
  String get listen => 'শুনুন';

  @override
  String get custom => 'নিজস্ব মান';

  @override
  String numberRange(String min, String max) {
    return '$min থেকে $max';
  }

  @override
  String get arabicFont => 'আরবি ফন্ট';

  @override
  String get interfaceFont => 'অ্যাপের ফন্ট';

  @override
  String get phoneFont => 'ফোনের ফন্ট';

  @override
  String get defaultLabel => 'ডিফল্ট';

  @override
  String get fontSample => 'সর্বোত্তম কথা আল্লাহর স্মরণ।';

  @override
  String get interfaceFontHint =>
      'মেনু, শিরোনাম ও অনুবাদের জন্য। যে ফন্টে অক্ষর নেই, সেখানে ফোনের ফন্ট ব্যবহৃত হয়।';

  @override
  String get quranFontHint =>
      'শুধু উসমানি লিপির সব চিহ্নযুক্ত ফন্ট দেখানো হয়।';

  @override
  String get minutesUnit => 'মিনিট';

  @override
  String get hapticFollow => 'ফোনের স্পর্শ কম্পন অনুসরণ করুন';

  @override
  String get hapticFollowHint =>
      'ফোনের সেটিংসে স্পর্শ কম্পন বন্ধ থাকলে গোনার সময়ও কম্পন হয় না।';

  @override
  String get deliveryVibrate => 'শুধু কম্পন';

  @override
  String get vibration => 'কম্পন';

  @override
  String get vibrationBrief => 'ছোট';

  @override
  String get vibrationNormal => 'সাধারণ';

  @override
  String get vibrationLong => 'লম্বা';

  @override
  String get vibrationPulsing => 'থেমে থেমে';

  @override
  String get dnd => 'নামাজের সময় নীরবতা';

  @override
  String get dndSwitch => 'নামাজের সময় ফোন নীরব রাখুন';

  @override
  String get dndHint =>
      'প্রতি নামাজে বিরক্ত করবেন না চালু করে, পরে বন্ধ করে। আপনি নিজে চালু করলে চালুই থাকে।';

  @override
  String get dndPrayers => 'নামাজ';

  @override
  String get dndStart => 'আজানের কতক্ষণ পর শুরু';

  @override
  String get dndLength => 'স্থায়িত্ব';

  @override
  String dndFromAdhan(String length) {
    return 'আজান থেকে, $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return 'আজানের $minutes পর, $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'ইকামত থেকে, $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'খুতবা থেকে, $length';
  }

  @override
  String get dndTarawih => 'তারাবিসহ ইশার স্থায়িত্ব';

  @override
  String get dndTarawihHint => 'শুধু রমজানে। বন্ধ থাকলে অন্য দিনের মতোই।';

  @override
  String get dndTimesHint =>
      'ইকামতের সময় দেওয়া থাকলে তখনই শুরু হয়। কোনো নামাজে চাপ দিয়ে তার নিজের সময় দিন।';

  @override
  String get dndAllows => 'তবু যা আসবে';

  @override
  String get dndPriority => 'ফোন যা অনুমতি দেয়';

  @override
  String get dndAlarmsOnly => 'শুধু অ্যালার্ম';

  @override
  String get dndAllowsHint =>
      'ফোনের বিরক্ত করবেন না সেটিংসে মানুষ ও অ্যাপ বেছে নিন। এ সময় Ascend-এর রিমাইন্ডার নীরব থাকে।';

  @override
  String get permissionDnd => 'বিরক্ত করবেন না-এর অনুমতি';

  @override
  String get permissionDndWhy =>
      'যাতে Ascend বিরক্ত করবেন না চালু ও বন্ধ করতে পারে।';

  @override
  String get dndTurnsOn => 'বিরক্ত করবেন না চালু হয়';

  @override
  String get dndTurnsOff => 'বিরক্ত করবেন না বন্ধ হয়';

  @override
  String get readingLayout => 'বিন্যাস';

  @override
  String get layoutFlowing => 'টানা লেখা';

  @override
  String get pageColor => 'পৃষ্ঠার রং';

  @override
  String get pageApp => 'অ্যাপের মতো';

  @override
  String get pageSepia => 'সেপিয়া';

  @override
  String get pageNight => 'উষ্ণ গাঢ়';

  @override
  String get goTo => 'যান';

  @override
  String get page => 'পৃষ্ঠা';

  @override
  String get textAndPage => 'লেখা ও পৃষ্ঠা';

  @override
  String get copyVerse => 'আয়াত কপি করুন';

  @override
  String get copied => 'কপি হয়েছে';

  @override
  String get highLatitudeHint =>
      'ছোট রাতের জন্য অন্য কোনো বিকল্প সাহায্য করতে পারে।';

  @override
  String get openCalculation => 'নামাজের সময়ের পদ্ধতি খুলুন';

  @override
  String hoursShort(int count) {
    return '$count ঘ';
  }

  @override
  String minutesShort(int count) {
    return '$count মি';
  }

  @override
  String secondsShort(int count) {
    return '$count সে';
  }

  @override
  String get firstReading => 'আমার পাঠ';

  @override
  String get readings => 'পাঠসমূহ';

  @override
  String get readingsHint =>
      'হোম থেকে কুরআন খুললে আপনার স্থান মনে রাখা হয় এবং লক্ষ্যে গণনা হয়। কোনো সূরা, বুকমার্ক বা অনুসন্ধানের ফল খুললে কিছুই বদলায় না।';

  @override
  String get newReading => 'নতুন পাঠ';

  @override
  String get editReading => 'পাঠ সম্পাদনা';

  @override
  String get readingName => 'নাম';

  @override
  String get readingNameHint => 'যেমন, মুখস্থ';

  @override
  String get startsAt => 'শুরু';

  @override
  String get lastVerseRead => 'সর্বশেষ পড়া আয়াত';

  @override
  String get surah => 'সূরা';

  @override
  String get verse => 'আয়াত';

  @override
  String get deleteReading => 'পাঠ মুছুন';

  @override
  String get deleteReadingHint =>
      'এর স্থান ও অগ্রগতি মুছে যাবে। আপনার লক্ষ্য ও ধারাবাহিকতা থাকবে।';

  @override
  String yourPlace(String place) {
    return 'আপনার স্থান: $place';
  }

  @override
  String get continueLabel => 'চালিয়ে যান';

  @override
  String get startReading => 'পড়া শুরু করুন';

  @override
  String quartersOf(String juz) {
    return '$juz-এর চার ভাগ';
  }

  @override
  String get bookmarkRemoved => 'বুকমার্ক সরানো হয়েছে';

  @override
  String get accuracyHigh => 'উচ্চ নির্ভুলতা';

  @override
  String get accuracyMedium => 'মাঝারি নির্ভুলতা';

  @override
  String get accuracyLow => 'কম নির্ভুলতা';

  @override
  String get accuracyUnknown => 'এই ফোন নির্ভুলতা জানায় না';

  @override
  String accuracyWithin(String degrees) {
    return 'প্রায় $degrees°-এর মধ্যে';
  }

  @override
  String get calibrateHint =>
      'উন্নতি না হওয়া পর্যন্ত ফোনটি কয়েকবার ইংরেজি আটের মতো ঘোরান।';

  @override
  String get magnetNearby =>
      'কাছে চৌম্বক কিছু থাকতে পারে। ধাতু ও স্পিকার থেকে সরুন, চৌম্বক কভার খুলুন। তারপর ফোনটি ইংরেজি আটের মতো ঘোরান।';

  @override
  String get compassUnreliable => 'এখনো কম্পাসের ওপর ভরসা করবেন না।';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return '$duration পর বাজবে';
  }

  @override
  String get vibrateOnlyHint =>
      'রিমাইন্ডার শব্দ বা আজানের বদলে কম্পন করে। অ্যালার্ম আগের মতোই বাজে।';

  @override
  String get layoutVerses => 'আয়াতের তালিকা';

  @override
  String get layoutAyah => 'এক এক আয়াত';

  @override
  String get dailyGoal => 'দৈনিক লক্ষ্য';

  @override
  String get dailyGoalHint =>
      'হোম থেকে কুরআন খুলে পড়া আয়াত গণনা হয়, প্রতিটি দিনে একবার। এটি শুধু আপনিই দেখেন।';

  @override
  String versesToday(String count, String goal) {
    return 'আজ $goal-এর মধ্যে $count আয়াত';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'টানা $count দিন',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'আজকের লক্ষ্য পূরণ হয়েছে';

  @override
  String surahFinished(String surah) {
    return '$surah শেষ হয়েছে';
  }

  @override
  String get quranFinished => 'আপনি পুরো কুরআন শেষ করেছেন';

  @override
  String get quranFinishedDetail => 'আপনার পরের পাঠ এখন শুরু।';

  @override
  String get toYourRight => 'আপনার ডানে';

  @override
  String get toYourLeft => 'আপনার বাঁয়ে';

  @override
  String get backToTop => 'ওপরে ফিরুন';

  @override
  String get returnToVerse => 'ফিরে যান';

  @override
  String get gregorian => 'গ্রেগরিয়ান';

  @override
  String get hijri => 'হিজরি';

  @override
  String get monthTitle => 'মাসের সময়সূচি';

  @override
  String get downloadTimes => 'নামাজের সময় ডাউনলোড করুন';

  @override
  String get ownPeriod => 'অন্য সময়কাল';

  @override
  String get filePdf => 'প্রিন্টের জন্য PDF';

  @override
  String get fileCalendar => 'ক্যালেন্ডার অ্যাপ';

  @override
  String get fileCalendarHint =>
      'প্রতিটি নামাজ আপনার ক্যালেন্ডারে যোগ করে। এখানে স্থান বা পদ্ধতি বদলালে সেগুলো বদলায় না।';

  @override
  String get importHint =>
      'এই ফোনের সেটিংস, অ্যালার্ম, বুকমার্ক ও অগ্রগতি বদলে দেয়।';

  @override
  String get prayerTimes => 'নামাজের সময়';

  @override
  String get saveAthkar => 'এই জিকিরগুলো সংরক্ষণ করুন';

  @override
  String get saved => 'সেভ করা';

  @override
  String get share => 'শেয়ার করুন';

  @override
  String get asImage => 'ছবি হিসেবে শেয়ার বা সংরক্ষণ করুন';

  @override
  String get imageSquare => 'বর্গাকার';

  @override
  String get imagePortrait => 'লম্বা';

  @override
  String get imageStory => 'স্টোরি';

  @override
  String get translation => 'অনুবাদ';

  @override
  String get translationHint =>
      'ইংরেজিতে, কুরআন, জিকির ও কাউন্টারের আরবির নিচে।';

  @override
  String get translationByTap => 'টানা লেখায় পড়তে আয়াতে চাপুন।';

  @override
  String get transliteration => 'লাতিন হরফে উচ্চারণ';

  @override
  String get reward => 'ফজিলত';

  @override
  String get transliterationHint =>
      'আরবির উচ্চারণ লাতিন হরফে: কাউন্টার এবং সকাল, সন্ধ্যা ও নামাজের পরের জিকিরের জন্য।';

  @override
  String get belowArabic => 'আরবির নিচে';

  @override
  String get sizeBelowArabic => 'আরবির নিচের লেখার আকার';

  @override
  String get rewardHint => 'হাদিসে যে ফজিলতের কথা আছে, বা সে বিষয়ে একটি টীকা।';

  @override
  String get meaningAndTafsir => 'অর্থ ও তাফসির';

  @override
  String get textColor => 'লেখার রং';

  @override
  String get alignLeft => 'বামে সারিবদ্ধ';

  @override
  String get alignCenter => 'মাঝখানে';

  @override
  String get alignRight => 'ডানে সারিবদ্ধ';

  @override
  String get fileFailed => 'কাজটি হয়নি। ফোনের জায়গা হয়তো পূর্ণ।';

  @override
  String get gradeSahih => 'সহিহ (বিশুদ্ধ)';

  @override
  String get gradeHasan => 'হাসান (উত্তম)';

  @override
  String get companionWords => 'একজন সাহাবির কথা';

  @override
  String get openSource => 'ব্রাউজারে উৎস খুলুন';

  @override
  String get noBrowser => 'এই ফোনের কোনো অ্যাপ লিংকটি খুলতে পারে না।';

  @override
  String get narratedIn => 'কোথায় বর্ণিত';

  @override
  String get suggestions => 'পরামর্শ';

  @override
  String get topicDaily => 'দৈনন্দিন জীবন';

  @override
  String get topicFood => 'খাবার ও রোজা';

  @override
  String get topicHajj => 'হজ ও কুরবানি';

  @override
  String get topicHardship => 'দুশ্চিন্তা ও সুরক্ষা';

  @override
  String get topicIllness => 'অসুস্থতা ও মৃত্যু';

  @override
  String get topicPeople => 'মানুষ ও মজলিস';

  @override
  String get topicPraise => 'ক্ষমা ও প্রশংসা';

  @override
  String get topicPrayer => 'নামাজ ও মসজিদ';

  @override
  String get topicSleep => 'ঘুম ও জাগরণ';

  @override
  String get topicTravel => 'সফর';

  @override
  String get topicWeather => 'আবহাওয়া ও নতুন চাঁদ';

  @override
  String get unsaveAthkar => 'সেভ থেকে সরান';

  @override
  String untilNext(String prayer) {
    return '$prayer পর্যন্ত';
  }

  @override
  String get widgetNextHint => 'পরবর্তী নামাজ, তার সময় এবং কত সময় বাকি।';

  @override
  String get widgetDay => 'আজকের নামাজ';

  @override
  String get widgetDayHint => 'পাঁচ ওয়াক্ত নামাজের সময়, পরেরটি চিহ্নিত।';

  @override
  String get timesNeedUpdate => 'সময় আপডেট করা দরকার';

  @override
  String get tapToOpen => 'Ascend খুলতে ট্যাপ করুন';

  @override
  String get chooseCity => 'আপনার শহর বেছে নিন';

  @override
  String get deleteAlarm => 'অ্যালার্ম মুছুন';

  @override
  String get sortAlarms => 'অ্যালার্ম সাজান';

  @override
  String get sortNextRing => 'পরবর্তী বাজবে';

  @override
  String get sortTimeOfDay => 'দিনের সময়';

  @override
  String get sortName => 'নাম';

  @override
  String get sortAdded => 'যোগ করার তারিখ';

  @override
  String get soonestFirst => 'নিকটতম আগে';

  @override
  String get latestFirst => 'সবচেয়ে দেরিরটি আগে';

  @override
  String get earliestFirst => 'সবচেয়ে আগেরটি প্রথমে';

  @override
  String get nameUp => 'A থেকে Z';

  @override
  String get nameDown => 'Z থেকে A';

  @override
  String get oldestFirst => 'পুরোনোটি আগে';

  @override
  String get newestFirst => 'নতুনটি আগে';

  @override
  String get testAlarm => 'অ্যালার্ম পরীক্ষা';

  @override
  String get testAlarmHint =>
      'উপরের শব্দ ও পছন্দ দিয়ে, আপনার অ্যালার্মের মতোই একবার বাজে। আপনার অ্যালার্ম যেমন আছে তেমনই থাকে। লক স্ক্রিন দেখতে ফোন লক করুন।';

  @override
  String get testDelay => 'কতক্ষণ পরে বাজবে';

  @override
  String get startTest => 'পরীক্ষা শুরু করুন';

  @override
  String get cancelTest => 'পরীক্ষা বাতিল করুন';

  @override
  String get alarmProblems => 'যা অ্যালার্ম আটকাতে পারে';

  @override
  String get noAlarmProblems => 'অ্যালার্ম আটকানোর মতো কিছু পাওয়া যায়নি।';

  @override
  String get alarmVolumeLow => 'অ্যালার্মের শব্দ সর্বনিম্নে আছে';

  @override
  String get alarmVolumeLowWhy =>
      'অ্যালার্ম শুনতে না-ও পেতে পারেন। ফোনের শব্দ সেটিংসে বাড়ান।';

  @override
  String get alarmsSilenced => 'বিরক্ত করবেন না অ্যালার্ম আটকাচ্ছে';

  @override
  String get alarmsSilencedWhy =>
      'এভাবে চালু থাকলে অ্যালার্ম নীরব থাকে। এর সেটিংসে অ্যালার্মের অনুমতি দিন।';

  @override
  String get alarmScreenBlocked => 'অ্যালার্মের বিজ্ঞপ্তি সীমিত';

  @override
  String get alarmScreenBlockedWhy =>
      'বাজতে থাকা অ্যালার্ম লক স্ক্রিনে না-ও দেখা যেতে পারে।';

  @override
  String get sharedWithMorning => 'এটি সকালের জিকিরেও গণনা হয়।';

  @override
  String get compassName => 'কম্পাস';

  @override
  String metersShort(String number) {
    return '$number মি';
  }

  @override
  String kilometersShort(String number) {
    return '$number কিমি';
  }

  @override
  String get qiblaTooClose => 'কাবার খুব কাছে: এতে দিক নির্ণয় করা যায় না।';

  @override
  String fastNext(String date) {
    return 'পরবর্তী রোজা: $date';
  }

  @override
  String get fastNone => 'কোনো দিন ঠিক করা নেই';

  @override
  String get repeatYearly => 'বার্ষিক';

  @override
  String get fastDawud => 'দাউদের রোজা';

  @override
  String get fastDawudHint => 'এক দিন রোজা, পরের দিন নয়';

  @override
  String get fastWhiteDaysHint => 'হিজরি মাসের 13, 14 ও 15';

  @override
  String get fastShawwal => 'শাওয়ালের ছয় দিন';

  @override
  String get fastShawwalHint => '2 থেকে 7 তারিখে ঠিক করা। নিচে বদলাতে পারেন।';

  @override
  String get fastAshura => 'আশুরা ও তার আগের দিন';

  @override
  String get fastDayByDay => 'দিন ধরে ধরে';

  @override
  String get fastDayByDayHint =>
      'আপনার পরিকল্পনার দিনগুলো চিহ্নিত। যোগ বা বাদ দিতে দিনে চাপুন।';

  @override
  String get fastUndoDays => 'আলাদা দিনের পরিবর্তন বাতিল করুন';

  @override
  String get fastFridayHint =>
      'শুক্রবারের রোজা আগের বা পরের দিনের সঙ্গে রাখা হয়।';

  @override
  String get noFastingDay => 'এই দিনে রোজা রাখা হয় না';

  @override
  String get fastBeforeRamadanHint =>
      'রমজানের এক বা দুই দিন আগে রোজা রাখা হয় না, তবে যিনি সাধারণত সেই দিনে রোজা রাখেন তিনি ছাড়া।';

  @override
  String get fastEveryDayHint =>
      'প্রতিদিন রোজা রাখা নিরুৎসাহিত। সর্বোত্তম রোজা একদিন পরপর।';

  @override
  String get fastArafahHint => 'যাঁরা হজে নেই তাঁদের জন্য';

  @override
  String get sunset => 'সূর্যাস্ত';

  @override
  String get sunHighest => 'সূর্য ঠিক মাথার উপর';

  @override
  String get afterFajrPrayer => 'ফজরের নামাজের পর';

  @override
  String get afterAsrPrayer => 'আসরের নামাজের পর';

  @override
  String get forbiddenTimes => 'নামাজের নিষিদ্ধ সময়';

  @override
  String noVoluntaryUntil(String time) {
    return '$time পর্যন্ত নফল নামাজ নেই';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return '$prayer-এর পর $time পর্যন্ত নফল নেই';
  }

  @override
  String get forbiddenTimesHint =>
      'এটি নফল নামাজের জন্য। অধিকাংশ আলেমের মতে দেরি হওয়া ফরজ নামাজ তখনও পড়া হয়। কারণযুক্ত নামাজ, যেমন তাহিয়্যাতুল মসজিদ, নিয়ে তাঁদের মতভেদ আছে।';

  @override
  String get forbiddenMinutesHint =>
      'সূর্যোদয়, দুপুর ও সূর্যাস্তের মিনিটগুলো আনুমানিক।';

  @override
  String get whichPrayersAllowed => 'কোন নামাজ পড়া যায়?';

  @override
  String get isAllowed => 'জায়েজ';

  @override
  String get isNotAllowed => 'জায়েজ নয়';

  @override
  String get notAtThreeTimes => 'সূর্যোদয়, দুপুর ও সূর্যাস্তে নয়';

  @override
  String get allFourSchools => 'চার মাজহাবই';

  @override
  String get schoolsButHanafi => 'মালিকি, শাফেয়ি ও হাম্বলি মাজহাব';

  @override
  String get schoolHanafi => 'হানাফি মাজহাব';

  @override
  String get schoolsButShafii => 'হানাফি, মালিকি ও হাম্বলি মাজহাব';

  @override
  String get shafiiAndOthers =>
      'শাফেয়ি মাজহাব, এবং ইবনে তাইমিয়া, ইবনুল কাইয়িম, ইবনে বায ও ইবনে উসাইমিন';

  @override
  String get todaysAsr => 'আজকের আসর, সূর্য ডোবার সময়ও';

  @override
  String get todaysAsrNote =>
      'সূর্যাস্তের আগে যে এর এক রাকাত পায়, সে আসর পেল। তবে এত দেরি করবেন না।';

  @override
  String get funeralAfterFajrAsr => 'ফজর ও আসরের পর জানাজার নামাজ';

  @override
  String get funeralNote =>
      'সূর্যোদয়, দুপুর ও সূর্যাস্তে মাজহাবগুলোর মত ভিন্ন।';

  @override
  String get missedPrayer => 'ছুটে যাওয়া ফরজ নামাজ';

  @override
  String get missedPrayerNote => 'যে নামাজ ভুলে যায়, সে মনে পড়লেই তা পড়ে।';

  @override
  String get prayerWithReason => 'কারণযুক্ত নফল নামাজ';

  @override
  String get prayerWithReasonNote =>
      'যেমন মসজিদে ঢুকে দুই রাকাত, বা গ্রহণের নামাজ।';

  @override
  String get otherVoluntary => 'অন্য যেকোনো নফল নামাজ';

  @override
  String get otherVoluntaryNote => 'এই সময়ের আগে বা পরে পড়ুন।';

  @override
  String get forbiddenExceptions => 'ব্যতিক্রম';

  @override
  String get middayMaliki =>
      'মালিকি মাজহাবে দুপুর নিষিদ্ধ সময় নয়। শাফেয়ি মাজহাবে শুক্রবারে নয়।';

  @override
  String get meccaExceptions =>
      'মক্কায় শাফেয়ি মাজহাবে সব সময় নামাজ জায়েজ। হাম্বলি মাজহাবে তাওয়াফের পর দুই রাকাত জায়েজ।';

  @override
  String get whyForbidden => 'কেন এই সময়গুলো?';

  @override
  String get whyForbiddenText =>
      'সূর্য ওঠা ও ডোবার সময় তার পূজারিরা তাকে সিজদা করে। দুপুরে জাহান্নাম উত্তপ্ত করা হয়। নবী ﷺ এভাবেই বুঝিয়েছেন।';

  @override
  String get forbiddenSummaryNote =>
      'কুয়েতি ফিকহ বিশ্বকোষ (খণ্ড ৭) ও dorar.net-এর ফিকহ বিশ্বকোষের সংক্ষিপ্তসার। কোনো আলেম এই পাতা দেখেননি। নিজের মাজহাব মানুন বা জ্ঞানী কাউকে জিজ্ঞাসা করুন।';

  @override
  String exportedWithout(String names) {
    return 'ব্যাকআপ সেভ হয়েছে। খুব বড় বলে বাদ পড়েছে: $names';
  }

  @override
  String get month => 'মাস';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint => 'যে বছর এই মাসে সেই দিন নেই, তা বাদ যায়।';

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get settingsLostTitle => 'কিছু সেটিংস নষ্ট হয়ে গিয়েছিল';

  @override
  String get settingsLostBody =>
      'সেগুলো পড়া যায়নি এবং ডিফল্ট মানে ফিরে গেছে। আপনার অ্যালার্ম, বুকমার্ক ও পড়ার অগ্রগতি বদলায়নি। আপনার শহর ও রিমাইন্ডার দেখে নিন।';

  @override
  String get damagedAlarms =>
      'সংরক্ষিত কিছু অ্যালার্ম নষ্ট এবং বাজবে না। সেগুলো মুছে আবার সেট করুন।';

  @override
  String get deleteDamagedAlarms => 'নষ্ট অ্যালার্ম মুছুন';

  @override
  String get alarmsNotLoaded =>
      'আপনার অ্যালার্ম লোড করা যায়নি। Ascend বন্ধ করে আবার খুলুন।';

  @override
  String get planFailed => 'রিমাইন্ডার ও অ্যালার্ম আপডেট করা যায়নি';

  @override
  String get planFailedHint =>
      'আগে সেট করাগুলো তবু বাজবে। আবার চেষ্টা করতে ট্যাপ করুন।';

  @override
  String get errorLog => 'ত্রুটির লগ শেয়ার করুন';

  @override
  String get errorLogHint =>
      'সমস্যা খুঁজতে সাহায্য করে। আপনি শেয়ার না করা পর্যন্ত এটি এই ফোনেই থাকে।';

  @override
  String get startFailed => 'Ascend চালু করা যায়নি';

  @override
  String get startFailedHint =>
      'কিছুই মোছা হয়নি। আবার চেষ্টা করুন বা ফোন রিস্টার্ট করুন।';

  @override
  String get exportFailed => 'ব্যাকআপ সংরক্ষণ করা যায়নি।';

  @override
  String get soundFailed =>
      'এই ফাইলটি যোগ করা যায়নি। অন্য একটি অডিও ফাইল চেষ্টা করুন।';

  @override
  String deleteSound(String name) {
    return '$name মুছবেন?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'যেসব রিমাইন্ডার ও অ্যালার্ম এটি ব্যবহার করে, সেগুলো এর বদলে “$sound” বাজাবে।';
  }

  @override
  String get deleteLabel => 'মুছুন';

  @override
  String get remindersAreOff => 'রিমাইন্ডার বন্ধ আছে';

  @override
  String get turnOn => 'চালু করুন';

  @override
  String get bellOneDay =>
      'শুধু এই দিনের জন্য। এরপর আবার আপনার সেটিংস কার্যকর হবে।';

  @override
  String get restore => 'ফিরিয়ে আনুন';

  @override
  String backupFrom(String date) {
    return 'এই ব্যাকআপটি $date তারিখের।';
  }

  @override
  String get undoForDays => '৭ দিন পর্যন্ত এখান থেকে এটি বাতিল করা যাবে।';

  @override
  String get resetConfirm =>
      'আপনার রোজার পরিকল্পনা, সময়ের সংশোধন, ইকামতের সময়, রিমাইন্ডার, অ্যাপের চেহারা এবং অন্য সব সেটিংস শুরুর অবস্থায় ফিরে যাবে। আপনার অবস্থান, ভাষা, অ্যালার্ম, বুকমার্ক, পড়ার অগ্রগতি ও গণনা থাকবে।';

  @override
  String get undoReplace => 'ফিরিয়ে আনা বা রিসেট বাতিল করুন';

  @override
  String backFrom(String date) {
    return 'সবকিছু $date তারিখের অবস্থায় ফিরে যাবে।';
  }

  @override
  String get undone => 'সবকিছু আগের মতো হয়েছে';

  @override
  String get backupPrivate =>
      'যার কাছে ফাইলটি আছে সে এটি পড়তে পারে, আপনার অবস্থানও।';

  @override
  String get notSaved => 'পরিবর্তন সংরক্ষিত হয়নি';

  @override
  String get keepEditing => 'সম্পাদনা চালিয়ে যান';

  @override
  String get notLoaded => 'এটি লোড করা যায়নি।';

  @override
  String get timeZoneUnknown => 'তালিকা থেকে একটি টাইম জোন বেছে নিন।';

  @override
  String get startAgainHint => 'এই আজকারের সব গণনা মুছে যাবে।';

  @override
  String get wrongAnswer => 'সঠিক হয়নি। আবার চেষ্টা করুন।';

  @override
  String get colorGreen => 'সবুজ';

  @override
  String get colorBlue => 'নীল';

  @override
  String get colorPurple => 'বেগুনি';

  @override
  String get colorRed => 'লাল';

  @override
  String get colorOrange => 'কমলা';

  @override
  String get colorOlive => 'জলপাই';

  @override
  String get ownColor => 'নিজের পছন্দের রং';

  @override
  String get ownPicture => 'নিজের পছন্দের ছবি';

  @override
  String get pictureFailed => 'এই ছবিটি খোলা যায়নি। অন্য একটি চেষ্টা করুন।';

  @override
  String get accentShades =>
      'অ্যাপ এ থেকেই হালকা ও গাঢ় রং তৈরি করে, তাই লেখা পড়া সহজ থাকে।';

  @override
  String get colorTeal => 'ফিরোজা';

  @override
  String get colorPink => 'গোলাপি';

  @override
  String get colorYellow => 'হলুদ';

  @override
  String get colorBrown => 'বাদামি';

  @override
  String compassOffBy(String degrees) {
    return 'দিকটি আনুমানিক: $degrees° পর্যন্ত ভুল হতে পারে।';
  }

  @override
  String get qiblaAhead => 'কিবলা মোটামুটি আপনার সামনে।';

  @override
  String searchLimited(String count) {
    return 'শুধু প্রথম $countটি আয়াত দেখানো হচ্ছে। ফলাফল কমাতে আরেকটি শব্দ যোগ করুন।';
  }

  @override
  String get fastDaysUndone => 'আলাদা দিনের পরিবর্তনগুলো সরানো হয়েছে';

  @override
  String get settingsReset => 'সেটিংস শুরুর অবস্থায় ফিরেছে';

  @override
  String get resetPage => 'এই পৃষ্ঠা রিসেট করুন';

  @override
  String get pageReset => 'এই পৃষ্ঠা শুরুর অবস্থায় ফিরেছে';

  @override
  String get remindersOnHint => 'নামাজ, জিকির, রোজা ও অন্যান্য সময়ের জন্য।';

  @override
  String get remindersOffHint =>
      'কোনো রিমাইন্ডার আসে না। অ্যালার্ম তবু বাজে, কাউন্টডাউনও থাকে।';

  @override
  String offsetBefore(String offset) {
    return '$offset আগে';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset পরে';
  }

  @override
  String get silentHint => 'শব্দ ও কম্পন ছাড়া আসে।';

  @override
  String get soundHint =>
      'ফোন সাইলেন্ট বা বিরক্ত করবেন না মোডে থাকলে শব্দ হয় না।';

  @override
  String get adhanHint =>
      'নামাজের সময়ে আপনার পুরো রেকর্ডিং বাজে। নোটিফিকেশন থেকে থামানো যায়।';

  @override
  String get addAdhanHint => 'আজান শুনতে শব্দ অংশে নিজের রেকর্ডিং যোগ করুন।';

  @override
  String get ownSoundsHint =>
      'আজান ও আপনার যোগ করা অন্য শব্দের জন্য। 100% মানে ফোনের রিংটোনের সমান জোরে।';

  @override
  String get timeLeftHint => 'বন্ধ থাকলে শুধু নামাজের সময় দেখা যায়।';

  @override
  String get expandHint => 'দেখতে নোটিফিকেশনের ওপর নিচের দিকে সোয়াইপ করুন।';

  @override
  String get removeAfterHint => 'আগে আসা রিমাইন্ডার সময় হলেও মিলিয়ে যায়।';

  @override
  String changeTo(String mode) {
    return 'বদলে করুন: $mode';
  }

  @override
  String get methodHint =>
      'এতে মূলত ফজর ও এশা বদলায়। আপনার মসজিদ যেটি ব্যবহার করে সেটি বেছে নিন।';

  @override
  String get madhabHint =>
      'আসর কখন শুরু হয় তা নিয়ে মাযহাবে মতভেদ আছে। হানাফি মতে দেরিতে।';

  @override
  String get shortNightsHint =>
      'বিষুবরেখা থেকে দূরে জরুরি, যেখানে গ্রীষ্মে পুরো অন্ধকার না-ও হতে পারে।';

  @override
  String get adjustmentsHint =>
      'যে মসজিদে সব সময় কয়েক মিনিট আগে বা পরে হয় তার জন্য। রিমাইন্ডার ও অ্যালার্মও সরে যায়।';

  @override
  String get gpsHint => 'আপনার অবস্থান এই ফোনেই থাকে।';

  @override
  String get travelOnHint =>
      'অন্য জায়গায় Ascend খুললে সময় নিজে থেকেই বদলে যায়।';

  @override
  String get travelNeedsGps =>
      '“আমার অবস্থান ব্যবহার করুন”-এ ট্যাপ করার পর কাজ করে।';

  @override
  String zoneOf(String city) {
    return '$city-এর সময়';
  }

  @override
  String get coordinatesHint =>
      'তালিকায় নেই এমন জায়গার জন্য। দক্ষিণ ও পশ্চিম ঋণাত্মক।';

  @override
  String get alarmDefaultsShared => 'ভলিউম ও ধীরে শুরু সব অ্যালার্মে প্রযোজ্য।';

  @override
  String get volumeRampHint =>
      'অ্যালার্ম পুরো শব্দে শুরু না হয়ে এই সময়ের মধ্যে জোরালো হয়।';

  @override
  String get challengeHint => 'আধোঘুমে এটি করা কঠিন। স্নুজের জন্য এটি লাগে না।';

  @override
  String get anchorHint => 'প্রতিদিন এই সময়ের সঙ্গে বদলায়।';

  @override
  String get labelHint => 'বাজার সময় দেখা যায়।';

  @override
  String get noSnoozeHint => 'অ্যালার্মে স্নুজ বোতাম থাকে না।';

  @override
  String get snoozeLimitHint =>
      '10 মিনিট ধরে কেউ অ্যালার্ম বন্ধ না করলে সেটি নিজেই স্নুজ হয়, যতক্ষণ না এই সংখ্যা শেষ হয়।';

  @override
  String get hijriMonthsHint =>
      'আপনার হিজরি ক্যালেন্ডারের সেটিংস অনুযায়ী চলে।';

  @override
  String get widgetLook => 'দুই উইজেটের চেহারা';

  @override
  String opacityHint(String percent) {
    return '$percent-এ আপনার ওয়ালপেপার দেখা যায়।';
  }

  @override
  String get morningEndsHint =>
      'হোম পেজ ফজর থেকে তখন পর্যন্ত সকালের জিকির দেখায়।';

  @override
  String get eveningHint =>
      'হোম পেজ এই দুই সময়ের মধ্যে সন্ধ্যার জিকির দেখায়।';

  @override
  String arrivesAfter(String prayer) {
    return '$prayer-এর পরে আসে।';
  }

  @override
  String get tapOpensAthkar => 'ট্যাপ করলে জিকির খোলে।';

  @override
  String get athkarSoundHint =>
      'শব্দ ও কম্পন নোটিফিকেশন সেটিংসের “সব নামাজ”-এর মতো।';

  @override
  String get dailyResetOffHint =>
      '“আবার শুরু করুন” বেছে না নেওয়া পর্যন্ত গণনা থাকে। জিকির কাউন্টার তবু ফজরে মুছে যায়।';

  @override
  String get counterSettings => 'কাউন্টারের সেটিংস';

  @override
  String get keepAwakeHint => 'বেশি ব্যাটারি খরচ হয়।';

  @override
  String get goToPageOrJuz => 'কোনো পৃষ্ঠা বা পারায় যান';

  @override
  String get languageHint => 'অ্যাপ, নোটিফিকেশন ও উইজেটের জন্য।';

  @override
  String showsTime(String time) {
    return '$time দেখায়।';
  }

  @override
  String get firstWeekdayHint => 'ক্যালেন্ডার ও দিনের তালিকার জন্য।';

  @override
  String get thicknessHint => 'জিকির ও কুরআনের বার ও বৃত্তের জন্য।';

  @override
  String get animationSpeedHint =>
      'বেশি মানে দ্রুত। ফোনে গতি কমানো থাকলে অ্যানিমেশন হয় না।';

  @override
  String get calendarSystemHint => 'এদের মধ্যে এক-দুই দিনের পার্থক্য হতে পারে।';

  @override
  String get rescheduleHint =>
      'কিছু না এলে এটি চেষ্টা করুন। আপনার সেটিংস যেমন আছে তেমনই থাকে।';

  @override
  String get nothingReplaced =>
      'কিছুই বদলানো হয়নি, কারণ ফিরে যাওয়ার কপি রাখা যায়নি। কিছু জায়গা খালি করে আবার চেষ্টা করুন।';

  @override
  String get undoFailed => 'এটি ফেরানো যায়নি।';

  @override
  String get qiblaNeedsPlace => 'কিবলা দেখতে আপনার অবস্থান বেছে নিন।';

  @override
  String get satellites => 'স্যাটেলাইট';

  @override
  String get satellitesSearching => 'খোঁজা হচ্ছে';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return '$distance-এর মধ্যে · $inViewটির মধ্যে $usedটি ব্যবহৃত';
  }

  @override
  String satellitesWithin(String distance) {
    return '$distance-এর মধ্যে। এই ফোন কতটি স্যাটেলাইট ব্যবহার করে তা জানায় না।';
  }

  @override
  String satellitesInView(String inView) {
    return 'দৃশ্যমান: $inView। বাইরে বা জানালার কাছে সবচেয়ে ভালো কাজ করে।';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'শেষ অবস্থানের পর সময়: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'এগুলো ছাড়া এখানে কিবলা $degrees° পর্যন্ত সরে থাকতে পারে।';
  }

  @override
  String get satellitesNotAllowed =>
      'স্যাটেলাইট ব্যবহার করতে আপনার সঠিক অবস্থানের অনুমতি দিন। এটি এই ফোনেই থাকে।';

  @override
  String get satellitesOff => 'এই ফোনে অবস্থান বন্ধ আছে। চালু করতে ট্যাপ করুন।';

  @override
  String get satellitesUnavailable =>
      'এই ফোন স্যাটেলাইট ধরতে পারে না। আপনার বেছে নেওয়া স্থান ব্যবহৃত হচ্ছে।';

  @override
  String get memorize => 'মুখস্থ করুন';

  @override
  String get memorizeIntro =>
      'কয়েকটি আয়াত মুখস্থ করুন, ভুলে যাওয়ার আগেই Ascend সেগুলো আবার সামনে আনবে।';

  @override
  String get memorizeTeacher =>
      'Ascend আপনাকে শুনতে পায় না। উচ্চারণ একজন শিক্ষকের কাছে শিখুন।';

  @override
  String get memorizeChoose => 'কী মুখস্থ করবেন বেছে নিন';

  @override
  String get memorizeNone => 'একটি ছোট সূরা দিয়ে শুরু করুন';

  @override
  String ofVerses(String count, String total) {
    return '$total-এর মধ্যে $count আয়াত';
  }

  @override
  String get addVerses => 'আয়াত যোগ করুন';

  @override
  String get someVerses => 'আয়াত';

  @override
  String get fromVerse => 'যে আয়াত থেকে';

  @override
  String get toVerse => 'যে আয়াত পর্যন্ত';

  @override
  String get knowAlready => 'এগুলো আমার আগেই মুখস্থ';

  @override
  String knowAlreadyHint(int count) {
    return 'এগুলো আগামী $count দিনে ভাগ হয়ে পুনরাবৃত্তির জন্য আসবে।';
  }

  @override
  String get memorizeFromHere => 'এখান থেকে মুখস্থ করুন';

  @override
  String get alreadyOnList => 'এই আয়াতগুলো আগেই আপনার তালিকায় আছে।';

  @override
  String versesAdded(String place) {
    return '$place আপনার তালিকায় আছে';
  }

  @override
  String get stopReviewing => 'পুনরাবৃত্তি বন্ধ করুন';

  @override
  String stopReviewingAsk(String place) {
    return '$place পুনরাবৃত্তি বন্ধ করবেন? এর অগ্রগতি মুছে যাবে।';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place আর পুনরাবৃত্তি হবে না';
  }

  @override
  String get learnRead => 'আয়াতটি কয়েকবার পড়ুন, পারলে শব্দ করে।';

  @override
  String get learnEveryOther => 'একটি বাদে একটি শব্দ ঢাকা। পুরো আয়াতটি বলুন।';

  @override
  String get learnFirstWord => 'শুধু প্রথম শব্দটি দেখা যাচ্ছে।';

  @override
  String get learnMemory => 'এবার মুখস্থ থেকে।';

  @override
  String get learnJoined => 'এবার আগের আয়াতের সঙ্গে একসাথে।';

  @override
  String get nextStep => 'পরবর্তী';

  @override
  String get again => 'আবার';

  @override
  String get skip => 'এড়িয়ে যান';

  @override
  String get sayThenUncover => 'আয়াতটি বলুন, তারপর খুলুন।';

  @override
  String get showNextWord => 'পরের শব্দ দেখান';

  @override
  String get showVerse => 'আয়াত দেখান';

  @override
  String get howDidItGo => 'কেমন হলো?';

  @override
  String get neededHelp => 'সাহায্য লেগেছে';

  @override
  String get hesitated => 'থেমে থেমে';

  @override
  String get knewIt => 'মনে ছিল';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন পর আবার আসবে',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'আগামীকাল আবার আসবে';

  @override
  String verseOf(String count, String total) {
    return '$total-এর মধ্যে আয়াত $count';
  }

  @override
  String get answersSaved => 'এ পর্যন্ত আপনার উত্তরগুলো সংরক্ষিত হয়েছে।';

  @override
  String get coveredWord => 'ঢাকা শব্দ';

  @override
  String coveredVerse(String verse) {
    return 'আয়াত $verse, ঢাকা';
  }

  @override
  String get doneForToday => 'আজকের মতো শেষ';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count আয়াত পুনরাবৃত্তি',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count আয়াত মুখস্থ',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'পরবর্তী: $place, $count দিন পর',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'পরবর্তী: $place, আগামীকাল';
  }

  @override
  String surahFirm(String surah) {
    return '$surah পাকা হয়েছে';
  }

  @override
  String get close => 'বন্ধ করুন';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count আয়াত পুনরাবৃত্তি করুন',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count নতুন আয়াত মুখস্থ করুন',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue =>
      'আজ পুনরাবৃত্তির কিছু নেই। আপনি নতুন কিছু মুখস্থ করতে পারেন।';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আগামীকাল $count আয়াত পুনরাবৃত্তির জন্য আছে।',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'প্রায় $count মিনিট',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'শুরু হয়নি';

  @override
  String get hifzLearning => 'মুখস্থ চলছে';

  @override
  String get hifzNeedsReview => 'পুনরাবৃত্তি দরকার';

  @override
  String get hifzFirm => 'পাকা';

  @override
  String get hifzFirmMeaning =>
      'পাকা: প্রতিটি আয়াত দুই সপ্তাহ আপনার মনে থেকেছে।';

  @override
  String get timePerDay => 'প্রতিদিনের সময়';

  @override
  String get timePerDayHint =>
      'পুনরাবৃত্তিতে এই সময় পূর্ণ হলে নতুন আয়াত অপেক্ষা করে।';

  @override
  String reviewEvery(int count) {
    return 'অন্তত প্রতি $count দিনে সবকিছু পুনরাবৃত্তি করুন';
  }

  @override
  String get helpedBefore => 'নিচে দাগ দেওয়া শব্দে আগে সাহায্য লেগেছিল।';

  @override
  String get hadithAscend =>
      'কুরআনের সঙ্গীকে বলা হবে: “পড়ো এবং উপরে ওঠো, আর ধীরে ধীরে পড়ো যেমন দুনিয়ায় পড়তে।”';

  @override
  String get hadithAscendSource => 'তিরমিযী 2914';

  @override
  String get hadithConstant =>
      'আল্লাহর কাছে সবচেয়ে প্রিয় আমল হলো যা সবচেয়ে নিয়মিত, যদিও তা অল্প হয়।';

  @override
  String get hadithConstantSource => 'বুখারী 6464';

  @override
  String get hadithKeepGoing =>
      'কুরআন নিয়মিত পুনরাবৃত্তি করতে থাকো। যাঁর হাতে আমার প্রাণ তাঁর শপথ, এটি দড়ি থেকে উটের ছুটে যাওয়ার চেয়েও দ্রুত চলে যায়।';

  @override
  String get hadithKeepGoingSource => 'বুখারী 5033';

  @override
  String get zad => 'যাদ';

  @override
  String get zadLine => 'আপনি যা পড়েন, মুখস্থ করেন ও বলেন';

  @override
  String get zadMeaning =>
      'যাদ অর্থ সফরের পাথেয়। কুরআনে আছে, সর্বোত্তম পাথেয় হলো তাকওয়া (আল-বাকারা 197)।';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count আয়াত পড়ুন',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'এক দফা জিকির বা আপনার সকাল-সন্ধ্যার জিকির';

  @override
  String get carryOn => 'যেখানে থেমেছিলেন, সেখান থেকে চালিয়ে যান।';

  @override
  String progressOf(String count, String total) {
    return '$total-এর মধ্যে $count';
  }

  @override
  String get yourSurahs => 'আপনার 114টি সূরা';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আয়াত পড়া হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আয়াত মুখস্থ',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'গত 5 সপ্তাহ';

  @override
  String get restDayHint =>
      'সপ্তাহে একদিন বাদ গেলে আপনার টানা দিনগুলো ভাঙে না।';

  @override
  String get showZad => 'যাদ দেখান';

  @override
  String get zadHidden => 'সব জায়গায় লুকানো। আপনার অগ্রগতি থেকে যায়।';

  @override
  String get dhikrThird => 'তৃতীয় ধাপ হিসেবে জিকির';

  @override
  String stepsDoneToday(String done, String total) {
    return 'আজ $totalটির মধ্যে $doneটি ধাপ সম্পন্ন';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'হোমে দেখান';

  @override
  String get showOnHomeHint => 'আজকের কাজ শেষ হলে সারিটি সরে যায়।';

  @override
  String get pause => 'বিরতি';

  @override
  String get pauseHint =>
      'পুনরাবৃত্তি অপেক্ষা করে এবং কোনো রিমাইন্ডার আসে না। আপনার দিনগুলো থেকে যায়।';

  @override
  String get pauseOpen => 'যতক্ষণ না আমি আবার শুরু করি';

  @override
  String get pauseUntilDate => 'একটি তারিখ পর্যন্ত';

  @override
  String get paused => 'বিরতিতে আছে। আপনার দিনগুলো যেমন আছে তেমনই থাকে।';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আবার স্বাগতম। আজ $countটি আয়াত দিয়ে শুরু।',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'বান্দা যখন অসুস্থ হয় বা সফর করে, তখন সে ঘরে ও সুস্থ অবস্থায় যা করত তা-ই তার জন্য লেখা হয়।';

  @override
  String get hadithAwaySource => 'বুখারী 2996';

  @override
  String get remindMe => 'আমাকে মনে করিয়ে দিন';

  @override
  String get remindAfterPrayer => 'কোনো নামাজের পর';

  @override
  String get remindAtTime => 'নির্দিষ্ট সময়ে';

  @override
  String get remindOnce => 'দিনে সর্বোচ্চ একবার, আর শেষ করে ফেললে নয়।';

  @override
  String get remindQuiet =>
      'এটি আপনার নীরব সময়ে পড়ে, তাই কোনো রিমাইন্ডার আসবে না।';

  @override
  String dueForReview(String place) {
    return '$place পুনরাবৃত্তির সময় হয়েছে';
  }

  @override
  String readyToLearn(String place) {
    return '$place মুখস্থ করার জন্য প্রস্তুত';
  }

  @override
  String get narrated => 'বর্ণিত';

  @override
  String get yourOwnGoal => 'আপনার নিজের লক্ষ্য';

  @override
  String get challengeKahf => 'সূরা কাহফের দশ আয়াত';

  @override
  String get challengeKahfTask => 'প্রথম দশটি মুখস্থ করুন।';

  @override
  String get challengeBaqara => 'সূরা বাকারার শেষাংশ';

  @override
  String get challengeBaqaraTask => 'শেষ দুই আয়াত মুখস্থ করুন।';

  @override
  String get challengeMulk => 'সূরা মুলক';

  @override
  String get challengeMulkTask => 'এর ৩০টি আয়াত মুখস্থ করুন, প্রতিদিন একটি।';

  @override
  String get challengeJuzAmma => 'আম্মা পারা';

  @override
  String get challengeJuzAmmaTask => 'এর ৩৭টি সূরা ধীরেসুস্থে মুখস্থ করুন।';

  @override
  String get challengeMonth => 'এক মাসে কুরআন';

  @override
  String get challengeMonthTask => 'প্রতিদিন প্রায় ২০ পৃষ্ঠা।';

  @override
  String get challengeRamadan => 'রমজানে কুরআন';

  @override
  String get challengeRamadanTask => 'এই মাসে পুরোটা পড়ুন।';

  @override
  String get challengeSteady => 'অল্প কিন্তু নিয়মিত';

  @override
  String get challengeSteadyTask => '৩০ দিনে একটি করে ধাপ।';

  @override
  String get challengeFirm => 'আবার পাকা';

  @override
  String get challengeFirmTask => 'যা পুনরাবৃত্তি দরকার সব করুন।';

  @override
  String get challengeMornings => 'সকালের এক সপ্তাহ';

  @override
  String get challengeMorningsTask => '৭ দিন আপনার সকালের যিকির।';

  @override
  String get challengeLengthHint =>
      'দিনের সংখ্যা একটি প্রস্তাব। আপনি এটি বদলাতে পারেন।';

  @override
  String get stopChallenge => 'চ্যালেঞ্জ বন্ধ করুন';

  @override
  String challengeProgress(int done, int total) {
    return '$totalটির মধ্যে $done';
  }

  @override
  String get challengeOver =>
      'দিনগুলো শেষ, আর আপনি যা করেছেন তা থেকে গেছে। চালিয়ে যাবেন?';

  @override
  String get carryOnButton => 'চালিয়ে যান';

  @override
  String get finishHere => 'এখানেই শেষ';

  @override
  String challengeComplete(String name) {
    return 'চ্যালেঞ্জ সম্পন্ন: $name';
  }

  @override
  String get inviteToChallenge => 'কাউকে এই চ্যালেঞ্জে আমন্ত্রণ জানান';

  @override
  String inviteMessage(String name, String link) {
    return '$name, Ascend-এ: $link';
  }

  @override
  String get inviteHint => 'লিংকে শুধু চ্যালেঞ্জের নাম থাকে।';

  @override
  String get unknownChallenge =>
      'এই চ্যালেঞ্জ আপনার Ascend-এ নেই। আপডেট করলে কাজ হতে পারে।';

  @override
  String get milestones => 'মাইলফলক';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি সূরা মুখস্থ',
      one: 'প্রথম সূরা মুখস্থ',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'আম্মা পারা মুখস্থ';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count পারা মুখস্থ',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'পুরো কুরআন মুখস্থ';

  @override
  String get milestoneTeacher =>
      'এমন উস্তাদকে শোনান যিনি তা সত্যায়ন করতে পারেন।';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আপনি $count বার পুরো কুরআন পড়েছেন',
      one: 'আপনি পুরো কুরআন পড়েছেন',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'প্রথমটি আসবে আপনার প্রথম সূরার সঙ্গে।';

  @override
  String get hadithLastTwo =>
      'যে ব্যক্তি রাতে সূরা বাকারার শেষ দুই আয়াত পাঠ করে, তা তার জন্য যথেষ্ট।';

  @override
  String get hadithLastTwoSource => 'বুখারী 5009, মুসলিম 807';

  @override
  String get hadithKahf =>
      'যে ব্যক্তি সূরা কাহফের প্রথম দশ আয়াত মুখস্থ করে, সে দাজ্জাল থেকে রক্ষা পায়।';

  @override
  String get hadithKahfSource => 'মুসলিম 809';

  @override
  String get hadithMulk =>
      'কুরআনের ত্রিশ আয়াতের একটি সূরা এক ব্যক্তির জন্য সুপারিশ করেছে, যতক্ষণ না তাকে ক্ষমা করা হয়েছে। সেটি সূরা মুলক।';

  @override
  String get hadithMulkSource => 'তিরমিযী 2891';

  @override
  String get hadithMonth =>
      'নবী ﷺ আবদুল্লাহ ইবনে আমরকে এক মাসে কুরআন পড়তে বলেছিলেন। তিনি আরও বেশি পারবেন বললে, তিনি সাত দিনে পড়তে বলেন, এর কমে নয়।';

  @override
  String get hadithMonthSource => 'বুখারী 5054';

  @override
  String get hadithRamadan =>
      'জিবরীল রমজানের প্রতি রাতে নবী ﷺ-এর সঙ্গে সাক্ষাৎ করে তাঁর সঙ্গে কুরআন চর্চা করতেন।';

  @override
  String get hadithRamadanSource => 'বুখারী 1902, মুসলিম 2308';

  @override
  String get challengeLength => 'মেয়াদ';

  @override
  String get challengeRamadanLater => 'রমজানে এটি শুরু করা যাবে।';

  @override
  String get challengeNothingToReview => 'এখন কিছু পুনরাবৃত্তির দরকার নেই।';

  @override
  String get editAlarm => 'অ্যালার্ম সম্পাদনা';

  @override
  String get wakeForFajr => 'ফজরের জন্য উঠতে চান?';

  @override
  String get wakeForFajrReason =>
      'আপনি বন্ধ না করা পর্যন্ত অ্যালার্ম বাজে। হোম পেজের ঘণ্টাগুলো শুধু বিজ্ঞপ্তি পাঠায়।';

  @override
  String get wakeForFajrHint => 'পরে “অ্যালার্ম” থেকে এটি বদলানো যাবে।';

  @override
  String get countAnywhere => 'গুনতে যেকোনো জায়গায় ট্যাপ করুন।';

  @override
  String get done => 'সম্পন্ন';

  @override
  String get showNames => 'নাম দেখান';

  @override
  String get showStars => 'তারকা দেখান';

  @override
  String get on => 'চালু';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি জিকির',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'ঠিক সময়ে';

  @override
  String get more => 'আরও';

  @override
  String get chooseDays => 'দিন বাছুন';

  @override
  String get wholeMonth => 'পুরো মাস';

  @override
  String get firstTenDays => 'প্রথম 10 দিন';

  @override
  String get lastTenDays => 'শেষ 10 দিন';

  @override
  String firstTenDaysOf(String month) {
    return '$month মাসের প্রথম 10 দিন';
  }

  @override
  String lastTenDaysOf(String month) {
    return '$month মাসের শেষ 10 দিন';
  }

  @override
  String get arrangeHome => 'হোম সাজান';

  @override
  String get arrangeHomeHint => 'হোমের কোনো কার্ড চেপে ধরে অন্য জায়গায় সরান।';

  @override
  String hideCard(String name) {
    return '$name লুকান';
  }

  @override
  String get halfWidth => 'অর্ধেক প্রস্থ';

  @override
  String get fullWidth => 'পূর্ণ প্রস্থ';

  @override
  String get hiddenCards => 'লুকানো কার্ড';
}

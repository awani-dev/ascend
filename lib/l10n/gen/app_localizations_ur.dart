// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'نماز';

  @override
  String get navQuran => 'قرآن';

  @override
  String get navAthkar => 'اذکار';

  @override
  String get navAlarms => 'الارم';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'فجر';

  @override
  String get sunrise => 'طلوع آفتاب';

  @override
  String get dhuhr => 'ظہر';

  @override
  String get asr => 'عصر';

  @override
  String get maghrib => 'مغرب';

  @override
  String get isha => 'عشاء';

  @override
  String get jumuah => 'جمعہ';

  @override
  String get midnight => 'آدھی رات';

  @override
  String get lastThird => 'رات کا آخری تہائی حصہ';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منٹ',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گھنٹے',
      one: '$count گھنٹہ',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سیکنڈ',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'اگلی:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer $duration میں، $time پر';
  }

  @override
  String atTimeOf(String name) {
    return '$name کے وقت';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$name سے $offset پہلے';
  }

  @override
  String afterTime(String offset, String name) {
    return '$name کے $offset بعد';
  }

  @override
  String prayerNow(String prayer) {
    return '$prayer کا وقت ہو گیا';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $yearھ';
  }

  @override
  String get hijriMonth1 => 'محرم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربیع الاول';

  @override
  String get hijriMonth4 => 'ربیع الثانی';

  @override
  String get hijriMonth5 => 'جمادی الاولیٰ';

  @override
  String get hijriMonth6 => 'جمادی الثانیہ';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوال';

  @override
  String get hijriMonth11 => 'ذوالقعدہ';

  @override
  String get hijriMonth12 => 'ذوالحجہ';

  @override
  String get eventNewYear => 'اسلامی نیا سال';

  @override
  String get eventAshura => 'یومِ عاشورہ';

  @override
  String get eventRamadan => 'آغازِ رمضان';

  @override
  String get eventArafah => 'یومِ عرفہ';

  @override
  String get eventEidFitr => 'عید الفطر';

  @override
  String get eventEidAdha => 'عید الاضحیٰ';

  @override
  String get eventWhiteDay => 'ایامِ بیض';

  @override
  String get today => 'آج';

  @override
  String get day => 'دن';

  @override
  String get previousDay => 'پچھلا دن';

  @override
  String get nextDay => 'اگلا دن';

  @override
  String get previousMonth => 'پچھلا مہینہ';

  @override
  String get nextMonth => 'اگلا مہینہ';

  @override
  String get monthTable => 'پورا مہینہ دیکھیں';

  @override
  String get wholeDay => 'پورا دن دیکھیں';

  @override
  String get onlyPrayers => 'صرف نمازیں';

  @override
  String get otherTimesHint =>
      'طلوع آفتاب، چاشت، آدھی رات اور رات کا آخری تہائی حصہ، پورے دن کے صفحے پر۔';

  @override
  String get allTimesInSky => 'آسمان پر تمام اوقات';

  @override
  String get allTimesInSkyHint =>
      'ہوم کے اوپر سورج کے راستے پر طلوع آفتاب، چاشت، آدھی رات اور آخری تہائی۔';

  @override
  String get remindersStay => 'ان کی یاد دہانیاں آتی رہیں گی';

  @override
  String get doneToday => 'آج کا مکمل ہوا';

  @override
  String get calendar => 'کیلنڈر';

  @override
  String get chooseLocation => 'مقام منتخب کریں';

  @override
  String get locationNeeded =>
      'نماز کے اوقات دیکھنے کے لیے اپنا مقام منتخب کریں۔';

  @override
  String get timesUnavailable =>
      'اس دن کے لیے یہاں نماز کے اوقات کا حساب ممکن نہیں۔';

  @override
  String untilTime(String time) {
    return '$time تک';
  }

  @override
  String iqamaAt(String time) {
    return 'اقامت $time';
  }

  @override
  String movedTo(String place) {
    return 'لگتا ہے آپ $place میں ہیں۔';
  }

  @override
  String get update => 'یہ مقام استعمال کریں';

  @override
  String get qibla => 'قبلہ';

  @override
  String degreesFromNorth(int degrees) {
    return 'شمال سے $degrees°';
  }

  @override
  String get noCompass =>
      'اس فون میں کمپاس نہیں ہے۔ شمال سے زاویہ استعمال کریں۔';

  @override
  String get facingQibla => 'آپ قبلہ رخ ہیں۔';

  @override
  String get compassHint => 'فون کو ہموار پکڑیں، دھات اور مقناطیس سے دور۔';

  @override
  String get newAlarm => 'نیا الارم';

  @override
  String get noAlarms =>
      'نماز کے حساب سے الارم لگائیں، مثلاً فجر سے 30 منٹ پہلے۔ یہ ہر روز نماز کے وقت کے ساتھ بدلتا ہے۔';

  @override
  String get alarmDeleted => 'الارم حذف ہو گیا';

  @override
  String get undo => 'واپس لائیں';

  @override
  String get once => 'ایک بار';

  @override
  String get everyDay => 'ہر روز';

  @override
  String get ringsOnce => 'کوئی دن منتخب نہیں، اس لیے ایک بار بجے گا۔';

  @override
  String nextRings(String date, String time) {
    return 'اگلی بار بجے گا: $date، $time';
  }

  @override
  String get noNextRing => 'کب بجے گا، یہ دیکھنے کے لیے اپنا مقام منتخب کریں۔';

  @override
  String get anchor => 'کب';

  @override
  String get before => 'پہلے';

  @override
  String get after => 'بعد';

  @override
  String get offset => 'کتنا وقت';

  @override
  String get repeat => 'دہرائیں';

  @override
  String get label => 'نام';

  @override
  String get vibrate => 'تھرتھراہٹ';

  @override
  String get snooze => 'اسنوز';

  @override
  String get dismiss => 'بند کریں';

  @override
  String get stop => 'روکیں';

  @override
  String get snoozeLength => 'اسنوز کا دورانیہ';

  @override
  String get snoozeLimit => 'کتنی بار اسنوز';

  @override
  String get challenge => 'چیلنج';

  @override
  String get challengeNone => 'بٹن دبائیں';

  @override
  String get challengeShake => 'فون ہلائیں';

  @override
  String get challengeMath => 'سوال حل کریں';

  @override
  String get challengeAndroidOnly =>
      'iPhone کے الارم ہمیشہ سسٹم کا روکنے والا بٹن دکھاتے ہیں، اس لیے یہ صرف Android پر ہے۔';

  @override
  String get shakeToDismiss => 'بند کرنے کے لیے فون ہلائیں';

  @override
  String get solveToDismiss => 'بند کرنے کے لیے یہ حل کریں';

  @override
  String get missedAlarm => 'چھوٹا ہوا الارم';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get choose => 'یہ آواز استعمال کریں';

  @override
  String get sound => 'آواز';

  @override
  String get soundChime => 'گھنٹی';

  @override
  String get soundSoft => 'نرم';

  @override
  String get soundDawn => 'سحر';

  @override
  String get pickAudio => 'اس ڈیوائس سے آڈیو شامل کریں';

  @override
  String get iosSoundLimit =>
      'iPhone زیادہ سے زیادہ 30 سیکنڈ کی اطلاعی آواز چلاتا ہے۔';

  @override
  String increase(String label) {
    return '$label بڑھائیں';
  }

  @override
  String decrease(String label) {
    return '$label گھٹائیں';
  }

  @override
  String get morningAthkar => 'صبح کے اذکار';

  @override
  String get eveningAthkar => 'شام کے اذکار';

  @override
  String get afterPrayerAthkar => 'نماز کے بعد کے اذکار';

  @override
  String get athkarReminderBody => 'Ascend کھول کر پڑھنے کے لیے ٹیپ کریں۔';

  @override
  String get searchAthkar => 'اذکار تلاش کریں';

  @override
  String get allAthkar => 'تمام اذکار';

  @override
  String get timeForThis => 'ابھی ان کا وقت ہے';

  @override
  String get noResults => 'کچھ نہیں ملا';

  @override
  String get textSize => 'متن کا سائز';

  @override
  String get startAgain => 'دوبارہ شروع کریں';

  @override
  String get progress => 'پیش رفت';

  @override
  String get sessionDone => 'سب مکمل۔ اللہ قبول فرمائے۔';

  @override
  String get countRepetition => 'ایک بار گنیں';

  @override
  String get searchQuran => 'سورتیں اور آیات تلاش کریں';

  @override
  String get surahs => 'سورتیں';

  @override
  String get juz => 'پارہ';

  @override
  String get bookmarks => 'نشانیاں';

  @override
  String get meccan => 'مکی';

  @override
  String get medinan => 'مدنی';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آیات',
      one: '$count آیت',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'پارہ $number';
  }

  @override
  String hizbNumber(int number) {
    return 'حزب $number';
  }

  @override
  String pageNumber(int number) {
    return 'صفحہ $number';
  }

  @override
  String get noBookmarks => 'نشانی لگانے کے لیے پڑھتے وقت آیت پر ٹیپ کریں۔';

  @override
  String get addBookmark => 'نشانی لگائیں';

  @override
  String get removeBookmark => 'نشانی ہٹائیں';

  @override
  String get searchSettings => 'ترتیبات تلاش کریں';

  @override
  String get location => 'مقام';

  @override
  String get useGps => 'میرا مقام استعمال کریں';

  @override
  String get locating => 'آپ کا مقام تلاش کیا جا رہا ہے…';

  @override
  String get searchCity => 'شہر تلاش کریں';

  @override
  String get coordinates => 'محددات';

  @override
  String get enterCoordinates => 'محددات درج کریں';

  @override
  String get useCoordinates => 'یہ محددات استعمال کریں';

  @override
  String get latitude => 'عرض بلد';

  @override
  String get longitude => 'طول بلد';

  @override
  String get timeZone => 'ٹائم زون';

  @override
  String get invalidCoordinates =>
      'عرض بلد −90 سے 90 اور طول بلد −180 سے 180 کے درمیان ہونا چاہیے۔';

  @override
  String get locationDenied =>
      'Ascend کو مقام کی اجازت نہیں ہے۔ اپنا شہر تلاش کریں یا ترتیبات میں اجازت دیں۔';

  @override
  String get locationOff =>
      'اس فون پر لوکیشن بند ہے۔ اسے آن کریں یا اپنا شہر تلاش کریں۔';

  @override
  String get locationFailed =>
      'آپ کا مقام نہیں ملا۔ کھلی جگہ کوشش کریں یا اپنا شہر تلاش کریں۔';

  @override
  String get openSettings => 'ترتیبات کھولیں';

  @override
  String get autoUpdateLocation => 'سفر میں اپ ڈیٹ کریں';

  @override
  String get autoUpdateLocationHint =>
      'جب آپ کسی اور جگہ Ascend کھولیں تو وہ پہلے پوچھتا ہے۔';

  @override
  String get checkMethod =>
      'آپ دوسرے ملک میں ہیں۔ ترتیبات میں حساب کا طریقہ دیکھ لیں۔';

  @override
  String get calculation => 'نماز کے اوقات کا طریقہ';

  @override
  String get method => 'طریقہ';

  @override
  String get ownAngles => 'اپنے زاویے';

  @override
  String get ownAnglesHint =>
      'سورج افق سے کتنا نیچے ہے۔ آپ کی مسجد اپنے زاویے بتا سکتی ہے۔';

  @override
  String get fajrAngle => 'فجر کا زاویہ';

  @override
  String get ishaAngle => 'عشاء کا زاویہ';

  @override
  String get madhab => 'عصر کا وقت';

  @override
  String get madhabShafi => 'معیاری (شافعی، مالکی، حنبلی)';

  @override
  String get madhabHanafi => 'حنفی (بعد میں)';

  @override
  String get highLatitude => 'چھوٹی راتوں میں فجر اور عشاء';

  @override
  String get automatic => 'خودکار (تجویز کردہ)';

  @override
  String get middleOfNight => 'آدھی رات تک';

  @override
  String get seventhOfNight => 'رات کے پہلے اور آخری ساتویں حصے میں';

  @override
  String get twilightAngle => 'طریقے کے زاویے کے مطابق';

  @override
  String get useSuggested => 'میرے ملک کا عام طریقہ استعمال کریں';

  @override
  String get adjustments => 'اوقات میں کمی بیشی (منٹ)';

  @override
  String get iqama => 'اقامت';

  @override
  String get iqamaHint =>
      'ہوم پیج پر ہر نماز کے نیچے آپ کی مسجد کی اقامت دکھاتا ہے، اذان سے گن کر۔ یہ یاد نہیں دلاتا۔';

  @override
  String sermonAt(String time) {
    return 'خطبہ $time';
  }

  @override
  String get hasJumuah => 'جمعہ کے دن نمازِ جمعہ';

  @override
  String get hasJumuahHint =>
      'جمعہ کے دن ظہر کی جگہ جمعہ ہوتا ہے، اپنی یاد دہانیوں کے ساتھ۔ گھر پر ظہر پڑھتے ہوں تو اسے بند کریں۔';

  @override
  String get sermonFixed => 'خطبہ مقررہ وقت پر';

  @override
  String get dhuhrFixed => 'ظہر کی اقامت مقررہ وقت پر';

  @override
  String get fixedTime => 'مقررہ وقت';

  @override
  String get fixedTimeHint =>
      'پہلے اور بعد کی یاد دہانیاں اسی سے گنی جاتی ہیں۔ نماز کے وقت والی ظہر شروع ہونے پر ہی آتی ہے۔';

  @override
  String get dhuhrFixedHint =>
      'جن دنوں ظہر اس کے بعد شروع ہو، یہ استعمال نہیں ہوتا۔';

  @override
  String get off => 'بند';

  @override
  String get display => 'زبان اور ڈسپلے';

  @override
  String get language => 'زبان';

  @override
  String get clockFormat => 'وقت کا فارمیٹ';

  @override
  String get use12Hour => '12 گھنٹے کی گھڑی (AM/PM)';

  @override
  String get use24Hour => '24 گھنٹے کی گھڑی';

  @override
  String get arabicDigits => 'عربی ہندسے (٠١٢)';

  @override
  String get firstWeekday => 'ہفتے کا پہلا دن';

  @override
  String get appearance => 'ظاہری شکل';

  @override
  String get theme => 'تھیم';

  @override
  String get themeSystem => 'فون جیسی';

  @override
  String get themeLight => 'ہلکی';

  @override
  String get themeDark => 'گہری';

  @override
  String get pureBlack => 'مکمل سیاہ';

  @override
  String get pureBlackHint =>
      'گہری تھیم کے لیے۔ OLED اسکرین پر بیٹری بچا سکتا ہے۔';

  @override
  String get dynamicColor => 'وال پیپر کے رنگ';

  @override
  String get dynamicColorHint =>
      'نیچے کے نمایاں رنگ کے بجائے آپ کے وال پیپر کے رنگ لیتا ہے۔';

  @override
  String get accentColor => 'نمایاں رنگ';

  @override
  String get notifications => 'اطلاعات';

  @override
  String get allowReminders => 'یاد دہانیاں';

  @override
  String get persistentNotification => 'الٹی گنتی کی اطلاع';

  @override
  String get persistentAndroidHint =>
      'اگلی نماز کے ساتھ ایک خاموش اطلاع جو موجود رہتی ہے۔ ہٹانے پر، آن رہنے تک واپس آ جاتی ہے۔';

  @override
  String get persistentIosHint =>
      'iPhone مستقل اطلاع کی اجازت نہیں دیتا۔ Ascend اس کی جگہ لائیو ایکٹیویٹی استعمال کرتا ہے۔ iOS اسے تقریباً 8 گھنٹے بعد ختم کر دیتا ہے اور Ascend کھولنے پر یہ واپس آتی ہے۔ ویجیٹ ہمیشہ تازہ رہتے ہیں۔';

  @override
  String get showPersistent => 'اگلی نماز دکھائیں';

  @override
  String get showLiveActivity => 'لائیو ایکٹیویٹی دکھائیں';

  @override
  String get showAllPrayers => 'پھیلانے پر تمام نمازیں دکھائیں';

  @override
  String get showOnLockScreen => 'لاک اسکرین پر دکھائیں';

  @override
  String get reminders => 'یاد دہانیاں';

  @override
  String get defaultForAll => 'تمام نمازیں';

  @override
  String usesRuleOf(String name) {
    return '”$name“ جیسا';
  }

  @override
  String useRuleOf(String name) {
    return '”$name“ کی ترتیبات استعمال کریں';
  }

  @override
  String get enabled => 'یاد دلائیں';

  @override
  String get atTime => 'نماز کے وقت';

  @override
  String get delivery => 'اطلاع دینے کا طریقہ';

  @override
  String get deliverySilent => 'خاموش';

  @override
  String get deliveryStandard => 'آواز';

  @override
  String get deliveryAdhan => 'پوری اذان';

  @override
  String get adhanPlaceholderHint =>
      'آواز میں اپنی ریکارڈنگ منتخب کریں۔ تب تک ایک مختصر دھن بجتی ہے۔';

  @override
  String get quietHours => 'خاموش اوقات';

  @override
  String get quietHoursHint =>
      'ان گھنٹوں میں یاد دہانیاں آواز اور تھرتھراہٹ کے بغیر آتی ہیں، فجر بھی اگر ان میں ہو۔ الارم پھر بھی بجتے ہیں۔';

  @override
  String get from => 'شروع';

  @override
  String get to => 'ختم';

  @override
  String get silenceAdhan => 'اذان خاموش رکھیں';

  @override
  String get silenceAdhanHint =>
      'آپ کی ریکارڈنگ نہیں بجتی۔ یاد دہانی بغیر آواز آتی ہے۔';

  @override
  String get alarmDefaultsHint => 'نئے الارم انہی سے شروع ہوتے ہیں۔';

  @override
  String get volumeRamp => 'دھیمی شروعات';

  @override
  String get morningEnds => 'صبح کا اختتام';

  @override
  String get eveningStarts => 'شام کا آغاز';

  @override
  String get eveningEnds => 'شام کا اختتام';

  @override
  String get counter => 'کاؤنٹر';

  @override
  String get haptics => 'گنتے وقت تھرتھراہٹ';

  @override
  String get dailyReset => 'ہر روز نئے سرے سے';

  @override
  String get dailyResetHint =>
      'تمام اذکار کی گنتی فجر پر صاف ہو جاتی ہے، اور نماز کے بعد والوں کی ہر نماز پر۔';

  @override
  String get font => 'فونٹ';

  @override
  String get keepAwake => 'پڑھتے وقت اسکرین روشن رکھیں';

  @override
  String get hijriCalendar => 'ہجری کیلنڈر';

  @override
  String get maghribRule =>
      'ہجری دن مغرب سے شروع ہوتا ہے اور تاریخ اسی وقت بدلتی ہے۔';

  @override
  String get calendarSystem => 'کیلنڈر';

  @override
  String get ummAlQura => 'ام القریٰ (سعودی عرب)';

  @override
  String get tabular => 'مقررہ ترتیب';

  @override
  String get dayAdjustment => 'دنوں میں کمی بیشی';

  @override
  String get dayAdjustmentHint =>
      'اگر آپ کے ہاں مہینہ کسی اور دن شروع ہوا ہو تو استعمال کریں۔ رمضان، ایامِ بیض اور ہجری الارم بھی ساتھ بدلتے ہیں۔';

  @override
  String get reliability => 'الارم کا بجنا یقینی بنائیں';

  @override
  String get reliabilityAndroid =>
      'بعض فون بجلی بچانے کے لیے یاد دہانیاں اور الارم روک لیتے ہیں۔ یہاں سب کی اجازت دیں تاکہ وہ وقت پر آئیں۔';

  @override
  String get reliabilityIos =>
      'iPhone زیادہ سے زیادہ 64 آنے والی اطلاعات رکھتا ہے۔ Ascend کھلنے پر اور iOS کی اجازت ملنے پر انہیں پورا کرتا ہے، اس لیے ہر چند دن بعد ایپ کھولیں۔';

  @override
  String get permissions => 'اجازتیں';

  @override
  String get permissionNotifications => 'اطلاعات';

  @override
  String get permissionNotificationsWhy =>
      'اس کے بغیر کوئی یاد دہانی، الٹی گنتی یا الارم کی اسکرین ظاہر نہیں ہو سکتی۔';

  @override
  String get permissionExact => 'عین وقت کے الارم';

  @override
  String get permissionExactWhy =>
      'اس کے بغیر یاد دہانیاں اور الارم دیر سے آ سکتے ہیں۔';

  @override
  String get permissionFullScreen => 'پوری اسکرین کے الارم';

  @override
  String get permissionFullScreenWhy =>
      'بجتا ہوا الارم لاک اسکرین کے اوپر دکھاتا ہے۔';

  @override
  String get permissionSystemAlarms => 'سسٹم الارم';

  @override
  String get permissionSystemAlarmsWhy =>
      'iOS 26 اور بعد میں الارم خاموش موڈ میں بھی بجتے ہیں۔ پرانے ورژن بار بار اطلاع بھیجتے ہیں۔';

  @override
  String get battery => 'بلا پابندی بیٹری';

  @override
  String get batteryWhy =>
      'فون کو بجلی بچانے کے لیے یاد دہانیاں مؤخر کرنے سے روکتا ہے۔';

  @override
  String get backgroundRefresh => 'پس منظر میں ریفریش';

  @override
  String get backgroundRefreshWhy =>
      'تاکہ iOS آنے والی یاد دہانیاں پوری کر سکے۔';

  @override
  String makerSettings(String maker) {
    return '$maker کی پس منظر ترتیبات';
  }

  @override
  String get makerSettingsWhy =>
      'یہ فون پس منظر میں ایپس روک سکتا ہے۔ Ascend کو خود شروع ہونے دیں۔';

  @override
  String get allow => 'اجازت دیں';

  @override
  String get allowed => 'اجازت ہے';

  @override
  String get open => 'کھولیں';

  @override
  String get rescheduleNow => 'سب کچھ دوبارہ سیٹ کریں';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders یاد دہانیاں اور $alarms الارم سیٹ ہیں';
  }

  @override
  String get diagnostics => 'آگے';

  @override
  String scheduledCount(int count) {
    return 'اس فون پر $count سیٹ ہیں';
  }

  @override
  String get fastingToday => 'آج روزہ ہے؟';

  @override
  String get yes => 'ہاں';

  @override
  String get no => 'نہیں';

  @override
  String get fasting => 'روزہ ہے';

  @override
  String get changeAnswer => 'جواب بدلیں';

  @override
  String get northShort => 'ش';

  @override
  String get preview => 'جھلک';

  @override
  String get notificationTextHint =>
      'اطلاعات کا متن آپ کے فون کے فونٹ سائز کے مطابق ہوتا ہے۔';

  @override
  String get notificationIcon => 'اطلاع کا آئیکن';

  @override
  String get iconMoon => 'آج رات کا چاند';

  @override
  String get iconPrayer => 'اگلی نماز';

  @override
  String get iconSymbol => 'Ascend کی علامت';

  @override
  String get appIcon => 'ایپ آئیکن';

  @override
  String get iconGraphite => 'گریفائٹ';

  @override
  String get iconCobalt => 'کوبالٹ';

  @override
  String get iconNavy => 'گہرا نیلا';

  @override
  String get iconWhite => 'سفید';

  @override
  String get iconBlack => 'سیاہ';

  @override
  String get iconEmerald => 'زمردی';

  @override
  String get iconDome => 'گنبد';

  @override
  String get iconCrescent => 'ہلال';

  @override
  String get iconGateway => 'دروازہ';

  @override
  String get iconStar => 'ستارہ';

  @override
  String get appIconHint =>
      'نیا آئیکن ایپ سے نکلنے کے کچھ لمحوں بعد ظاہر ہوتا ہے۔';

  @override
  String get notificationColor => 'اطلاع کا رنگ';

  @override
  String get iftarCountdown => 'افطار کی الٹی گنتی';

  @override
  String get iftarCountdownHint => 'روزے کے دنوں میں، فجر سے مغرب تک۔';

  @override
  String get showMoon => 'تاریخ کے ساتھ چاند';

  @override
  String get reminderLook => 'یاد دہانی میں کیا دکھے';

  @override
  String get reminderCountdownHint => 'پیشگی یاد دہانی میں، نماز تک باقی وقت۔';

  @override
  String get popUp => 'اسکرین پر ابھرے';

  @override
  String get popUpHint =>
      'بند ہو تو یاد دہانیاں سیدھی اطلاعات کے پینل میں جاتی ہیں۔ پوری اذان اور الارم ہمیشہ ابھرتے ہیں تاکہ آپ انہیں روک سکیں۔';

  @override
  String get removeAfter => 'اتنی دیر بعد ہٹائیں';

  @override
  String get keepUntilDismissed => 'ہٹائے جانے تک';

  @override
  String get colorAmber => 'عنبری';

  @override
  String get colorNeutral => 'سادہ';

  @override
  String get tryNotification => 'اطلاع آزمائیں';

  @override
  String get notificationsBlocked =>
      'Ascend کی اطلاعات بند ہیں۔ فون کی ترتیبات میں آن کریں۔';

  @override
  String get phoneNotificationSettings => 'فون کی اطلاعاتی ترتیبات';

  @override
  String get phoneNotificationSettingsHint =>
      'آپ کا فون بھی ہر قسم کی اطلاع کو خاموش یا پوشیدہ کر سکتا ہے۔';

  @override
  String get shownDetails => 'ویجیٹس کیا دکھاتے ہیں';

  @override
  String get showHijriDate => 'ہجری تاریخ';

  @override
  String get showCity => 'شہر';

  @override
  String get showSunrise => 'فہرست میں طلوع آفتاب شامل کریں';

  @override
  String get showCountdown => 'باقی وقت';

  @override
  String get showPrayerList => 'تمام نمازوں کے اوقات';

  @override
  String get showPrayerListHint => 'چوڑا ویجیٹ درکار ہے، تقریباً 4 کالم۔';

  @override
  String get homeWidget => 'ہوم اسکرین ویجیٹ';

  @override
  String get addWidget => 'ہوم اسکرین پر شامل کریں';

  @override
  String get addWidgetFailed =>
      'آپ کی ہوم اسکرین یہاں سے شامل نہیں کر سکتی۔ ہوم اسکرین کو دبا کر رکھیں اور ویجیٹس منتخب کریں۔';

  @override
  String get background => 'پس منظر';

  @override
  String get opacity => 'پس منظر کی دھندلاہٹ';

  @override
  String get askOnHome => 'پوچھیں کہ میرا روزہ ہے یا نہیں';

  @override
  String get askOnHomeHint =>
      'منصوبے سے باہر کے دنوں میں ہوم پیج پوچھتا ہے۔ ہاں کہنے پر وہ افطار تک گنتا ہے۔';

  @override
  String get fastingRemindersHint =>
      'یہ آپ کے منصوبے کے دنوں میں آتی ہیں۔ افطار کی یاد دہانیاں تب بھی آتی ہیں جب آپ ہوم پیج پر بتائیں کہ آپ کا روزہ ہے۔';

  @override
  String get suhoorReminder => 'سحری ختم ہونے سے پہلے';

  @override
  String get iftarReminder => 'افطار سے پہلے';

  @override
  String get iftarNowReminder => 'افطار کے وقت';

  @override
  String get fastingDays => 'روزوں کا منصوبہ';

  @override
  String get fastingDaysHint =>
      'ان دنوں Ascend آپ کو روزے سے سمجھتا ہے، جب تک آپ ہوم اسکرین پر نہیں نہ کہیں۔ عید اور ایامِ تشریق کبھی شامل نہیں ہوتے۔';

  @override
  String get fastMondayThursday => 'پیر اور جمعرات';

  @override
  String get fastWhiteDays => 'ایامِ بیض';

  @override
  String get suhoor => 'سحری';

  @override
  String get iftar => 'افطار';

  @override
  String suhoorEndsIn(String time) {
    return 'سحری ختم ہونے میں $time';
  }

  @override
  String iftarIn(String time) {
    return 'افطار میں $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'دن ختم ہونے میں $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'رات ختم ہونے میں $time';
  }

  @override
  String get breakFast => 'افطار کا وقت ہو گیا';

  @override
  String get remindersOff =>
      'اطلاعات کی ترتیبات میں یاد دہانیاں بند ہیں، اس لیے یہ نہیں آئیں گی۔';

  @override
  String get fastCompleted => 'روزہ مکمل';

  @override
  String get notFasting => 'روزہ نہیں';

  @override
  String get nextHolidays => 'اگلے اسلامی دن';

  @override
  String get holidaysHint =>
      'تاریخیں حسابی ہیں۔ مقامی رویتِ ہلال سے ایک دو دن کا فرق ہو سکتا ہے۔';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن بعد',
      one: 'کل',
      zero: 'آج',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'الٹی گنتی اگلی نماز پر جاتی ہے';

  @override
  String get nothingScheduled => 'کچھ سیٹ نہیں ہے۔';

  @override
  String get data => 'آپ کا ڈیٹا';

  @override
  String get exportSettings => 'بیک اپ لیں';

  @override
  String get exportHint =>
      'آپ کا سب کچھ ایک فائل میں محفوظ کرتا ہے: ترتیبات، مقام، الارم، روزوں کا منصوبہ، نشانیاں، پڑھنے کی پیش رفت، گنتی، آپ کی شامل کردہ آوازیں اور ایپ کا آئیکن۔';

  @override
  String get exported => 'بیک اپ محفوظ ہو گیا';

  @override
  String get importSettings => 'بیک اپ بحال کریں';

  @override
  String get imported => 'بیک اپ بحال ہو گیا';

  @override
  String get importFailed =>
      'یہ فائل بحال نہیں ہو سکتی۔ ”بیک اپ لیں“ سے بنی فائل منتخب کریں۔ اگر وہ نئے Ascend کی ہے تو پہلے ایپ اپ ڈیٹ کریں۔';

  @override
  String get resetSettings => 'ترتیبات ری سیٹ کریں';

  @override
  String get resetHint =>
      'آپ کا روزوں کا منصوبہ، اوقات کی درستیاں، یاد دہانیاں اور باقی تمام ترتیبات مٹا دیتا ہے۔ مقام، زبان، الارم اور نشانیاں باقی رہتی ہیں۔';

  @override
  String get about => 'تعارف';

  @override
  String get support => 'ترقی میں تعاون کریں';

  @override
  String get supportHint => 'رضاکارانہ تعاون · patreon.com کھلتا ہے';

  @override
  String get supportMission =>
      'Ascend سب کے لیے مفت ہے، بغیر اشتہارات اور بغیر اکاؤنٹ کے۔ اگر یہ آپ کے کام آتا ہے تو آپ اس کی ترقی کے اخراجات میں تعاون کر سکتے ہیں۔';

  @override
  String get supportFree =>
      'تمام سہولتیں مفت ہیں۔ تعاون رضاکارانہ ہے اور اس سے ایپ میں کچھ اضافی نہیں کھلتا۔';

  @override
  String get openPatreon => 'Patreon کھولیں';

  @override
  String get supportThanks => 'خوشی ہے کہ آج یہ کام آیا';

  @override
  String get supportAsk =>
      'Ascend سب کے لیے مفت ہے۔ چاہیں تو اسے ایسا ہی رکھنے میں مدد کر سکتے ہیں۔';

  @override
  String get maybeLater => 'شاید بعد میں';

  @override
  String get supportLater =>
      'ہم دوبارہ نہیں پوچھیں گے۔ یہ آپ کو ترتیبات میں ہمیشہ ملے گا۔';

  @override
  String get version => 'ورژن';

  @override
  String get licenses => 'لائسنس';

  @override
  String get credits => 'اظہارِ تشکر';

  @override
  String get offlinePromise =>
      'Ascend مکمل طور پر آپ کے فون پر چلتا ہے۔ یہ کبھی انٹرنیٹ سے نہیں جڑتا۔';

  @override
  String get privacyPolicy => 'رازداری کی پالیسی';

  @override
  String get privacyPolicyHint => 'انگریزی میں · براؤزر میں کھلتی ہے';

  @override
  String get welcome => 'Ascend میں خوش آمدید';

  @override
  String get whereAreYou => 'آپ کہاں ہیں؟';

  @override
  String get locationReason =>
      'نماز کے اوقات آپ کے مقام پر منحصر ہیں۔ یہ معلومات اسی فون پر رہتی ہیں۔';

  @override
  String get howCalculated => 'اوقات کا حساب کیسے ہو؟';

  @override
  String get methodReason =>
      'آپ کے علاقے میں یہی طریقہ عام ہے۔ اپنی مسجد سے ملا لیں اور ضرورت ہو تو بدلیں۔';

  @override
  String get stayOnTime => 'وقت پر رہیں';

  @override
  String get permissionsReason =>
      'اس کی اجازت دیں تاکہ یاد دہانیاں اور الارم دیر سے نہ آئیں۔ بعد میں ترتیبات میں بدل سکتے ہیں۔';

  @override
  String get back => 'واپس';

  @override
  String get start => 'شروع کریں';

  @override
  String get channelReminders => 'یاد دہانیاں';

  @override
  String get channelSilent => 'خاموش یاد دہانیاں';

  @override
  String get channelAdhan => 'پوری اذان';

  @override
  String get repeatWeekly => 'ہفتہ وار';

  @override
  String get repeatInterval => 'ہر چند دن';

  @override
  String get repeatMonthly => 'ماہانہ';

  @override
  String get repeatDates => 'منتخب تاریخیں';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہر $count ہفتے بعد',
      one: 'ہر ہفتے',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہر $count دن بعد',
      one: 'ہر روز',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'کتنی بار';

  @override
  String get startingOn => 'آغاز';

  @override
  String monthlyOn(String days) {
    return 'ہر مہینے: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'ہر ہجری مہینے: $days';
  }

  @override
  String get hijriMonths => 'ہجری مہینے استعمال کریں';

  @override
  String get monthDayHint =>
      'جن مہینوں میں منتخب دن نہ ہو وہ چھوڑ دیے جاتے ہیں۔';

  @override
  String get addDate => 'تاریخ شامل کریں';

  @override
  String get removeDate => 'یہ تاریخ ہٹائیں';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تاریخیں',
      one: '$count تاریخ',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'ہر دن کے لیے الگ وقت';

  @override
  String get noUpcoming => 'کوئی آنے والا دن نہیں۔ کم از کم ایک منتخب کریں۔';

  @override
  String get clockTime => 'گھڑی کا وقت';

  @override
  String get ringAt => 'بجنے کا وقت';

  @override
  String get duha => 'چاشت';

  @override
  String get fajrEnded => 'فجر کا وقت ختم ہو گیا';

  @override
  String get otherTimes => 'دیگر اوقات';

  @override
  String get duhaHint =>
      'چاشت طلوع آفتاب کے تقریباً 15 منٹ بعد شروع ہوتی ہے اور سورج کے بلند ترین مقام سے گزرنے سے تقریباً 10 منٹ پہلے ختم ہوتی ہے۔';

  @override
  String get monochrome => 'یک رنگ';

  @override
  String get tasbeeh => 'ذکر کاؤنٹر';

  @override
  String get tasbeehHint => 'ذکر گنیں، حوالے کے ساتھ';

  @override
  String get beforeSleep => 'سونے سے پہلے';

  @override
  String get goal => 'میرا ہدف';

  @override
  String get noGoal => 'کوئی ہدف نہیں';

  @override
  String get noNarratedCount =>
      'اس کے لیے کوئی تعداد منقول نہیں، اس لیے ہدف آپ کا اپنا انتخاب ہے۔';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دور مکمل',
      zero: 'ابھی کوئی دور نہیں',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'آج: $count';
  }

  @override
  String get undoCount => 'ایک واپس لیں';

  @override
  String get moon => 'چاند';

  @override
  String get moonNew => 'نیا چاند';

  @override
  String get moonWaxingCrescent => 'بڑھتا ہلال';

  @override
  String get moonFirstQuarter => 'پہلا چوتھائی';

  @override
  String get moonWaxingGibbous => 'بڑھتا چاند';

  @override
  String get moonFull => 'پورا چاند';

  @override
  String get moonWaningGibbous => 'گھٹتا چاند';

  @override
  String get moonLastQuarter => 'آخری چوتھائی';

  @override
  String get moonWaningCrescent => 'گھٹتا ہلال';

  @override
  String moonLit(String percent) {
    return '$percent روشن';
  }

  @override
  String get nextPhases => 'اگلے مراحل';

  @override
  String get moonHint =>
      'آپ کے ٹائم زون کے مطابق حساب۔ ہجری مہینہ نئے ہلال سے شروع ہوتا ہے، نئے چاند کے ایک یا زیادہ دن بعد، اس لیے تاریخیں کچھ مختلف ہیں۔';

  @override
  String get chooseDhikr => 'دوسرا ذکر منتخب کریں';

  @override
  String get hapticStrength => 'تھرتھراہٹ کی طاقت';

  @override
  String get hapticMilestones => 'صرف گنتی مکمل ہونے پر';

  @override
  String get hapticMilestonesHint =>
      'ہر گنتی پر نہیں، بلکہ جملہ یا دور مکمل ہونے پر تھرتھراتا ہے۔';

  @override
  String get hapticHint => 'خاموش موڈ میں تھرتھراہٹ نہیں ہوتی۔';

  @override
  String get hapticUnsupported => 'یہ ڈیوائس تھرتھرا نہیں سکتی۔';

  @override
  String resetToDefault(String label) {
    return '$label ری سیٹ کریں';
  }

  @override
  String get motionAndProgress => 'اینیمیشن اور پیش رفت';

  @override
  String get animationSpeed => 'اینیمیشن کی رفتار';

  @override
  String get progressThickness => 'پیش رفت کی پٹی کی موٹائی';

  @override
  String get tapToTry => 'آزمانے کے لیے نمبر پر ٹیپ کریں';

  @override
  String get alarmVolume => 'الارم کی آواز';

  @override
  String get adhanVolume => 'آپ کی اپنی آوازوں کی سطح';

  @override
  String get volumeHint => '100% فون کے الارم کی آواز جتنی بلند ہے۔';

  @override
  String get listen => 'سنیں';

  @override
  String get custom => 'اپنی قدر';

  @override
  String numberRange(String min, String max) {
    return '$min سے $max تک';
  }

  @override
  String get arabicFont => 'عربی فونٹ';

  @override
  String get interfaceFont => 'ایپ کا فونٹ';

  @override
  String get phoneFont => 'فون کا فونٹ';

  @override
  String get defaultLabel => 'طے شدہ';

  @override
  String get fontSample => 'بہترین کلام اللہ کا ذکر ہے۔';

  @override
  String get interfaceFontHint =>
      'مینو، عنوانات اور ترجمے کے لیے۔ جن فونٹس میں یہ حروف نہیں، وہ فون کا فونٹ استعمال کرتے ہیں۔';

  @override
  String get quranFontHint =>
      'صرف وہ فونٹ دکھائے جاتے ہیں جن میں رسمِ عثمانی کی تمام علامات ہیں۔';

  @override
  String get minutesUnit => 'منٹ';

  @override
  String get hapticFollow => 'فون کی چھونے والی تھرتھراہٹ کے مطابق';

  @override
  String get hapticFollowHint =>
      'فون کی ترتیبات میں یہ بند ہو تو گنتے وقت بھی تھرتھراہٹ نہیں ہوتی۔';

  @override
  String get deliveryVibrate => 'صرف تھرتھراہٹ';

  @override
  String get vibration => 'تھرتھراہٹ';

  @override
  String get vibrationBrief => 'مختصر';

  @override
  String get vibrationNormal => 'معمول';

  @override
  String get vibrationLong => 'طویل';

  @override
  String get vibrationPulsing => 'وقفے وقفے سے';

  @override
  String get dnd => 'نماز کے دوران خاموشی';

  @override
  String get dndSwitch => 'نماز کے دوران فون خاموش رکھیں';

  @override
  String get dndHint =>
      'ہر نماز پر ڈسٹرب نہ کریں آن کرتا ہے، پھر بند کر دیتا ہے۔ آپ نے خود آن کیا ہو تو آن رہتا ہے۔';

  @override
  String get dndPrayers => 'نمازیں';

  @override
  String get dndStart => 'اذان کے کتنی دیر بعد';

  @override
  String get dndLength => 'دورانیہ';

  @override
  String dndFromAdhan(String length) {
    return 'اذان سے، $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return 'اذان کے $minutes بعد، $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'اقامت سے، $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'خطبے سے، $length';
  }

  @override
  String get dndTarawih => 'تراویح کے ساتھ عشاء کا دورانیہ';

  @override
  String get dndTarawihHint => 'صرف رمضان میں۔ بند ہو تو باقی دنوں جتنا۔';

  @override
  String get dndTimesHint =>
      'اقامت کا وقت مقرر ہو تو اسی وقت شروع ہوتا ہے۔ کسی نماز کو اپنا وقت دینے کے لیے اس پر ٹیپ کریں۔';

  @override
  String get dndAllows => 'پھر بھی کیا آئے';

  @override
  String get dndPriority => 'جو میرا فون اجازت دے';

  @override
  String get dndAlarmsOnly => 'صرف الارم';

  @override
  String get dndAllowsHint =>
      'فون کی ڈسٹرب نہ کریں ترتیبات میں لوگ اور ایپس منتخب کریں۔ اس دوران Ascend کی یاد دہانیاں خاموش رہتی ہیں۔';

  @override
  String get permissionDnd => 'ڈسٹرب نہ کریں کی اجازت';

  @override
  String get permissionDndWhy =>
      'تاکہ Ascend ڈسٹرب نہ کریں کو آن اور آف کر سکے۔';

  @override
  String get dndTurnsOn => 'ڈسٹرب نہ کریں آن ہوتا ہے';

  @override
  String get dndTurnsOff => 'ڈسٹرب نہ کریں بند ہوتا ہے';

  @override
  String get readingLayout => 'ترتیبِ متن';

  @override
  String get layoutFlowing => 'مسلسل متن';

  @override
  String get pageColor => 'صفحے کا رنگ';

  @override
  String get pageApp => 'ایپ جیسا';

  @override
  String get pageSepia => 'سیپیا';

  @override
  String get pageNight => 'گرم گہرا';

  @override
  String get goTo => 'یہاں جائیں';

  @override
  String get page => 'صفحہ';

  @override
  String get textAndPage => 'متن اور صفحہ';

  @override
  String get copyVerse => 'آیت کاپی کریں';

  @override
  String get copied => 'کاپی ہو گیا';

  @override
  String get highLatitudeHint =>
      'چھوٹی راتوں کے لیے کوئی دوسرا انتخاب مدد دے سکتا ہے۔';

  @override
  String get openCalculation => 'نماز کے اوقات کا طریقہ کھولیں';

  @override
  String hoursShort(int count) {
    return '$count گھ';
  }

  @override
  String minutesShort(int count) {
    return '$count م';
  }

  @override
  String secondsShort(int count) {
    return '$count سیکنڈ';
  }

  @override
  String get firstReading => 'میری تلاوت';

  @override
  String get readings => 'تلاوتیں';

  @override
  String get readingsHint =>
      'ہوم سے قرآن کھولنے پر آپ کی جگہ محفوظ رہتی ہے اور ہدف میں شمار ہوتا ہے۔ کوئی سورت، نشانی یا تلاش کا نتیجہ کھولنے سے کچھ نہیں بدلتا۔';

  @override
  String get newReading => 'نئی تلاوت';

  @override
  String get editReading => 'تلاوت میں ترمیم';

  @override
  String get readingName => 'نام';

  @override
  String get readingNameHint => 'مثلاً حفظ';

  @override
  String get startsAt => 'یہاں سے شروع';

  @override
  String get lastVerseRead => 'آخری پڑھی ہوئی آیت';

  @override
  String get surah => 'سورت';

  @override
  String get verse => 'آیت';

  @override
  String get deleteReading => 'تلاوت حذف کریں';

  @override
  String get deleteReadingHint =>
      'اس کی جگہ اور پیش رفت حذف ہو جائے گی۔ آپ کا ہدف اور مسلسل دن باقی رہیں گے۔';

  @override
  String yourPlace(String place) {
    return 'آپ کی جگہ: $place';
  }

  @override
  String get continueLabel => 'جاری رکھیں';

  @override
  String get startReading => 'پڑھنا شروع کریں';

  @override
  String quartersOf(String juz) {
    return '$juz کے چوتھائی حصے';
  }

  @override
  String get bookmarkRemoved => 'نشانی ہٹا دی گئی';

  @override
  String get accuracyHigh => 'زیادہ درستی';

  @override
  String get accuracyMedium => 'درمیانی درستی';

  @override
  String get accuracyLow => 'کم درستی';

  @override
  String get accuracyUnknown => 'یہ فون اپنی درستی نہیں بتاتا';

  @override
  String accuracyWithin(String degrees) {
    return 'تقریباً $degrees° کے اندر';
  }

  @override
  String get calibrateHint =>
      'بہتر ہونے تک فون کو چند بار انگریزی آٹھ کی شکل میں گھمائیں۔';

  @override
  String get magnetNearby =>
      'شاید قریب کوئی مقناطیسی چیز ہے۔ دھات اور اسپیکر سے دور ہوں اور مقناطیسی کور اتاریں۔ پھر فون کو انگریزی آٹھ کی شکل میں گھمائیں۔';

  @override
  String get compassUnreliable => 'ابھی کمپاس پر بھروسہ نہ کریں۔';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return '$duration میں بجے گا';
  }

  @override
  String get vibrateOnlyHint =>
      'یاد دہانیاں آواز یا اذان کی جگہ تھرتھراتی ہیں۔ الارم پھر بھی بجتے ہیں۔';

  @override
  String get layoutVerses => 'آیات کی فہرست';

  @override
  String get layoutAyah => 'ایک ایک آیت';

  @override
  String get dailyGoal => 'روزانہ کا ہدف';

  @override
  String get dailyGoalHint =>
      'ہوم سے قرآن کھول کر پڑھی گئی آیات شمار ہوتی ہیں، ہر ایک دن میں ایک بار۔ یہ صرف آپ کو نظر آتا ہے۔';

  @override
  String versesToday(String count, String goal) {
    return 'آج $goal میں سے $count آیات';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مسلسل $count دن',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'آج کا ہدف مکمل';

  @override
  String surahFinished(String surah) {
    return '$surah مکمل';
  }

  @override
  String get quranFinished => 'آپ نے پورا قرآن مکمل کر لیا';

  @override
  String get quranFinishedDetail => 'آپ کی اگلی تلاوت اب شروع ہوتی ہے۔';

  @override
  String get toYourRight => 'آپ کے دائیں';

  @override
  String get toYourLeft => 'آپ کے بائیں';

  @override
  String get backToTop => 'اوپر جائیں';

  @override
  String get returnToVerse => 'واپس جائیں';

  @override
  String get gregorian => 'عیسوی';

  @override
  String get hijri => 'ہجری';

  @override
  String get monthTitle => 'مہینے کے اوقات';

  @override
  String get downloadTimes => 'نماز کے اوقات ڈاؤن لوڈ کریں';

  @override
  String get ownPeriod => 'کوئی اور مدت';

  @override
  String get filePdf => 'پرنٹ کے لیے PDF';

  @override
  String get fileCalendar => 'کیلنڈر ایپ';

  @override
  String get fileCalendarHint =>
      'ہر نماز آپ کے کیلنڈر میں شامل کرتا ہے۔ یہاں جگہ یا طریقہ بدلنے سے اندراجات نہیں بدلتے۔';

  @override
  String get importHint =>
      'اس فون کی ترتیبات، الارم، نشانیاں اور پیش رفت بدل دیتا ہے۔';

  @override
  String get prayerTimes => 'نماز کے اوقات';

  @override
  String get saveAthkar => 'یہ اذکار محفوظ کریں';

  @override
  String get saved => 'محفوظ شدہ';

  @override
  String get share => 'شیئر کریں';

  @override
  String get asImage => 'تصویر کے طور پر شیئر یا محفوظ کریں';

  @override
  String get imageSquare => 'مربع';

  @override
  String get imagePortrait => 'عمودی';

  @override
  String get imageStory => 'اسٹوری';

  @override
  String get translation => 'ترجمہ';

  @override
  String get translationHint =>
      'انگریزی میں، قرآن، اذکار اور کاؤنٹر کی عربی کے نیچے۔';

  @override
  String get translationByTap => 'مسلسل متن میں پڑھنے کے لیے آیت پر ٹیپ کریں۔';

  @override
  String get transliteration => 'رومن حروف میں تلفظ';

  @override
  String get reward => 'فضیلت';

  @override
  String get transliterationHint =>
      'عربی کا تلفظ لاطینی حروف میں، کاؤنٹر اور صبح، شام اور نماز کے بعد کے اذکار کے لیے۔';

  @override
  String get belowArabic => 'عربی متن کے نیچے';

  @override
  String get sizeBelowArabic => 'عربی متن کے نیچے کا سائز';

  @override
  String get rewardHint =>
      'حدیث میں بیان کی گئی فضیلت، یا اس کے بارے میں ایک نوٹ۔';

  @override
  String get meaningAndTafsir => 'معنی اور تفسیر';

  @override
  String get textColor => 'متن کا رنگ';

  @override
  String get alignLeft => 'بائیں جانب';

  @override
  String get alignCenter => 'درمیان میں';

  @override
  String get alignRight => 'دائیں جانب';

  @override
  String get fileFailed => 'یہ نہیں ہو سکا۔ شاید فون بھرا ہوا ہے۔';

  @override
  String get gradeSahih => 'صحیح (مستند)';

  @override
  String get gradeHasan => 'حسن (قابلِ قبول)';

  @override
  String get companionWords => 'ایک صحابی کے الفاظ';

  @override
  String get openSource => 'ماخذ براؤزر میں کھولیں';

  @override
  String get noBrowser => 'اس فون میں کوئی ایپ یہ لنک نہیں کھول سکتی۔';

  @override
  String get narratedIn => 'کہاں مروی ہے';

  @override
  String get suggestions => 'تجاویز';

  @override
  String get topicDaily => 'روزمرہ زندگی';

  @override
  String get topicFood => 'کھانا اور روزہ';

  @override
  String get topicHajj => 'حج اور قربانی';

  @override
  String get topicHardship => 'پریشانی اور حفاظت';

  @override
  String get topicIllness => 'بیماری اور موت';

  @override
  String get topicPeople => 'لوگ اور مجلسیں';

  @override
  String get topicPraise => 'مغفرت اور حمد';

  @override
  String get topicPrayer => 'نماز اور مسجد';

  @override
  String get topicSleep => 'سونا اور جاگنا';

  @override
  String get topicTravel => 'سفر';

  @override
  String get topicWeather => 'موسم اور نیا چاند';

  @override
  String get unsaveAthkar => 'محفوظ سے ہٹائیں';

  @override
  String untilNext(String prayer) {
    return '$prayer تک';
  }

  @override
  String get widgetNextHint => 'اگلی نماز، اس کا وقت اور کتنا وقت باقی ہے۔';

  @override
  String get widgetDay => 'آج کی نمازیں';

  @override
  String get widgetDayHint => 'پانچوں نمازوں کے اوقات، اگلی نماز نمایاں۔';

  @override
  String get timesNeedUpdate => 'اوقات کو اپ ڈیٹ کرنا ہے';

  @override
  String get tapToOpen => 'Ascend کھولنے کے لیے تھپتھپائیں';

  @override
  String get chooseCity => 'اپنا شہر منتخب کریں';

  @override
  String get deleteAlarm => 'الارم حذف کریں';

  @override
  String get sortAlarms => 'الارم ترتیب دیں';

  @override
  String get sortNextRing => 'اگلا بجنے والا';

  @override
  String get sortTimeOfDay => 'دن کا وقت';

  @override
  String get sortName => 'نام';

  @override
  String get sortAdded => 'شامل کرنے کی تاریخ';

  @override
  String get soonestFirst => 'قریب ترین پہلے';

  @override
  String get latestFirst => 'سب سے دیر والا پہلے';

  @override
  String get earliestFirst => 'سب سے جلدی والا پہلے';

  @override
  String get nameUp => 'ا سے ے';

  @override
  String get nameDown => 'ے سے ا';

  @override
  String get oldestFirst => 'پرانا پہلے';

  @override
  String get newestFirst => 'نیا پہلے';

  @override
  String get testAlarm => 'الارم کی جانچ';

  @override
  String get testAlarmHint =>
      'اوپر کی آواز اور اختیارات کے ساتھ، آپ کے الارم کی طرح ایک بار بجتا ہے۔ آپ کے الارم جوں کے توں رہتے ہیں۔ لاک اسکرین دیکھنے کے لیے فون لاک کریں۔';

  @override
  String get testDelay => 'کتنی دیر بعد بجے';

  @override
  String get startTest => 'جانچ شروع کریں';

  @override
  String get cancelTest => 'جانچ منسوخ کریں';

  @override
  String get alarmProblems => 'الارم کو کیا روک سکتا ہے';

  @override
  String get noAlarmProblems => 'الارم کو روکنے والی کوئی چیز نہیں ملی۔';

  @override
  String get alarmVolumeLow => 'الارم کی آواز سب سے کم ہے';

  @override
  String get alarmVolumeLowWhy =>
      'ہو سکتا ہے الارم سنائی نہ دے۔ فون کی آواز کی ترتیبات میں اسے بڑھائیں۔';

  @override
  String get alarmsSilenced => 'ڈسٹرب نہ کریں الارم روک رہا ہے';

  @override
  String get alarmsSilencedWhy =>
      'جب تک یہ اس طرح آن ہے، الارم خاموش رہیں گے۔ اس کی ترتیبات میں الارم کی اجازت دیں۔';

  @override
  String get alarmScreenBlocked => 'الارم کی اطلاعات محدود ہیں';

  @override
  String get alarmScreenBlockedWhy =>
      'بجتا الارم شاید لاک اسکرین پر نظر نہ آئے۔';

  @override
  String get sharedWithMorning => 'یہ صبح کے اذکار میں بھی گنا جاتا ہے۔';

  @override
  String get compassName => 'قطب نما';

  @override
  String metersShort(String number) {
    return '$number میٹر';
  }

  @override
  String kilometersShort(String number) {
    return '$number کلومیٹر';
  }

  @override
  String get qiblaTooClose => 'کعبہ کے بہت قریب: اس سے سمت معلوم نہیں ہو سکتی۔';

  @override
  String fastNext(String date) {
    return 'اگلا روزہ: $date';
  }

  @override
  String get fastNone => 'کوئی دن طے نہیں';

  @override
  String get repeatYearly => 'سالانہ';

  @override
  String get fastDawud => 'صومِ داؤد';

  @override
  String get fastDawudHint => 'ایک دن روزہ، اگلے دن نہیں';

  @override
  String get fastWhiteDaysHint => 'ہجری مہینے کی 13، 14 اور 15';

  @override
  String get fastShawwal => 'شوال کے چھ دن';

  @override
  String get fastShawwalHint =>
      '2 سے 7 تاریخ تک طے ہیں۔ آپ انہیں نیچے بدل سکتے ہیں۔';

  @override
  String get fastAshura => 'عاشورہ اور اس سے ایک دن پہلے';

  @override
  String get fastDayByDay => 'دن بہ دن';

  @override
  String get fastDayByDayHint =>
      'آپ کے منصوبے کے دن نشان زد ہیں۔ شامل کرنے یا نکالنے کے لیے دن پر ٹیپ کریں۔';

  @override
  String get fastUndoDays => 'الگ الگ دنوں کی تبدیلیاں واپس لیں';

  @override
  String get fastFridayHint =>
      'جمعے کا روزہ اس سے پہلے یا بعد کے دن کے ساتھ رکھا جاتا ہے۔';

  @override
  String get noFastingDay => 'اس دن روزہ نہیں رکھا جاتا';

  @override
  String get fastBeforeRamadanHint =>
      'رمضان سے ایک یا دو دن پہلے روزہ نہیں رکھا جاتا، سوائے اس کے جو عام طور پر اس دن روزہ رکھتا ہو۔';

  @override
  String get fastEveryDayHint =>
      'ہر روز روزہ رکھنا ناپسندیدہ ہے۔ بہترین روزہ ایک دن چھوڑ کر ایک دن کا ہے۔';

  @override
  String get fastArafahHint => 'ان کے لیے جو حج پر نہیں ہیں';

  @override
  String get sunset => 'غروبِ آفتاب';

  @override
  String get sunHighest => 'سورج عین سر پر';

  @override
  String get afterFajrPrayer => 'نمازِ فجر کے بعد';

  @override
  String get afterAsrPrayer => 'نمازِ عصر کے بعد';

  @override
  String get forbiddenTimes => 'نماز کے ممنوع اوقات';

  @override
  String noVoluntaryUntil(String time) {
    return '$time تک نفل نماز نہیں';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return '$prayer کے بعد $time تک نفل نہیں';
  }

  @override
  String get forbiddenTimesHint =>
      'یہ نفل نمازوں کے بارے میں ہے۔ اکثر علماء کے نزدیک رہ جانے والی فرض نماز تب بھی پڑھی جاتی ہے۔ سبب والی نمازوں میں، جیسے تحیۃ المسجد، ان کا اختلاف ہے۔';

  @override
  String get forbiddenMinutesHint => 'طلوع، زوال اور غروب کے منٹ اندازاً ہیں۔';

  @override
  String get whichPrayersAllowed => 'کون سی نمازیں جائز ہیں؟';

  @override
  String get isAllowed => 'جائز';

  @override
  String get isNotAllowed => 'جائز نہیں';

  @override
  String get notAtThreeTimes => 'طلوع، زوال اور غروب کے وقت نہیں';

  @override
  String get allFourSchools => 'چاروں مذاہب';

  @override
  String get schoolsButHanafi => 'مالکی، شافعی اور حنبلی مذہب';

  @override
  String get schoolHanafi => 'حنفی مذہب';

  @override
  String get schoolsButShafii => 'حنفی، مالکی اور حنبلی مذہب';

  @override
  String get shafiiAndOthers =>
      'شافعی مذہب، نیز ابن تیمیہ، ابن قیم، ابن باز اور ابن عثیمین';

  @override
  String get todaysAsr => 'آج کی عصر، غروب کے وقت بھی';

  @override
  String get todaysAsrNote =>
      'جس نے غروب سے پہلے ایک رکعت پا لی، اس نے عصر پا لی۔ اتنی دیر نہ کریں۔';

  @override
  String get funeralAfterFajrAsr => 'فجر اور عصر کے بعد نماز جنازہ';

  @override
  String get funeralNote => 'طلوع، زوال اور غروب کے وقت مذاہب میں اختلاف ہے۔';

  @override
  String get missedPrayer => 'چھوٹی ہوئی فرض نماز';

  @override
  String get missedPrayerNote => 'جو نماز بھول جائے، یاد آنے پر پڑھ لے۔';

  @override
  String get prayerWithReason => 'سبب والی نفل نماز';

  @override
  String get prayerWithReasonNote =>
      'جیسے مسجد میں داخل ہونے پر دو رکعت، یا نماز کسوف۔';

  @override
  String get otherVoluntary => 'کوئی اور نفل نماز';

  @override
  String get otherVoluntaryNote => 'اسے ان اوقات سے پہلے یا بعد میں پڑھیں۔';

  @override
  String get forbiddenExceptions => 'مستثنیات';

  @override
  String get middayMaliki =>
      'مالکی مذہب میں زوال ممنوع وقت نہیں۔ شافعی مذہب میں جمعے کے دن نہیں۔';

  @override
  String get meccaExceptions =>
      'مکہ میں شافعی مذہب ہر وقت نماز کی اجازت دیتا ہے۔ حنبلی مذہب طواف کے بعد دو رکعت کی اجازت دیتا ہے۔';

  @override
  String get whyForbidden => 'یہ اوقات کیوں؟';

  @override
  String get whyForbiddenText =>
      'سورج نکلتے اور ڈوبتے وقت اس کے پجاری اسے سجدہ کرتے ہیں۔ دوپہر کو جہنم بھڑکائی جاتی ہے۔ نبی ﷺ نے یوں بیان فرمایا۔';

  @override
  String get forbiddenSummaryNote =>
      'کویتی فقہی انسائیکلوپیڈیا (جلد 7) اور dorar.net کے فقہی انسائیکلوپیڈیا کا مختصر خلاصہ۔ کسی عالم نے یہ صفحہ نہیں دیکھا۔ اپنے مذہب پر چلیں یا کسی عالم سے پوچھیں۔';

  @override
  String exportedWithout(String names) {
    return 'بیک اپ محفوظ ہو گیا۔ بہت بڑی ہونے کی وجہ سے شامل نہیں: $names';
  }

  @override
  String get month => 'مہینہ';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint =>
      'جن سالوں میں اس مہینے میں یہ دن نہ ہو وہ چھوڑ دیے جاتے ہیں۔';

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String get settingsLostTitle => 'کچھ ترتیبات خراب ہو گئی تھیں';

  @override
  String get settingsLostBody =>
      'انہیں پڑھا نہیں جا سکا اور وہ ڈیفالٹ پر واپس آ گئی ہیں۔ آپ کے الارم، بک مارک اور پڑھنے کی پیش رفت تبدیل نہیں ہوئی۔ براہ کرم اپنا شہر اور یاد دہانیاں دیکھ لیں۔';

  @override
  String get damagedAlarms =>
      'کچھ محفوظ الارم خراب ہیں اور نہیں بجیں گے۔ انہیں حذف کر کے دوبارہ لگائیں۔';

  @override
  String get deleteDamagedAlarms => 'خراب الارم حذف کریں';

  @override
  String get alarmsNotLoaded =>
      'آپ کے الارم لوڈ نہیں ہو سکے۔ Ascend بند کر کے دوبارہ کھولیں۔';

  @override
  String get planFailed => 'یاد دہانیاں اور الارم اپ ڈیٹ نہیں ہو سکے';

  @override
  String get planFailedHint =>
      'پہلے سے لگے ہوئے پھر بھی بجیں گے۔ دوبارہ کوشش کے لیے ٹیپ کریں۔';

  @override
  String get errorLog => 'غلطیوں کا ریکارڈ شیئر کریں';

  @override
  String get errorLogHint =>
      'مسئلہ تلاش کرنے میں مدد دیتا ہے۔ جب تک آپ شیئر نہ کریں یہ اسی فون پر رہتا ہے۔';

  @override
  String get startFailed => 'Ascend شروع نہیں ہو سکا';

  @override
  String get startFailedHint =>
      'کچھ حذف نہیں ہوا۔ دوبارہ کوشش کریں یا فون ری اسٹارٹ کریں۔';

  @override
  String get exportFailed => 'بیک اپ محفوظ نہیں ہو سکا۔';

  @override
  String get soundFailed =>
      'یہ فائل شامل نہیں ہو سکی۔ کوئی دوسری آڈیو فائل آزمائیں۔';

  @override
  String deleteSound(String name) {
    return '$name حذف کریں؟';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'جو یاد دہانیاں اور الارم اسے استعمال کرتے ہیں وہ اس کی جگہ “$sound” بجائیں گے۔';
  }

  @override
  String get deleteLabel => 'حذف کریں';

  @override
  String get remindersAreOff => 'یاد دہانیاں بند ہیں';

  @override
  String get turnOn => 'چالو کریں';

  @override
  String get bellOneDay =>
      'صرف اس دن کے لیے۔ اس کے بعد پھر آپ کی ترتیبات چلیں گی۔';

  @override
  String get restore => 'بحال کریں';

  @override
  String backupFrom(String date) {
    return 'یہ بیک اپ $date کا ہے۔';
  }

  @override
  String get undoForDays => 'آپ 7 دن تک یہیں سے اسے واپس لا سکتے ہیں۔';

  @override
  String get resetConfirm =>
      'آپ کا روزوں کا منصوبہ، اوقات کی درستیاں، اقامت کے اوقات، یاد دہانیاں، ایپ کی شکل اور باقی تمام ترتیبات ابتدائی حالت پر واپس چلی جائیں گی۔ آپ کا مقام، زبان، الارم، نشانیاں، پڑھنے کی پیش رفت اور گنتی باقی رہیں گے۔';

  @override
  String get undoReplace => 'بحالی یا ری سیٹ واپس لیں';

  @override
  String backFrom(String date) {
    return 'سب کچھ ویسا ہو جائے گا جیسا $date کو تھا۔';
  }

  @override
  String get undone => 'سب کچھ پہلے جیسا ہو گیا';

  @override
  String get backupPrivate =>
      'جس کے پاس یہ فائل ہو وہ اسے پڑھ سکتا ہے، آپ کا مقام بھی۔';

  @override
  String get notSaved => 'تبدیلیاں محفوظ نہیں ہوئیں';

  @override
  String get keepEditing => 'ترمیم جاری رکھیں';

  @override
  String get notLoaded => 'یہ لوڈ نہیں ہو سکا۔';

  @override
  String get timeZoneUnknown => 'فہرست میں سے ٹائم زون چنیں۔';

  @override
  String get startAgainHint => 'ان اذکار کی تمام گنتی صاف ہو جائے گی۔';

  @override
  String get wrongAnswer => 'درست نہیں۔ دوبارہ کوشش کریں۔';

  @override
  String get colorGreen => 'سبز';

  @override
  String get colorBlue => 'نیلا';

  @override
  String get colorPurple => 'جامنی';

  @override
  String get colorRed => 'سرخ';

  @override
  String get colorOrange => 'نارنجی';

  @override
  String get colorOlive => 'زیتونی';

  @override
  String get ownColor => 'اپنی پسند کا رنگ';

  @override
  String get ownPicture => 'اپنی پسند کی تصویر';

  @override
  String get pictureFailed => 'یہ تصویر نہیں کھل سکی۔ کوئی دوسری آزمائیں۔';

  @override
  String get accentShades =>
      'ایپ اسی سے اپنے ہلکے اور گہرے رنگ بناتی ہے، تاکہ متن پڑھنا آسان رہے۔';

  @override
  String get colorTeal => 'فیروزی';

  @override
  String get colorPink => 'گلابی';

  @override
  String get colorYellow => 'پیلا';

  @override
  String get colorBrown => 'بھورا';

  @override
  String compassOffBy(String degrees) {
    return 'سمت اندازاً ہے: $degrees° تک غلط ہو سکتی ہے۔';
  }

  @override
  String get qiblaAhead => 'قبلہ تقریباً آپ کے سامنے ہے۔';

  @override
  String searchLimited(String count) {
    return 'صرف پہلی $count آیات دکھائی گئی ہیں۔ نتائج کم کرنے کے لیے ایک لفظ اور لکھیں۔';
  }

  @override
  String get fastDaysUndone => 'الگ دنوں کی تبدیلیاں ہٹا دی گئیں';

  @override
  String get settingsReset => 'ترتیبات ابتدائی حالت پر آ گئیں';

  @override
  String get resetPage => 'یہ صفحہ ری سیٹ کریں';

  @override
  String get pageReset => 'یہ صفحہ ابتدائی حالت پر آ گیا';

  @override
  String get remindersOnHint => 'نماز، اذکار، روزے اور دیگر اوقات کے لیے۔';

  @override
  String get remindersOffHint =>
      'کوئی یاد دہانی نہیں آتی۔ الارم پھر بھی بجتے ہیں اور الٹی گنتی باقی رہتی ہے۔';

  @override
  String offsetBefore(String offset) {
    return '$offset پہلے';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset بعد';
  }

  @override
  String get silentHint => 'آواز اور تھرتھراہٹ کے بغیر آتی ہے۔';

  @override
  String get soundHint => 'فون خاموش یا ڈسٹرب نہ کریں پر ہو تو آواز نہیں آتی۔';

  @override
  String get adhanHint =>
      'نماز کے وقت آپ کی پوری ریکارڈنگ بجتی ہے۔ اسے اطلاع سے روکا جا سکتا ہے۔';

  @override
  String get addAdhanHint =>
      'اذان سننے کے لیے آواز میں اپنی ریکارڈنگ شامل کریں۔';

  @override
  String get ownSoundsHint =>
      'اذان اور آپ کی شامل کی ہوئی دوسری آوازوں کے لیے۔ 100% فون کی رنگ ٹون جتنی بلند ہے۔';

  @override
  String get timeLeftHint => 'بند ہو تو صرف نماز کا وقت دکھائی دیتا ہے۔';

  @override
  String get expandHint =>
      'انہیں دیکھنے کے لیے اطلاع پر نیچے کی طرف سوائپ کریں۔';

  @override
  String get removeAfterHint =>
      'پہلے سے آنے والی یاد دہانیاں وقت ہونے پر بھی ہٹ جاتی ہیں۔';

  @override
  String changeTo(String mode) {
    return 'بدل کر کریں: $mode';
  }

  @override
  String get methodHint =>
      'اس سے زیادہ تر فجر اور عشاء بدلتے ہیں۔ وہی منتخب کریں جو آپ کی مسجد استعمال کرتی ہے۔';

  @override
  String get madhabHint =>
      'عصر کب شروع ہوتی ہے، اس میں مسالک کا اختلاف ہے۔ حنفی کے مطابق دیر سے ہوتی ہے۔';

  @override
  String get shortNightsHint =>
      'خطِ استوا سے دور اہم ہے، جہاں گرمیوں میں شاید پورا اندھیرا نہ ہو۔';

  @override
  String get adjustmentsHint =>
      'ایسی مسجد کے لیے جو ہمیشہ چند منٹ پہلے یا بعد میں ہو۔ یاد دہانیاں اور الارم بھی ساتھ بدلتے ہیں۔';

  @override
  String get gpsHint => 'آپ کا مقام اسی فون پر رہتا ہے۔';

  @override
  String get travelOnHint =>
      'جب آپ کسی اور جگہ Ascend کھولیں تو اوقات خود بدل جاتے ہیں۔';

  @override
  String get travelNeedsGps =>
      '”میرا مقام استعمال کریں“ دبانے کے بعد کام کرتا ہے۔';

  @override
  String zoneOf(String city) {
    return '$city کا وقت';
  }

  @override
  String get coordinatesHint =>
      'ان جگہوں کے لیے جو فہرست میں نہیں۔ جنوب اور مغرب منفی ہوتے ہیں۔';

  @override
  String get alarmDefaultsShared =>
      'آواز کی سطح اور دھیمی شروعات تمام الارم پر لاگو ہوتی ہیں۔';

  @override
  String get volumeRampHint =>
      'الارم پوری آواز سے شروع ہونے کے بجائے اتنی دیر میں بلند ہوتا ہے۔';

  @override
  String get challengeHint =>
      'آدھی نیند میں یہ مشکل ہوتا ہے۔ اسنوز کے لیے اس کی ضرورت نہیں۔';

  @override
  String get anchorHint => 'ہر دن اس وقت کے ساتھ بدلتا ہے۔';

  @override
  String get labelHint => 'بجتے وقت دکھائی دیتا ہے۔';

  @override
  String get noSnoozeHint => 'الارم میں اسنوز کا بٹن نہیں ہوتا۔';

  @override
  String get snoozeLimitHint =>
      'جس الارم کو 10 منٹ تک کوئی بند نہ کرے وہ خود اسنوز ہو جاتا ہے، جب تک یہ تعداد ختم نہ ہو۔';

  @override
  String get hijriMonthsHint =>
      'آپ کے ہجری کیلنڈر کی ترتیبات کے مطابق چلتا ہے۔';

  @override
  String get widgetLook => 'دونوں ویجیٹس کی ظاہری شکل';

  @override
  String opacityHint(String percent) {
    return '$percent پر آپ کا وال پیپر آر پار دکھائی دیتا ہے۔';
  }

  @override
  String get morningEndsHint =>
      'ہوم پیج فجر سے اس وقت تک صبح کے اذکار پیش کرتا ہے۔';

  @override
  String get eveningHint =>
      'ہوم پیج ان اوقات کے درمیان شام کے اذکار پیش کرتا ہے۔';

  @override
  String arrivesAfter(String prayer) {
    return '$prayer کے بعد آتی ہے۔';
  }

  @override
  String get tapOpensAthkar => 'ٹیپ کرنے سے اذکار کھلتے ہیں۔';

  @override
  String get athkarSoundHint =>
      'آواز اور تھرتھراہٹ اطلاعات کی ترتیبات میں ”تمام نمازیں“ والی ہوتی ہیں۔';

  @override
  String get dailyResetOffHint =>
      'گنتی تب تک رہتی ہے جب تک آپ ”دوبارہ شروع کریں“ نہ چنیں۔ ذکر کاؤنٹر پھر بھی فجر پر صاف ہوتا ہے۔';

  @override
  String get counterSettings => 'کاؤنٹر کی ترتیبات';

  @override
  String get keepAwakeHint => 'بیٹری زیادہ خرچ ہوتی ہے۔';

  @override
  String get goToPageOrJuz => 'کسی صفحے یا پارے پر جائیں';

  @override
  String get languageHint => 'ایپ، اطلاعات اور ویجیٹس کے لیے۔';

  @override
  String showsTime(String time) {
    return '$time دکھاتا ہے۔';
  }

  @override
  String get firstWeekdayHint => 'کیلنڈر اور دنوں کی فہرستوں کے لیے۔';

  @override
  String get thicknessHint => 'اذکار اور قرآن کی پٹیوں اور حلقوں کے لیے۔';

  @override
  String get animationSpeedHint =>
      'زیادہ یعنی تیز۔ فون میں حرکت کم کرنے کا اختیار آن ہو تو اینیمیشن نہیں ہوتی۔';

  @override
  String get calendarSystemHint => 'ان میں ایک دو دن کا فرق ہو سکتا ہے۔';

  @override
  String get rescheduleHint =>
      'اگر کچھ نہ آیا ہو تو یہ آزمائیں۔ آپ کی ترتیبات ویسی ہی رہتی ہیں۔';

  @override
  String get nothingReplaced =>
      'کچھ نہیں بدلا گیا، کیونکہ واپسی کی نقل محفوظ نہ ہو سکی۔ کچھ جگہ خالی کریں اور دوبارہ کوشش کریں۔';

  @override
  String get undoFailed => 'اسے واپس نہیں کیا جا سکا۔';

  @override
  String get qiblaNeedsPlace => 'قبلہ دیکھنے کے لیے اپنا مقام منتخب کریں۔';

  @override
  String get satellites => 'سیٹلائٹ';

  @override
  String get satellitesSearching => 'تلاش جاری';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return '$distance کے اندر · $inView میں سے $used استعمال میں';
  }

  @override
  String satellitesWithin(String distance) {
    return '$distance کے اندر۔ یہ فون نہیں بتاتا کہ وہ کتنے سیٹلائٹ استعمال کرتا ہے۔';
  }

  @override
  String satellitesInView(String inView) {
    return 'نظر میں: $inView۔ باہر یا کھڑکی کے پاس بہترین کام کرتا ہے۔';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'آخری مقام کے بعد کا وقت: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'ان کے بغیر یہاں قبلہ $degrees° تک ہٹ سکتا ہے۔';
  }

  @override
  String get satellitesNotAllowed =>
      'سیٹلائٹ استعمال کرنے کے لیے اپنے درست مقام کی اجازت دیں۔ یہ اسی فون پر رہتا ہے۔';

  @override
  String get satellitesOff => 'اس فون پر مقام بند ہے۔ آن کرنے کے لیے ٹیپ کریں۔';

  @override
  String get satellitesUnavailable =>
      'یہ فون سیٹلائٹ وصول نہیں کر سکتا۔ آپ کا منتخب مقام استعمال ہوتا ہے۔';

  @override
  String get memorize => 'حفظ کریں';

  @override
  String get memorizeIntro =>
      'چند آیات یاد کریں، اور بھولنے سے پہلے Ascend انہیں دوبارہ سامنے لاتا ہے۔';

  @override
  String get memorizeTeacher =>
      'Ascend آپ کو سن نہیں سکتا۔ تلفظ کسی استاد سے سیکھیں۔';

  @override
  String get memorizeChoose => 'چنیں کہ کیا یاد کرنا ہے';

  @override
  String get memorizeNone => 'کسی چھوٹی سورت سے شروع کریں';

  @override
  String ofVerses(String count, String total) {
    return '$total میں سے $count آیات';
  }

  @override
  String get addVerses => 'آیات شامل کریں';

  @override
  String get someVerses => 'آیات';

  @override
  String get fromVerse => 'آیت سے';

  @override
  String get toVerse => 'آیت تک';

  @override
  String get knowAlready => 'یہ مجھے پہلے سے یاد ہیں';

  @override
  String knowAlreadyHint(int count) {
    return 'یہ اگلے $count دنوں میں دہرائی کے لیے آئیں گی۔';
  }

  @override
  String get memorizeFromHere => 'یہاں سے حفظ کریں';

  @override
  String get alreadyOnList => 'یہ آیات پہلے سے آپ کی فہرست میں ہیں۔';

  @override
  String versesAdded(String place) {
    return '$place آپ کی فہرست میں ہے';
  }

  @override
  String get stopReviewing => 'دہرانا بند کریں';

  @override
  String stopReviewingAsk(String place) {
    return '$place کو دہرانا بند کریں؟ اس کی پیش رفت حذف ہو جائے گی۔';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place اب نہیں دہرائی جائے گی';
  }

  @override
  String get learnRead => 'آیت چند بار پڑھیں، ممکن ہو تو آواز سے۔';

  @override
  String get learnEveryOther => 'ہر دوسرا لفظ ڈھکا ہے۔ پوری آیت کہیں۔';

  @override
  String get learnFirstWord => 'صرف پہلا لفظ نظر آ رہا ہے۔';

  @override
  String get learnMemory => 'اب زبانی۔';

  @override
  String get learnJoined => 'اب اس سے پہلی آیت کے ساتھ۔';

  @override
  String get nextStep => 'اگلا';

  @override
  String get again => 'دوبارہ';

  @override
  String get skip => 'چھوڑیں';

  @override
  String get sayThenUncover => 'آیت کہیں، پھر اسے کھولیں۔';

  @override
  String get showNextWord => 'اگلا لفظ دکھائیں';

  @override
  String get showVerse => 'آیت دکھائیں';

  @override
  String get howDidItGo => 'کیسا رہا؟';

  @override
  String get neededHelp => 'مدد لگی';

  @override
  String get hesitated => 'اٹک اٹک کر';

  @override
  String get knewIt => 'یاد تھی';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن بعد دوبارہ آئے گی',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'کل دوبارہ آئے گی';

  @override
  String verseOf(String count, String total) {
    return '$total میں سے آیت $count';
  }

  @override
  String get answersSaved => 'اب تک کے آپ کے جواب محفوظ ہیں۔';

  @override
  String get coveredWord => 'ڈھکا لفظ';

  @override
  String coveredVerse(String verse) {
    return 'آیت $verse، ڈھکی ہوئی';
  }

  @override
  String get doneForToday => 'آج کا مکمل ہوا';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آیات دہرائیں',
      one: '$count آیت دہرائی',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آیات یاد کیں',
      one: '$count آیت یاد کی',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اگلا: $place، $count دن بعد',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'اگلا: $place، کل';
  }

  @override
  String surahFirm(String surah) {
    return '$surah پختہ ہوئی';
  }

  @override
  String get close => 'بند کریں';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آیات دہرائیں',
      one: '$count آیت دہرائیں',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نئی آیات یاد کریں',
      one: '$count نئی آیت یاد کریں',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue => 'آج دہرانے کو کچھ نہیں۔ آپ کچھ نیا یاد کر سکتے ہیں۔';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'کل $count آیات دہرانی ہیں۔',
      one: 'کل $count آیت دہرانی ہے۔',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تقریباً $count منٹ',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'شروع نہیں ہوئی';

  @override
  String get hifzLearning => 'یاد ہو رہی ہے';

  @override
  String get hifzNeedsReview => 'دہرانے کی ضرورت';

  @override
  String get hifzFirm => 'پختہ';

  @override
  String get hifzFirmMeaning => 'پختہ: ہر آیت دو ہفتے آپ کو یاد رہی۔';

  @override
  String get timePerDay => 'روزانہ کا وقت';

  @override
  String get timePerDayHint =>
      'جب دہرانے میں یہ وقت پورا ہو جائے تو نئی آیات انتظار کرتی ہیں۔';

  @override
  String reviewEvery(int count) {
    return 'سب کچھ کم از کم ہر $count دن میں دہرائیں';
  }

  @override
  String get helpedBefore => 'خط کشیدہ الفاظ میں پہلے مدد لگی تھی۔';

  @override
  String get hadithAscend =>
      'صاحبِ قرآن سے کہا جائے گا: ”پڑھو اور چڑھتے جاؤ، اور ٹھہر ٹھہر کر پڑھو جیسے تم دنیا میں پڑھتے تھے۔“';

  @override
  String get hadithAscendSource => 'ترمذی 2914';

  @override
  String get hadithConstant =>
      'اللہ کو سب سے پیارے اعمال وہ ہیں جو سب سے زیادہ پابندی سے ہوں، چاہے تھوڑے ہوں۔';

  @override
  String get hadithConstantSource => 'بخاری 6464';

  @override
  String get hadithKeepGoing =>
      'قرآن کو برابر دہراتے رہو۔ اس کی قسم جس کے ہاتھ میں میری جان ہے، یہ اونٹوں کے اپنی رسیوں سے نکل بھاگنے سے بھی تیز نکل جاتا ہے۔';

  @override
  String get hadithKeepGoingSource => 'بخاری 5033';

  @override
  String get zad => 'زاد';

  @override
  String get zadLine => 'جو آپ پڑھتے، یاد کرتے اور کہتے ہیں';

  @override
  String get zadMeaning =>
      'زاد کا مطلب سفر کا توشہ ہے۔ قرآن میں ہے کہ بہترین توشہ تقویٰ ہے (البقرہ 197)۔';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آیات پڑھیں',
      one: '$count آیت پڑھیں',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'ذکر کا ایک دور یا آپ کے اذکار';

  @override
  String get carryOn => 'جہاں رکے تھے، وہیں سے جاری رکھیں۔';

  @override
  String progressOf(String count, String total) {
    return '$total میں سے $count';
  }

  @override
  String get yourSurahs => 'آپ کی 114 سورتیں';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آیات پڑھیں',
      one: 'آیت پڑھی',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آیات یاد',
      one: 'آیت یاد',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'پچھلے 5 ہفتے';

  @override
  String get restDayHint =>
      'ہفتے میں ایک دن چھوٹنے سے آپ کے لگاتار دن نہیں ٹوٹتے۔';

  @override
  String get showZad => 'زاد دکھائیں';

  @override
  String get zadHidden => 'ہر جگہ چھپا ہوا۔ آپ کی پیش رفت محفوظ رہتی ہے۔';

  @override
  String get dhikrThird => 'ذکر بطور تیسرا قدم';

  @override
  String stepsDoneToday(String done, String total) {
    return 'آج $total میں سے $done قدم مکمل';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah، $state، $verses';
  }

  @override
  String get showOnHome => 'ہوم پر دکھائیں';

  @override
  String get showOnHomeHint => 'آج کا کام پورا ہونے پر یہ سطر ہٹ جاتی ہے۔';

  @override
  String get pause => 'وقفہ';

  @override
  String get pauseHint =>
      'دہرائی رکی رہتی ہے اور کوئی یاد دہانی نہیں آتی۔ آپ کے دن برقرار رہتے ہیں۔';

  @override
  String get pauseOpen => 'جب تک میں خود جاری نہ رکھوں';

  @override
  String get pauseUntilDate => 'کسی تاریخ تک';

  @override
  String get paused => 'وقفہ جاری ہے۔ آپ کے دن جوں کے توں رہتے ہیں۔';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'واپسی پر خوش آمدید۔ آج $count آیات سے آغاز ہے۔',
      one: 'واپسی پر خوش آمدید۔ آج 1 آیت سے آغاز ہے۔',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'جب بندہ بیمار ہوتا ہے یا سفر کرتا ہے تو اس کے لیے وہی لکھا جاتا ہے جو وہ گھر پر اور صحت میں کیا کرتا تھا۔';

  @override
  String get hadithAwaySource => 'بخاری 2996';

  @override
  String get remindMe => 'مجھے یاد دلائیں';

  @override
  String get remindAfterPrayer => 'کسی نماز کے بعد';

  @override
  String get remindAtTime => 'کسی مقررہ وقت پر';

  @override
  String get remindOnce =>
      'دن میں زیادہ سے زیادہ ایک بار، اور مکمل کر لینے پر نہیں۔';

  @override
  String get remindQuiet =>
      'یہ آپ کے خاموش اوقات میں آتا ہے، اس لیے کوئی یاد دہانی نہیں آئے گی۔';

  @override
  String dueForReview(String place) {
    return '$place کی دہرائی کا وقت ہے';
  }

  @override
  String readyToLearn(String place) {
    return '$place حفظ کے لیے تیار ہے';
  }

  @override
  String get narrated => 'روایت سے ثابت';

  @override
  String get yourOwnGoal => 'آپ کا اپنا ہدف';

  @override
  String get challengeKahf => 'سورۂ کہف کی دس آیات';

  @override
  String get challengeKahfTask => 'پہلی دس آیات حفظ کریں۔';

  @override
  String get challengeBaqara => 'سورۂ بقرہ کا اختتام';

  @override
  String get challengeBaqaraTask => 'آخری دو آیات حفظ کریں۔';

  @override
  String get challengeMulk => 'سورۂ ملک';

  @override
  String get challengeMulkTask => 'اس کی 30 آیات حفظ کریں، روزانہ ایک۔';

  @override
  String get challengeJuzAmma => 'پارۂ عمّ';

  @override
  String get challengeJuzAmmaTask => 'اس کی 37 سورتیں اطمینان سے حفظ کریں۔';

  @override
  String get challengeMonth => 'ایک مہینے میں قرآن';

  @override
  String get challengeMonthTask => 'روزانہ تقریباً 20 صفحات۔';

  @override
  String get challengeRamadan => 'رمضان میں قرآن';

  @override
  String get challengeRamadanTask => 'اس مہینے میں مکمل پڑھیں۔';

  @override
  String get challengeSteady => 'تھوڑا مگر مسلسل';

  @override
  String get challengeSteadyTask => '30 دنوں میں ایک ایک قدم۔';

  @override
  String get challengeFirm => 'دوبارہ پختہ';

  @override
  String get challengeFirmTask => 'جسے دہرائی کی ضرورت ہے وہ سب دہرائیں۔';

  @override
  String get challengeMornings => 'صبح کا ایک ہفتہ';

  @override
  String get challengeMorningsTask => '7 دن آپ کے صبح کے اذکار۔';

  @override
  String get challengeLengthHint =>
      'دنوں کی تعداد ایک تجویز ہے۔ آپ اسے بدل سکتے ہیں۔';

  @override
  String get stopChallenge => 'چیلنج ختم کریں';

  @override
  String challengeProgress(int done, int total) {
    return '$total میں سے $done';
  }

  @override
  String get challengeOver =>
      'دن ختم ہو گئے، اور آپ کا کیا ہوا باقی ہے۔ جاری رکھیں؟';

  @override
  String get carryOnButton => 'جاری رکھیں';

  @override
  String get finishHere => 'یہیں ختم کریں';

  @override
  String challengeComplete(String name) {
    return 'چیلنج مکمل: $name';
  }

  @override
  String get inviteToChallenge => 'کسی کو اس چیلنج کی دعوت دیں';

  @override
  String inviteMessage(String name, String link) {
    return '$name، Ascend میں: $link';
  }

  @override
  String get inviteHint => 'لنک میں صرف چیلنج کا نام ہوتا ہے۔';

  @override
  String get unknownChallenge =>
      'یہ چیلنج آپ کے Ascend میں نہیں ہے۔ اپ ڈیٹ سے مدد مل سکتی ہے۔';

  @override
  String get milestones => 'سنگِ میل';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سورتیں حفظ',
      one: 'پہلی سورت حفظ',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'پارۂ عمّ حفظ';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پارے حفظ',
      one: '1 پارہ حفظ',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'پورا قرآن حفظ';

  @override
  String get milestoneTeacher =>
      'اسے کسی ایسے استاد کو سنائیں جو تصدیق کر سکے۔';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آپ نے $count بار پورا قرآن پڑھا',
      one: 'آپ نے پورا قرآن پڑھا',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'پہلا آپ کی پہلی سورت کے ساتھ آتا ہے۔';

  @override
  String get hadithLastTwo =>
      'جو شخص رات میں سورۂ بقرہ کی آخری دو آیتیں پڑھے، وہ اسے کافی ہیں۔';

  @override
  String get hadithLastTwoSource => 'بخاری 5009، مسلم 807';

  @override
  String get hadithKahf =>
      'جو سورۂ کہف کے شروع کی دس آیتیں حفظ کر لے، وہ دجال سے محفوظ رہے گا۔';

  @override
  String get hadithKahfSource => 'مسلم 809';

  @override
  String get hadithMulk =>
      'قرآن کی تیس آیات والی ایک سورت نے ایک آدمی کی سفارش کی یہاں تک کہ اسے بخش دیا گیا۔ وہ سورۂ ملک ہے۔';

  @override
  String get hadithMulkSource => 'ترمذی 2891';

  @override
  String get hadithMonth =>
      'نبی ﷺ نے عبداللہ بن عمرو کو ایک مہینے میں قرآن پڑھنے کا حکم دیا۔ جب انہوں نے کہا کہ وہ اس سے زیادہ کر سکتے ہیں تو فرمایا: سات دن میں، اور اس سے کم میں نہیں۔';

  @override
  String get hadithMonthSource => 'بخاری 5054';

  @override
  String get hadithRamadan =>
      'جبریل رمضان کی ہر رات نبی ﷺ سے ملتے اور آپ کے ساتھ قرآن کا دور کرتے تھے۔';

  @override
  String get hadithRamadanSource => 'بخاری 1902، مسلم 2308';

  @override
  String get challengeLength => 'مدت';

  @override
  String get challengeRamadanLater => 'اسے رمضان میں شروع کیا جا سکتا ہے۔';

  @override
  String get challengeNothingToReview => 'ابھی کسی چیز کی دہرائی درکار نہیں۔';

  @override
  String get editAlarm => 'الارم میں ترمیم';

  @override
  String get wakeForFajr => 'کیا آپ فجر کے لیے جاگنا چاہتے ہیں؟';

  @override
  String get wakeForFajrReason =>
      'الارم اس وقت تک بجتا ہے جب تک آپ اسے بند نہ کریں۔ ہوم پیج کی گھنٹیاں صرف اطلاع بھیجتی ہیں۔';

  @override
  String get wakeForFajrHint => 'اسے بعد میں ”الارم“ میں بدل سکتے ہیں۔';

  @override
  String get countAnywhere => 'گننے کے لیے کہیں بھی ٹیپ کریں۔';

  @override
  String get done => 'ہو گیا';

  @override
  String get showNames => 'نام دکھائیں';

  @override
  String get showStars => 'ستارے دکھائیں';

  @override
  String get on => 'آن';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اذکار',
      one: '$count ذکر',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'عین وقت پر';

  @override
  String get more => 'مزید';

  @override
  String get chooseDays => 'دن منتخب کریں';

  @override
  String get wholeMonth => 'پورا مہینہ';

  @override
  String get firstTenDays => 'پہلے 10 دن';

  @override
  String get lastTenDays => 'آخری 10 دن';

  @override
  String firstTenDaysOf(String month) {
    return '$month کے پہلے 10 دن';
  }

  @override
  String lastTenDaysOf(String month) {
    return '$month کے آخری 10 دن';
  }

  @override
  String get arrangeHome => 'ہوم ترتیب دیں';

  @override
  String get arrangeHomeHint =>
      'ہوم کے کسی کارڈ کو دبائے رکھ کر دوسری جگہ لے جائیں۔';

  @override
  String hideCard(String name) {
    return '$name چھپائیں';
  }

  @override
  String get halfWidth => 'آدھی چوڑائی';

  @override
  String get fullWidth => 'پوری چوڑائی';

  @override
  String get hiddenCards => 'چھپے ہوئے کارڈ';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'الصلوات';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navAthkar => 'الأذكار';

  @override
  String get navAlarms => 'المنبّهات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get am => 'ص';

  @override
  String get pm => 'م';

  @override
  String get fajr => 'الفجر';

  @override
  String get sunrise => 'الشروق';

  @override
  String get dhuhr => 'الظهر';

  @override
  String get asr => 'العصر';

  @override
  String get maghrib => 'المغرب';

  @override
  String get isha => 'العشاء';

  @override
  String get jumuah => 'الجمعة';

  @override
  String get midnight => 'منتصف الليل';

  @override
  String get lastThird => 'الثلث الأخير من الليل';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '0 دقيقة',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '0 ساعة',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ثانية',
      many: '$count ثانية',
      few: '$count ثوانٍ',
      two: 'ثانيتان',
      one: 'ثانية واحدة',
      zero: '0 ثانية',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'التالية:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer بعد $duration، عند $time';
  }

  @override
  String atTimeOf(String name) {
    return 'عند $name';
  }

  @override
  String beforeTime(String offset, String name) {
    return 'قبل $name بـ $offset';
  }

  @override
  String afterTime(String offset, String name) {
    return 'بعد $name بـ $offset';
  }

  @override
  String prayerNow(String prayer) {
    return 'حان الآن وقت صلاة $prayer';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year هـ';
  }

  @override
  String get hijriMonth1 => 'محرّم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربيع الأول';

  @override
  String get hijriMonth4 => 'ربيع الآخر';

  @override
  String get hijriMonth5 => 'جمادى الأولى';

  @override
  String get hijriMonth6 => 'جمادى الآخرة';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوّال';

  @override
  String get hijriMonth11 => 'ذو القعدة';

  @override
  String get hijriMonth12 => 'ذو الحجة';

  @override
  String get eventNewYear => 'رأس السنة الهجرية';

  @override
  String get eventAshura => 'يوم عاشوراء';

  @override
  String get eventRamadan => 'أول رمضان';

  @override
  String get eventArafah => 'يوم عرفة';

  @override
  String get eventEidFitr => 'عيد الفطر';

  @override
  String get eventEidAdha => 'عيد الأضحى';

  @override
  String get eventWhiteDay => 'من الأيام البيض';

  @override
  String get today => 'اليوم';

  @override
  String get day => 'اليوم';

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get monthTable => 'عرض الشهر كاملًا';

  @override
  String get wholeDay => 'عرض اليوم كاملًا';

  @override
  String get onlyPrayers => 'الصلوات فقط';

  @override
  String get otherTimesHint =>
      'الشروق والضحى ومنتصف الليل والثلث الأخير من الليل، في صفحة اليوم الكامل.';

  @override
  String get allTimesInSky => 'كل الأوقات في السماء';

  @override
  String get allTimesInSkyHint =>
      'الشروق والضحى ومنتصف الليل والثلث الأخير على مسار الشمس أعلى الصفحة الرئيسية.';

  @override
  String get remindersStay => 'تذكيراتها ما زالت تصل';

  @override
  String get doneToday => 'أُنجز اليوم';

  @override
  String get calendar => 'التقويم';

  @override
  String get chooseLocation => 'اختر الموقع';

  @override
  String get locationNeeded => 'اختر موقعك لعرض أوقات الصلاة.';

  @override
  String get timesUnavailable =>
      'لا يمكن حساب أوقات الصلاة لهذا اليوم في هذا المكان.';

  @override
  String untilTime(String time) {
    return 'حتى $time';
  }

  @override
  String iqamaAt(String time) {
    return 'الإقامة $time';
  }

  @override
  String movedTo(String place) {
    return 'يبدو أنك في $place.';
  }

  @override
  String get update => 'استخدام هذا المكان';

  @override
  String get qibla => 'القبلة';

  @override
  String degreesFromNorth(int degrees) {
    return '$degrees° من الشمال';
  }

  @override
  String get noCompass =>
      'لا توجد قراءة للبوصلة في هذا الهاتف. استعمل الزاوية من الشمال.';

  @override
  String get facingQibla => 'أنت متجه إلى القبلة.';

  @override
  String get compassHint =>
      'أبقِ الهاتف مستويًا وبعيدًا عن المعادن والمغناطيس.';

  @override
  String get newAlarm => 'منبّه جديد';

  @override
  String get noAlarms =>
      'اضبط منبّهًا مرتبطًا بالصلاة، مثل: قبل الفجر بـ 30 دقيقة. ويتغيّر كل يوم مع وقت الصلاة.';

  @override
  String get alarmDeleted => 'حُذف المنبّه';

  @override
  String get undo => 'تراجع';

  @override
  String get once => 'مرة واحدة';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get ringsOnce => 'لم تختر أيامًا، لذلك سيرنّ مرة واحدة.';

  @override
  String nextRings(String date, String time) {
    return 'يرنّ في: $date، $time';
  }

  @override
  String get noNextRing => 'اختر موقعك لمعرفة موعد الرنين.';

  @override
  String get anchor => 'متى';

  @override
  String get before => 'قبل';

  @override
  String get after => 'بعد';

  @override
  String get offset => 'المدة';

  @override
  String get repeat => 'التكرار';

  @override
  String get label => 'الاسم';

  @override
  String get vibrate => 'اهتزاز';

  @override
  String get snooze => 'غفوة';

  @override
  String get dismiss => 'إيقاف';

  @override
  String get stop => 'إيقاف';

  @override
  String get snoozeLength => 'مدة الغفوة';

  @override
  String get snoozeLimit => 'عدد مرات الغفوة';

  @override
  String get challenge => 'تحدٍّ';

  @override
  String get challengeNone => 'الضغط على زر';

  @override
  String get challengeShake => 'هزّ الهاتف';

  @override
  String get challengeMath => 'حلّ عملية جمع';

  @override
  String get challengeAndroidOnly =>
      'تعرض منبّهات آيفون دائمًا زر الإيقاف الخاص بالنظام، لذلك يعمل هذا الخيار على أندرويد فقط.';

  @override
  String get shakeToDismiss => 'هزّ الهاتف لإيقاف المنبّه';

  @override
  String get solveToDismiss => 'حلّ العملية لإيقاف المنبّه';

  @override
  String get missedAlarm => 'منبّه فائت';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get choose => 'استخدام هذا الصوت';

  @override
  String get sound => 'الصوت';

  @override
  String get soundChime => 'رنّة';

  @override
  String get soundSoft => 'هادئ';

  @override
  String get soundDawn => 'الفجر';

  @override
  String get pickAudio => 'إضافة صوت من هذا الجهاز';

  @override
  String get iosSoundLimit =>
      'يشغّل آيفون أصوات الإشعارات التي مدتها 30 ثانية أو أقل.';

  @override
  String increase(String label) {
    return 'زيادة $label';
  }

  @override
  String decrease(String label) {
    return 'إنقاص $label';
  }

  @override
  String get morningAthkar => 'أذكار الصباح';

  @override
  String get eveningAthkar => 'أذكار المساء';

  @override
  String get afterPrayerAthkar => 'أذكار بعد الصلاة';

  @override
  String get athkarReminderBody => 'اضغط لفتح Ascend والقراءة.';

  @override
  String get searchAthkar => 'البحث في الأذكار';

  @override
  String get allAthkar => 'كل الأذكار';

  @override
  String get timeForThis => 'هذا وقتها';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get textSize => 'حجم النص';

  @override
  String get startAgain => 'البدء من جديد';

  @override
  String get progress => 'التقدّم';

  @override
  String get sessionDone => 'اكتملت الأذكار. تقبّل الله.';

  @override
  String get countRepetition => 'عدّ مرة';

  @override
  String get searchQuran => 'البحث في السور والآيات';

  @override
  String get surahs => 'السور';

  @override
  String get juz => 'الأجزاء';

  @override
  String get bookmarks => 'العلامات';

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'الجزء $number';
  }

  @override
  String hizbNumber(int number) {
    return 'الحزب $number';
  }

  @override
  String pageNumber(int number) {
    return 'الصفحة $number';
  }

  @override
  String get noBookmarks => 'اضغط على آية أثناء القراءة لإضافة علامة.';

  @override
  String get addBookmark => 'إضافة علامة';

  @override
  String get removeBookmark => 'إزالة العلامة';

  @override
  String get searchSettings => 'البحث في الإعدادات';

  @override
  String get location => 'الموقع';

  @override
  String get useGps => 'استخدام موقعي';

  @override
  String get locating => 'جارٍ تحديد موقعك…';

  @override
  String get searchCity => 'البحث عن مدينة';

  @override
  String get coordinates => 'الإحداثيات';

  @override
  String get enterCoordinates => 'إدخال الإحداثيات';

  @override
  String get useCoordinates => 'استخدام هذه الإحداثيات';

  @override
  String get latitude => 'خط العرض';

  @override
  String get longitude => 'خط الطول';

  @override
  String get timeZone => 'المنطقة الزمنية';

  @override
  String get invalidCoordinates =>
      'يجب أن يكون خط العرض بين −90 و90، وخط الطول بين −180 و180.';

  @override
  String get locationDenied =>
      'الوصول إلى الموقع غير مسموح لـ Ascend. ابحث عن مدينتك أو اسمح بالوصول من الإعدادات.';

  @override
  String get locationOff =>
      'خدمة الموقع متوقفة في هذا الهاتف. شغّلها أو ابحث عن مدينتك.';

  @override
  String get locationFailed =>
      'تعذّر تحديد موقعك. جرّب في مكان مفتوح أو ابحث عن مدينتك.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get autoUpdateLocation => 'التحديث عند السفر';

  @override
  String get autoUpdateLocationHint =>
      'عندما تفتح Ascend في مكان آخر، يسألك أولًا.';

  @override
  String get checkMethod => 'لقد غيّرت البلد. راجع طريقة الحساب في الإعدادات.';

  @override
  String get calculation => 'طريقة حساب المواقيت';

  @override
  String get method => 'الطريقة';

  @override
  String get ownAngles => 'زوايا خاصة';

  @override
  String get ownAnglesHint =>
      'مقدار انخفاض الشمس تحت الأفق. يمكن لمسجدك أن يخبرك بزاويتيه.';

  @override
  String get fajrAngle => 'زاوية الفجر';

  @override
  String get ishaAngle => 'زاوية العشاء';

  @override
  String get madhab => 'وقت العصر';

  @override
  String get madhabShafi => 'الجمهور (الشافعي والمالكي والحنبلي)';

  @override
  String get madhabHanafi => 'الحنفي (متأخر)';

  @override
  String get highLatitude => 'الفجر والعشاء في الليالي القصيرة';

  @override
  String get automatic => 'تلقائي (موصى به)';

  @override
  String get middleOfNight => 'حتى منتصف الليل';

  @override
  String get seventhOfNight => 'ضمن السُّبع الأول والأخير من الليل';

  @override
  String get twilightAngle => 'حسب زاوية الطريقة';

  @override
  String get useSuggested => 'استخدام الطريقة المعتادة في بلدي';

  @override
  String get adjustments => 'تعديل الأوقات (بالدقائق)';

  @override
  String get iqama => 'الإقامة';

  @override
  String get iqamaHint =>
      'يعرض إقامة مسجدك تحت كل صلاة في الشاشة الرئيسية، محسوبةً من الأذان، من دون تذكير.';

  @override
  String sermonAt(String time) {
    return 'الخطبة $time';
  }

  @override
  String get hasJumuah => 'الجمعة يوم الجمعة';

  @override
  String get hasJumuahHint =>
      'يوم الجمعة تحل الجمعة محل الظهر، ولها تذكيراتها. أوقفه إن كنت تصلي الظهر في البيت.';

  @override
  String get sermonFixed => 'الخطبة في وقت ثابت';

  @override
  String get dhuhrFixed => 'إقامة الظهر في وقت ثابت';

  @override
  String get fixedTime => 'الوقت الثابت';

  @override
  String get fixedTimeHint =>
      'التذكيرات قبله وبعده تُحسب منه. أما تذكير وقت الصلاة فيبقى عند دخول الظهر.';

  @override
  String get dhuhrFixedHint =>
      'لا يُستعمل في الأيام التي يدخل فيها الظهر بعده.';

  @override
  String get off => 'متوقف';

  @override
  String get display => 'اللغة والعرض';

  @override
  String get language => 'اللغة';

  @override
  String get clockFormat => 'تنسيق الوقت';

  @override
  String get use12Hour => 'نظام 12 ساعة (ص/م)';

  @override
  String get use24Hour => 'نظام 24 ساعة';

  @override
  String get arabicDigits => 'الأرقام العربية المشرقية';

  @override
  String get firstWeekday => 'أول أيام الأسبوع';

  @override
  String get appearance => 'المظهر';

  @override
  String get theme => 'السمة';

  @override
  String get themeSystem => 'مثل الهاتف';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get pureBlack => 'أسود خالص';

  @override
  String get pureBlackHint => 'للوضع الداكن. قد يوفّر البطارية على شاشات OLED.';

  @override
  String get dynamicColor => 'ألوان الخلفية';

  @override
  String get dynamicColorHint =>
      'يأخذ ألوان خلفية هاتفك بدل اللون الأساسي أدناه.';

  @override
  String get accentColor => 'اللون الأساسي';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get allowReminders => 'التذكيرات';

  @override
  String get persistentNotification => 'إشعار العدّ التنازلي';

  @override
  String get persistentAndroidHint =>
      'إشعار صامت يبقى ظاهرًا مع الصلاة التالية. إذا أزلته فسيعود ما دام هذا الخيار مفعّلًا.';

  @override
  String get persistentIosHint =>
      'لا يسمح آيفون بإشعار دائم. يستخدم Ascend بدلًا منه نشاطًا مباشرًا ينهيه iOS بعد نحو 8 ساعات ويعود عند فتح Ascend. أما أدوات شاشة القفل والشاشة الرئيسية فتبقى محدّثة دائمًا.';

  @override
  String get showPersistent => 'إظهار الصلاة التالية';

  @override
  String get showLiveActivity => 'إظهار نشاط مباشر';

  @override
  String get showAllPrayers => 'عرض كل الصلوات عند التوسيع';

  @override
  String get showOnLockScreen => 'الإظهار على شاشة القفل';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get defaultForAll => 'كل الصلوات';

  @override
  String usesRuleOf(String name) {
    return 'مثل «$name»';
  }

  @override
  String useRuleOf(String name) {
    return 'استخدام إعدادات «$name»';
  }

  @override
  String get enabled => 'ذكّرني';

  @override
  String get atTime => 'عند وقت الصلاة';

  @override
  String get delivery => 'طريقة التنبيه';

  @override
  String get deliverySilent => 'صامت';

  @override
  String get deliveryStandard => 'صوت';

  @override
  String get deliveryAdhan => 'الأذان كاملًا';

  @override
  String get adhanPlaceholderHint =>
      'اختر تسجيلك من خيار الصوت. وحتى ذلك الحين تُشغَّل نغمة قصيرة.';

  @override
  String get quietHours => 'ساعات الهدوء';

  @override
  String get quietHoursHint =>
      'تصل التذكيرات في هذه الساعات بلا صوت ولا اهتزاز، حتى الفجر إن وقع فيها. أما المنبّهات فترنّ.';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get silenceAdhan => 'كتم الأذان';

  @override
  String get silenceAdhanHint => 'لا يُشغَّل تسجيلك، ويصل التذكير بلا صوت.';

  @override
  String get alarmDefaultsHint => 'تبدأ المنبّهات الجديدة بهذه الخيارات.';

  @override
  String get volumeRamp => 'البدء بهدوء';

  @override
  String get morningEnds => 'ينتهي الصباح عند';

  @override
  String get eveningStarts => 'يبدأ المساء عند';

  @override
  String get eveningEnds => 'ينتهي المساء عند';

  @override
  String get counter => 'العدّاد';

  @override
  String get haptics => 'الاهتزاز أثناء العد';

  @override
  String get dailyReset => 'البدء من جديد كل يوم';

  @override
  String get dailyResetHint =>
      'يُصفَّر عدّ الأذكار عند الفجر، وأذكار بعد الصلاة مع كل صلاة.';

  @override
  String get font => 'الخط';

  @override
  String get keepAwake => 'إبقاء الشاشة مضاءة أثناء القراءة';

  @override
  String get hijriCalendar => 'التقويم الهجري';

  @override
  String get maghribRule =>
      'يبدأ اليوم الهجري عند المغرب، فيتغيّر التاريخ حينها.';

  @override
  String get calendarSystem => 'التقويم';

  @override
  String get ummAlQura => 'أم القرى (السعودية)';

  @override
  String get tabular => 'نمط حسابي ثابت';

  @override
  String get dayAdjustment => 'تعديل الأيام';

  @override
  String get dayAdjustmentHint =>
      'استعمله إذا بدأ الشهر في يوم آخر في بلدك. ويتغيّر معه رمضان والأيام البيض والمنبّهات الهجرية.';

  @override
  String get reliability => 'ضمان رنين المنبّهات';

  @override
  String get reliabilityAndroid =>
      'تؤخّر بعض الهواتف التذكيرات والمنبّهات لتوفير الطاقة. اسمح بكل ما يلي لتصل في وقتها.';

  @override
  String get reliabilityIos =>
      'يحتفظ آيفون بما لا يزيد على 64 إشعارًا قادمًا. يعيد Ascend ملأها كلما فتحته وعندما يسمح iOS بالتحديث في الخلفية، لذلك افتح التطبيق كل بضعة أيام.';

  @override
  String get permissions => 'الأذونات';

  @override
  String get permissionNotifications => 'الإشعارات';

  @override
  String get permissionNotificationsWhy =>
      'من دونها لا يمكن أن يظهر أي تذكير أو عدّ تنازلي أو شاشة منبّه.';

  @override
  String get permissionExact => 'المنبّهات الدقيقة';

  @override
  String get permissionExactWhy => 'من دونها قد تتأخّر التذكيرات والمنبّهات.';

  @override
  String get permissionFullScreen => 'المنبّهات بملء الشاشة';

  @override
  String get permissionFullScreenWhy => 'لعرض المنبّه فوق شاشة القفل.';

  @override
  String get permissionSystemAlarms => 'منبّهات النظام';

  @override
  String get permissionSystemAlarmsWhy =>
      'على iOS 26 والأحدث ترنّ المنبّهات حتى في الوضع الصامت. أما الإصدارات الأقدم فترسل تنبيهات متكررة.';

  @override
  String get battery => 'بطارية غير مقيّدة';

  @override
  String get batteryWhy => 'يمنع الهاتف من تأخير التذكيرات لتوفير الطاقة.';

  @override
  String get backgroundRefresh => 'التحديث في الخلفية';

  @override
  String get backgroundRefreshWhy => 'يتيح لـ iOS إعادة ملء التذكيرات القادمة.';

  @override
  String makerSettings(String maker) {
    return 'إعدادات الخلفية في $maker';
  }

  @override
  String get makerSettingsWhy =>
      'قد يوقف هذا الهاتف التطبيقات في الخلفية. اسمح لـ Ascend بالتشغيل التلقائي.';

  @override
  String get allow => 'سماح';

  @override
  String get allowed => 'مسموح';

  @override
  String get open => 'فتح';

  @override
  String get rescheduleNow => 'إعادة ضبط كل شيء';

  @override
  String rescheduled(int reminders, int alarms) {
    return 'التذكيرات المضبوطة: $reminders، والمنبّهات: $alarms';
  }

  @override
  String get diagnostics => 'القادم';

  @override
  String scheduledCount(int count) {
    return 'المضبوط على هذا الهاتف: $count';
  }

  @override
  String get fastingToday => 'صيام اليوم؟';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get fasting => 'صيام';

  @override
  String get changeAnswer => 'تغيير الإجابة';

  @override
  String get northShort => 'ش';

  @override
  String get preview => 'معاينة';

  @override
  String get notificationTextHint =>
      'يتبع نص الإشعارات حجم الخط في إعدادات الشاشة بهاتفك.';

  @override
  String get notificationIcon => 'أيقونة الإشعار';

  @override
  String get iconMoon => 'قمر الليلة';

  @override
  String get iconPrayer => 'الصلاة التالية';

  @override
  String get iconSymbol => 'رمز Ascend';

  @override
  String get appIcon => 'أيقونة التطبيق';

  @override
  String get iconGraphite => 'غرافيت';

  @override
  String get iconCobalt => 'كوبالت';

  @override
  String get iconNavy => 'كحلي';

  @override
  String get iconWhite => 'أبيض';

  @override
  String get iconBlack => 'أسود';

  @override
  String get iconEmerald => 'زمردي';

  @override
  String get iconDome => 'قبة';

  @override
  String get iconCrescent => 'هلال';

  @override
  String get iconGateway => 'بوابة';

  @override
  String get iconStar => 'نجمة';

  @override
  String get appIconHint =>
      'تظهر الأيقونة الجديدة بعد لحظات من مغادرة التطبيق.';

  @override
  String get notificationColor => 'لون الإشعار';

  @override
  String get iftarCountdown => 'العد التنازلي للإفطار';

  @override
  String get iftarCountdownHint => 'في أيام صيامك، من الفجر إلى المغرب.';

  @override
  String get showMoon => 'القمر بجانب التاريخ';

  @override
  String get reminderLook => 'ما تعرضه التذكيرات';

  @override
  String get reminderCountdownHint =>
      'الوقت المتبقي حتى الصلاة في التذكيرات المسبقة.';

  @override
  String get popUp => 'الظهور أعلى الشاشة';

  @override
  String get popUpHint =>
      'عند إيقافه تصل التذكيرات إلى لوحة الإشعارات مباشرة. الأذان الكامل والمنبهات تظهر دائمًا لتتمكن من إيقافها.';

  @override
  String get removeAfter => 'الإزالة بعد';

  @override
  String get keepUntilDismissed => 'حتى إزالتها';

  @override
  String get colorAmber => 'كهرماني';

  @override
  String get colorNeutral => 'محايد';

  @override
  String get tryNotification => 'تجربة إشعار';

  @override
  String get notificationsBlocked =>
      'إشعارات Ascend متوقفة. فعّلها من إعدادات هاتفك.';

  @override
  String get phoneNotificationSettings => 'إعدادات الإشعارات في الهاتف';

  @override
  String get phoneNotificationSettingsHint =>
      'يستطيع هاتفك أيضًا كتم كل نوع من الإشعارات أو إخفاءه.';

  @override
  String get shownDetails => 'ما تعرضه الأداتان';

  @override
  String get showHijriDate => 'التاريخ الهجري';

  @override
  String get showCity => 'المدينة';

  @override
  String get showSunrise => 'إظهار الشروق في القائمة';

  @override
  String get showCountdown => 'الوقت المتبقي';

  @override
  String get showPrayerList => 'كل أوقات الصلاة';

  @override
  String get showPrayerListHint => 'تحتاج إلى أداة عريضة، نحو 4 أعمدة.';

  @override
  String get homeWidget => 'أداة الشاشة الرئيسية';

  @override
  String get addWidget => 'إضافة إلى الشاشة الرئيسية';

  @override
  String get addWidgetFailed =>
      'لا يمكن إضافتها من هنا. اضغط مطوّلًا على الشاشة الرئيسية ثم اختر الأدوات.';

  @override
  String get background => 'الخلفية';

  @override
  String get opacity => 'عتامة الخلفية';

  @override
  String get askOnHome => 'السؤال هل أنا صائم';

  @override
  String get askOnHomeHint =>
      'في الأيام خارج خطتك تسألك الشاشة الرئيسية، وبعد الإجابة بنعم يبدأ العدّ إلى الإفطار.';

  @override
  String get fastingRemindersHint =>
      'تصل في أيام خطتك، وتصل تذكيرات الإفطار أيضًا عندما تذكر في الشاشة الرئيسية أنك صائم.';

  @override
  String get suhoorReminder => 'قبل انتهاء السحور';

  @override
  String get iftarReminder => 'قبل الإفطار';

  @override
  String get iftarNowReminder => 'عند الإفطار';

  @override
  String get fastingDays => 'خطة الصيام';

  @override
  String get fastingDaysHint =>
      'في هذه الأيام يعدّك Ascend صائمًا حتى تجيب بلا في الشاشة الرئيسية. ولا يشمل ذلك العيدين وأيام التشريق أبدًا.';

  @override
  String get fastMondayThursday => 'الاثنين والخميس';

  @override
  String get fastWhiteDays => 'الأيام البيض';

  @override
  String get suhoor => 'السحور';

  @override
  String get iftar => 'الإفطار';

  @override
  String suhoorEndsIn(String time) {
    return 'ينتهي السحور بعد $time';
  }

  @override
  String iftarIn(String time) {
    return 'الإفطار بعد $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'ينتهي النهار بعد $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'ينتهي الليل بعد $time';
  }

  @override
  String get breakFast => 'حان وقت الإفطار';

  @override
  String get remindersOff =>
      'التذكيرات متوقفة في إعدادات الإشعارات، لذلك لن تصل هذه.';

  @override
  String get fastCompleted => 'اكتمل الصيام';

  @override
  String get notFasting => 'بلا صيام';

  @override
  String get nextHolidays => 'المناسبات القادمة';

  @override
  String get holidaysHint =>
      'التواريخ محسوبة، وقد تختلف يومًا أو يومين حسب رؤية الهلال محليًا.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يوم',
      many: 'بعد $days يومًا',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'غدًا',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'ينتقل العد التنازلي إلى الصلاة التالية';

  @override
  String get nothingScheduled => 'لا يوجد شيء مضبوط.';

  @override
  String get data => 'بياناتك';

  @override
  String get exportSettings => 'نسخة احتياطية';

  @override
  String get exportHint =>
      'يحفظ كل ما يخصّك في ملف واحد: الإعدادات والموقع والمنبّهات وخطة الصيام والعلامات وتقدّم القراءة والعدّادات والأصوات التي أضفتها وأيقونة التطبيق.';

  @override
  String get exported => 'حُفظت النسخة الاحتياطية';

  @override
  String get importSettings => 'استعادة نسخة احتياطية';

  @override
  String get imported => 'استُعيدت النسخة الاحتياطية';

  @override
  String get importFailed =>
      'لا يمكن استعادة هذا الملف. اختر ملفًا أنشأته بخيار «نسخة احتياطية». وإن كان من إصدار أحدث من Ascend فحدّث التطبيق أولًا.';

  @override
  String get resetSettings => 'إعادة ضبط الإعدادات';

  @override
  String get resetHint =>
      'يمسح خطة الصيام وتصحيحات الأوقات والتذكيرات وكل الإعدادات الأخرى. ويبقى الموقع واللغة والمنبّهات والعلامات.';

  @override
  String get about => 'حول التطبيق';

  @override
  String get support => 'ادعم التطوير';

  @override
  String get supportHint => 'مساهمة طوعية · يفتح patreon.com';

  @override
  String get supportMission =>
      'تطبيق Ascend مجاني للجميع، بلا إعلانات وبلا حساب. إن كان ينفعك، يمكنك المساهمة في تكاليف تطويره.';

  @override
  String get supportFree =>
      'كل الميزات مجانية. المساهمة طوعية ولا تفتح أي شيء إضافي في التطبيق.';

  @override
  String get openPatreon => 'افتح Patreon';

  @override
  String get supportThanks => 'يسعدنا أن التطبيق أفادك اليوم';

  @override
  String get supportAsk =>
      'تطبيق Ascend مجاني للجميع. إن أحببت، يمكنك المساعدة في إبقائه كذلك.';

  @override
  String get maybeLater => 'ربما لاحقًا';

  @override
  String get supportLater => 'لن نسألك مرة أخرى. ستجده دائمًا في الإعدادات.';

  @override
  String get version => 'الإصدار';

  @override
  String get licenses => 'التراخيص';

  @override
  String get credits => 'المصادر';

  @override
  String get offlinePromise =>
      'يعمل Ascend بالكامل على هاتفك، ولا يتصل بالإنترنت أبدًا.';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get privacyPolicyHint => 'بالإنجليزية · تُفتح في المتصفح';

  @override
  String get welcome => 'مرحبًا بك في Ascend';

  @override
  String get whereAreYou => 'أين أنت؟';

  @override
  String get locationReason =>
      'تعتمد أوقات الصلاة على موقعك. ويبقى موقعك على هذا الهاتف.';

  @override
  String get howCalculated => 'كيف تُحسب الأوقات؟';

  @override
  String get methodReason =>
      'هذه هي الطريقة المعتادة في منطقتك. قارنها بمسجدك وغيّرها إن لزم.';

  @override
  String get stayOnTime => 'في الوقت دائمًا';

  @override
  String get permissionsReason =>
      'اسمح بما يلي حتى لا تتأخر التذكيرات والمنبّهات. يمكنك تغييره لاحقًا من الإعدادات.';

  @override
  String get back => 'رجوع';

  @override
  String get start => 'ابدأ';

  @override
  String get channelReminders => 'التذكيرات';

  @override
  String get channelSilent => 'تذكيرات صامتة';

  @override
  String get channelAdhan => 'الأذان كاملًا';

  @override
  String get repeatWeekly => 'أسبوعيًا';

  @override
  String get repeatInterval => 'كل عدة أيام';

  @override
  String get repeatMonthly => 'شهريًا';

  @override
  String get repeatDates => 'تواريخ محددة';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count أسبوعًا',
      few: 'كل $count أسابيع',
      two: 'كل أسبوعين',
      one: 'كل أسبوع',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count يومًا',
      few: 'كل $count أيام',
      two: 'كل يومين',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'التكرار';

  @override
  String get startingOn => 'ابتداءً من';

  @override
  String monthlyOn(String days) {
    return 'كل شهر: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'كل شهر هجري: $days';
  }

  @override
  String get hijriMonths => 'استخدام الأشهر الهجرية';

  @override
  String get monthDayHint => 'تُتجاوز الأشهر التي لا تحتوي على اليوم المختار.';

  @override
  String get addDate => 'إضافة تاريخ';

  @override
  String get removeDate => 'إزالة هذا التاريخ';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تاريخًا',
      few: '$count تواريخ',
      two: 'تاريخان',
      one: 'تاريخ واحد',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'وقت مختلف لكل يوم';

  @override
  String get noUpcoming => 'لا يوجد يوم قادم. اختر يومًا واحدًا على الأقل.';

  @override
  String get clockTime => 'وقت محدد';

  @override
  String get ringAt => 'يرن عند';

  @override
  String get duha => 'الضحى';

  @override
  String get fajrEnded => 'انتهى وقت الفجر';

  @override
  String get otherTimes => 'أوقات أخرى';

  @override
  String get duhaHint =>
      'يبدأ الضحى بعد الشروق بنحو 15 دقيقة، وينتهي قبل الزوال بنحو 10 دقائق.';

  @override
  String get monochrome => 'أحادي اللون';

  @override
  String get tasbeeh => 'عدّاد الذكر';

  @override
  String get tasbeehHint => 'عدّاد الأذكار مع مصادرها';

  @override
  String get beforeSleep => 'عند النوم';

  @override
  String get goal => 'هدفي';

  @override
  String get noGoal => 'بلا هدف';

  @override
  String get noNarratedCount =>
      'لم يرد لهذا الذكر عدد معيّن، فالهدف من اختيارك.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اكتملت $count جولة',
      few: 'اكتملت $count جولات',
      two: 'اكتملت جولتان',
      one: 'اكتملت جولة واحدة',
      zero: 'لم تكتمل جولة بعد',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'اليوم: $count';
  }

  @override
  String get undoCount => 'تراجع عن واحدة';

  @override
  String get moon => 'القمر';

  @override
  String get moonNew => 'المحاق';

  @override
  String get moonWaxingCrescent => 'هلال متزايد';

  @override
  String get moonFirstQuarter => 'التربيع الأول';

  @override
  String get moonWaxingGibbous => 'أحدب متزايد';

  @override
  String get moonFull => 'البدر';

  @override
  String get moonWaningGibbous => 'أحدب متناقص';

  @override
  String get moonLastQuarter => 'التربيع الأخير';

  @override
  String get moonWaningCrescent => 'هلال متناقص';

  @override
  String moonLit(String percent) {
    return 'الإضاءة $percent';
  }

  @override
  String get nextPhases => 'الأطوار القادمة';

  @override
  String get moonHint =>
      'محسوبة حسب منطقتك الزمنية. يبدأ الشهر الهجري بالهلال الجديد، بعد المحاق بيوم أو أكثر، لذلك تختلف التواريخ قليلًا.';

  @override
  String get chooseDhikr => 'اختيار ذكر آخر';

  @override
  String get hapticStrength => 'قوة الاهتزاز';

  @override
  String get hapticMilestones => 'عند إتمام العدد فقط';

  @override
  String get hapticMilestonesHint =>
      'يهتز الهاتف عند إتمام الذكر أو الجولة، لا مع كل عدّة.';

  @override
  String get hapticHint => 'لا يوجد اهتزاز في الوضع الصامت.';

  @override
  String get hapticUnsupported => 'هذا الجهاز لا يدعم الاهتزاز.';

  @override
  String resetToDefault(String label) {
    return 'إعادة $label إلى الافتراضي';
  }

  @override
  String get motionAndProgress => 'الحركة ومؤشر التقدم';

  @override
  String get animationSpeed => 'سرعة الحركة';

  @override
  String get progressThickness => 'سُمك شريط التقدم';

  @override
  String get tapToTry => 'اضغط على الرقم للتجربة';

  @override
  String get alarmVolume => 'مستوى صوت المنبّه';

  @override
  String get adhanVolume => 'مستوى أصواتك الخاصة';

  @override
  String get volumeHint => '100% تساوي مستوى صوت المنبّه في هاتفك.';

  @override
  String get listen => 'استماع';

  @override
  String get custom => 'مخصّص';

  @override
  String numberRange(String min, String max) {
    return 'من $min إلى $max';
  }

  @override
  String get arabicFont => 'الخط العربي';

  @override
  String get interfaceFont => 'خط التطبيق';

  @override
  String get phoneFont => 'خط الهاتف';

  @override
  String get defaultLabel => 'الافتراضي';

  @override
  String get fontSample => 'خير الكلام ذكر الله.';

  @override
  String get interfaceFontHint =>
      'للقوائم والعناوين والترجمات. تُعرض العربية بخط الهاتف إن لم يدعمها الخط المختار.';

  @override
  String get quranFontHint =>
      'تظهر هنا الخطوط التي تحتوي جميع علامات الرسم العثماني فقط.';

  @override
  String get minutesUnit => 'دقيقة';

  @override
  String get hapticFollow => 'اتباع اهتزاز اللمس في الهاتف';

  @override
  String get hapticFollowHint =>
      'إذا كان اهتزاز اللمس متوقفًا في إعدادات الهاتف، فلن يهتز عند العد أيضًا.';

  @override
  String get deliveryVibrate => 'اهتزاز فقط';

  @override
  String get vibration => 'الاهتزاز';

  @override
  String get vibrationBrief => 'قصير';

  @override
  String get vibrationNormal => 'عادي';

  @override
  String get vibrationLong => 'طويل';

  @override
  String get vibrationPulsing => 'متقطع';

  @override
  String get dnd => 'الصمت وقت الصلاة';

  @override
  String get dndSwitch => 'إسكات الهاتف أثناء الصلاة';

  @override
  String get dndHint =>
      'يشغّل وضع عدم الإزعاج في هاتفك لكل صلاة ثم يوقفه. وإن كنت قد شغّلته بنفسك فسيبقى قيد التشغيل.';

  @override
  String get dndPrayers => 'الصلوات';

  @override
  String get dndStart => 'يبدأ بعد الأذان';

  @override
  String get dndLength => 'المدة';

  @override
  String dndFromAdhan(String length) {
    return 'من الأذان، لمدة $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return 'بعد الأذان بـ $minutes، لمدة $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'من الإقامة، لمدة $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'من الخطبة، لمدة $length';
  }

  @override
  String get dndTarawih => 'مدة العشاء مع التراويح';

  @override
  String get dndTarawihHint => 'في رمضان فقط. عند إيقافه: كبقية الأيام.';

  @override
  String get dndTimesHint =>
      'إذا حددت وقت الإقامة فسيبدأ عندها. اضغط على صلاة لتجعل لها وقتها الخاص.';

  @override
  String get dndAllows => 'ما يُسمح به';

  @override
  String get dndPriority => 'ما يسمح به هاتفي';

  @override
  String get dndAlarmsOnly => 'المنبهات فقط';

  @override
  String get dndAllowsHint =>
      'اختر الأشخاص والتطبيقات من إعدادات عدم الإزعاج في الهاتف. وتبقى تذكيرات Ascend صامتة خلال هذا الوقت.';

  @override
  String get permissionDnd => 'الوصول إلى عدم الإزعاج';

  @override
  String get permissionDndWhy =>
      'يتيح لتطبيق Ascend تشغيل عدم الإزعاج وإيقافه.';

  @override
  String get dndTurnsOn => 'تشغيل عدم الإزعاج';

  @override
  String get dndTurnsOff => 'إيقاف عدم الإزعاج';

  @override
  String get readingLayout => 'طريقة العرض';

  @override
  String get layoutFlowing => 'نص متصل';

  @override
  String get pageColor => 'لون الصفحة';

  @override
  String get pageApp => 'مثل التطبيق';

  @override
  String get pageSepia => 'ورقي';

  @override
  String get pageNight => 'داكن دافئ';

  @override
  String get goTo => 'الانتقال إلى';

  @override
  String get page => 'الصفحة';

  @override
  String get textAndPage => 'النص والصفحة';

  @override
  String get copyVerse => 'نسخ الآية';

  @override
  String get copied => 'تم النسخ';

  @override
  String get highLatitudeHint => 'قد يفيد اختيار آخر لليالي القصيرة.';

  @override
  String get openCalculation => 'فتح طريقة حساب المواقيت';

  @override
  String hoursShort(int count) {
    return '$count س';
  }

  @override
  String minutesShort(int count) {
    return '$count د';
  }

  @override
  String secondsShort(int count) {
    return '$count ث';
  }

  @override
  String get firstReading => 'قراءتي';

  @override
  String get readings => 'القراءات';

  @override
  String get readingsHint =>
      'فتح القرآن من الشاشة الرئيسية يحفظ موضعك ويُحتسب في هدفك. أما فتح سورة أو علامة أو نتيجة بحث فلا يغيّر شيئًا.';

  @override
  String get newReading => 'قراءة جديدة';

  @override
  String get editReading => 'تعديل القراءة';

  @override
  String get readingName => 'الاسم';

  @override
  String get readingNameHint => 'مثل: الحفظ';

  @override
  String get startsAt => 'تبدأ من';

  @override
  String get lastVerseRead => 'آخر آية قرأتها';

  @override
  String get surah => 'السورة';

  @override
  String get verse => 'الآية';

  @override
  String get deleteReading => 'حذف القراءة';

  @override
  String get deleteReadingHint =>
      'سيُحذف موضعها وتقدّمها. ويبقى هدفك وأيامك المتتالية.';

  @override
  String yourPlace(String place) {
    return 'موضعك: $place';
  }

  @override
  String get continueLabel => 'متابعة';

  @override
  String get startReading => 'ابدأ القراءة';

  @override
  String quartersOf(String juz) {
    return 'أرباع $juz';
  }

  @override
  String get bookmarkRemoved => 'أُزيلت العلامة';

  @override
  String get accuracyHigh => 'دقة عالية';

  @override
  String get accuracyMedium => 'دقة متوسطة';

  @override
  String get accuracyLow => 'دقة منخفضة';

  @override
  String get accuracyUnknown => 'لا يعرض هذا الهاتف دقة البوصلة';

  @override
  String accuracyWithin(String degrees) {
    return 'بهامش $degrees° تقريبًا';
  }

  @override
  String get calibrateHint =>
      'حرّك الهاتف على شكل الرقم 8 بضع مرات حتى تتحسن الدقة.';

  @override
  String get magnetNearby =>
      'قد يكون هناك جسم مغناطيسي قريب. ابتعد عن المعادن ومكبرات الصوت، وانزع الغطاء المغناطيسي. ثم حرّك الهاتف على شكل الرقم 8.';

  @override
  String get compassUnreliable => 'لا تعتمد على البوصلة الآن.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'باقٍ على الرنين: $duration';
  }

  @override
  String get vibrateOnlyHint =>
      'تهتز التذكيرات بدل تشغيل صوت أو أذان. أما المنبّهات فترنّ.';

  @override
  String get layoutVerses => 'قائمة الآيات';

  @override
  String get layoutAyah => 'آية آية';

  @override
  String get dailyGoal => 'الهدف اليومي';

  @override
  String get dailyGoalHint =>
      'تُحتسب الآيات التي تقرؤها بعد فتح القرآن من الشاشة الرئيسية، كل آية مرة في اليوم. لا يرى هذا غيرك.';

  @override
  String versesToday(String count, String goal) {
    return 'آيات اليوم: $count من $goal';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ',
      many: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'اكتمل هدف اليوم';

  @override
  String surahFinished(String surah) {
    return 'اكتملت سورة $surah';
  }

  @override
  String get quranFinished => 'ختمت القرآن الكريم';

  @override
  String get quranFinishedDetail => 'تبدأ ختمتك التالية الآن.';

  @override
  String get toYourRight => 'إلى يمينك';

  @override
  String get toYourLeft => 'إلى يسارك';

  @override
  String get backToTop => 'العودة إلى الأعلى';

  @override
  String get returnToVerse => 'رجوع';

  @override
  String get gregorian => 'ميلادي';

  @override
  String get hijri => 'هجري';

  @override
  String get monthTitle => 'مواقيت الشهر';

  @override
  String get downloadTimes => 'تنزيل مواقيت الصلاة';

  @override
  String get ownPeriod => 'فترة أخرى';

  @override
  String get filePdf => 'PDF للطباعة';

  @override
  String get fileCalendar => 'تطبيق تقويم';

  @override
  String get fileCalendarHint =>
      'يضيف كل صلاة إلى تقويمك كموعد. لا تتغير المواعيد إذا غيّرت المكان أو طريقة الحساب هنا.';

  @override
  String get importHint =>
      'تحلّ محلّ إعداداتك ومنبّهاتك وعلاماتك وتقدّمك على هذا الهاتف.';

  @override
  String get prayerTimes => 'مواقيت الصلاة';

  @override
  String get saveAthkar => 'حفظ هذه الأذكار';

  @override
  String get saved => 'المحفوظة';

  @override
  String get share => 'مشاركة';

  @override
  String get asImage => 'مشاركة أو حفظ كصورة';

  @override
  String get imageSquare => 'مربع';

  @override
  String get imagePortrait => 'طولي';

  @override
  String get imageStory => 'قصة';

  @override
  String get translation => 'الترجمة';

  @override
  String get translationHint =>
      'بالإنجليزية، تحت النص العربي في القرآن والأذكار والعدّاد.';

  @override
  String get translationByTap => 'في النص المتصل، اضغط على الآية لقراءتها.';

  @override
  String get transliteration => 'النطق بالحروف اللاتينية';

  @override
  String get reward => 'الفضل';

  @override
  String get transliterationHint =>
      'نطق النص العربي بحروف لاتينية، للعدّاد ولأذكار الصباح والمساء وبعد الصلاة.';

  @override
  String get belowArabic => 'تحت النص العربي';

  @override
  String get sizeBelowArabic => 'حجم ما تحت النص العربي';

  @override
  String get rewardHint => 'ما ورد في الحديث من فضل، أو فائدة عنه.';

  @override
  String get meaningAndTafsir => 'المعنى والتفسير';

  @override
  String get textColor => 'لون النص';

  @override
  String get alignLeft => 'محاذاة إلى اليسار';

  @override
  String get alignCenter => 'توسيط';

  @override
  String get alignRight => 'محاذاة إلى اليمين';

  @override
  String get fileFailed => 'تعذّر ذلك. قد تكون ذاكرة الهاتف ممتلئة.';

  @override
  String get gradeSahih => 'صحيح';

  @override
  String get gradeHasan => 'حسن';

  @override
  String get companionWords => 'من كلام صحابي';

  @override
  String get openSource => 'فتح المصدر في المتصفح';

  @override
  String get noBrowser => 'لا يوجد في هاتفك تطبيق يفتح هذا الرابط.';

  @override
  String get narratedIn => 'مصادر الأحاديث';

  @override
  String get suggestions => 'اقتراحات';

  @override
  String get topicDaily => 'الحياة اليومية';

  @override
  String get topicFood => 'الطعام والصيام';

  @override
  String get topicHajj => 'الحج والذبح';

  @override
  String get topicHardship => 'الهمّ والتحصين';

  @override
  String get topicIllness => 'المرض والموت';

  @override
  String get topicPeople => 'الناس والمجالس';

  @override
  String get topicPraise => 'الاستغفار والذكر';

  @override
  String get topicPrayer => 'الصلاة والمسجد';

  @override
  String get topicSleep => 'النوم والاستيقاظ';

  @override
  String get topicTravel => 'السفر';

  @override
  String get topicWeather => 'الطقس والهلال';

  @override
  String get unsaveAthkar => 'إزالة من المحفوظة';

  @override
  String untilNext(String prayer) {
    return 'حتى $prayer';
  }

  @override
  String get widgetNextHint => 'الصلاة التالية ووقتها وكم بقي عليها.';

  @override
  String get widgetDay => 'صلوات اليوم';

  @override
  String get widgetDayHint => 'أوقات الصلوات الخمس مع تمييز الصلاة التالية.';

  @override
  String get timesNeedUpdate => 'الأوقات بحاجة إلى تحديث';

  @override
  String get tapToOpen => 'اضغط لفتح Ascend';

  @override
  String get chooseCity => 'اختر مدينتك';

  @override
  String get deleteAlarm => 'حذف المنبّه';

  @override
  String get sortAlarms => 'ترتيب المنبّهات';

  @override
  String get sortNextRing => 'الأقرب رنينًا';

  @override
  String get sortTimeOfDay => 'وقت اليوم';

  @override
  String get sortName => 'الاسم';

  @override
  String get sortAdded => 'تاريخ الإضافة';

  @override
  String get soonestFirst => 'الأقرب أولًا';

  @override
  String get latestFirst => 'الأبعد أولًا';

  @override
  String get earliestFirst => 'الأبكر أولًا';

  @override
  String get nameUp => 'من أ إلى ي';

  @override
  String get nameDown => 'من ي إلى أ';

  @override
  String get oldestFirst => 'الأقدم أولًا';

  @override
  String get newestFirst => 'الأحدث أولًا';

  @override
  String get testAlarm => 'تجربة المنبّه';

  @override
  String get testAlarmHint =>
      'يرنّ مرة واحدة مثل منبّهاتك تمامًا، بالصوت والخيارات أعلاه. وتبقى منبّهاتك كما هي. اقفل الهاتف لترى شاشة القفل.';

  @override
  String get testDelay => 'يرنّ بعد';

  @override
  String get startTest => 'بدء التجربة';

  @override
  String get cancelTest => 'إلغاء التجربة';

  @override
  String get alarmProblems => 'ما قد يمنع المنبّه';

  @override
  String get noAlarmProblems => 'لم نجد ما قد يمنع المنبّه.';

  @override
  String get alarmVolumeLow => 'مستوى صوت المنبّه في أدنى حدّ';

  @override
  String get alarmVolumeLowWhy =>
      'قد لا تسمع المنبّه. ارفعه من إعدادات الصوت في الهاتف.';

  @override
  String get alarmsSilenced => 'وضع عدم الإزعاج يمنع المنبّهات';

  @override
  String get alarmsSilencedWhy =>
      'تبقى المنبّهات صامتة ما دام مفعّلًا هكذا. اسمح بالمنبّهات في إعداداته.';

  @override
  String get alarmScreenBlocked => 'إشعارات المنبّهات مخفّضة';

  @override
  String get alarmScreenBlockedWhy =>
      'قد لا يظهر المنبّه فوق شاشة القفل عند الرنين.';

  @override
  String get sharedWithMorning => 'يُحتسب أيضًا في أذكار الصباح.';

  @override
  String get compassName => 'البوصلة';

  @override
  String metersShort(String number) {
    return '$number م';
  }

  @override
  String kilometersShort(String number) {
    return '$number كم';
  }

  @override
  String get qiblaTooClose =>
      'أنت قريب جدًا من الكعبة، فلا يكفي هذا لتحديد الاتجاه.';

  @override
  String fastNext(String date) {
    return 'الصيام القادم: $date';
  }

  @override
  String get fastNone => 'لا أيام مخططة';

  @override
  String get repeatYearly => 'سنويًا';

  @override
  String get fastDawud => 'صيام داود';

  @override
  String get fastDawudHint => 'صيام يوم وإفطار يوم';

  @override
  String get fastWhiteDaysHint => '13 و14 و15 من الشهر الهجري';

  @override
  String get fastShawwal => 'ست من شوال';

  @override
  String get fastShawwalHint => 'من 2 إلى 7. ويمكنك تغييرها في الأسفل.';

  @override
  String get fastAshura => 'عاشوراء ويوم قبله';

  @override
  String get fastDayByDay => 'يومًا بيوم';

  @override
  String get fastDayByDayHint =>
      'أيام خطتك مميّزة. اضغط على يوم لإضافته أو استثنائه.';

  @override
  String get fastUndoDays => 'إلغاء تغييرات الأيام المفردة';

  @override
  String get fastFridayHint => 'يُصام يوم الجمعة مع يوم قبله أو بعده.';

  @override
  String get noFastingDay => 'لا يُصام هذا اليوم';

  @override
  String get fastBeforeRamadanHint =>
      'لا يُتقدَّم رمضان بصوم يوم أو يومين، إلا لمن وافق ذلك صومًا اعتاده.';

  @override
  String get fastEveryDayHint =>
      'يُنهى عن صيام الدهر، وأفضل الصيام صيام يوم وإفطار يوم.';

  @override
  String get fastArafahHint => 'لغير الحاج';

  @override
  String get sunset => 'الغروب';

  @override
  String get sunHighest => 'قائم الظهيرة';

  @override
  String get afterFajrPrayer => 'بعد صلاة الفجر';

  @override
  String get afterAsrPrayer => 'بعد صلاة العصر';

  @override
  String get forbiddenTimes => 'أوقات النهي عن الصلاة';

  @override
  String noVoluntaryUntil(String time) {
    return 'لا صلاة نافلة حتى $time';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return 'بعد $prayer: لا نافلة حتى $time';
  }

  @override
  String get forbiddenTimesHint =>
      'هذا في صلاة النافلة. وأكثر العلماء على أن الفريضة الفائتة تُصلّى في هذه الأوقات. واختلفوا في ذوات الأسباب كتحية المسجد.';

  @override
  String get forbiddenMinutesHint => 'ودقائق الشروق والزوال والغروب تقديرية.';

  @override
  String get whichPrayersAllowed => 'ما الصلوات الجائزة؟';

  @override
  String get isAllowed => 'جائزة';

  @override
  String get isNotAllowed => 'غير جائزة';

  @override
  String get notAtThreeTimes => 'لا تجوز عند الشروق وقائم الظهيرة والغروب';

  @override
  String get allFourSchools => 'المذاهب الأربعة';

  @override
  String get schoolsButHanafi => 'المالكية والشافعية والحنابلة';

  @override
  String get schoolHanafi => 'الحنفية';

  @override
  String get schoolsButShafii => 'الحنفية والمالكية والحنابلة';

  @override
  String get shafiiAndOthers =>
      'الشافعية، واختاره ابن تيمية وابن القيم وابن باز وابن عثيمين';

  @override
  String get todaysAsr => 'عصر اليوم، ولو عند الغروب';

  @override
  String get todaysAsrNote =>
      'من أدرك منه ركعة قبل الغروب فقد أدركه. ولا يُؤخَّر إلى ذلك الوقت.';

  @override
  String get funeralAfterFajrAsr => 'صلاة الجنازة بعد الفجر والعصر';

  @override
  String get funeralNote => 'واختلفوا فيها عند الشروق وقائم الظهيرة والغروب.';

  @override
  String get missedPrayer => 'قضاء الفريضة الفائتة';

  @override
  String get missedPrayerNote => 'من نسي صلاة صلّاها إذا ذكرها.';

  @override
  String get prayerWithReason => 'النافلة ذات السبب';

  @override
  String get prayerWithReasonNote => 'كتحية المسجد عند دخوله، وصلاة الكسوف.';

  @override
  String get otherVoluntary => 'النافلة المطلقة';

  @override
  String get otherVoluntaryNote => 'تُصلّى قبل هذه الأوقات أو بعدها.';

  @override
  String get forbiddenExceptions => 'استثناءات';

  @override
  String get middayMaliki =>
      'وقت الاستواء ليس من أوقات النهي عند المالكية، ولا يوم الجمعة عند الشافعية.';

  @override
  String get meccaExceptions =>
      'في مكة تجوز الصلاة في كل وقت عند الشافعية، وأجاز الحنابلة ركعتي الطواف.';

  @override
  String get whyForbidden => 'لماذا هذه الأوقات؟';

  @override
  String get whyForbiddenText =>
      'عند طلوع الشمس وغروبها يسجد لها الكفار، وعند قائم الظهيرة تُسجَر جهنم. كذا بيّنه النبي ﷺ.';

  @override
  String get forbiddenSummaryNote =>
      'ملخص موجز من الموسوعة الفقهية الكويتية (الجزء 7) والموسوعة الفقهية بموقع dorar.net. ولم يراجع هذه الصفحة عالم، فاتبع مذهبك أو اسأل أهل العلم.';

  @override
  String exportedWithout(String names) {
    return 'حُفظت النسخة. أصوات أكبر من أن تُضمَّن: $names';
  }

  @override
  String get month => 'الشهر';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint =>
      'تُتجاوز السنوات التي لا يوجد فيها هذا اليوم في الشهر.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get settingsLostTitle => 'بعض الإعدادات تالفة';

  @override
  String get settingsLostBody =>
      'تعذرت قراءتها فعادت إلى قيمها الافتراضية. لم تتأثر المنبّهات والعلامات وتقدم القراءة. يرجى مراجعة مدينتك وتذكيراتك.';

  @override
  String get damagedAlarms =>
      'بعض المنبّهات المحفوظة تالفة ولن ترن. احذفها واضبطها من جديد.';

  @override
  String get deleteDamagedAlarms => 'حذف المنبّهات التالفة';

  @override
  String get alarmsNotLoaded =>
      'تعذر تحميل المنبّهات. أغلق Ascend ثم افتحه من جديد.';

  @override
  String get planFailed => 'تعذر تحديث التذكيرات والمنبّهات';

  @override
  String get planFailedHint => 'ما ضُبط من قبل سيرن. اضغط للمحاولة مرة أخرى.';

  @override
  String get errorLog => 'مشاركة سجل الأخطاء';

  @override
  String get errorLogHint =>
      'يساعد في معرفة سبب المشكلة. يبقى على هذا الهاتف حتى تشاركه.';

  @override
  String get startFailed => 'تعذر تشغيل Ascend';

  @override
  String get startFailedHint =>
      'لم يُحذف شيء. حاول مرة أخرى أو أعد تشغيل هاتفك.';

  @override
  String get exportFailed => 'تعذر حفظ النسخة الاحتياطية.';

  @override
  String get soundFailed => 'تعذّرت إضافة هذا الملف. جرّب ملفًا صوتيًا آخر.';

  @override
  String deleteSound(String name) {
    return 'حذف $name؟';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'التذكيرات والمنبّهات التي تستخدمه ستشغّل «$sound» بدلًا منه.';
  }

  @override
  String get deleteLabel => 'حذف';

  @override
  String get remindersAreOff => 'التذكيرات متوقفة';

  @override
  String get turnOn => 'تشغيل';

  @override
  String get bellOneDay => 'لهذا اليوم فقط، ثم تعود إعداداتك.';

  @override
  String get restore => 'استعادة';

  @override
  String backupFrom(String date) {
    return 'هذه النسخة من $date.';
  }

  @override
  String get undoForDays => 'يمكنك التراجع من هنا خلال 7 أيام.';

  @override
  String get resetConfirm =>
      'تعود خطة الصيام وتعديلات الأوقات وأوقات الإقامة والتذكيرات ومظهر التطبيق وكل الإعدادات الأخرى إلى ما كانت عليه في الأصل. ويبقى موقعك ولغتك ومنبّهاتك وعلاماتك وتقدّمك في القراءة وعدّاداتك.';

  @override
  String get undoReplace => 'التراجع عن الاستعادة أو إعادة الضبط';

  @override
  String backFrom(String date) {
    return 'يعود كل شيء كما كان في $date.';
  }

  @override
  String get undone => 'عاد كل شيء كما كان';

  @override
  String get backupPrivate => 'كل من لديه الملف يستطيع قراءته، بما فيه موقعك.';

  @override
  String get notSaved => 'لم تُحفظ التغييرات';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get notLoaded => 'تعذّر تحميل هذا.';

  @override
  String get timeZoneUnknown => 'اختر منطقة زمنية من القائمة.';

  @override
  String get startAgainHint => 'تُصفَّر كل عدّادات هذه الأذكار.';

  @override
  String get wrongAnswer => 'غير صحيح. حاول مرة أخرى.';

  @override
  String get colorGreen => 'أخضر';

  @override
  String get colorBlue => 'أزرق';

  @override
  String get colorPurple => 'بنفسجي';

  @override
  String get colorRed => 'أحمر';

  @override
  String get colorOrange => 'برتقالي';

  @override
  String get colorOlive => 'زيتوني';

  @override
  String get ownColor => 'لون من اختيارك';

  @override
  String get ownPicture => 'صورة من اختيارك';

  @override
  String get pictureFailed => 'تعذّر فتح هذه الصورة. جرّب صورة أخرى.';

  @override
  String get accentShades =>
      'يشتقّ التطبيق منه درجاته الفاتحة والداكنة، فيبقى النص سهل القراءة.';

  @override
  String get colorTeal => 'فيروزي';

  @override
  String get colorPink => 'وردي';

  @override
  String get colorYellow => 'أصفر';

  @override
  String get colorBrown => 'بني';

  @override
  String compassOffBy(String degrees) {
    return 'اتجاه تقريبي، وقد ينحرف بمقدار $degrees°.';
  }

  @override
  String get qiblaAhead => 'القبلة أمامك تقريبًا.';

  @override
  String searchLimited(String count) {
    return 'تظهر أول $count آية فقط. أضف كلمة لتضييق البحث.';
  }

  @override
  String get fastDaysUndone => 'أُزيلت تغييرات الأيام المفردة';

  @override
  String get settingsReset => 'عادت الإعدادات إلى الأصل';

  @override
  String get resetPage => 'إعادة ضبط هذه الصفحة';

  @override
  String get pageReset => 'عادت هذه الصفحة إلى الأصل';

  @override
  String get remindersOnHint => 'للصلوات والأذكار والصيام والأوقات الأخرى.';

  @override
  String get remindersOffHint =>
      'لا يصل أي تذكير. أما المنبّهات فترنّ، ويبقى العدّ التنازلي.';

  @override
  String offsetBefore(String offset) {
    return 'قبلها بـ $offset';
  }

  @override
  String offsetAfter(String offset) {
    return 'بعدها بـ $offset';
  }

  @override
  String get silentHint => 'يصل بلا صوت ولا اهتزاز.';

  @override
  String get soundHint =>
      'يبقى بلا صوت عندما يكون هاتفك في الوضع الصامت أو وضع عدم الإزعاج.';

  @override
  String get adhanHint =>
      'يشغّل تسجيلك كاملًا عند وقت الصلاة، ويمكنك إيقافه من الإشعار.';

  @override
  String get addAdhanHint => 'لسماع الأذان، أضف تسجيلك من خيار الصوت.';

  @override
  String get ownSoundsHint =>
      'للأذان والأصوات الأخرى التي أضفتها. و100% تساوي مستوى رنين هاتفك.';

  @override
  String get timeLeftHint => 'عند الإيقاف، يظهر وقت الصلاة فقط.';

  @override
  String get expandHint => 'اسحب الإشعار إلى الأسفل لرؤيتها.';

  @override
  String get removeAfterHint =>
      'التذكيرات المسبقة تختفي أيضًا عندما يحين وقتها.';

  @override
  String changeTo(String mode) {
    return 'التغيير إلى: $mode';
  }

  @override
  String get methodHint =>
      'تؤثر غالبًا في الفجر والعشاء. اختر ما يعتمده مسجدك.';

  @override
  String get madhabHint =>
      'تختلف المذاهب في بداية وقت العصر، وهو عند الحنفية متأخر.';

  @override
  String get shortNightsHint =>
      'يهمّ البلدان البعيدة عن خط الاستواء، حيث قد لا يحلّ الظلام التام صيفًا.';

  @override
  String get adjustmentsHint =>
      'لمسجد يتقدّم أو يتأخّر دائمًا بضع دقائق. وتتغيّر معها التذكيرات والمنبّهات.';

  @override
  String get gpsHint => 'يبقى موقعك على هذا الهاتف.';

  @override
  String get travelOnHint =>
      'عندما تفتح Ascend في مكان آخر، تتغيّر المواقيت تلقائيًا.';

  @override
  String get travelNeedsGps => 'يعمل بعد أن تضغط «استخدام موقعي».';

  @override
  String zoneOf(String city) {
    return 'توقيت $city';
  }

  @override
  String get coordinatesHint =>
      'للأماكن غير الموجودة في القائمة. الجنوب والغرب بالسالب.';

  @override
  String get alarmDefaultsShared =>
      'أما مستوى الصوت والبداية الهادئة فينطبقان على كل المنبّهات.';

  @override
  String get volumeRampHint =>
      'يعلو صوت المنبّه خلال هذه المدة بدل أن يبدأ بأعلى مستوى.';

  @override
  String get challengeHint => 'أصعب وأنت نصف نائم. أما الغفوة فلا تتطلب ذلك.';

  @override
  String get anchorHint => 'يتغيّر مع هذا الوقت من يوم إلى آخر.';

  @override
  String get labelHint => 'يظهر أثناء الرنين.';

  @override
  String get noSnoozeHint => 'لا يحتوي المنبّه على زر غفوة.';

  @override
  String get snoozeLimitHint =>
      'المنبّه الذي لا يوقفه أحد خلال 10 دقائق يدخل في الغفوة تلقائيًا إلى أن تنفد هذه المرات.';

  @override
  String get hijriMonthsHint => 'يتبع إعدادات التقويم الهجري لديك.';

  @override
  String get widgetLook => 'مظهر الأداتين';

  @override
  String opacityHint(String percent) {
    return 'عند $percent تظهر خلفية هاتفك من ورائها.';
  }

  @override
  String get morningEndsHint =>
      'تعرض الشاشة الرئيسية أذكار الصباح من الفجر حتى ذلك الوقت.';

  @override
  String get eveningHint =>
      'تعرض الشاشة الرئيسية أذكار المساء بين هذين الوقتين.';

  @override
  String arrivesAfter(String prayer) {
    return 'يصل بعد $prayer.';
  }

  @override
  String get tapOpensAthkar => 'والضغط عليه يفتح الأذكار.';

  @override
  String get athkarSoundHint =>
      'الصوت والاهتزاز هما المختاران في «كل الصلوات» ضمن إعدادات الإشعارات.';

  @override
  String get dailyResetOffHint =>
      'يبقى العدّ حتى تختار «البدء من جديد». أما عدّاد الذكر فيُصفَّر عند الفجر.';

  @override
  String get counterSettings => 'إعدادات العدّاد';

  @override
  String get keepAwakeHint => 'يستهلك مزيدًا من البطارية.';

  @override
  String get goToPageOrJuz => 'الانتقال إلى صفحة أو جزء';

  @override
  String get languageHint => 'للتطبيق والإشعارات والأدوات.';

  @override
  String showsTime(String time) {
    return 'يعرض $time.';
  }

  @override
  String get firstWeekdayHint => 'للتقويمات وقوائم الأيام.';

  @override
  String get thicknessHint => 'لأشرطة التقدّم وحلقاته في الأذكار والقرآن.';

  @override
  String get animationSpeedHint =>
      'كلما زادت النسبة زادت السرعة. لا تظهر الحركة إذا كان هاتفك يقلّل الحركة.';

  @override
  String get calendarSystemHint => 'قد يختلفان بيوم أو يومين.';

  @override
  String get rescheduleHint =>
      'جرّب هذا إذا لم يصل شيء ما. تبقى إعداداتك كما هي.';

  @override
  String get nothingReplaced =>
      'لم يتغيّر شيء لتعذّر حفظ نسخة للرجوع. أفرغ بعض مساحة التخزين وحاول مجددًا.';

  @override
  String get undoFailed => 'تعذّر التراجع عن هذا.';

  @override
  String get qiblaNeedsPlace => 'اختر موقعك لعرض القبلة.';

  @override
  String get satellites => 'الأقمار الصناعية';

  @override
  String get satellitesSearching => 'جارٍ البحث';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return 'ضمن $distance · المستخدم $used من $inView';
  }

  @override
  String satellitesWithin(String distance) {
    return 'ضمن $distance. لا يُظهر هذا الهاتف عدد الأقمار التي يستخدمها.';
  }

  @override
  String satellitesInView(String inView) {
    return 'الظاهرة الآن: $inView. يعمل أفضل في الخارج أو قرب نافذة.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'الوقت منذ آخر تحديد للموقع: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'من دونها قد تنحرف القبلة هنا بما يصل إلى $degrees°.';
  }

  @override
  String get satellitesNotAllowed =>
      'اسمح بموقعك الدقيق لاستخدام الأقمار الصناعية. يبقى على هذا الهاتف.';

  @override
  String get satellitesOff => 'الموقع مُعطّل على هذا الهاتف. اضغط لتشغيله.';

  @override
  String get satellitesUnavailable =>
      'لا يستطيع هذا الهاتف استقبال الأقمار الصناعية. يُستخدم المكان الذي اخترته.';

  @override
  String get memorize => 'الحفظ';

  @override
  String get memorizeIntro =>
      'احفظ آيات قليلة، ويعيدها إليك Ascend قبل أن تنساها.';

  @override
  String get memorizeTeacher =>
      'لا يستطيع Ascend سماعك، فتعلّم النطق على يد معلّم.';

  @override
  String get memorizeChoose => 'اختر ما تحفظه';

  @override
  String get memorizeNone => 'ابدأ بسورة قصيرة';

  @override
  String ofVerses(String count, String total) {
    return '$count من $total آية';
  }

  @override
  String get addVerses => 'إضافة آيات';

  @override
  String get someVerses => 'آيات';

  @override
  String get fromVerse => 'من الآية';

  @override
  String get toVerse => 'إلى الآية';

  @override
  String get knowAlready => 'أحفظها من قبل';

  @override
  String knowAlreadyHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تأتيك للمراجعة موزعةً على $count يومًا القادمة.',
      few: 'تأتيك للمراجعة موزعةً على $count أيام القادمة.',
    );
    return '$_temp0';
  }

  @override
  String get memorizeFromHere => 'ابدأ الحفظ من هنا';

  @override
  String get alreadyOnList => 'هذه الآيات في قائمتك من قبل.';

  @override
  String versesAdded(String place) {
    return 'أُضيفت $place إلى قائمتك';
  }

  @override
  String get stopReviewing => 'إيقاف المراجعة';

  @override
  String stopReviewingAsk(String place) {
    return 'إيقاف مراجعة $place؟ سيُحذف تقدّمها.';
  }

  @override
  String stoppedReviewing(String place) {
    return 'لم تعد $place ضمن المراجعة';
  }

  @override
  String get learnRead => 'اقرأ الآية مرات، وبصوت مسموع إن أمكن.';

  @override
  String get learnEveryOther => 'كلمة ظاهرة وكلمة مخفية. قل الآية كاملة.';

  @override
  String get learnFirstWord => 'تظهر الكلمة الأولى وحدها.';

  @override
  String get learnMemory => 'والآن من حفظك.';

  @override
  String get learnJoined => 'والآن مع الآية التي قبلها.';

  @override
  String get nextStep => 'التالي';

  @override
  String get again => 'إعادة';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get sayThenUncover => 'قل الآية، ثم أظهرها.';

  @override
  String get showNextWord => 'إظهار الكلمة التالية';

  @override
  String get showVerse => 'إظهار الآية';

  @override
  String get howDidItGo => 'كيف كان حفظك؟';

  @override
  String get neededHelp => 'احتجت إلى مساعدة';

  @override
  String get hesitated => 'تردّدت';

  @override
  String get knewIt => 'أتقنتها';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعود بعد $count يوم',
      many: 'تعود بعد $count يومًا',
      few: 'تعود بعد $count أيام',
      two: 'تعود بعد يومين',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'تعود غدًا';

  @override
  String verseOf(String count, String total) {
    return 'الآية $count من $total';
  }

  @override
  String get answersSaved => 'حُفظت إجاباتك حتى الآن.';

  @override
  String get coveredWord => 'كلمة مخفية';

  @override
  String coveredVerse(String verse) {
    return 'الآية $verse، مخفية';
  }

  @override
  String get doneForToday => 'تمّ ورد اليوم';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'راجعت $count آية',
      many: 'راجعت $count آية',
      few: 'راجعت $count آيات',
      two: 'راجعت آيتين',
      one: 'راجعت آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظت $count آية',
      many: 'حفظت $count آية',
      few: 'حفظت $count آيات',
      two: 'حفظت آيتين',
      one: 'حفظت آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'التالي: $place، بعد $count يوم',
      many: 'التالي: $place، بعد $count يومًا',
      few: 'التالي: $place، بعد $count أيام',
      two: 'التالي: $place، بعد يومين',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'التالي: $place، غدًا';
  }

  @override
  String surahFirm(String surah) {
    return 'أتقنت سورة $surah';
  }

  @override
  String get close => 'إغلاق';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مراجعة $count آية',
      many: 'مراجعة $count آية',
      few: 'مراجعة $count آيات',
      two: 'مراجعة آيتين',
      one: 'مراجعة آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظ $count آية جديدة',
      many: 'حفظ $count آية جديدة',
      few: 'حفظ $count آيات جديدة',
      two: 'حفظ آيتين جديدتين',
      one: 'حفظ آية جديدة',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue => 'لا مراجعة اليوم. يمكنك حفظ شيء جديد.';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'غدًا موعد $count آية.',
      many: 'غدًا موعد $count آية.',
      few: 'غدًا موعد $count آيات.',
      two: 'غدًا موعد آيتين.',
      one: 'غدًا موعد آية واحدة.',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نحو $count دقيقة',
      many: 'نحو $count دقيقة',
      few: 'نحو $count دقائق',
      two: 'نحو دقيقتين',
      one: 'نحو دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'لم تبدأ';

  @override
  String get hifzLearning => 'قيد الحفظ';

  @override
  String get hifzNeedsReview => 'تحتاج إلى مراجعة';

  @override
  String get hifzFirm => 'متقنة';

  @override
  String get hifzFirmMeaning => 'متقنة: ثبتت كل آياتها عندك أسبوعين.';

  @override
  String get timePerDay => 'الوقت في اليوم';

  @override
  String get timePerDayHint =>
      'إذا ملأت المراجعة هذا الوقت انتظرت الآيات الجديدة.';

  @override
  String reviewEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مراجعة كل شيء مرة كل $count يومًا على الأقل',
      few: 'مراجعة كل شيء مرة كل $count أيام على الأقل',
    );
    return '$_temp0';
  }

  @override
  String get helpedBefore =>
      'احتجت من قبل إلى مساعدة في الكلمات التي تحتها خط.';

  @override
  String get hadithAscend =>
      'يُقال لصاحب القرآن: اقرأ وارتقِ، ورتّل كما كنت ترتّل في الدنيا.';

  @override
  String get hadithAscendSource => 'الترمذي، برقم 2914';

  @override
  String get hadithConstant => 'أحبّ الأعمال أدومها إلى الله وإن قلّ.';

  @override
  String get hadithConstantSource => 'البخاري، برقم 6464';

  @override
  String get hadithKeepGoing =>
      'تعاهدوا القرآن، فوالذي نفسي بيده لهو أشدّ تفصّيًا من الإبل في عُقُلها.';

  @override
  String get hadithKeepGoingSource => 'البخاري، برقم 5033';

  @override
  String get zad => 'زاد';

  @override
  String get zadLine => 'ما تقرؤه وتحفظه وتذكر الله به';

  @override
  String get zadMeaning =>
      'الزاد ما يتزوّد به المسافر. وفي سورة البقرة (197) أن خير الزاد التقوى.';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قراءة $count آية',
      many: 'قراءة $count آية',
      few: 'قراءة $count آيات',
      two: 'قراءة آيتين',
      one: 'قراءة آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'جولة ذكر أو أذكارك';

  @override
  String get carryOn => 'تابع من حيث توقفت.';

  @override
  String progressOf(String count, String total) {
    return '$count من $total';
  }

  @override
  String get yourSurahs => 'سورك الـ114';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آيات مقروءة',
      two: 'آيتان مقروءتان',
      one: 'آية مقروءة',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آيات محفوظة',
      two: 'آيتان محفوظتان',
      one: 'آية محفوظة',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'آخر 5 أسابيع';

  @override
  String get restDayHint => 'يوم فائت واحد في الأسبوع لا يقطع أيامك المتتالية.';

  @override
  String get showZad => 'إظهار زاد';

  @override
  String get zadHidden => 'مخفي في كل مكان، ويبقى تقدّمك محفوظًا.';

  @override
  String get dhikrThird => 'الذكر خطوة ثالثة';

  @override
  String stepsDoneToday(String done, String total) {
    return 'أُنجزت $done من $total خطوات اليوم';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah، $state، $verses';
  }

  @override
  String get showOnHome => 'الإظهار في الشاشة الرئيسية';

  @override
  String get showOnHomeHint => 'يختفي السطر حين يتمّ ورد اليوم.';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get pauseHint => 'تنتظر المراجعة ولا يصل تذكير، وتبقى أيامك.';

  @override
  String get pauseOpen => 'حتى أتابع بنفسي';

  @override
  String get pauseUntilDate => 'حتى تاريخ';

  @override
  String get paused => 'متوقف مؤقتًا. وتبقى أيامك كما هي.';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مرحبًا بعودتك. نبدأ اليوم بـ$count آية.',
      many: 'مرحبًا بعودتك. نبدأ اليوم بـ$count آية.',
      few: 'مرحبًا بعودتك. نبدأ اليوم بـ$count آيات.',
      two: 'مرحبًا بعودتك. نبدأ اليوم بآيتين.',
      one: 'مرحبًا بعودتك. نبدأ اليوم بآية واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'إذا مرض العبد أو سافر، كُتب له مثل ما كان يعمل مقيمًا صحيحًا.';

  @override
  String get hadithAwaySource => 'البخاري، برقم 2996';

  @override
  String get remindMe => 'ذكّرني';

  @override
  String get remindAfterPrayer => 'بعد صلاة';

  @override
  String get remindAtTime => 'في وقت محدد';

  @override
  String get remindOnce => 'مرة في اليوم على الأكثر، ولا يصل إن أتممت وردك.';

  @override
  String get remindQuiet => 'هذا الوقت ضمن ساعات الهدوء، فلن يصلك التذكير.';

  @override
  String dueForReview(String place) {
    return 'حان موعد مراجعة $place';
  }

  @override
  String readyToLearn(String place) {
    return '$place جاهزة للحفظ';
  }

  @override
  String get narrated => 'وارد في السنة';

  @override
  String get yourOwnGoal => 'هدف من اختيارك';

  @override
  String get challengeKahf => 'عشر آيات من الكهف';

  @override
  String get challengeKahfTask => 'احفظ العشر الأولى.';

  @override
  String get challengeBaqara => 'خواتيم البقرة';

  @override
  String get challengeBaqaraTask => 'احفظ الآيتين الأخيرتين.';

  @override
  String get challengeMulk => 'الملك';

  @override
  String get challengeMulkTask => 'احفظ آياتها الثلاثين، آية كل يوم.';

  @override
  String get challengeJuzAmma => 'جزء عمّ';

  @override
  String get challengeJuzAmmaTask => 'احفظ سوره الـ37 على مهل.';

  @override
  String get challengeMonth => 'القرآن في شهر';

  @override
  String get challengeMonthTask => 'نحو 20 صفحة في اليوم.';

  @override
  String get challengeRamadan => 'القرآن في رمضان';

  @override
  String get challengeRamadanTask => 'اختمه في هذا الشهر.';

  @override
  String get challengeSteady => 'قليل دائم';

  @override
  String get challengeSteadyTask => 'خطوة واحدة في 30 يومًا.';

  @override
  String get challengeFirm => 'تثبيت';

  @override
  String get challengeFirmTask => 'راجع كل ما يحتاج إلى مراجعة.';

  @override
  String get challengeMornings => 'أسبوع أذكار الصباح';

  @override
  String get challengeMorningsTask => 'أذكار الصباح في 7 أيام.';

  @override
  String get challengeLengthHint => 'عدد الأيام اقتراح يمكنك تغييره.';

  @override
  String get stopChallenge => 'إنهاء التحدي';

  @override
  String challengeProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String get challengeOver => 'انتهت الأيام وبقي ما أنجزته. هل تتابع؟';

  @override
  String get carryOnButton => 'متابعة';

  @override
  String get finishHere => 'الاكتفاء بهذا';

  @override
  String challengeComplete(String name) {
    return 'اكتمل التحدي: $name';
  }

  @override
  String get inviteToChallenge => 'ادعُ أحدًا إلى هذا التحدي';

  @override
  String inviteMessage(String name, String link) {
    return '$name، في Ascend: $link';
  }

  @override
  String get inviteHint => 'لا يحمل الرابط إلا اسم التحدي.';

  @override
  String get unknownChallenge =>
      'هذا التحدي غير موجود في نسختك من Ascend. قد يفيد التحديث.';

  @override
  String get milestones => 'محطات';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سورة محفوظة',
      many: '$count سورة محفوظة',
      few: '$count سور محفوظة',
      two: 'سورتان محفوظتان',
      one: 'أول سورة محفوظة',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'حفظ جزء عمّ';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظ $count جزء',
      many: 'حفظ $count جزءًا',
      few: 'حفظ $count أجزاء',
      two: 'حفظ جزأين',
      one: 'حفظ جزء واحد',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'حفظ القرآن كاملًا';

  @override
  String get milestoneTeacher => 'اعرضه على شيخ يجيزك.';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ختمت القرآن $count مرة',
      many: 'ختمت القرآن $count مرة',
      few: 'ختمت القرآن $count مرات',
      two: 'ختمت القرآن مرتين',
      one: 'ختمت القرآن',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'تأتي المحطة الأولى مع أول سورة.';

  @override
  String get hadithLastTwo =>
      'من قرأ بالآيتين من آخر سورة البقرة في ليلة كفتاه.';

  @override
  String get hadithLastTwoSource => 'البخاري، برقم 5009، ومسلم، برقم 807';

  @override
  String get hadithKahf => 'من حفظ عشر آيات من أول سورة الكهف عُصم من الدجال.';

  @override
  String get hadithKahfSource => 'مسلم، برقم 809';

  @override
  String get hadithMulk =>
      'إن سورة من القرآن ثلاثون آية شفعت لرجل حتى غُفر له، وهي تبارك الذي بيده الملك.';

  @override
  String get hadithMulkSource => 'الترمذي، برقم 2891';

  @override
  String get hadithMonth =>
      'أمر النبي ﷺ عبد الله بن عمرو أن يقرأ القرآن في شهر، فلما قال إنه يجد قوة قال: في سبع، ولا تزد على ذلك.';

  @override
  String get hadithMonthSource => 'البخاري، برقم 5054';

  @override
  String get hadithRamadan =>
      'كان جبريل يلقى النبي ﷺ في كل ليلة من رمضان فيدارسه القرآن.';

  @override
  String get hadithRamadanSource => 'البخاري، برقم 1902، ومسلم، برقم 2308';

  @override
  String get challengeLength => 'المدة';

  @override
  String get challengeRamadanLater => 'يمكن بدؤه في رمضان.';

  @override
  String get challengeNothingToReview => 'لا شيء يحتاج إلى مراجعة الآن.';

  @override
  String get editAlarm => 'تعديل المنبّه';

  @override
  String get wakeForFajr => 'أتريد الاستيقاظ للفجر؟';

  @override
  String get wakeForFajrReason =>
      'يرنّ المنبّه حتى توقفه. أما الأجراس في الشاشة الرئيسية فترسل إشعارًا فقط.';

  @override
  String get wakeForFajrHint => 'يمكنك تغييره لاحقًا في «المنبّهات».';

  @override
  String get countAnywhere => 'اضغط في أي مكان للعدّ.';

  @override
  String get done => 'تم';

  @override
  String get showNames => 'عرض الأسماء';

  @override
  String get showStars => 'عرض النجوم';

  @override
  String get on => 'مفعّل';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ذكر',
      many: '$count ذكرًا',
      few: '$count أذكار',
      two: 'ذكران',
      one: 'ذكر واحد',
      zero: 'لا أذكار',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'عند الوقت';

  @override
  String get more => 'المزيد';

  @override
  String get chooseDays => 'اختر الأيام';

  @override
  String get wholeMonth => 'الشهر كله';

  @override
  String get firstTenDays => 'العشر الأوائل';

  @override
  String get lastTenDays => 'العشر الأواخر';

  @override
  String firstTenDaysOf(String month) {
    return '$month: العشر الأوائل';
  }

  @override
  String lastTenDaysOf(String month) {
    return '$month: العشر الأواخر';
  }

  @override
  String get arrangeHome => 'ترتيب الشاشة الرئيسية';

  @override
  String get arrangeHomeHint =>
      'اضغط مطولًا على بطاقة في الشاشة الرئيسية لنقلها إلى مكان آخر.';

  @override
  String hideCard(String name) {
    return 'إخفاء $name';
  }

  @override
  String get halfWidth => 'نصف العرض';

  @override
  String get fullWidth => 'العرض الكامل';

  @override
  String get hiddenCards => 'البطاقات المخفية';
}

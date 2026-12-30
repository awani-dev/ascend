// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'Prayers';

  @override
  String get navQuran => 'Quran';

  @override
  String get navAthkar => 'Athkar';

  @override
  String get navAlarms => 'Alarms';

  @override
  String get navSettings => 'Settings';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get jumuah => 'Jumu’ah';

  @override
  String get midnight => 'Midnight';

  @override
  String get lastThird => 'Last third of the night';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'Next:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer in $duration, at $time';
  }

  @override
  String atTimeOf(String name) {
    return 'At $name';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$offset before $name';
  }

  @override
  String afterTime(String offset, String name) {
    return '$offset after $name';
  }

  @override
  String prayerNow(String prayer) {
    return 'It is time for $prayer';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year AH';
  }

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi al-Thani';

  @override
  String get hijriMonth5 => 'Jumada al-Ula';

  @override
  String get hijriMonth6 => 'Jumada al-Akhirah';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Shaban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Dhu al-Qadah';

  @override
  String get hijriMonth12 => 'Dhu al-Hijjah';

  @override
  String get eventNewYear => 'Islamic New Year';

  @override
  String get eventAshura => 'Day of Ashura';

  @override
  String get eventRamadan => 'Start of Ramadan';

  @override
  String get eventArafah => 'Day of Arafah';

  @override
  String get eventEidFitr => 'Eid al-Fitr';

  @override
  String get eventEidAdha => 'Eid al-Adha';

  @override
  String get eventWhiteDay => 'White Day';

  @override
  String get today => 'Today';

  @override
  String get day => 'Day';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get monthTable => 'See the whole month';

  @override
  String get wholeDay => 'See the whole day';

  @override
  String get onlyPrayers => 'Only the prayers';

  @override
  String get otherTimesHint =>
      'Sunrise, Duha, midnight and the last third of the night, on the page of the whole day.';

  @override
  String get allTimesInSky => 'All times in the sky';

  @override
  String get allTimesInSkyHint =>
      'Sunrise, Duha, midnight and the last third on the sun’s path at the top of home.';

  @override
  String get remindersStay => 'Their reminders still arrive';

  @override
  String get doneToday => 'Done today';

  @override
  String get calendar => 'Calendar';

  @override
  String get chooseLocation => 'Choose location';

  @override
  String get locationNeeded => 'Choose your location to see prayer times.';

  @override
  String get timesUnavailable =>
      'Prayer times cannot be calculated for this day here.';

  @override
  String untilTime(String time) {
    return 'Until $time';
  }

  @override
  String iqamaAt(String time) {
    return 'Iqama $time';
  }

  @override
  String movedTo(String place) {
    return 'You seem to be in $place.';
  }

  @override
  String get update => 'Use this place';

  @override
  String get qibla => 'Qibla';

  @override
  String degreesFromNorth(int degrees) {
    return '$degrees° from north';
  }

  @override
  String get noCompass =>
      'This phone has no compass reading. Use the angle from north.';

  @override
  String get facingQibla => 'You are facing the Qibla.';

  @override
  String get compassHint =>
      'Hold the phone flat and away from metal and magnets.';

  @override
  String get newAlarm => 'New alarm';

  @override
  String get noAlarms =>
      'Set an alarm around a prayer, such as 30 minutes before Fajr. It moves with the prayer time each day.';

  @override
  String get alarmDeleted => 'Alarm deleted';

  @override
  String get undo => 'Undo';

  @override
  String get once => 'Once';

  @override
  String get everyDay => 'Every day';

  @override
  String get ringsOnce => 'No days chosen, so it rings once.';

  @override
  String nextRings(String date, String time) {
    return 'Next rings: $date, $time';
  }

  @override
  String get noNextRing => 'Choose your location to see when this rings.';

  @override
  String get anchor => 'When';

  @override
  String get before => 'Before';

  @override
  String get after => 'After';

  @override
  String get offset => 'How long';

  @override
  String get repeat => 'Repeat';

  @override
  String get label => 'Name';

  @override
  String get vibrate => 'Vibrate';

  @override
  String get snooze => 'Snooze';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get stop => 'Stop';

  @override
  String get snoozeLength => 'Snooze length';

  @override
  String get snoozeLimit => 'Snoozes allowed';

  @override
  String get challenge => 'Challenge';

  @override
  String get challengeNone => 'Tap a button';

  @override
  String get challengeShake => 'Shake the phone';

  @override
  String get challengeMath => 'Solve a sum';

  @override
  String get challengeAndroidOnly =>
      'iPhone alarms always show the system\'s own stop button, so this applies on Android only.';

  @override
  String get shakeToDismiss => 'Shake the phone to dismiss';

  @override
  String get solveToDismiss => 'Solve this to dismiss';

  @override
  String get missedAlarm => 'Missed alarm';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get choose => 'Use this sound';

  @override
  String get sound => 'Sound';

  @override
  String get soundChime => 'Chime';

  @override
  String get soundSoft => 'Soft';

  @override
  String get soundDawn => 'Dawn';

  @override
  String get pickAudio => 'Add audio from this device';

  @override
  String get iosSoundLimit =>
      'iPhone plays notification sounds of 30 seconds or less.';

  @override
  String increase(String label) {
    return 'Increase $label';
  }

  @override
  String decrease(String label) {
    return 'Decrease $label';
  }

  @override
  String get morningAthkar => 'Morning athkar';

  @override
  String get eveningAthkar => 'Evening athkar';

  @override
  String get afterPrayerAthkar => 'After-prayer athkar';

  @override
  String get athkarReminderBody => 'Tap to open Ascend and read.';

  @override
  String get searchAthkar => 'Search athkar';

  @override
  String get allAthkar => 'All athkar';

  @override
  String get timeForThis => 'Now is the time for these';

  @override
  String get noResults => 'Nothing found';

  @override
  String get textSize => 'Text size';

  @override
  String get startAgain => 'Start again';

  @override
  String get progress => 'Progress';

  @override
  String get sessionDone => 'All done. May Allah accept it.';

  @override
  String get countRepetition => 'Count one repetition';

  @override
  String get searchQuran => 'Search surahs and verses';

  @override
  String get surahs => 'Surahs';

  @override
  String get juz => 'Juz';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get meccan => 'Meccan';

  @override
  String get medinan => 'Medinan';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'Juz $number';
  }

  @override
  String hizbNumber(int number) {
    return 'Hizb $number';
  }

  @override
  String pageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get noBookmarks => 'Tap a verse while reading to bookmark it.';

  @override
  String get addBookmark => 'Add bookmark';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get searchSettings => 'Search settings';

  @override
  String get location => 'Location';

  @override
  String get useGps => 'Use my location';

  @override
  String get locating => 'Finding your location…';

  @override
  String get searchCity => 'Search for a city';

  @override
  String get coordinates => 'Coordinates';

  @override
  String get enterCoordinates => 'Enter coordinates';

  @override
  String get useCoordinates => 'Use these coordinates';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get timeZone => 'Time zone';

  @override
  String get invalidCoordinates =>
      'Latitude must be between −90 and 90, and longitude between −180 and 180.';

  @override
  String get locationDenied =>
      'Location access is off for Ascend. Search for your city, or allow access in settings.';

  @override
  String get locationOff =>
      'Location is turned off on this phone. Turn it on, or search for your city.';

  @override
  String get locationFailed =>
      'Your location could not be found. Try outdoors, or search for your city.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get autoUpdateLocation => 'Update when I travel';

  @override
  String get autoUpdateLocationHint =>
      'When you open Ascend in another place, it asks first.';

  @override
  String get checkMethod =>
      'You changed country. Check the prayer time method in settings.';

  @override
  String get calculation => 'Prayer time method';

  @override
  String get method => 'Method';

  @override
  String get ownAngles => 'Own angles';

  @override
  String get ownAnglesHint =>
      'How far the sun is below the horizon. Your mosque can tell you its angles.';

  @override
  String get fajrAngle => 'Fajr angle';

  @override
  String get ishaAngle => 'Isha angle';

  @override
  String get madhab => 'Asr time';

  @override
  String get madhabShafi => 'Standard (Shafi, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafi (later)';

  @override
  String get highLatitude => 'Fajr and Isha on short nights';

  @override
  String get automatic => 'Automatic (recommended)';

  @override
  String get middleOfNight => 'Up to the middle of the night';

  @override
  String get seventhOfNight => 'Within the first and last seventh of the night';

  @override
  String get twilightAngle => 'By the angle of the method';

  @override
  String get useSuggested => 'Use the usual method for my country';

  @override
  String get adjustments => 'Adjust times (minutes)';

  @override
  String get iqama => 'Iqama';

  @override
  String get iqamaHint =>
      'Shows the iqama of your mosque below each prayer on home, counted from the adhan. It does not remind you.';

  @override
  String sermonAt(String time) {
    return 'Sermon $time';
  }

  @override
  String get hasJumuah => 'Jumu’ah on Fridays';

  @override
  String get hasJumuahHint =>
      'On Fridays, Jumu’ah takes the place of Dhuhr, with its own reminders. Turn it off if you pray Dhuhr at home.';

  @override
  String get sermonFixed => 'Sermon at a fixed time';

  @override
  String get dhuhrFixed => 'Iqama of Dhuhr at a fixed time';

  @override
  String get fixedTime => 'Fixed time';

  @override
  String get fixedTimeHint =>
      'Reminders before and after count from it. The one at prayer time still comes when Dhuhr begins.';

  @override
  String get dhuhrFixedHint =>
      'On days when Dhuhr begins later than this, it is not used.';

  @override
  String get off => 'Off';

  @override
  String get display => 'Language and display';

  @override
  String get language => 'Language';

  @override
  String get clockFormat => 'Time format';

  @override
  String get use12Hour => '12-hour clock (AM/PM)';

  @override
  String get use24Hour => '24-hour clock';

  @override
  String get arabicDigits => 'Arabic-Indic numerals';

  @override
  String get firstWeekday => 'First day of the week';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get pureBlack => 'Pure black';

  @override
  String get pureBlackHint =>
      'For dark mode. Can save battery on OLED screens.';

  @override
  String get dynamicColor => 'Wallpaper colors';

  @override
  String get dynamicColorHint =>
      'Takes the colors of your wallpaper instead of the accent color below.';

  @override
  String get accentColor => 'Accent color';

  @override
  String get notifications => 'Notifications';

  @override
  String get allowReminders => 'Reminders';

  @override
  String get persistentNotification => 'Countdown notification';

  @override
  String get persistentAndroidHint =>
      'A quiet notification that stays in place with the next prayer. If you swipe it away, it comes back while this is on.';

  @override
  String get persistentIosHint =>
      'iPhone does not allow a permanent notification. Ascend uses a Live Activity instead. iOS ends it after about 8 hours, and it returns when you open Ascend. Lock Screen and Home Screen widgets always stay current.';

  @override
  String get showPersistent => 'Show the next prayer';

  @override
  String get showLiveActivity => 'Show a Live Activity';

  @override
  String get showAllPrayers => 'List all prayers when expanded';

  @override
  String get showOnLockScreen => 'Show on lock screen';

  @override
  String get reminders => 'Reminders';

  @override
  String get defaultForAll => 'All prayers';

  @override
  String usesRuleOf(String name) {
    return 'Same as “$name”';
  }

  @override
  String useRuleOf(String name) {
    return 'Use the settings of “$name”';
  }

  @override
  String get enabled => 'Remind me';

  @override
  String get atTime => 'At prayer time';

  @override
  String get delivery => 'How it alerts';

  @override
  String get deliverySilent => 'Silent';

  @override
  String get deliveryStandard => 'Sound';

  @override
  String get deliveryAdhan => 'Full adhan';

  @override
  String get adhanPlaceholderHint =>
      'Choose your recording under Sound. Until then a short tone plays.';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietHoursHint =>
      'Reminders in these hours arrive without sound or vibration, Fajr too if it falls in them. Alarms still ring.';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get silenceAdhan => 'Silence the adhan';

  @override
  String get silenceAdhanHint =>
      'Your recording does not play. The reminder arrives without a sound.';

  @override
  String get alarmDefaultsHint => 'New alarms start with these.';

  @override
  String get volumeRamp => 'Start quietly';

  @override
  String get morningEnds => 'Morning ends at';

  @override
  String get eveningStarts => 'Evening starts at';

  @override
  String get eveningEnds => 'Evening ends at';

  @override
  String get counter => 'Counter';

  @override
  String get haptics => 'Vibrate while counting';

  @override
  String get dailyReset => 'Start again each day';

  @override
  String get dailyResetHint =>
      'The counts of all athkar clear at Fajr. Those after prayer clear at each prayer.';

  @override
  String get font => 'Font';

  @override
  String get keepAwake => 'Keep the screen on while reading';

  @override
  String get hijriCalendar => 'Hijri calendar';

  @override
  String get maghribRule =>
      'The Hijri day begins at Maghrib, so the date changes then.';

  @override
  String get calendarSystem => 'Calendar';

  @override
  String get ummAlQura => 'Umm al-Qura (Saudi Arabia)';

  @override
  String get tabular => 'Fixed pattern';

  @override
  String get dayAdjustment => 'Adjust by days';

  @override
  String get dayAdjustmentHint =>
      'Use this if the month began on another day where you live. Ramadan, White Days and Hijri alarms move too.';

  @override
  String get reliability => 'Make sure alarms ring';

  @override
  String get reliabilityAndroid =>
      'Some phones hold reminders and alarms back to save power. Allow everything here so that they arrive on time.';

  @override
  String get reliabilityIos =>
      'iPhone keeps up to 64 upcoming notifications. Ascend refills them whenever you open it and when iOS allows a background refresh, so open the app every few days.';

  @override
  String get permissions => 'Permissions';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionNotificationsWhy =>
      'Without this, no reminder, countdown or alarm screen can appear.';

  @override
  String get permissionExact => 'Exact alarms';

  @override
  String get permissionExactWhy =>
      'Without this, reminders and alarms can come late.';

  @override
  String get permissionFullScreen => 'Full-screen alarms';

  @override
  String get permissionFullScreenWhy =>
      'Shows a ringing alarm over the lock screen.';

  @override
  String get permissionSystemAlarms => 'System alarms';

  @override
  String get permissionSystemAlarmsWhy =>
      'On iOS 26 and later, alarms ring even in silent mode. Earlier versions send repeated alerts instead.';

  @override
  String get battery => 'Unrestricted battery';

  @override
  String get batteryWhy =>
      'Stops the phone from delaying reminders to save power.';

  @override
  String get backgroundRefresh => 'Background refresh';

  @override
  String get backgroundRefreshWhy => 'Lets iOS refill upcoming reminders.';

  @override
  String makerSettings(String maker) {
    return '$maker background settings';
  }

  @override
  String get makerSettingsWhy =>
      'This phone may stop background apps. Allow Ascend to start by itself.';

  @override
  String get allow => 'Allow';

  @override
  String get allowed => 'Allowed';

  @override
  String get open => 'Open';

  @override
  String get rescheduleNow => 'Set everything again';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders reminders and $alarms alarms are set';
  }

  @override
  String get diagnostics => 'Coming up';

  @override
  String scheduledCount(int count) {
    return '$count set on this phone';
  }

  @override
  String get fastingToday => 'Fasting today?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get fasting => 'Fasting';

  @override
  String get changeAnswer => 'Change answer';

  @override
  String get northShort => 'N';

  @override
  String get preview => 'Preview';

  @override
  String get notificationTextHint =>
      'Text in notifications follows the font size in your phone\'s display settings.';

  @override
  String get notificationIcon => 'Notification icon';

  @override
  String get iconMoon => 'Tonight\'s moon';

  @override
  String get iconPrayer => 'Next prayer';

  @override
  String get iconSymbol => 'Ascend symbol';

  @override
  String get appIcon => 'App icon';

  @override
  String get iconGraphite => 'Graphite';

  @override
  String get iconCobalt => 'Cobalt';

  @override
  String get iconNavy => 'Navy';

  @override
  String get iconWhite => 'White';

  @override
  String get iconBlack => 'Black';

  @override
  String get iconEmerald => 'Emerald';

  @override
  String get iconDome => 'Dome';

  @override
  String get iconCrescent => 'Crescent';

  @override
  String get iconGateway => 'Gateway';

  @override
  String get iconStar => 'Star';

  @override
  String get appIconHint =>
      'The new icon appears shortly after you leave the app.';

  @override
  String get notificationColor => 'Notification color';

  @override
  String get iftarCountdown => 'Iftar countdown';

  @override
  String get iftarCountdownHint =>
      'On days you are fasting, from Fajr to Maghrib.';

  @override
  String get showMoon => 'Moon beside the date';

  @override
  String get reminderLook => 'What reminders show';

  @override
  String get reminderCountdownHint =>
      'On reminders in advance, the time left until the prayer.';

  @override
  String get popUp => 'Pop up on screen';

  @override
  String get popUpHint =>
      'When off, reminders go straight to the notification panel. The full adhan and alarms always pop up, so you can stop them.';

  @override
  String get removeAfter => 'Remove after';

  @override
  String get keepUntilDismissed => 'Until dismissed';

  @override
  String get colorAmber => 'Amber';

  @override
  String get colorNeutral => 'Neutral';

  @override
  String get tryNotification => 'Try a notification';

  @override
  String get notificationsBlocked =>
      'Notifications are off for Ascend. Turn them on in your phone\'s settings.';

  @override
  String get phoneNotificationSettings => 'Phone notification settings';

  @override
  String get phoneNotificationSettingsHint =>
      'Your phone can also silence or hide each kind of notification.';

  @override
  String get shownDetails => 'What the widgets show';

  @override
  String get showHijriDate => 'Hijri date';

  @override
  String get showCity => 'City';

  @override
  String get showSunrise => 'Include sunrise in the list';

  @override
  String get showCountdown => 'Time left';

  @override
  String get showPrayerList => 'All prayer times';

  @override
  String get showPrayerListHint => 'Needs a wide widget, about 4 columns.';

  @override
  String get homeWidget => 'Home screen widget';

  @override
  String get addWidget => 'Add to home screen';

  @override
  String get addWidgetFailed =>
      'Your home screen cannot add it from here. Long-press the home screen and choose Widgets.';

  @override
  String get background => 'Background';

  @override
  String get opacity => 'Background opacity';

  @override
  String get askOnHome => 'Ask if I am fasting';

  @override
  String get askOnHomeHint =>
      'On days outside your plan, home asks you. After a yes it counts down to iftar.';

  @override
  String get fastingRemindersHint =>
      'They arrive on the days of your plan. The iftar reminders also arrive when you say on home that you are fasting.';

  @override
  String get suhoorReminder => 'Before suhoor ends';

  @override
  String get iftarReminder => 'Before iftar';

  @override
  String get iftarNowReminder => 'At iftar';

  @override
  String get fastingDays => 'Fasting plan';

  @override
  String get fastingDaysHint =>
      'On these days Ascend counts you as fasting, until you say no on the home screen. Eid and the days of Tashriq are never included.';

  @override
  String get fastMondayThursday => 'Mondays and Thursdays';

  @override
  String get fastWhiteDays => 'White Days';

  @override
  String get suhoor => 'Suhoor';

  @override
  String get iftar => 'Iftar';

  @override
  String suhoorEndsIn(String time) {
    return 'Suhoor ends in $time';
  }

  @override
  String iftarIn(String time) {
    return 'Iftar in $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'Day ends in $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'Night ends in $time';
  }

  @override
  String get breakFast => 'Time to break your fast';

  @override
  String get remindersOff =>
      'Reminders are off in the notification settings, so these will not arrive.';

  @override
  String get fastCompleted => 'Fast completed';

  @override
  String get notFasting => 'Not fasting';

  @override
  String get nextHolidays => 'Next holidays';

  @override
  String get holidaysHint =>
      'Dates are calculated. Local moon sighting may move them by a day or two.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'Countdown moves to the next prayer';

  @override
  String get nothingScheduled => 'Nothing is set.';

  @override
  String get data => 'Your data';

  @override
  String get exportSettings => 'Back up';

  @override
  String get exportHint =>
      'Saves everything of yours in one file: settings, location, alarms, fasting plan, bookmarks, reading progress, counts, the sounds you added and the app icon.';

  @override
  String get exported => 'Backup saved';

  @override
  String get importSettings => 'Restore a backup';

  @override
  String get imported => 'Backup restored';

  @override
  String get importFailed =>
      'This file cannot be restored. Choose one made with Back up. If it comes from a newer Ascend, update first.';

  @override
  String get resetSettings => 'Reset settings';

  @override
  String get resetHint =>
      'Clears your fasting plan, time corrections, reminders and all other settings. Location, language, alarms and bookmarks stay.';

  @override
  String get about => 'About';

  @override
  String get support => 'Support development';

  @override
  String get supportHint => 'Voluntary contribution · opens patreon.com';

  @override
  String get supportMission =>
      'Ascend is free for everyone, without ads and without an account. If it helps you, you can help pay for its development.';

  @override
  String get supportFree =>
      'All features are free. A contribution is voluntary and unlocks nothing in the app.';

  @override
  String get openPatreon => 'Open Patreon';

  @override
  String get supportThanks => 'Glad this helped today';

  @override
  String get supportAsk =>
      'Ascend is free for everyone. If you like, you can help keep it that way.';

  @override
  String get maybeLater => 'Maybe later';

  @override
  String get supportLater =>
      'We will not ask again. You can always find it in the settings.';

  @override
  String get version => 'Version';

  @override
  String get licenses => 'Licenses';

  @override
  String get credits => 'Credits';

  @override
  String get offlinePromise =>
      'Ascend works entirely on your phone. It never connects to the internet.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyHint => 'In English · opens in the browser';

  @override
  String get welcome => 'Welcome to Ascend';

  @override
  String get whereAreYou => 'Where are you?';

  @override
  String get locationReason =>
      'Prayer times depend on your position. It stays on this phone.';

  @override
  String get howCalculated => 'How are times calculated?';

  @override
  String get methodReason =>
      'This is the usual method for your region. Compare it with your mosque and change it if needed.';

  @override
  String get stayOnTime => 'Stay on time';

  @override
  String get permissionsReason =>
      'Allow these so reminders and alarms are never late. You can change them later in settings.';

  @override
  String get back => 'Back';

  @override
  String get start => 'Start';

  @override
  String get channelReminders => 'Reminders';

  @override
  String get channelSilent => 'Silent reminders';

  @override
  String get channelAdhan => 'Full adhan';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatInterval => 'Every few days';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatDates => 'Chosen dates';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'How often';

  @override
  String get startingOn => 'Starting';

  @override
  String monthlyOn(String days) {
    return 'Each month: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'Each Hijri month: $days';
  }

  @override
  String get hijriMonths => 'Use Hijri months';

  @override
  String get monthDayHint => 'Months without a chosen day are skipped.';

  @override
  String get addDate => 'Add a date';

  @override
  String get removeDate => 'Remove this date';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dates',
      one: '1 date',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'Different time for each day';

  @override
  String get noUpcoming => 'No upcoming day. Choose at least one.';

  @override
  String get clockTime => 'Clock time';

  @override
  String get ringAt => 'Rings at';

  @override
  String get duha => 'Duha';

  @override
  String get fajrEnded => 'The time of Fajr has ended';

  @override
  String get otherTimes => 'Other times';

  @override
  String get duhaHint =>
      'Duha begins about 15 minutes after sunrise and ends about 10 minutes before the sun passes its highest point.';

  @override
  String get monochrome => 'Monochrome';

  @override
  String get tasbeeh => 'Dhikr counter';

  @override
  String get tasbeehHint => 'Count dhikr, with its source';

  @override
  String get beforeSleep => 'Before sleep';

  @override
  String get goal => 'My goal';

  @override
  String get noGoal => 'No goal';

  @override
  String get noNarratedCount =>
      'No number is narrated for this, so any goal is your own choice.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds done',
      one: '1 round done',
      zero: 'No rounds yet',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'Today: $count';
  }

  @override
  String get undoCount => 'Undo one';

  @override
  String get moon => 'Moon';

  @override
  String get moonNew => 'New moon';

  @override
  String get moonWaxingCrescent => 'Waxing crescent';

  @override
  String get moonFirstQuarter => 'First quarter';

  @override
  String get moonWaxingGibbous => 'Waxing gibbous';

  @override
  String get moonFull => 'Full moon';

  @override
  String get moonWaningGibbous => 'Waning gibbous';

  @override
  String get moonLastQuarter => 'Last quarter';

  @override
  String get moonWaningCrescent => 'Waning crescent';

  @override
  String moonLit(String percent) {
    return '$percent lit';
  }

  @override
  String get nextPhases => 'Next phases';

  @override
  String get moonHint =>
      'Calculated for your time zone. A Hijri month starts with the new crescent, a day or more after the new moon, so the dates differ a little.';

  @override
  String get chooseDhikr => 'Choose another dhikr';

  @override
  String get hapticStrength => 'Vibration strength';

  @override
  String get hapticMilestones => 'Only at key counts';

  @override
  String get hapticMilestonesHint =>
      'Vibrates when a phrase or a round is finished, not on each count.';

  @override
  String get hapticHint => 'In silent mode there is no vibration.';

  @override
  String get hapticUnsupported => 'This device cannot vibrate.';

  @override
  String resetToDefault(String label) {
    return 'Reset $label to default';
  }

  @override
  String get motionAndProgress => 'Animation and progress';

  @override
  String get animationSpeed => 'Animation speed';

  @override
  String get progressThickness => 'Progress bar thickness';

  @override
  String get tapToTry => 'Tap the number to try it';

  @override
  String get alarmVolume => 'Alarm volume';

  @override
  String get adhanVolume => 'Volume of your own sounds';

  @override
  String get volumeHint => '100% is as loud as the alarm volume of your phone.';

  @override
  String get listen => 'Listen';

  @override
  String get custom => 'Custom';

  @override
  String numberRange(String min, String max) {
    return 'From $min to $max';
  }

  @override
  String get arabicFont => 'Arabic font';

  @override
  String get interfaceFont => 'App font';

  @override
  String get phoneFont => 'Phone font';

  @override
  String get defaultLabel => 'Default';

  @override
  String get fontSample => 'The best words are the remembrance of Allah.';

  @override
  String get interfaceFontHint =>
      'For menus, titles and translations. Fonts without Arabic letters use the phone’s font for Arabic.';

  @override
  String get quranFontHint =>
      'Only fonts with every sign of the Uthmani text are listed.';

  @override
  String get minutesUnit => 'minutes';

  @override
  String get hapticFollow => 'Follow the phone’s touch vibration';

  @override
  String get hapticFollowHint =>
      'When touch vibration is off in the phone’s settings, counting does not vibrate either.';

  @override
  String get deliveryVibrate => 'Vibrate only';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationBrief => 'Short';

  @override
  String get vibrationNormal => 'Normal';

  @override
  String get vibrationLong => 'Long';

  @override
  String get vibrationPulsing => 'Pulsing';

  @override
  String get dnd => 'Silence during prayer';

  @override
  String get dndSwitch => 'Silence the phone during prayer';

  @override
  String get dndHint =>
      'Turns on your phone’s Do Not Disturb for each prayer, then off again. If you turned it on yourself, it stays on.';

  @override
  String get dndPrayers => 'Prayers';

  @override
  String get dndStart => 'Starts after the adhan';

  @override
  String get dndLength => 'Lasts';

  @override
  String dndFromAdhan(String length) {
    return 'From the adhan, for $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return '$minutes after the adhan, for $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'From the iqama, for $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'From the sermon, for $length';
  }

  @override
  String get dndTarawih => 'Isha with Tarawih lasts';

  @override
  String get dndTarawihHint =>
      'In Ramadan only. Off: as long as on other days.';

  @override
  String get dndTimesHint =>
      'With an iqama time, it starts then. Tap a prayer to give it times of its own.';

  @override
  String get dndAllows => 'What still comes through';

  @override
  String get dndPriority => 'What my phone allows';

  @override
  String get dndAlarmsOnly => 'Alarms only';

  @override
  String get dndAllowsHint =>
      'Choose people and apps in the phone’s own Do Not Disturb settings. Ascend’s reminders stay quiet during this time.';

  @override
  String get permissionDnd => 'Do Not Disturb access';

  @override
  String get permissionDndWhy => 'Lets Ascend turn Do Not Disturb on and off.';

  @override
  String get dndTurnsOn => 'Do Not Disturb turns on';

  @override
  String get dndTurnsOff => 'Do Not Disturb turns off';

  @override
  String get readingLayout => 'Layout';

  @override
  String get layoutFlowing => 'Continuous text';

  @override
  String get pageColor => 'Page color';

  @override
  String get pageApp => 'Same as the app';

  @override
  String get pageSepia => 'Sepia';

  @override
  String get pageNight => 'Warm dark';

  @override
  String get goTo => 'Go to';

  @override
  String get page => 'Page';

  @override
  String get textAndPage => 'Text and page';

  @override
  String get copyVerse => 'Copy verse';

  @override
  String get copied => 'Copied';

  @override
  String get highLatitudeHint => 'Another choice for short nights may help.';

  @override
  String get openCalculation => 'Open the prayer time method';

  @override
  String hoursShort(int count) {
    return '$count h';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String secondsShort(int count) {
    return '$count s';
  }

  @override
  String get firstReading => 'My reading';

  @override
  String get readings => 'Readings';

  @override
  String get readingsHint =>
      'Opening the Quran from home keeps your place and counts towards your goal. Opening a surah, a bookmark or a search result changes nothing.';

  @override
  String get newReading => 'New reading';

  @override
  String get editReading => 'Edit reading';

  @override
  String get readingName => 'Name';

  @override
  String get readingNameHint => 'For example, Memorizing';

  @override
  String get startsAt => 'Starts at';

  @override
  String get lastVerseRead => 'Last verse read';

  @override
  String get surah => 'Surah';

  @override
  String get verse => 'Verse';

  @override
  String get deleteReading => 'Delete reading';

  @override
  String get deleteReadingHint =>
      'Its place and progress are deleted. Your goal and streak stay.';

  @override
  String yourPlace(String place) {
    return 'Your place: $place';
  }

  @override
  String get continueLabel => 'Continue';

  @override
  String get startReading => 'Start reading';

  @override
  String quartersOf(String juz) {
    return 'Quarters of $juz';
  }

  @override
  String get bookmarkRemoved => 'Bookmark removed';

  @override
  String get accuracyHigh => 'High accuracy';

  @override
  String get accuracyMedium => 'Medium accuracy';

  @override
  String get accuracyLow => 'Low accuracy';

  @override
  String get accuracyUnknown => 'This phone does not report its accuracy';

  @override
  String accuracyWithin(String degrees) {
    return 'Within about $degrees°';
  }

  @override
  String get calibrateHint =>
      'Move the phone in a figure of eight a few times until this improves.';

  @override
  String get magnetNearby =>
      'Something magnetic may be close. Move away from metal and speakers, and take off a magnetic case. Then move the phone in a figure of eight.';

  @override
  String get compassUnreliable => 'Do not rely on the compass yet.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'Rings in $duration';
  }

  @override
  String get vibrateOnlyHint =>
      'Reminders vibrate instead of playing a sound or the adhan. Alarms still ring.';

  @override
  String get layoutVerses => 'Verse list';

  @override
  String get layoutAyah => 'Verse by verse';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get dailyGoalHint =>
      'Verses you read after opening the Quran from home count, each once a day. Only you see this.';

  @override
  String versesToday(String count, String goal) {
    return '$count of $goal verses today';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Today’s goal is complete';

  @override
  String surahFinished(String surah) {
    return '$surah finished';
  }

  @override
  String get quranFinished => 'You finished the whole Quran';

  @override
  String get quranFinishedDetail => 'Your next reading starts now.';

  @override
  String get toYourRight => 'to your right';

  @override
  String get toYourLeft => 'to your left';

  @override
  String get backToTop => 'Back to top';

  @override
  String get returnToVerse => 'Return';

  @override
  String get gregorian => 'Gregorian';

  @override
  String get hijri => 'Hijri';

  @override
  String get monthTitle => 'Monthly times';

  @override
  String get downloadTimes => 'Download prayer times';

  @override
  String get ownPeriod => 'Other period';

  @override
  String get filePdf => 'PDF to print';

  @override
  String get fileCalendar => 'Calendar app';

  @override
  String get fileCalendarHint =>
      'Adds each prayer to your calendar as an entry. The entries do not change when you change your place or method here.';

  @override
  String get importHint =>
      'Replaces your settings, alarms, bookmarks and progress on this phone.';

  @override
  String get prayerTimes => 'Prayer times';

  @override
  String get saveAthkar => 'Save these athkar';

  @override
  String get saved => 'Saved';

  @override
  String get share => 'Share';

  @override
  String get asImage => 'Share or save as an image';

  @override
  String get imageSquare => 'Square';

  @override
  String get imagePortrait => 'Portrait';

  @override
  String get imageStory => 'Story';

  @override
  String get translation => 'Translation';

  @override
  String get translationHint =>
      'English, under the Arabic of the Quran, athkar and counters.';

  @override
  String get translationByTap => 'In continuous text, tap a verse to read it.';

  @override
  String get transliteration => 'Transliteration';

  @override
  String get reward => 'Reward';

  @override
  String get transliterationHint =>
      'The sound of the Arabic in Latin letters, for the counters and the athkar of the morning, the evening and after prayer.';

  @override
  String get belowArabic => 'Below the Arabic';

  @override
  String get sizeBelowArabic => 'Size below the Arabic';

  @override
  String get rewardHint => 'What the hadith promises, or a note on it.';

  @override
  String get meaningAndTafsir => 'Meaning and tafsir';

  @override
  String get textColor => 'Text color';

  @override
  String get alignLeft => 'Align left';

  @override
  String get alignCenter => 'Center';

  @override
  String get alignRight => 'Align right';

  @override
  String get fileFailed => 'That did not work. The phone may be full.';

  @override
  String get gradeSahih => 'Sahih (authentic)';

  @override
  String get gradeHasan => 'Hasan (good)';

  @override
  String get companionWords => 'Words of a Companion';

  @override
  String get openSource => 'Open the source in the browser';

  @override
  String get noBrowser => 'No app on this phone can open the link.';

  @override
  String get narratedIn => 'Where it is narrated';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get topicDaily => 'Daily life';

  @override
  String get topicFood => 'Food and fasting';

  @override
  String get topicHajj => 'Hajj and sacrifice';

  @override
  String get topicHardship => 'Worry and protection';

  @override
  String get topicIllness => 'Illness and death';

  @override
  String get topicPeople => 'People and gatherings';

  @override
  String get topicPraise => 'Forgiveness and praise';

  @override
  String get topicPrayer => 'Prayer and mosque';

  @override
  String get topicSleep => 'Sleep and waking';

  @override
  String get topicTravel => 'Travel';

  @override
  String get topicWeather => 'Weather and new moon';

  @override
  String get unsaveAthkar => 'Remove from saved';

  @override
  String untilNext(String prayer) {
    return 'until $prayer';
  }

  @override
  String get widgetNextHint =>
      'The next prayer, its time and how long is left.';

  @override
  String get widgetDay => 'Today’s prayers';

  @override
  String get widgetDayHint =>
      'All five prayer times, with the next one marked.';

  @override
  String get timesNeedUpdate => 'Times need an update';

  @override
  String get tapToOpen => 'Tap to open Ascend';

  @override
  String get chooseCity => 'Choose your city';

  @override
  String get deleteAlarm => 'Delete alarm';

  @override
  String get sortAlarms => 'Sort alarms';

  @override
  String get sortNextRing => 'Next to ring';

  @override
  String get sortTimeOfDay => 'Time of day';

  @override
  String get sortName => 'Name';

  @override
  String get sortAdded => 'Date added';

  @override
  String get soonestFirst => 'Soonest first';

  @override
  String get latestFirst => 'Latest first';

  @override
  String get earliestFirst => 'Earliest first';

  @override
  String get nameUp => 'A to Z';

  @override
  String get nameDown => 'Z to A';

  @override
  String get oldestFirst => 'Oldest first';

  @override
  String get newestFirst => 'Newest first';

  @override
  String get testAlarm => 'Test alarm';

  @override
  String get testAlarmHint =>
      'Rings once, just like your alarms, with the sound and choices above. Your own alarms stay as they are. Lock the phone to see the lock screen.';

  @override
  String get testDelay => 'Rings after';

  @override
  String get startTest => 'Start test';

  @override
  String get cancelTest => 'Cancel test';

  @override
  String get alarmProblems => 'What could stop an alarm';

  @override
  String get noAlarmProblems => 'Nothing found that would stop an alarm.';

  @override
  String get alarmVolumeLow => 'Alarm volume is at its lowest';

  @override
  String get alarmVolumeLowWhy =>
      'You may not hear an alarm. Raise it in the phone’s sound settings.';

  @override
  String get alarmsSilenced => 'Do Not Disturb holds alarms back';

  @override
  String get alarmsSilencedWhy =>
      'Alarms stay silent while it is on like this. Allow alarms in its settings.';

  @override
  String get alarmScreenBlocked => 'Alarm notifications are turned down';

  @override
  String get alarmScreenBlockedWhy =>
      'A ringing alarm may not appear over the lock screen.';

  @override
  String get sharedWithMorning => 'Also counts in your morning athkar.';

  @override
  String get compassName => 'Compass';

  @override
  String metersShort(String number) {
    return '$number m';
  }

  @override
  String kilometersShort(String number) {
    return '$number km';
  }

  @override
  String get qiblaTooClose =>
      'Too close to the Kaaba to tell the direction from this.';

  @override
  String fastNext(String date) {
    return 'Next fast: $date';
  }

  @override
  String get fastNone => 'No days planned';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String get fastDawud => 'Fast of Dawud';

  @override
  String get fastDawudHint => 'One day fasting, the next day not';

  @override
  String get fastWhiteDaysHint => '13, 14 and 15 of the Hijri month';

  @override
  String get fastShawwal => 'Six days of Shawwal';

  @override
  String get fastShawwalHint =>
      'Planned from the 2nd to the 7th. You can move them below.';

  @override
  String get fastAshura => 'Ashura and the day before';

  @override
  String get fastDayByDay => 'Day by day';

  @override
  String get fastDayByDayHint =>
      'Your plan is marked. Tap a day to add it or leave it out.';

  @override
  String get fastUndoDays => 'Undo changes to single days';

  @override
  String get fastFridayHint =>
      'A Friday is fasted with the day before or after it.';

  @override
  String get noFastingDay => 'No fasting on this day';

  @override
  String get fastBeforeRamadanHint =>
      'The last day or two before Ramadan are not fasted, except by someone who usually fasts that day.';

  @override
  String get fastEveryDayHint =>
      'Fasting every day is discouraged. The best fast is every other day.';

  @override
  String get fastArafahHint => 'For everyone who is not on Hajj';

  @override
  String get sunset => 'Sunset';

  @override
  String get sunHighest => 'Sun at its highest';

  @override
  String get afterFajrPrayer => 'After the Fajr prayer';

  @override
  String get afterAsrPrayer => 'After the Asr prayer';

  @override
  String get forbiddenTimes => 'Forbidden prayer times';

  @override
  String noVoluntaryUntil(String time) {
    return 'No voluntary prayers until $time';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return 'After $prayer: no voluntary prayers until $time';
  }

  @override
  String get forbiddenTimesHint =>
      'This is about voluntary prayers. Most scholars hold that a late obligatory prayer is still prayed then. They differ on prayers with a reason, such as greeting the mosque.';

  @override
  String get forbiddenMinutesHint =>
      'The minutes at sunrise, midday and sunset are estimates.';

  @override
  String get whichPrayersAllowed => 'Which prayers are allowed?';

  @override
  String get isAllowed => 'Allowed';

  @override
  String get isNotAllowed => 'Not allowed';

  @override
  String get notAtThreeTimes => 'Not at sunrise, midday and sunset';

  @override
  String get allFourSchools => 'All four schools';

  @override
  String get schoolsButHanafi => 'Maliki, Shafi’i and Hanbali schools';

  @override
  String get schoolHanafi => 'Hanafi school';

  @override
  String get schoolsButShafii => 'Hanafi, Maliki and Hanbali schools';

  @override
  String get shafiiAndOthers =>
      'Shafi’i school, and Ibn Taymiyya, Ibn al-Qayyim, Ibn Baz and Ibn Uthaymin';

  @override
  String get todaysAsr => 'Today’s Asr, even while the sun sets';

  @override
  String get todaysAsrNote =>
      'Whoever prays one rak’a of it before sunset has reached it. Do not put it off until then.';

  @override
  String get funeralAfterFajrAsr => 'The funeral prayer after Fajr and Asr';

  @override
  String get funeralNote => 'At sunrise, midday and sunset the schools differ.';

  @override
  String get missedPrayer => 'A missed obligatory prayer';

  @override
  String get missedPrayerNote =>
      'Whoever forgets a prayer prays it when they remember it.';

  @override
  String get prayerWithReason => 'A voluntary prayer with a reason';

  @override
  String get prayerWithReasonNote =>
      'Such as two rak’as on entering a mosque, or the eclipse prayer.';

  @override
  String get otherVoluntary => 'Any other voluntary prayer';

  @override
  String get otherVoluntaryNote => 'Pray it before or after these times.';

  @override
  String get forbiddenExceptions => 'Exceptions';

  @override
  String get middayMaliki =>
      'Midday is not a forbidden time in the Maliki school. In the Shafi’i school it is not one on Fridays.';

  @override
  String get meccaExceptions =>
      'In Mecca the Shafi’i school allows prayer at any time. The Hanbali school allows the two rak’as after circling the Kaaba.';

  @override
  String get whyForbidden => 'Why these times?';

  @override
  String get whyForbiddenText =>
      'When the sun rises and sets, people who worship it bow down to it. At midday Hell is stoked. So the Prophet ﷺ explained it.';

  @override
  String get forbiddenSummaryNote =>
      'A short summary of the Kuwaiti Encyclopedia of Fiqh (volume 7) and the fiqh encyclopedia of dorar.net. No scholar has reviewed this page. Follow your school, or ask someone with knowledge.';

  @override
  String exportedWithout(String names) {
    return 'Backup saved. Too large to include: $names';
  }

  @override
  String get month => 'Month';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint =>
      'Years when this month has no such day are skipped.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get settingsLostTitle => 'Some settings were damaged';

  @override
  String get settingsLostBody =>
      'They could not be read and are back to their defaults. Your alarms, bookmarks and reading progress were not touched. Please check your city and your reminders.';

  @override
  String get damagedAlarms =>
      'Some saved alarms are damaged and will not ring. Delete them and set them again.';

  @override
  String get deleteDamagedAlarms => 'Delete damaged alarms';

  @override
  String get alarmsNotLoaded =>
      'Your alarms could not be loaded. Close Ascend and open it again.';

  @override
  String get planFailed => 'Reminders and alarms could not be updated';

  @override
  String get planFailedHint =>
      'Those already set still ring. Tap to try again.';

  @override
  String get errorLog => 'Share error log';

  @override
  String get errorLogHint =>
      'Helps to find a problem. It stays on this phone until you share it.';

  @override
  String get startFailed => 'Ascend could not start';

  @override
  String get startFailedHint =>
      'Nothing was deleted. Try again, or restart your phone.';

  @override
  String get exportFailed => 'The backup could not be saved.';

  @override
  String get soundFailed =>
      'This file could not be added. Try another audio file.';

  @override
  String deleteSound(String name) {
    return 'Delete $name?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'Reminders and alarms that use it will play “$sound” instead.';
  }

  @override
  String get deleteLabel => 'Delete';

  @override
  String get remindersAreOff => 'Reminders are off';

  @override
  String get turnOn => 'Turn on';

  @override
  String get bellOneDay =>
      'For this day only. After it, your settings apply again.';

  @override
  String get restore => 'Restore';

  @override
  String backupFrom(String date) {
    return 'This backup is from $date.';
  }

  @override
  String get undoForDays => 'You can undo this here for 7 days.';

  @override
  String get resetConfirm =>
      'Your fasting plan, time corrections, iqama times, reminders, the look of the app and all other settings go back to their defaults. Your location, language, alarms, bookmarks, reading progress and counts stay.';

  @override
  String get undoReplace => 'Undo restore or reset';

  @override
  String backFrom(String date) {
    return 'Everything goes back to how it was on $date.';
  }

  @override
  String get undone => 'Everything is back as it was';

  @override
  String get backupPrivate =>
      'Anyone who has the file can read it, including your location.';

  @override
  String get notSaved => 'Changes not saved';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get notLoaded => 'This could not be loaded.';

  @override
  String get timeZoneUnknown => 'Choose a time zone from the list.';

  @override
  String get startAgainHint => 'All counts of these athkar are cleared.';

  @override
  String get wrongAnswer => 'Not right. Try again.';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorRed => 'Red';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorOlive => 'Olive';

  @override
  String get ownColor => 'Your own color';

  @override
  String get ownPicture => 'Your own picture';

  @override
  String get pictureFailed =>
      'This picture could not be opened. Try another one.';

  @override
  String get accentShades =>
      'Ascend takes its light and dark shades from it, so that text stays easy to read.';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorBrown => 'Brown';

  @override
  String compassOffBy(String degrees) {
    return 'Only approximate: it can be off by $degrees°.';
  }

  @override
  String get qiblaAhead => 'The Qibla is roughly ahead.';

  @override
  String searchLimited(String count) {
    return 'Only the first $count verses are shown. Add a word to find fewer.';
  }

  @override
  String get fastDaysUndone => 'Changes to single days were removed';

  @override
  String get settingsReset => 'Settings are back to their defaults';

  @override
  String get resetPage => 'Reset this page';

  @override
  String get pageReset => 'This page is back to its defaults';

  @override
  String get remindersOnHint => 'For prayers, athkar, fasting and other times.';

  @override
  String get remindersOffHint =>
      'No reminder arrives. Alarms still ring, and the countdown stays.';

  @override
  String offsetBefore(String offset) {
    return '$offset before';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset after';
  }

  @override
  String get silentHint => 'Arrives without sound or vibration.';

  @override
  String get soundHint =>
      'Stays quiet while your phone is on silent or Do Not Disturb.';

  @override
  String get adhanHint =>
      'Plays your whole recording at prayer time. You can stop it from the notification.';

  @override
  String get addAdhanHint =>
      'To hear the adhan, add your own recording under Sound.';

  @override
  String get ownSoundsHint =>
      'For the adhan and other sounds you added. 100% is as loud as your phone’s ringtone.';

  @override
  String get timeLeftHint => 'When off, only the time of the prayer shows.';

  @override
  String get expandHint => 'Swipe down on the notification to see them.';

  @override
  String get removeAfterHint =>
      'Reminders in advance also disappear when their time comes.';

  @override
  String changeTo(String mode) {
    return 'Change to $mode';
  }

  @override
  String get methodHint =>
      'Mostly changes Fajr and Isha. Choose the one your mosque uses.';

  @override
  String get madhabHint =>
      'The schools differ on when Asr begins. With Hanafi it is later.';

  @override
  String get shortNightsHint =>
      'Matters far from the equator, where it may not get fully dark in summer.';

  @override
  String get adjustmentsHint =>
      'For a mosque that is always a few minutes earlier or later. Reminders and alarms move too.';

  @override
  String get gpsHint => 'Your position stays on this phone.';

  @override
  String get travelOnHint =>
      'When you open Ascend in another place, the times follow by themselves.';

  @override
  String get travelNeedsGps => 'Works after you tap Use my location.';

  @override
  String zoneOf(String city) {
    return '$city time';
  }

  @override
  String get coordinatesHint =>
      'For places that are not in the list. South and west are negative.';

  @override
  String get alarmDefaultsShared =>
      'Volume and quiet start apply to all alarms.';

  @override
  String get volumeRampHint =>
      'The alarm gets louder over this time instead of starting at full volume.';

  @override
  String get challengeHint =>
      'Harder to do half asleep. Snoozing needs neither.';

  @override
  String get anchorHint => 'Moves with this time from day to day.';

  @override
  String get labelHint => 'Shown while it rings.';

  @override
  String get noSnoozeHint => 'The alarm has no snooze button.';

  @override
  String get snoozeLimitHint =>
      'An alarm that nobody stops for 10 minutes snoozes by itself, until these are used up.';

  @override
  String get hijriMonthsHint => 'Follows your Hijri calendar settings.';

  @override
  String get widgetLook => 'Appearance of both widgets';

  @override
  String opacityHint(String percent) {
    return 'At $percent your wallpaper shows through.';
  }

  @override
  String get morningEndsHint =>
      'Home offers the morning athkar from Fajr until then.';

  @override
  String get eveningHint =>
      'Home offers the evening athkar between these times.';

  @override
  String arrivesAfter(String prayer) {
    return 'Arrives after $prayer.';
  }

  @override
  String get tapOpensAthkar => 'A tap opens the athkar.';

  @override
  String get athkarSoundHint =>
      'Sound and vibration are those of “All prayers” in the notification settings.';

  @override
  String get dailyResetOffHint =>
      'Counts stay until you choose Start again. The dhikr counter still clears at Fajr.';

  @override
  String get counterSettings => 'Counter settings';

  @override
  String get keepAwakeHint => 'Uses more battery.';

  @override
  String get goToPageOrJuz => 'Go to a page or juz';

  @override
  String get languageHint => 'For the app, notifications and widgets.';

  @override
  String showsTime(String time) {
    return 'Shows $time.';
  }

  @override
  String get firstWeekdayHint => 'For calendars and lists of days.';

  @override
  String get thicknessHint =>
      'For the bars and rings of the athkar and the Quran.';

  @override
  String get animationSpeedHint =>
      'Higher is faster. There is no animation while your phone reduces motion.';

  @override
  String get calendarSystemHint => 'They can differ by a day or two.';

  @override
  String get rescheduleHint =>
      'Try this if something did not arrive. Your settings stay as they are.';

  @override
  String get nothingReplaced =>
      'Nothing was changed, because the way back could not be saved. Free some storage and try again.';

  @override
  String get undoFailed => 'This could not be undone.';

  @override
  String get qiblaNeedsPlace => 'Choose your location to see the Qibla.';

  @override
  String get satellites => 'Satellites';

  @override
  String get satellitesSearching => 'Searching';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return 'Within $distance · $used of $inView used';
  }

  @override
  String satellitesWithin(String distance) {
    return 'Within $distance. This phone does not tell how many satellites it uses.';
  }

  @override
  String satellitesInView(String inView) {
    return 'In view: $inView. It works best outside or near a window.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'Time since the last position: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'Without them, the Qibla can be off by up to $degrees° here.';
  }

  @override
  String get satellitesNotAllowed =>
      'Allow your exact location to use satellites. It stays on this phone.';

  @override
  String get satellitesOff =>
      'Location is off on this phone. Tap to turn it on.';

  @override
  String get satellitesUnavailable =>
      'This phone cannot receive satellites. The place you chose is used.';

  @override
  String get memorize => 'Memorize';

  @override
  String get memorizeIntro =>
      'Learn a few verses, and Ascend brings them back before you forget them.';

  @override
  String get memorizeTeacher =>
      'Ascend cannot hear you. Learn the pronunciation with a teacher.';

  @override
  String get memorizeChoose => 'Choose what to learn';

  @override
  String get memorizeNone => 'Start with a short surah';

  @override
  String ofVerses(String count, String total) {
    return '$count of $total verses';
  }

  @override
  String get addVerses => 'Add verses';

  @override
  String get someVerses => 'Verses';

  @override
  String get fromVerse => 'From verse';

  @override
  String get toVerse => 'To verse';

  @override
  String get knowAlready => 'I already know these';

  @override
  String knowAlreadyHint(int count) {
    return 'They come up for review over the next $count days.';
  }

  @override
  String get memorizeFromHere => 'Memorize from here';

  @override
  String get alreadyOnList => 'These verses are already on your list.';

  @override
  String versesAdded(String place) {
    return '$place is on your list';
  }

  @override
  String get stopReviewing => 'Stop reviewing';

  @override
  String stopReviewingAsk(String place) {
    return 'Stop reviewing $place? Its progress is deleted.';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place is no longer reviewed';
  }

  @override
  String get learnRead => 'Read the verse a few times, aloud if you can.';

  @override
  String get learnEveryOther =>
      'Every other word is covered. Say the whole verse.';

  @override
  String get learnFirstWord => 'Only the first word shows.';

  @override
  String get learnMemory => 'Now from memory.';

  @override
  String get learnJoined => 'Now together with the verse before it.';

  @override
  String get nextStep => 'Next';

  @override
  String get again => 'Again';

  @override
  String get skip => 'Skip';

  @override
  String get sayThenUncover => 'Say the verse, then uncover it.';

  @override
  String get showNextWord => 'Show the next word';

  @override
  String get showVerse => 'Show the verse';

  @override
  String get howDidItGo => 'How did it go?';

  @override
  String get neededHelp => 'Needed help';

  @override
  String get hesitated => 'Hesitated';

  @override
  String get knewIt => 'Knew it';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comes back in $count days',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'Comes back tomorrow';

  @override
  String verseOf(String count, String total) {
    return 'Verse $count of $total';
  }

  @override
  String get answersSaved => 'Your answers so far are saved.';

  @override
  String get coveredWord => 'Covered word';

  @override
  String coveredVerse(String verse) {
    return 'Verse $verse, covered';
  }

  @override
  String get doneForToday => 'Done for today';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses reviewed',
      one: '1 verse reviewed',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses learned',
      one: '1 verse learned',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Next: $place, in $count days',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'Next: $place, tomorrow';
  }

  @override
  String surahFirm(String surah) {
    return '$surah is firm';
  }

  @override
  String get close => 'Close';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review $count verses',
      one: 'Review 1 verse',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Learn $count new verses',
      one: 'Learn 1 new verse',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue => 'Nothing is due today. You can learn something new.';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses are due tomorrow.',
      one: '1 verse is due tomorrow.',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count minutes',
      one: 'About 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'Not started';

  @override
  String get hifzLearning => 'Learning';

  @override
  String get hifzNeedsReview => 'Needs review';

  @override
  String get hifzFirm => 'Firm';

  @override
  String get hifzFirmMeaning =>
      'Firm: every verse has stayed with you for two weeks.';

  @override
  String get timePerDay => 'Time per day';

  @override
  String get timePerDayHint => 'When reviews fill this time, new verses wait.';

  @override
  String reviewEvery(int count) {
    return 'Review everything at least every $count days';
  }

  @override
  String get helpedBefore => 'Underlined words needed help before.';

  @override
  String get hadithAscend =>
      'The companion of the Quran will be told: “Recite and ascend, and recite with care as you did in the world.”';

  @override
  String get hadithAscendSource => 'at-Tirmidhi 2914';

  @override
  String get hadithConstant =>
      'The deeds dearest to Allah are the most constant, even if they are few.';

  @override
  String get hadithConstantSource => 'al-Bukhari 6464';

  @override
  String get hadithKeepGoing =>
      'Keep going over the Quran. By Him in whose hand my soul is, it slips away faster than camels from their ropes.';

  @override
  String get hadithKeepGoingSource => 'al-Bukhari 5033';

  @override
  String get zad => 'Zad';

  @override
  String get zadLine => 'What you read, learn and say';

  @override
  String get zadMeaning =>
      'Zad means provision for a journey. The Quran says that the best provision is taqwa (al-Baqara 197).';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Read $count verses',
      one: 'Read 1 verse',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'One round of dhikr or your athkar';

  @override
  String get carryOn => 'Carry on where you stopped.';

  @override
  String progressOf(String count, String total) {
    return '$count of $total';
  }

  @override
  String get yourSurahs => 'Your 114 surahs';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'verses read',
      one: 'verse read',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'verses known',
      one: 'verse known',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'Last 5 weeks';

  @override
  String get restDayHint =>
      'One missed day a week does not end your days in a row.';

  @override
  String get showZad => 'Show Zad';

  @override
  String get zadHidden => 'Hidden everywhere. Your progress is kept.';

  @override
  String get dhikrThird => 'Dhikr as a third step';

  @override
  String stepsDoneToday(String done, String total) {
    return '$done of $total steps done today';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'Show on home';

  @override
  String get showOnHomeHint => 'The row leaves when today is done.';

  @override
  String get pause => 'Pause';

  @override
  String get pauseHint =>
      'Reviews wait and no reminder arrives. Your days stay.';

  @override
  String get pauseOpen => 'Until I continue';

  @override
  String get pauseUntilDate => 'Until a date';

  @override
  String get paused => 'Paused. Your days stay as they are.';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Welcome back. Today starts with $count verses.',
      one: 'Welcome back. Today starts with 1 verse.',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'When a servant falls ill or travels, what they used to do at home and in good health is written for them.';

  @override
  String get hadithAwaySource => 'al-Bukhari 2996';

  @override
  String get remindMe => 'Remind me';

  @override
  String get remindAfterPrayer => 'After a prayer';

  @override
  String get remindAtTime => 'At a time';

  @override
  String get remindOnce => 'Once a day at most, and not when you are done.';

  @override
  String get remindQuiet =>
      'This falls in your quiet hours, so no reminder arrives.';

  @override
  String dueForReview(String place) {
    return '$place is due for review';
  }

  @override
  String readyToLearn(String place) {
    return '$place is ready to learn';
  }

  @override
  String get narrated => 'Narrated';

  @override
  String get yourOwnGoal => 'Your own goal';

  @override
  String get challengeKahf => 'Ten verses of al-Kahf';

  @override
  String get challengeKahfTask => 'Learn the first ten.';

  @override
  String get challengeBaqara => 'The end of al-Baqara';

  @override
  String get challengeBaqaraTask => 'Learn the last two verses.';

  @override
  String get challengeMulk => 'Al-Mulk';

  @override
  String get challengeMulkTask => 'Learn its 30 verses, one a day.';

  @override
  String get challengeJuzAmma => 'Juz Amma';

  @override
  String get challengeJuzAmmaTask =>
      'Learn its 37 surahs, as slowly as you like.';

  @override
  String get challengeMonth => 'The Quran in a month';

  @override
  String get challengeMonthTask => 'About 20 pages a day.';

  @override
  String get challengeRamadan => 'The Quran in Ramadan';

  @override
  String get challengeRamadanTask => 'Read it all this month.';

  @override
  String get challengeSteady => 'Small and steady';

  @override
  String get challengeSteadyTask => 'One step on 30 days.';

  @override
  String get challengeFirm => 'Firm again';

  @override
  String get challengeFirmTask => 'Review everything that needs it.';

  @override
  String get challengeMornings => 'A week of mornings';

  @override
  String get challengeMorningsTask => 'Your morning athkar on 7 days.';

  @override
  String get challengeLengthHint =>
      'The number of days is a suggestion. You can change it.';

  @override
  String get stopChallenge => 'Stop challenge';

  @override
  String challengeProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get challengeOver =>
      'The days are over, and what you did stays. Carry on?';

  @override
  String get carryOnButton => 'Carry on';

  @override
  String get finishHere => 'Finish here';

  @override
  String challengeComplete(String name) {
    return 'Challenge complete: $name';
  }

  @override
  String get inviteToChallenge => 'Invite someone to this challenge';

  @override
  String inviteMessage(String name, String link) {
    return '$name, in Ascend: $link';
  }

  @override
  String get inviteHint => 'The link holds only the name of the challenge.';

  @override
  String get unknownChallenge =>
      'This challenge is not in your Ascend. An update may help.';

  @override
  String get milestones => 'Milestones';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count surahs by heart',
      one: 'First surah by heart',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'Juz Amma by heart';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juz by heart',
      one: '1 juz by heart',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'The whole Quran by heart';

  @override
  String get milestoneTeacher => 'Recite it to a teacher who can confirm it.';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You read the whole Quran $count times',
      one: 'You read the whole Quran',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'The first one comes with your first surah.';

  @override
  String get hadithLastTwo =>
      'Whoever recites the last two verses of al-Baqara in a night, they suffice them.';

  @override
  String get hadithLastTwoSource => 'al-Bukhari 5009, Muslim 807';

  @override
  String get hadithKahf =>
      'Whoever memorizes ten verses from the beginning of al-Kahf is protected from the Dajjal.';

  @override
  String get hadithKahfSource => 'Muslim 809';

  @override
  String get hadithMulk =>
      'A surah of thirty verses in the Quran interceded for a man until he was forgiven. It is Al-Mulk.';

  @override
  String get hadithMulkSource => 'at-Tirmidhi 2891';

  @override
  String get hadithMonth =>
      'The Prophet ﷺ told Abdullah ibn Amr to recite the Quran in a month. When he said that he could do more, he told him seven days, and not less.';

  @override
  String get hadithMonthSource => 'al-Bukhari 5054';

  @override
  String get hadithRamadan =>
      'Jibril met the Prophet ﷺ every night of Ramadan and studied the Quran with him.';

  @override
  String get hadithRamadanSource => 'al-Bukhari 1902, Muslim 2308';

  @override
  String get challengeLength => 'Length';

  @override
  String get challengeRamadanLater => 'It can be started in Ramadan.';

  @override
  String get challengeNothingToReview => 'Nothing needs review now.';

  @override
  String get editAlarm => 'Edit alarm';

  @override
  String get wakeForFajr => 'Wake up for Fajr?';

  @override
  String get wakeForFajrReason =>
      'An alarm rings until you stop it. The bells on the home screen only send a notification.';

  @override
  String get wakeForFajrHint => 'You can change it later under Alarms.';

  @override
  String get countAnywhere => 'Tap anywhere to count.';

  @override
  String get done => 'Done';

  @override
  String get showNames => 'Show names';

  @override
  String get showStars => 'Show stars';

  @override
  String get on => 'On';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count athkar',
      one: '1 dhikr',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'On time';

  @override
  String get more => 'More';

  @override
  String get chooseDays => 'Choose days';

  @override
  String get wholeMonth => 'Whole month';

  @override
  String get firstTenDays => 'First 10 days';

  @override
  String get lastTenDays => 'Last 10 days';

  @override
  String firstTenDaysOf(String month) {
    return 'First 10 days of $month';
  }

  @override
  String lastTenDaysOf(String month) {
    return 'Last 10 days of $month';
  }

  @override
  String get arrangeHome => 'Arrange home';

  @override
  String get arrangeHomeHint =>
      'Hold a card on home to move it to another place.';

  @override
  String hideCard(String name) {
    return 'Hide $name';
  }

  @override
  String get halfWidth => 'Half width';

  @override
  String get fullWidth => 'Full width';

  @override
  String get hiddenCards => 'Hidden cards';
}

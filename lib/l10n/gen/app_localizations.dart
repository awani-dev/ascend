import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('ur'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Ascend'**
  String get appTitle;

  /// No description provided for @navPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get navPrayers;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @navAthkar.
  ///
  /// In en, this message translates to:
  /// **'Athkar'**
  String get navAthkar;

  /// No description provided for @navAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get navAlarms;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @am.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get am;

  /// No description provided for @pm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get pm;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @jumuah.
  ///
  /// In en, this message translates to:
  /// **'Jumu’ah'**
  String get jumuah;

  /// No description provided for @midnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get midnight;

  /// No description provided for @lastThird.
  ///
  /// In en, this message translates to:
  /// **'Last third of the night'**
  String get lastThird;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String minutes(int count);

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String hours(int count);

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String seconds(int count);

  /// No description provided for @nextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next:'**
  String get nextLabel;

  /// No description provided for @nextPrayerSpoken.
  ///
  /// In en, this message translates to:
  /// **'{prayer} in {duration}, at {time}'**
  String nextPrayerSpoken(String prayer, String duration, String time);

  /// No description provided for @atTimeOf.
  ///
  /// In en, this message translates to:
  /// **'At {name}'**
  String atTimeOf(String name);

  /// No description provided for @beforeTime.
  ///
  /// In en, this message translates to:
  /// **'{offset} before {name}'**
  String beforeTime(String offset, String name);

  /// No description provided for @afterTime.
  ///
  /// In en, this message translates to:
  /// **'{offset} after {name}'**
  String afterTime(String offset, String name);

  /// No description provided for @prayerNow.
  ///
  /// In en, this message translates to:
  /// **'It is time for {prayer}'**
  String prayerNow(String prayer);

  /// No description provided for @hijriDate.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year} AH'**
  String hijriDate(int day, String month, int year);

  /// No description provided for @hijriMonth1.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hijriMonth1;

  /// No description provided for @hijriMonth2.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hijriMonth2;

  /// No description provided for @hijriMonth3.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Awwal'**
  String get hijriMonth3;

  /// No description provided for @hijriMonth4.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Thani'**
  String get hijriMonth4;

  /// No description provided for @hijriMonth5.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Ula'**
  String get hijriMonth5;

  /// No description provided for @hijriMonth6.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Akhirah'**
  String get hijriMonth6;

  /// No description provided for @hijriMonth7.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hijriMonth7;

  /// No description provided for @hijriMonth8.
  ///
  /// In en, this message translates to:
  /// **'Shaban'**
  String get hijriMonth8;

  /// No description provided for @hijriMonth9.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get hijriMonth9;

  /// No description provided for @hijriMonth10.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hijriMonth10;

  /// No description provided for @hijriMonth11.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qadah'**
  String get hijriMonth11;

  /// No description provided for @hijriMonth12.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hijriMonth12;

  /// No description provided for @eventNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get eventNewYear;

  /// No description provided for @eventAshura.
  ///
  /// In en, this message translates to:
  /// **'Day of Ashura'**
  String get eventAshura;

  /// No description provided for @eventRamadan.
  ///
  /// In en, this message translates to:
  /// **'Start of Ramadan'**
  String get eventRamadan;

  /// No description provided for @eventArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get eventArafah;

  /// No description provided for @eventEidFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get eventEidFitr;

  /// No description provided for @eventEidAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get eventEidAdha;

  /// No description provided for @eventWhiteDay.
  ///
  /// In en, this message translates to:
  /// **'White Day'**
  String get eventWhiteDay;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @monthTable.
  ///
  /// In en, this message translates to:
  /// **'See the whole month'**
  String get monthTable;

  /// No description provided for @wholeDay.
  ///
  /// In en, this message translates to:
  /// **'See the whole day'**
  String get wholeDay;

  /// No description provided for @onlyPrayers.
  ///
  /// In en, this message translates to:
  /// **'Only the prayers'**
  String get onlyPrayers;

  /// No description provided for @otherTimesHint.
  ///
  /// In en, this message translates to:
  /// **'Sunrise, Duha, midnight and the last third of the night, on the page of the whole day.'**
  String get otherTimesHint;

  /// No description provided for @allTimesInSky.
  ///
  /// In en, this message translates to:
  /// **'All times in the sky'**
  String get allTimesInSky;

  /// No description provided for @allTimesInSkyHint.
  ///
  /// In en, this message translates to:
  /// **'Sunrise, Duha, midnight and the last third on the sun’s path at the top of home.'**
  String get allTimesInSkyHint;

  /// No description provided for @remindersStay.
  ///
  /// In en, this message translates to:
  /// **'Their reminders still arrive'**
  String get remindersStay;

  /// No description provided for @doneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get doneToday;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @chooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get chooseLocation;

  /// No description provided for @locationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose your location to see prayer times.'**
  String get locationNeeded;

  /// No description provided for @timesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Prayer times cannot be calculated for this day here.'**
  String get timesUnavailable;

  /// No description provided for @untilTime.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String untilTime(String time);

  /// No description provided for @iqamaAt.
  ///
  /// In en, this message translates to:
  /// **'Iqama {time}'**
  String iqamaAt(String time);

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'You seem to be in {place}.'**
  String movedTo(String place);

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Use this place'**
  String get update;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @degreesFromNorth.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° from north'**
  String degreesFromNorth(int degrees);

  /// No description provided for @noCompass.
  ///
  /// In en, this message translates to:
  /// **'This phone has no compass reading. Use the angle from north.'**
  String get noCompass;

  /// No description provided for @facingQibla.
  ///
  /// In en, this message translates to:
  /// **'You are facing the Qibla.'**
  String get facingQibla;

  /// No description provided for @compassHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone flat and away from metal and magnets.'**
  String get compassHint;

  /// No description provided for @newAlarm.
  ///
  /// In en, this message translates to:
  /// **'New alarm'**
  String get newAlarm;

  /// No description provided for @noAlarms.
  ///
  /// In en, this message translates to:
  /// **'Set an alarm around a prayer, such as 30 minutes before Fajr. It moves with the prayer time each day.'**
  String get noAlarms;

  /// No description provided for @alarmDeleted.
  ///
  /// In en, this message translates to:
  /// **'Alarm deleted'**
  String get alarmDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @once.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get once;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @ringsOnce.
  ///
  /// In en, this message translates to:
  /// **'No days chosen, so it rings once.'**
  String get ringsOnce;

  /// No description provided for @nextRings.
  ///
  /// In en, this message translates to:
  /// **'Next rings: {date}, {time}'**
  String nextRings(String date, String time);

  /// No description provided for @noNextRing.
  ///
  /// In en, this message translates to:
  /// **'Choose your location to see when this rings.'**
  String get noNextRing;

  /// No description provided for @anchor.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get anchor;

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get before;

  /// No description provided for @after.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get after;

  /// No description provided for @offset.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get offset;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get label;

  /// No description provided for @vibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibrate'**
  String get vibrate;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get snooze;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @snoozeLength.
  ///
  /// In en, this message translates to:
  /// **'Snooze length'**
  String get snoozeLength;

  /// No description provided for @snoozeLimit.
  ///
  /// In en, this message translates to:
  /// **'Snoozes allowed'**
  String get snoozeLimit;

  /// No description provided for @challenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get challenge;

  /// No description provided for @challengeNone.
  ///
  /// In en, this message translates to:
  /// **'Tap a button'**
  String get challengeNone;

  /// No description provided for @challengeShake.
  ///
  /// In en, this message translates to:
  /// **'Shake the phone'**
  String get challengeShake;

  /// No description provided for @challengeMath.
  ///
  /// In en, this message translates to:
  /// **'Solve a sum'**
  String get challengeMath;

  /// No description provided for @challengeAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'iPhone alarms always show the system\'s own stop button, so this applies on Android only.'**
  String get challengeAndroidOnly;

  /// No description provided for @shakeToDismiss.
  ///
  /// In en, this message translates to:
  /// **'Shake the phone to dismiss'**
  String get shakeToDismiss;

  /// No description provided for @solveToDismiss.
  ///
  /// In en, this message translates to:
  /// **'Solve this to dismiss'**
  String get solveToDismiss;

  /// No description provided for @missedAlarm.
  ///
  /// In en, this message translates to:
  /// **'Missed alarm'**
  String get missedAlarm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Use this sound'**
  String get choose;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @soundChime.
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get soundChime;

  /// No description provided for @soundSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get soundSoft;

  /// No description provided for @soundDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get soundDawn;

  /// No description provided for @pickAudio.
  ///
  /// In en, this message translates to:
  /// **'Add audio from this device'**
  String get pickAudio;

  /// No description provided for @iosSoundLimit.
  ///
  /// In en, this message translates to:
  /// **'iPhone plays notification sounds of 30 seconds or less.'**
  String get iosSoundLimit;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase {label}'**
  String increase(String label);

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease {label}'**
  String decrease(String label);

  /// No description provided for @morningAthkar.
  ///
  /// In en, this message translates to:
  /// **'Morning athkar'**
  String get morningAthkar;

  /// No description provided for @eveningAthkar.
  ///
  /// In en, this message translates to:
  /// **'Evening athkar'**
  String get eveningAthkar;

  /// No description provided for @afterPrayerAthkar.
  ///
  /// In en, this message translates to:
  /// **'After-prayer athkar'**
  String get afterPrayerAthkar;

  /// No description provided for @athkarReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open Ascend and read.'**
  String get athkarReminderBody;

  /// No description provided for @searchAthkar.
  ///
  /// In en, this message translates to:
  /// **'Search athkar'**
  String get searchAthkar;

  /// No description provided for @allAthkar.
  ///
  /// In en, this message translates to:
  /// **'All athkar'**
  String get allAthkar;

  /// No description provided for @timeForThis.
  ///
  /// In en, this message translates to:
  /// **'Now is the time for these'**
  String get timeForThis;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get noResults;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @startAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get startAgain;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @sessionDone.
  ///
  /// In en, this message translates to:
  /// **'All done. May Allah accept it.'**
  String get sessionDone;

  /// No description provided for @countRepetition.
  ///
  /// In en, this message translates to:
  /// **'Count one repetition'**
  String get countRepetition;

  /// No description provided for @searchQuran.
  ///
  /// In en, this message translates to:
  /// **'Search surahs and verses'**
  String get searchQuran;

  /// No description provided for @surahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get surahs;

  /// No description provided for @juz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get juz;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @meccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get medinan;

  /// No description provided for @ayahCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse} other{{count} verses}}'**
  String ayahCount(int count);

  /// No description provided for @juzNumber.
  ///
  /// In en, this message translates to:
  /// **'Juz {number}'**
  String juzNumber(int number);

  /// No description provided for @hizbNumber.
  ///
  /// In en, this message translates to:
  /// **'Hizb {number}'**
  String hizbNumber(int number);

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String pageNumber(int number);

  /// No description provided for @noBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Tap a verse while reading to bookmark it.'**
  String get noBookmarks;

  /// No description provided for @addBookmark.
  ///
  /// In en, this message translates to:
  /// **'Add bookmark'**
  String get addBookmark;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get removeBookmark;

  /// No description provided for @searchSettings.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get searchSettings;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @useGps.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useGps;

  /// No description provided for @locating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get locating;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchCity;

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates;

  /// No description provided for @enterCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Enter coordinates'**
  String get enterCoordinates;

  /// No description provided for @useCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Use these coordinates'**
  String get useCoordinates;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @timeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timeZone;

  /// No description provided for @invalidCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Latitude must be between −90 and 90, and longitude between −180 and 180.'**
  String get invalidCoordinates;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access is off for Ascend. Search for your city, or allow access in settings.'**
  String get locationDenied;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone. Turn it on, or search for your city.'**
  String get locationOff;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Your location could not be found. Try outdoors, or search for your city.'**
  String get locationFailed;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @autoUpdateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update when I travel'**
  String get autoUpdateLocation;

  /// No description provided for @autoUpdateLocationHint.
  ///
  /// In en, this message translates to:
  /// **'When you open Ascend in another place, it asks first.'**
  String get autoUpdateLocationHint;

  /// No description provided for @checkMethod.
  ///
  /// In en, this message translates to:
  /// **'You changed country. Check the prayer time method in settings.'**
  String get checkMethod;

  /// No description provided for @calculation.
  ///
  /// In en, this message translates to:
  /// **'Prayer time method'**
  String get calculation;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// No description provided for @ownAngles.
  ///
  /// In en, this message translates to:
  /// **'Own angles'**
  String get ownAngles;

  /// No description provided for @ownAnglesHint.
  ///
  /// In en, this message translates to:
  /// **'How far the sun is below the horizon. Your mosque can tell you its angles.'**
  String get ownAnglesHint;

  /// No description provided for @fajrAngle.
  ///
  /// In en, this message translates to:
  /// **'Fajr angle'**
  String get fajrAngle;

  /// No description provided for @ishaAngle.
  ///
  /// In en, this message translates to:
  /// **'Isha angle'**
  String get ishaAngle;

  /// No description provided for @madhab.
  ///
  /// In en, this message translates to:
  /// **'Asr time'**
  String get madhab;

  /// No description provided for @madhabShafi.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shafi, Maliki, Hanbali)'**
  String get madhabShafi;

  /// No description provided for @madhabHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi (later)'**
  String get madhabHanafi;

  /// No description provided for @highLatitude.
  ///
  /// In en, this message translates to:
  /// **'Fajr and Isha on short nights'**
  String get highLatitude;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic (recommended)'**
  String get automatic;

  /// No description provided for @middleOfNight.
  ///
  /// In en, this message translates to:
  /// **'Up to the middle of the night'**
  String get middleOfNight;

  /// No description provided for @seventhOfNight.
  ///
  /// In en, this message translates to:
  /// **'Within the first and last seventh of the night'**
  String get seventhOfNight;

  /// No description provided for @twilightAngle.
  ///
  /// In en, this message translates to:
  /// **'By the angle of the method'**
  String get twilightAngle;

  /// No description provided for @useSuggested.
  ///
  /// In en, this message translates to:
  /// **'Use the usual method for my country'**
  String get useSuggested;

  /// No description provided for @adjustments.
  ///
  /// In en, this message translates to:
  /// **'Adjust times (minutes)'**
  String get adjustments;

  /// No description provided for @iqama.
  ///
  /// In en, this message translates to:
  /// **'Iqama'**
  String get iqama;

  /// No description provided for @iqamaHint.
  ///
  /// In en, this message translates to:
  /// **'Shows the iqama of your mosque below each prayer on home, counted from the adhan. It does not remind you.'**
  String get iqamaHint;

  /// No description provided for @sermonAt.
  ///
  /// In en, this message translates to:
  /// **'Sermon {time}'**
  String sermonAt(String time);

  /// No description provided for @hasJumuah.
  ///
  /// In en, this message translates to:
  /// **'Jumu’ah on Fridays'**
  String get hasJumuah;

  /// No description provided for @hasJumuahHint.
  ///
  /// In en, this message translates to:
  /// **'On Fridays, Jumu’ah takes the place of Dhuhr, with its own reminders. Turn it off if you pray Dhuhr at home.'**
  String get hasJumuahHint;

  /// No description provided for @sermonFixed.
  ///
  /// In en, this message translates to:
  /// **'Sermon at a fixed time'**
  String get sermonFixed;

  /// No description provided for @dhuhrFixed.
  ///
  /// In en, this message translates to:
  /// **'Iqama of Dhuhr at a fixed time'**
  String get dhuhrFixed;

  /// No description provided for @fixedTime.
  ///
  /// In en, this message translates to:
  /// **'Fixed time'**
  String get fixedTime;

  /// No description provided for @fixedTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Reminders before and after count from it. The one at prayer time still comes when Dhuhr begins.'**
  String get fixedTimeHint;

  /// No description provided for @dhuhrFixedHint.
  ///
  /// In en, this message translates to:
  /// **'On days when Dhuhr begins later than this, it is not used.'**
  String get dhuhrFixedHint;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @display.
  ///
  /// In en, this message translates to:
  /// **'Language and display'**
  String get display;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @clockFormat.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get clockFormat;

  /// No description provided for @use12Hour.
  ///
  /// In en, this message translates to:
  /// **'12-hour clock (AM/PM)'**
  String get use12Hour;

  /// No description provided for @use24Hour.
  ///
  /// In en, this message translates to:
  /// **'24-hour clock'**
  String get use24Hour;

  /// No description provided for @arabicDigits.
  ///
  /// In en, this message translates to:
  /// **'Arabic-Indic numerals'**
  String get arabicDigits;

  /// No description provided for @firstWeekday.
  ///
  /// In en, this message translates to:
  /// **'First day of the week'**
  String get firstWeekday;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @pureBlack.
  ///
  /// In en, this message translates to:
  /// **'Pure black'**
  String get pureBlack;

  /// No description provided for @pureBlackHint.
  ///
  /// In en, this message translates to:
  /// **'For dark mode. Can save battery on OLED screens.'**
  String get pureBlackHint;

  /// No description provided for @dynamicColor.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper colors'**
  String get dynamicColor;

  /// No description provided for @dynamicColorHint.
  ///
  /// In en, this message translates to:
  /// **'Takes the colors of your wallpaper instead of the accent color below.'**
  String get dynamicColorHint;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @allowReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get allowReminders;

  /// No description provided for @persistentNotification.
  ///
  /// In en, this message translates to:
  /// **'Countdown notification'**
  String get persistentNotification;

  /// No description provided for @persistentAndroidHint.
  ///
  /// In en, this message translates to:
  /// **'A quiet notification that stays in place with the next prayer. If you swipe it away, it comes back while this is on.'**
  String get persistentAndroidHint;

  /// No description provided for @persistentIosHint.
  ///
  /// In en, this message translates to:
  /// **'iPhone does not allow a permanent notification. Ascend uses a Live Activity instead. iOS ends it after about 8 hours, and it returns when you open Ascend. Lock Screen and Home Screen widgets always stay current.'**
  String get persistentIosHint;

  /// No description provided for @showPersistent.
  ///
  /// In en, this message translates to:
  /// **'Show the next prayer'**
  String get showPersistent;

  /// No description provided for @showLiveActivity.
  ///
  /// In en, this message translates to:
  /// **'Show a Live Activity'**
  String get showLiveActivity;

  /// No description provided for @showAllPrayers.
  ///
  /// In en, this message translates to:
  /// **'List all prayers when expanded'**
  String get showAllPrayers;

  /// No description provided for @showOnLockScreen.
  ///
  /// In en, this message translates to:
  /// **'Show on lock screen'**
  String get showOnLockScreen;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @defaultForAll.
  ///
  /// In en, this message translates to:
  /// **'All prayers'**
  String get defaultForAll;

  /// No description provided for @usesRuleOf.
  ///
  /// In en, this message translates to:
  /// **'Same as “{name}”'**
  String usesRuleOf(String name);

  /// No description provided for @useRuleOf.
  ///
  /// In en, this message translates to:
  /// **'Use the settings of “{name}”'**
  String useRuleOf(String name);

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get enabled;

  /// No description provided for @atTime.
  ///
  /// In en, this message translates to:
  /// **'At prayer time'**
  String get atTime;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'How it alerts'**
  String get delivery;

  /// No description provided for @deliverySilent.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get deliverySilent;

  /// No description provided for @deliveryStandard.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get deliveryStandard;

  /// No description provided for @deliveryAdhan.
  ///
  /// In en, this message translates to:
  /// **'Full adhan'**
  String get deliveryAdhan;

  /// No description provided for @adhanPlaceholderHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your recording under Sound. Until then a short tone plays.'**
  String get adhanPlaceholderHint;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietHoursHint.
  ///
  /// In en, this message translates to:
  /// **'Reminders in these hours arrive without sound or vibration, Fajr too if it falls in them. Alarms still ring.'**
  String get quietHoursHint;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @silenceAdhan.
  ///
  /// In en, this message translates to:
  /// **'Silence the adhan'**
  String get silenceAdhan;

  /// No description provided for @silenceAdhanHint.
  ///
  /// In en, this message translates to:
  /// **'Your recording does not play. The reminder arrives without a sound.'**
  String get silenceAdhanHint;

  /// No description provided for @alarmDefaultsHint.
  ///
  /// In en, this message translates to:
  /// **'New alarms start with these.'**
  String get alarmDefaultsHint;

  /// No description provided for @volumeRamp.
  ///
  /// In en, this message translates to:
  /// **'Start quietly'**
  String get volumeRamp;

  /// No description provided for @morningEnds.
  ///
  /// In en, this message translates to:
  /// **'Morning ends at'**
  String get morningEnds;

  /// No description provided for @eveningStarts.
  ///
  /// In en, this message translates to:
  /// **'Evening starts at'**
  String get eveningStarts;

  /// No description provided for @eveningEnds.
  ///
  /// In en, this message translates to:
  /// **'Evening ends at'**
  String get eveningEnds;

  /// No description provided for @counter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get counter;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Vibrate while counting'**
  String get haptics;

  /// No description provided for @dailyReset.
  ///
  /// In en, this message translates to:
  /// **'Start again each day'**
  String get dailyReset;

  /// No description provided for @dailyResetHint.
  ///
  /// In en, this message translates to:
  /// **'The counts of all athkar clear at Fajr. Those after prayer clear at each prayer.'**
  String get dailyResetHint;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// No description provided for @keepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on while reading'**
  String get keepAwake;

  /// No description provided for @hijriCalendar.
  ///
  /// In en, this message translates to:
  /// **'Hijri calendar'**
  String get hijriCalendar;

  /// No description provided for @maghribRule.
  ///
  /// In en, this message translates to:
  /// **'The Hijri day begins at Maghrib, so the date changes then.'**
  String get maghribRule;

  /// No description provided for @calendarSystem.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarSystem;

  /// No description provided for @ummAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura (Saudi Arabia)'**
  String get ummAlQura;

  /// No description provided for @tabular.
  ///
  /// In en, this message translates to:
  /// **'Fixed pattern'**
  String get tabular;

  /// No description provided for @dayAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjust by days'**
  String get dayAdjustment;

  /// No description provided for @dayAdjustmentHint.
  ///
  /// In en, this message translates to:
  /// **'Use this if the month began on another day where you live. Ramadan, White Days and Hijri alarms move too.'**
  String get dayAdjustmentHint;

  /// No description provided for @reliability.
  ///
  /// In en, this message translates to:
  /// **'Make sure alarms ring'**
  String get reliability;

  /// No description provided for @reliabilityAndroid.
  ///
  /// In en, this message translates to:
  /// **'Some phones hold reminders and alarms back to save power. Allow everything here so that they arrive on time.'**
  String get reliabilityAndroid;

  /// No description provided for @reliabilityIos.
  ///
  /// In en, this message translates to:
  /// **'iPhone keeps up to 64 upcoming notifications. Ascend refills them whenever you open it and when iOS allows a background refresh, so open the app every few days.'**
  String get reliabilityIos;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissions;

  /// No description provided for @permissionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotifications;

  /// No description provided for @permissionNotificationsWhy.
  ///
  /// In en, this message translates to:
  /// **'Without this, no reminder, countdown or alarm screen can appear.'**
  String get permissionNotificationsWhy;

  /// No description provided for @permissionExact.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms'**
  String get permissionExact;

  /// No description provided for @permissionExactWhy.
  ///
  /// In en, this message translates to:
  /// **'Without this, reminders and alarms can come late.'**
  String get permissionExactWhy;

  /// No description provided for @permissionFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full-screen alarms'**
  String get permissionFullScreen;

  /// No description provided for @permissionFullScreenWhy.
  ///
  /// In en, this message translates to:
  /// **'Shows a ringing alarm over the lock screen.'**
  String get permissionFullScreenWhy;

  /// No description provided for @permissionSystemAlarms.
  ///
  /// In en, this message translates to:
  /// **'System alarms'**
  String get permissionSystemAlarms;

  /// No description provided for @permissionSystemAlarmsWhy.
  ///
  /// In en, this message translates to:
  /// **'On iOS 26 and later, alarms ring even in silent mode. Earlier versions send repeated alerts instead.'**
  String get permissionSystemAlarmsWhy;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Unrestricted battery'**
  String get battery;

  /// No description provided for @batteryWhy.
  ///
  /// In en, this message translates to:
  /// **'Stops the phone from delaying reminders to save power.'**
  String get batteryWhy;

  /// No description provided for @backgroundRefresh.
  ///
  /// In en, this message translates to:
  /// **'Background refresh'**
  String get backgroundRefresh;

  /// No description provided for @backgroundRefreshWhy.
  ///
  /// In en, this message translates to:
  /// **'Lets iOS refill upcoming reminders.'**
  String get backgroundRefreshWhy;

  /// No description provided for @makerSettings.
  ///
  /// In en, this message translates to:
  /// **'{maker} background settings'**
  String makerSettings(String maker);

  /// No description provided for @makerSettingsWhy.
  ///
  /// In en, this message translates to:
  /// **'This phone may stop background apps. Allow Ascend to start by itself.'**
  String get makerSettingsWhy;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @allowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get allowed;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @rescheduleNow.
  ///
  /// In en, this message translates to:
  /// **'Set everything again'**
  String get rescheduleNow;

  /// No description provided for @rescheduled.
  ///
  /// In en, this message translates to:
  /// **'{reminders} reminders and {alarms} alarms are set'**
  String rescheduled(int reminders, int alarms);

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get diagnostics;

  /// No description provided for @scheduledCount.
  ///
  /// In en, this message translates to:
  /// **'{count} set on this phone'**
  String scheduledCount(int count);

  /// No description provided for @fastingToday.
  ///
  /// In en, this message translates to:
  /// **'Fasting today?'**
  String get fastingToday;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @fasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get fasting;

  /// No description provided for @changeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Change answer'**
  String get changeAnswer;

  /// No description provided for @northShort.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get northShort;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @notificationTextHint.
  ///
  /// In en, this message translates to:
  /// **'Text in notifications follows the font size in your phone\'s display settings.'**
  String get notificationTextHint;

  /// No description provided for @notificationIcon.
  ///
  /// In en, this message translates to:
  /// **'Notification icon'**
  String get notificationIcon;

  /// No description provided for @iconMoon.
  ///
  /// In en, this message translates to:
  /// **'Tonight\'s moon'**
  String get iconMoon;

  /// No description provided for @iconPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get iconPrayer;

  /// No description provided for @iconSymbol.
  ///
  /// In en, this message translates to:
  /// **'Ascend symbol'**
  String get iconSymbol;

  /// No description provided for @appIcon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get appIcon;

  /// No description provided for @iconGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get iconGraphite;

  /// No description provided for @iconCobalt.
  ///
  /// In en, this message translates to:
  /// **'Cobalt'**
  String get iconCobalt;

  /// No description provided for @iconNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get iconNavy;

  /// No description provided for @iconWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get iconWhite;

  /// No description provided for @iconBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get iconBlack;

  /// No description provided for @iconEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get iconEmerald;

  /// No description provided for @iconDome.
  ///
  /// In en, this message translates to:
  /// **'Dome'**
  String get iconDome;

  /// No description provided for @iconCrescent.
  ///
  /// In en, this message translates to:
  /// **'Crescent'**
  String get iconCrescent;

  /// No description provided for @iconGateway.
  ///
  /// In en, this message translates to:
  /// **'Gateway'**
  String get iconGateway;

  /// No description provided for @iconStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get iconStar;

  /// No description provided for @appIconHint.
  ///
  /// In en, this message translates to:
  /// **'The new icon appears shortly after you leave the app.'**
  String get appIconHint;

  /// No description provided for @notificationColor.
  ///
  /// In en, this message translates to:
  /// **'Notification color'**
  String get notificationColor;

  /// No description provided for @iftarCountdown.
  ///
  /// In en, this message translates to:
  /// **'Iftar countdown'**
  String get iftarCountdown;

  /// No description provided for @iftarCountdownHint.
  ///
  /// In en, this message translates to:
  /// **'On days you are fasting, from Fajr to Maghrib.'**
  String get iftarCountdownHint;

  /// No description provided for @showMoon.
  ///
  /// In en, this message translates to:
  /// **'Moon beside the date'**
  String get showMoon;

  /// No description provided for @reminderLook.
  ///
  /// In en, this message translates to:
  /// **'What reminders show'**
  String get reminderLook;

  /// No description provided for @reminderCountdownHint.
  ///
  /// In en, this message translates to:
  /// **'On reminders in advance, the time left until the prayer.'**
  String get reminderCountdownHint;

  /// No description provided for @popUp.
  ///
  /// In en, this message translates to:
  /// **'Pop up on screen'**
  String get popUp;

  /// No description provided for @popUpHint.
  ///
  /// In en, this message translates to:
  /// **'When off, reminders go straight to the notification panel. The full adhan and alarms always pop up, so you can stop them.'**
  String get popUpHint;

  /// No description provided for @removeAfter.
  ///
  /// In en, this message translates to:
  /// **'Remove after'**
  String get removeAfter;

  /// No description provided for @keepUntilDismissed.
  ///
  /// In en, this message translates to:
  /// **'Until dismissed'**
  String get keepUntilDismissed;

  /// No description provided for @colorAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get colorAmber;

  /// No description provided for @colorNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get colorNeutral;

  /// No description provided for @tryNotification.
  ///
  /// In en, this message translates to:
  /// **'Try a notification'**
  String get tryNotification;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Ascend. Turn them on in your phone\'s settings.'**
  String get notificationsBlocked;

  /// No description provided for @phoneNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Phone notification settings'**
  String get phoneNotificationSettings;

  /// No description provided for @phoneNotificationSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Your phone can also silence or hide each kind of notification.'**
  String get phoneNotificationSettingsHint;

  /// No description provided for @shownDetails.
  ///
  /// In en, this message translates to:
  /// **'What the widgets show'**
  String get shownDetails;

  /// No description provided for @showHijriDate.
  ///
  /// In en, this message translates to:
  /// **'Hijri date'**
  String get showHijriDate;

  /// No description provided for @showCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get showCity;

  /// No description provided for @showSunrise.
  ///
  /// In en, this message translates to:
  /// **'Include sunrise in the list'**
  String get showSunrise;

  /// No description provided for @showCountdown.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get showCountdown;

  /// No description provided for @showPrayerList.
  ///
  /// In en, this message translates to:
  /// **'All prayer times'**
  String get showPrayerList;

  /// No description provided for @showPrayerListHint.
  ///
  /// In en, this message translates to:
  /// **'Needs a wide widget, about 4 columns.'**
  String get showPrayerListHint;

  /// No description provided for @homeWidget.
  ///
  /// In en, this message translates to:
  /// **'Home screen widget'**
  String get homeWidget;

  /// No description provided for @addWidget.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get addWidget;

  /// No description provided for @addWidgetFailed.
  ///
  /// In en, this message translates to:
  /// **'Your home screen cannot add it from here. Long-press the home screen and choose Widgets.'**
  String get addWidgetFailed;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @opacity.
  ///
  /// In en, this message translates to:
  /// **'Background opacity'**
  String get opacity;

  /// No description provided for @askOnHome.
  ///
  /// In en, this message translates to:
  /// **'Ask if I am fasting'**
  String get askOnHome;

  /// No description provided for @askOnHomeHint.
  ///
  /// In en, this message translates to:
  /// **'On days outside your plan, home asks you. After a yes it counts down to iftar.'**
  String get askOnHomeHint;

  /// No description provided for @fastingRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'They arrive on the days of your plan. The iftar reminders also arrive when you say on home that you are fasting.'**
  String get fastingRemindersHint;

  /// No description provided for @suhoorReminder.
  ///
  /// In en, this message translates to:
  /// **'Before suhoor ends'**
  String get suhoorReminder;

  /// No description provided for @iftarReminder.
  ///
  /// In en, this message translates to:
  /// **'Before iftar'**
  String get iftarReminder;

  /// No description provided for @iftarNowReminder.
  ///
  /// In en, this message translates to:
  /// **'At iftar'**
  String get iftarNowReminder;

  /// No description provided for @fastingDays.
  ///
  /// In en, this message translates to:
  /// **'Fasting plan'**
  String get fastingDays;

  /// No description provided for @fastingDaysHint.
  ///
  /// In en, this message translates to:
  /// **'On these days Ascend counts you as fasting, until you say no on the home screen. Eid and the days of Tashriq are never included.'**
  String get fastingDaysHint;

  /// No description provided for @fastMondayThursday.
  ///
  /// In en, this message translates to:
  /// **'Mondays and Thursdays'**
  String get fastMondayThursday;

  /// No description provided for @fastWhiteDays.
  ///
  /// In en, this message translates to:
  /// **'White Days'**
  String get fastWhiteDays;

  /// No description provided for @suhoor.
  ///
  /// In en, this message translates to:
  /// **'Suhoor'**
  String get suhoor;

  /// No description provided for @iftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get iftar;

  /// No description provided for @suhoorEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends in {time}'**
  String suhoorEndsIn(String time);

  /// No description provided for @iftarIn.
  ///
  /// In en, this message translates to:
  /// **'Iftar in {time}'**
  String iftarIn(String time);

  /// No description provided for @dayEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Day ends in {time}'**
  String dayEndsIn(String time);

  /// No description provided for @nightEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Night ends in {time}'**
  String nightEndsIn(String time);

  /// No description provided for @breakFast.
  ///
  /// In en, this message translates to:
  /// **'Time to break your fast'**
  String get breakFast;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off in the notification settings, so these will not arrive.'**
  String get remindersOff;

  /// No description provided for @fastCompleted.
  ///
  /// In en, this message translates to:
  /// **'Fast completed'**
  String get fastCompleted;

  /// No description provided for @notFasting.
  ///
  /// In en, this message translates to:
  /// **'Not fasting'**
  String get notFasting;

  /// No description provided for @nextHolidays.
  ///
  /// In en, this message translates to:
  /// **'Next holidays'**
  String get nextHolidays;

  /// No description provided for @holidaysHint.
  ///
  /// In en, this message translates to:
  /// **'Dates are calculated. Local moon sighting may move them by a day or two.'**
  String get holidaysHint;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{Tomorrow} other{In {days} days}}'**
  String inDays(int days);

  /// No description provided for @countdownMoves.
  ///
  /// In en, this message translates to:
  /// **'Countdown moves to the next prayer'**
  String get countdownMoves;

  /// No description provided for @nothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing is set.'**
  String get nothingScheduled;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get data;

  /// No description provided for @exportSettings.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get exportSettings;

  /// No description provided for @exportHint.
  ///
  /// In en, this message translates to:
  /// **'Saves everything of yours in one file: settings, location, alarms, fasting plan, bookmarks, reading progress, counts, the sounds you added and the app icon.'**
  String get exportHint;

  /// No description provided for @exported.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get exported;

  /// No description provided for @importSettings.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get importSettings;

  /// No description provided for @imported.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get imported;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be restored. Choose one made with Back up. If it comes from a newer Ascend, update first.'**
  String get importFailed;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset settings'**
  String get resetSettings;

  /// No description provided for @resetHint.
  ///
  /// In en, this message translates to:
  /// **'Clears your fasting plan, time corrections, reminders and all other settings. Location, language, alarms and bookmarks stay.'**
  String get resetHint;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support development'**
  String get support;

  /// No description provided for @supportHint.
  ///
  /// In en, this message translates to:
  /// **'Voluntary contribution · opens patreon.com'**
  String get supportHint;

  /// No description provided for @supportMission.
  ///
  /// In en, this message translates to:
  /// **'Ascend is free for everyone, without ads and without an account. If it helps you, you can help pay for its development.'**
  String get supportMission;

  /// No description provided for @supportFree.
  ///
  /// In en, this message translates to:
  /// **'All features are free. A contribution is voluntary and unlocks nothing in the app.'**
  String get supportFree;

  /// No description provided for @openPatreon.
  ///
  /// In en, this message translates to:
  /// **'Open Patreon'**
  String get openPatreon;

  /// No description provided for @supportThanks.
  ///
  /// In en, this message translates to:
  /// **'Glad this helped today'**
  String get supportThanks;

  /// No description provided for @supportAsk.
  ///
  /// In en, this message translates to:
  /// **'Ascend is free for everyone. If you like, you can help keep it that way.'**
  String get supportAsk;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get maybeLater;

  /// No description provided for @supportLater.
  ///
  /// In en, this message translates to:
  /// **'We will not ask again. You can always find it in the settings.'**
  String get supportLater;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @offlinePromise.
  ///
  /// In en, this message translates to:
  /// **'Ascend works entirely on your phone. It never connects to the internet.'**
  String get offlinePromise;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyHint.
  ///
  /// In en, this message translates to:
  /// **'In English · opens in the browser'**
  String get privacyPolicyHint;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Ascend'**
  String get welcome;

  /// No description provided for @whereAreYou.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get whereAreYou;

  /// No description provided for @locationReason.
  ///
  /// In en, this message translates to:
  /// **'Prayer times depend on your position. It stays on this phone.'**
  String get locationReason;

  /// No description provided for @howCalculated.
  ///
  /// In en, this message translates to:
  /// **'How are times calculated?'**
  String get howCalculated;

  /// No description provided for @methodReason.
  ///
  /// In en, this message translates to:
  /// **'This is the usual method for your region. Compare it with your mosque and change it if needed.'**
  String get methodReason;

  /// No description provided for @stayOnTime.
  ///
  /// In en, this message translates to:
  /// **'Stay on time'**
  String get stayOnTime;

  /// No description provided for @permissionsReason.
  ///
  /// In en, this message translates to:
  /// **'Allow these so reminders and alarms are never late. You can change them later in settings.'**
  String get permissionsReason;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @channelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get channelReminders;

  /// No description provided for @channelSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent reminders'**
  String get channelSilent;

  /// No description provided for @channelAdhan.
  ///
  /// In en, this message translates to:
  /// **'Full adhan'**
  String get channelAdhan;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatInterval.
  ///
  /// In en, this message translates to:
  /// **'Every few days'**
  String get repeatInterval;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatDates.
  ///
  /// In en, this message translates to:
  /// **'Chosen dates'**
  String get repeatDates;

  /// No description provided for @everyNWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every week} other{Every {count} weeks}}'**
  String everyNWeeks(int count);

  /// No description provided for @everyNDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String everyNDays(int count);

  /// No description provided for @howOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get howOften;

  /// No description provided for @startingOn.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get startingOn;

  /// No description provided for @monthlyOn.
  ///
  /// In en, this message translates to:
  /// **'Each month: {days}'**
  String monthlyOn(String days);

  /// No description provided for @hijriMonthlyOn.
  ///
  /// In en, this message translates to:
  /// **'Each Hijri month: {days}'**
  String hijriMonthlyOn(String days);

  /// No description provided for @hijriMonths.
  ///
  /// In en, this message translates to:
  /// **'Use Hijri months'**
  String get hijriMonths;

  /// No description provided for @monthDayHint.
  ///
  /// In en, this message translates to:
  /// **'Months without a chosen day are skipped.'**
  String get monthDayHint;

  /// No description provided for @addDate.
  ///
  /// In en, this message translates to:
  /// **'Add a date'**
  String get addDate;

  /// No description provided for @removeDate.
  ///
  /// In en, this message translates to:
  /// **'Remove this date'**
  String get removeDate;

  /// No description provided for @datesChosen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 date} other{{count} dates}}'**
  String datesChosen(int count);

  /// No description provided for @differentTimes.
  ///
  /// In en, this message translates to:
  /// **'Different time for each day'**
  String get differentTimes;

  /// No description provided for @noUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming day. Choose at least one.'**
  String get noUpcoming;

  /// No description provided for @clockTime.
  ///
  /// In en, this message translates to:
  /// **'Clock time'**
  String get clockTime;

  /// No description provided for @ringAt.
  ///
  /// In en, this message translates to:
  /// **'Rings at'**
  String get ringAt;

  /// No description provided for @duha.
  ///
  /// In en, this message translates to:
  /// **'Duha'**
  String get duha;

  /// No description provided for @fajrEnded.
  ///
  /// In en, this message translates to:
  /// **'The time of Fajr has ended'**
  String get fajrEnded;

  /// No description provided for @otherTimes.
  ///
  /// In en, this message translates to:
  /// **'Other times'**
  String get otherTimes;

  /// No description provided for @duhaHint.
  ///
  /// In en, this message translates to:
  /// **'Duha begins about 15 minutes after sunrise and ends about 10 minutes before the sun passes its highest point.'**
  String get duhaHint;

  /// No description provided for @monochrome.
  ///
  /// In en, this message translates to:
  /// **'Monochrome'**
  String get monochrome;

  /// No description provided for @tasbeeh.
  ///
  /// In en, this message translates to:
  /// **'Dhikr counter'**
  String get tasbeeh;

  /// No description provided for @tasbeehHint.
  ///
  /// In en, this message translates to:
  /// **'Count dhikr, with its source'**
  String get tasbeehHint;

  /// No description provided for @beforeSleep.
  ///
  /// In en, this message translates to:
  /// **'Before sleep'**
  String get beforeSleep;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'My goal'**
  String get goal;

  /// No description provided for @noGoal.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get noGoal;

  /// No description provided for @noNarratedCount.
  ///
  /// In en, this message translates to:
  /// **'No number is narrated for this, so any goal is your own choice.'**
  String get noNarratedCount;

  /// No description provided for @roundsDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No rounds yet} =1{1 round done} other{{count} rounds done}}'**
  String roundsDone(int count);

  /// No description provided for @todayCount.
  ///
  /// In en, this message translates to:
  /// **'Today: {count}'**
  String todayCount(String count);

  /// No description provided for @undoCount.
  ///
  /// In en, this message translates to:
  /// **'Undo one'**
  String get undoCount;

  /// No description provided for @moon.
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get moon;

  /// No description provided for @moonNew.
  ///
  /// In en, this message translates to:
  /// **'New moon'**
  String get moonNew;

  /// No description provided for @moonWaxingCrescent.
  ///
  /// In en, this message translates to:
  /// **'Waxing crescent'**
  String get moonWaxingCrescent;

  /// No description provided for @moonFirstQuarter.
  ///
  /// In en, this message translates to:
  /// **'First quarter'**
  String get moonFirstQuarter;

  /// No description provided for @moonWaxingGibbous.
  ///
  /// In en, this message translates to:
  /// **'Waxing gibbous'**
  String get moonWaxingGibbous;

  /// No description provided for @moonFull.
  ///
  /// In en, this message translates to:
  /// **'Full moon'**
  String get moonFull;

  /// No description provided for @moonWaningGibbous.
  ///
  /// In en, this message translates to:
  /// **'Waning gibbous'**
  String get moonWaningGibbous;

  /// No description provided for @moonLastQuarter.
  ///
  /// In en, this message translates to:
  /// **'Last quarter'**
  String get moonLastQuarter;

  /// No description provided for @moonWaningCrescent.
  ///
  /// In en, this message translates to:
  /// **'Waning crescent'**
  String get moonWaningCrescent;

  /// No description provided for @moonLit.
  ///
  /// In en, this message translates to:
  /// **'{percent} lit'**
  String moonLit(String percent);

  /// No description provided for @nextPhases.
  ///
  /// In en, this message translates to:
  /// **'Next phases'**
  String get nextPhases;

  /// No description provided for @moonHint.
  ///
  /// In en, this message translates to:
  /// **'Calculated for your time zone. A Hijri month starts with the new crescent, a day or more after the new moon, so the dates differ a little.'**
  String get moonHint;

  /// No description provided for @chooseDhikr.
  ///
  /// In en, this message translates to:
  /// **'Choose another dhikr'**
  String get chooseDhikr;

  /// No description provided for @hapticStrength.
  ///
  /// In en, this message translates to:
  /// **'Vibration strength'**
  String get hapticStrength;

  /// No description provided for @hapticMilestones.
  ///
  /// In en, this message translates to:
  /// **'Only at key counts'**
  String get hapticMilestones;

  /// No description provided for @hapticMilestonesHint.
  ///
  /// In en, this message translates to:
  /// **'Vibrates when a phrase or a round is finished, not on each count.'**
  String get hapticMilestonesHint;

  /// No description provided for @hapticHint.
  ///
  /// In en, this message translates to:
  /// **'In silent mode there is no vibration.'**
  String get hapticHint;

  /// No description provided for @hapticUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device cannot vibrate.'**
  String get hapticUnsupported;

  /// No description provided for @resetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset {label} to default'**
  String resetToDefault(String label);

  /// No description provided for @motionAndProgress.
  ///
  /// In en, this message translates to:
  /// **'Animation and progress'**
  String get motionAndProgress;

  /// No description provided for @animationSpeed.
  ///
  /// In en, this message translates to:
  /// **'Animation speed'**
  String get animationSpeed;

  /// No description provided for @progressThickness.
  ///
  /// In en, this message translates to:
  /// **'Progress bar thickness'**
  String get progressThickness;

  /// No description provided for @tapToTry.
  ///
  /// In en, this message translates to:
  /// **'Tap the number to try it'**
  String get tapToTry;

  /// No description provided for @alarmVolume.
  ///
  /// In en, this message translates to:
  /// **'Alarm volume'**
  String get alarmVolume;

  /// No description provided for @adhanVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume of your own sounds'**
  String get adhanVolume;

  /// No description provided for @volumeHint.
  ///
  /// In en, this message translates to:
  /// **'100% is as loud as the alarm volume of your phone.'**
  String get volumeHint;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @numberRange.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String numberRange(String min, String max);

  /// No description provided for @arabicFont.
  ///
  /// In en, this message translates to:
  /// **'Arabic font'**
  String get arabicFont;

  /// No description provided for @interfaceFont.
  ///
  /// In en, this message translates to:
  /// **'App font'**
  String get interfaceFont;

  /// No description provided for @phoneFont.
  ///
  /// In en, this message translates to:
  /// **'Phone font'**
  String get phoneFont;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @fontSample.
  ///
  /// In en, this message translates to:
  /// **'The best words are the remembrance of Allah.'**
  String get fontSample;

  /// No description provided for @interfaceFontHint.
  ///
  /// In en, this message translates to:
  /// **'For menus, titles and translations. Fonts without Arabic letters use the phone’s font for Arabic.'**
  String get interfaceFontHint;

  /// No description provided for @quranFontHint.
  ///
  /// In en, this message translates to:
  /// **'Only fonts with every sign of the Uthmani text are listed.'**
  String get quranFontHint;

  /// No description provided for @minutesUnit.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutesUnit;

  /// No description provided for @hapticFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow the phone’s touch vibration'**
  String get hapticFollow;

  /// No description provided for @hapticFollowHint.
  ///
  /// In en, this message translates to:
  /// **'When touch vibration is off in the phone’s settings, counting does not vibrate either.'**
  String get hapticFollowHint;

  /// No description provided for @deliveryVibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibrate only'**
  String get deliveryVibrate;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @vibrationBrief.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get vibrationBrief;

  /// No description provided for @vibrationNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get vibrationNormal;

  /// No description provided for @vibrationLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get vibrationLong;

  /// No description provided for @vibrationPulsing.
  ///
  /// In en, this message translates to:
  /// **'Pulsing'**
  String get vibrationPulsing;

  /// No description provided for @dnd.
  ///
  /// In en, this message translates to:
  /// **'Silence during prayer'**
  String get dnd;

  /// No description provided for @dndSwitch.
  ///
  /// In en, this message translates to:
  /// **'Silence the phone during prayer'**
  String get dndSwitch;

  /// No description provided for @dndHint.
  ///
  /// In en, this message translates to:
  /// **'Turns on your phone’s Do Not Disturb for each prayer, then off again. If you turned it on yourself, it stays on.'**
  String get dndHint;

  /// No description provided for @dndPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get dndPrayers;

  /// No description provided for @dndStart.
  ///
  /// In en, this message translates to:
  /// **'Starts after the adhan'**
  String get dndStart;

  /// No description provided for @dndLength.
  ///
  /// In en, this message translates to:
  /// **'Lasts'**
  String get dndLength;

  /// No description provided for @dndFromAdhan.
  ///
  /// In en, this message translates to:
  /// **'From the adhan, for {length}'**
  String dndFromAdhan(String length);

  /// No description provided for @dndAfterAdhan.
  ///
  /// In en, this message translates to:
  /// **'{minutes} after the adhan, for {length}'**
  String dndAfterAdhan(String minutes, String length);

  /// No description provided for @dndFromIqama.
  ///
  /// In en, this message translates to:
  /// **'From the iqama, for {length}'**
  String dndFromIqama(String length);

  /// No description provided for @dndFromSermon.
  ///
  /// In en, this message translates to:
  /// **'From the sermon, for {length}'**
  String dndFromSermon(String length);

  /// No description provided for @dndTarawih.
  ///
  /// In en, this message translates to:
  /// **'Isha with Tarawih lasts'**
  String get dndTarawih;

  /// No description provided for @dndTarawihHint.
  ///
  /// In en, this message translates to:
  /// **'In Ramadan only. Off: as long as on other days.'**
  String get dndTarawihHint;

  /// No description provided for @dndTimesHint.
  ///
  /// In en, this message translates to:
  /// **'With an iqama time, it starts then. Tap a prayer to give it times of its own.'**
  String get dndTimesHint;

  /// No description provided for @dndAllows.
  ///
  /// In en, this message translates to:
  /// **'What still comes through'**
  String get dndAllows;

  /// No description provided for @dndPriority.
  ///
  /// In en, this message translates to:
  /// **'What my phone allows'**
  String get dndPriority;

  /// No description provided for @dndAlarmsOnly.
  ///
  /// In en, this message translates to:
  /// **'Alarms only'**
  String get dndAlarmsOnly;

  /// No description provided for @dndAllowsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose people and apps in the phone’s own Do Not Disturb settings. Ascend’s reminders stay quiet during this time.'**
  String get dndAllowsHint;

  /// No description provided for @permissionDnd.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb access'**
  String get permissionDnd;

  /// No description provided for @permissionDndWhy.
  ///
  /// In en, this message translates to:
  /// **'Lets Ascend turn Do Not Disturb on and off.'**
  String get permissionDndWhy;

  /// No description provided for @dndTurnsOn.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb turns on'**
  String get dndTurnsOn;

  /// No description provided for @dndTurnsOff.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb turns off'**
  String get dndTurnsOff;

  /// No description provided for @readingLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get readingLayout;

  /// No description provided for @layoutFlowing.
  ///
  /// In en, this message translates to:
  /// **'Continuous text'**
  String get layoutFlowing;

  /// No description provided for @pageColor.
  ///
  /// In en, this message translates to:
  /// **'Page color'**
  String get pageColor;

  /// No description provided for @pageApp.
  ///
  /// In en, this message translates to:
  /// **'Same as the app'**
  String get pageApp;

  /// No description provided for @pageSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get pageSepia;

  /// No description provided for @pageNight.
  ///
  /// In en, this message translates to:
  /// **'Warm dark'**
  String get pageNight;

  /// No description provided for @goTo.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get goTo;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get page;

  /// No description provided for @textAndPage.
  ///
  /// In en, this message translates to:
  /// **'Text and page'**
  String get textAndPage;

  /// No description provided for @copyVerse.
  ///
  /// In en, this message translates to:
  /// **'Copy verse'**
  String get copyVerse;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @highLatitudeHint.
  ///
  /// In en, this message translates to:
  /// **'Another choice for short nights may help.'**
  String get highLatitudeHint;

  /// No description provided for @openCalculation.
  ///
  /// In en, this message translates to:
  /// **'Open the prayer time method'**
  String get openCalculation;

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String hoursShort(int count);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesShort(int count);

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} s'**
  String secondsShort(int count);

  /// No description provided for @firstReading.
  ///
  /// In en, this message translates to:
  /// **'My reading'**
  String get firstReading;

  /// No description provided for @readings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get readings;

  /// No description provided for @readingsHint.
  ///
  /// In en, this message translates to:
  /// **'Opening the Quran from home keeps your place and counts towards your goal. Opening a surah, a bookmark or a search result changes nothing.'**
  String get readingsHint;

  /// No description provided for @newReading.
  ///
  /// In en, this message translates to:
  /// **'New reading'**
  String get newReading;

  /// No description provided for @editReading.
  ///
  /// In en, this message translates to:
  /// **'Edit reading'**
  String get editReading;

  /// No description provided for @readingName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get readingName;

  /// No description provided for @readingNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, Memorizing'**
  String get readingNameHint;

  /// No description provided for @startsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get startsAt;

  /// No description provided for @lastVerseRead.
  ///
  /// In en, this message translates to:
  /// **'Last verse read'**
  String get lastVerseRead;

  /// No description provided for @surah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get surah;

  /// No description provided for @verse.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get verse;

  /// No description provided for @deleteReading.
  ///
  /// In en, this message translates to:
  /// **'Delete reading'**
  String get deleteReading;

  /// No description provided for @deleteReadingHint.
  ///
  /// In en, this message translates to:
  /// **'Its place and progress are deleted. Your goal and streak stay.'**
  String get deleteReadingHint;

  /// No description provided for @yourPlace.
  ///
  /// In en, this message translates to:
  /// **'Your place: {place}'**
  String yourPlace(String place);

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @startReading.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get startReading;

  /// No description provided for @quartersOf.
  ///
  /// In en, this message translates to:
  /// **'Quarters of {juz}'**
  String quartersOf(String juz);

  /// No description provided for @bookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get bookmarkRemoved;

  /// No description provided for @accuracyHigh.
  ///
  /// In en, this message translates to:
  /// **'High accuracy'**
  String get accuracyHigh;

  /// No description provided for @accuracyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium accuracy'**
  String get accuracyMedium;

  /// No description provided for @accuracyLow.
  ///
  /// In en, this message translates to:
  /// **'Low accuracy'**
  String get accuracyLow;

  /// No description provided for @accuracyUnknown.
  ///
  /// In en, this message translates to:
  /// **'This phone does not report its accuracy'**
  String get accuracyUnknown;

  /// No description provided for @accuracyWithin.
  ///
  /// In en, this message translates to:
  /// **'Within about {degrees}°'**
  String accuracyWithin(String degrees);

  /// No description provided for @calibrateHint.
  ///
  /// In en, this message translates to:
  /// **'Move the phone in a figure of eight a few times until this improves.'**
  String get calibrateHint;

  /// No description provided for @magnetNearby.
  ///
  /// In en, this message translates to:
  /// **'Something magnetic may be close. Move away from metal and speakers, and take off a magnetic case. Then move the phone in a figure of eight.'**
  String get magnetNearby;

  /// No description provided for @compassUnreliable.
  ///
  /// In en, this message translates to:
  /// **'Do not rely on the compass yet.'**
  String get compassUnreliable;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @ringsIn.
  ///
  /// In en, this message translates to:
  /// **'Rings in {duration}'**
  String ringsIn(String duration);

  /// No description provided for @vibrateOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Reminders vibrate instead of playing a sound or the adhan. Alarms still ring.'**
  String get vibrateOnlyHint;

  /// No description provided for @layoutVerses.
  ///
  /// In en, this message translates to:
  /// **'Verse list'**
  String get layoutVerses;

  /// No description provided for @layoutAyah.
  ///
  /// In en, this message translates to:
  /// **'Verse by verse'**
  String get layoutAyah;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoal;

  /// No description provided for @dailyGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Verses you read after opening the Quran from home count, each once a day. Only you see this.'**
  String get dailyGoalHint;

  /// No description provided for @versesToday.
  ///
  /// In en, this message translates to:
  /// **'{count} of {goal} verses today'**
  String versesToday(String count, String goal);

  /// No description provided for @daysInARow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in a row} other{{count} days in a row}}'**
  String daysInARow(int count);

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Today’s goal is complete'**
  String get goalReached;

  /// No description provided for @surahFinished.
  ///
  /// In en, this message translates to:
  /// **'{surah} finished'**
  String surahFinished(String surah);

  /// No description provided for @quranFinished.
  ///
  /// In en, this message translates to:
  /// **'You finished the whole Quran'**
  String get quranFinished;

  /// No description provided for @quranFinishedDetail.
  ///
  /// In en, this message translates to:
  /// **'Your next reading starts now.'**
  String get quranFinishedDetail;

  /// No description provided for @toYourRight.
  ///
  /// In en, this message translates to:
  /// **'to your right'**
  String get toYourRight;

  /// No description provided for @toYourLeft.
  ///
  /// In en, this message translates to:
  /// **'to your left'**
  String get toYourLeft;

  /// No description provided for @backToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get backToTop;

  /// No description provided for @returnToVerse.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnToVerse;

  /// No description provided for @gregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get gregorian;

  /// No description provided for @hijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri'**
  String get hijri;

  /// No description provided for @monthTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly times'**
  String get monthTitle;

  /// No description provided for @downloadTimes.
  ///
  /// In en, this message translates to:
  /// **'Download prayer times'**
  String get downloadTimes;

  /// No description provided for @ownPeriod.
  ///
  /// In en, this message translates to:
  /// **'Other period'**
  String get ownPeriod;

  /// No description provided for @filePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF to print'**
  String get filePdf;

  /// No description provided for @fileCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar app'**
  String get fileCalendar;

  /// No description provided for @fileCalendarHint.
  ///
  /// In en, this message translates to:
  /// **'Adds each prayer to your calendar as an entry. The entries do not change when you change your place or method here.'**
  String get fileCalendarHint;

  /// No description provided for @importHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces your settings, alarms, bookmarks and progress on this phone.'**
  String get importHint;

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get prayerTimes;

  /// No description provided for @saveAthkar.
  ///
  /// In en, this message translates to:
  /// **'Save these athkar'**
  String get saveAthkar;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @asImage.
  ///
  /// In en, this message translates to:
  /// **'Share or save as an image'**
  String get asImage;

  /// No description provided for @imageSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get imageSquare;

  /// No description provided for @imagePortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get imagePortrait;

  /// No description provided for @imageStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get imageStory;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @translationHint.
  ///
  /// In en, this message translates to:
  /// **'English, under the Arabic of the Quran, athkar and counters.'**
  String get translationHint;

  /// No description provided for @translationByTap.
  ///
  /// In en, this message translates to:
  /// **'In continuous text, tap a verse to read it.'**
  String get translationByTap;

  /// No description provided for @transliteration.
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get transliteration;

  /// No description provided for @reward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get reward;

  /// No description provided for @transliterationHint.
  ///
  /// In en, this message translates to:
  /// **'The sound of the Arabic in Latin letters, for the counters and the athkar of the morning, the evening and after prayer.'**
  String get transliterationHint;

  /// No description provided for @belowArabic.
  ///
  /// In en, this message translates to:
  /// **'Below the Arabic'**
  String get belowArabic;

  /// No description provided for @sizeBelowArabic.
  ///
  /// In en, this message translates to:
  /// **'Size below the Arabic'**
  String get sizeBelowArabic;

  /// No description provided for @rewardHint.
  ///
  /// In en, this message translates to:
  /// **'What the hadith promises, or a note on it.'**
  String get rewardHint;

  /// No description provided for @meaningAndTafsir.
  ///
  /// In en, this message translates to:
  /// **'Meaning and tafsir'**
  String get meaningAndTafsir;

  /// No description provided for @textColor.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get textColor;

  /// No description provided for @alignLeft.
  ///
  /// In en, this message translates to:
  /// **'Align left'**
  String get alignLeft;

  /// No description provided for @alignCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get alignCenter;

  /// No description provided for @alignRight.
  ///
  /// In en, this message translates to:
  /// **'Align right'**
  String get alignRight;

  /// No description provided for @fileFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. The phone may be full.'**
  String get fileFailed;

  /// No description provided for @gradeSahih.
  ///
  /// In en, this message translates to:
  /// **'Sahih (authentic)'**
  String get gradeSahih;

  /// No description provided for @gradeHasan.
  ///
  /// In en, this message translates to:
  /// **'Hasan (good)'**
  String get gradeHasan;

  /// No description provided for @companionWords.
  ///
  /// In en, this message translates to:
  /// **'Words of a Companion'**
  String get companionWords;

  /// No description provided for @openSource.
  ///
  /// In en, this message translates to:
  /// **'Open the source in the browser'**
  String get openSource;

  /// No description provided for @noBrowser.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open the link.'**
  String get noBrowser;

  /// No description provided for @narratedIn.
  ///
  /// In en, this message translates to:
  /// **'Where it is narrated'**
  String get narratedIn;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @topicDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily life'**
  String get topicDaily;

  /// No description provided for @topicFood.
  ///
  /// In en, this message translates to:
  /// **'Food and fasting'**
  String get topicFood;

  /// No description provided for @topicHajj.
  ///
  /// In en, this message translates to:
  /// **'Hajj and sacrifice'**
  String get topicHajj;

  /// No description provided for @topicHardship.
  ///
  /// In en, this message translates to:
  /// **'Worry and protection'**
  String get topicHardship;

  /// No description provided for @topicIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness and death'**
  String get topicIllness;

  /// No description provided for @topicPeople.
  ///
  /// In en, this message translates to:
  /// **'People and gatherings'**
  String get topicPeople;

  /// No description provided for @topicPraise.
  ///
  /// In en, this message translates to:
  /// **'Forgiveness and praise'**
  String get topicPraise;

  /// No description provided for @topicPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer and mosque'**
  String get topicPrayer;

  /// No description provided for @topicSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep and waking'**
  String get topicSleep;

  /// No description provided for @topicTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get topicTravel;

  /// No description provided for @topicWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather and new moon'**
  String get topicWeather;

  /// No description provided for @unsaveAthkar.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get unsaveAthkar;

  /// No description provided for @untilNext.
  ///
  /// In en, this message translates to:
  /// **'until {prayer}'**
  String untilNext(String prayer);

  /// No description provided for @widgetNextHint.
  ///
  /// In en, this message translates to:
  /// **'The next prayer, its time and how long is left.'**
  String get widgetNextHint;

  /// No description provided for @widgetDay.
  ///
  /// In en, this message translates to:
  /// **'Today’s prayers'**
  String get widgetDay;

  /// No description provided for @widgetDayHint.
  ///
  /// In en, this message translates to:
  /// **'All five prayer times, with the next one marked.'**
  String get widgetDayHint;

  /// No description provided for @timesNeedUpdate.
  ///
  /// In en, this message translates to:
  /// **'Times need an update'**
  String get timesNeedUpdate;

  /// No description provided for @tapToOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap to open Ascend'**
  String get tapToOpen;

  /// No description provided for @chooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose your city'**
  String get chooseCity;

  /// No description provided for @deleteAlarm.
  ///
  /// In en, this message translates to:
  /// **'Delete alarm'**
  String get deleteAlarm;

  /// No description provided for @sortAlarms.
  ///
  /// In en, this message translates to:
  /// **'Sort alarms'**
  String get sortAlarms;

  /// No description provided for @sortNextRing.
  ///
  /// In en, this message translates to:
  /// **'Next to ring'**
  String get sortNextRing;

  /// No description provided for @sortTimeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get sortTimeOfDay;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortAdded.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get sortAdded;

  /// No description provided for @soonestFirst.
  ///
  /// In en, this message translates to:
  /// **'Soonest first'**
  String get soonestFirst;

  /// No description provided for @latestFirst.
  ///
  /// In en, this message translates to:
  /// **'Latest first'**
  String get latestFirst;

  /// No description provided for @earliestFirst.
  ///
  /// In en, this message translates to:
  /// **'Earliest first'**
  String get earliestFirst;

  /// No description provided for @nameUp.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get nameUp;

  /// No description provided for @nameDown.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get nameDown;

  /// No description provided for @oldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get oldestFirst;

  /// No description provided for @newestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get newestFirst;

  /// No description provided for @testAlarm.
  ///
  /// In en, this message translates to:
  /// **'Test alarm'**
  String get testAlarm;

  /// No description provided for @testAlarmHint.
  ///
  /// In en, this message translates to:
  /// **'Rings once, just like your alarms, with the sound and choices above. Your own alarms stay as they are. Lock the phone to see the lock screen.'**
  String get testAlarmHint;

  /// No description provided for @testDelay.
  ///
  /// In en, this message translates to:
  /// **'Rings after'**
  String get testDelay;

  /// No description provided for @startTest.
  ///
  /// In en, this message translates to:
  /// **'Start test'**
  String get startTest;

  /// No description provided for @cancelTest.
  ///
  /// In en, this message translates to:
  /// **'Cancel test'**
  String get cancelTest;

  /// No description provided for @alarmProblems.
  ///
  /// In en, this message translates to:
  /// **'What could stop an alarm'**
  String get alarmProblems;

  /// No description provided for @noAlarmProblems.
  ///
  /// In en, this message translates to:
  /// **'Nothing found that would stop an alarm.'**
  String get noAlarmProblems;

  /// No description provided for @alarmVolumeLow.
  ///
  /// In en, this message translates to:
  /// **'Alarm volume is at its lowest'**
  String get alarmVolumeLow;

  /// No description provided for @alarmVolumeLowWhy.
  ///
  /// In en, this message translates to:
  /// **'You may not hear an alarm. Raise it in the phone’s sound settings.'**
  String get alarmVolumeLowWhy;

  /// No description provided for @alarmsSilenced.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb holds alarms back'**
  String get alarmsSilenced;

  /// No description provided for @alarmsSilencedWhy.
  ///
  /// In en, this message translates to:
  /// **'Alarms stay silent while it is on like this. Allow alarms in its settings.'**
  String get alarmsSilencedWhy;

  /// No description provided for @alarmScreenBlocked.
  ///
  /// In en, this message translates to:
  /// **'Alarm notifications are turned down'**
  String get alarmScreenBlocked;

  /// No description provided for @alarmScreenBlockedWhy.
  ///
  /// In en, this message translates to:
  /// **'A ringing alarm may not appear over the lock screen.'**
  String get alarmScreenBlockedWhy;

  /// No description provided for @sharedWithMorning.
  ///
  /// In en, this message translates to:
  /// **'Also counts in your morning athkar.'**
  String get sharedWithMorning;

  /// No description provided for @compassName.
  ///
  /// In en, this message translates to:
  /// **'Compass'**
  String get compassName;

  /// No description provided for @metersShort.
  ///
  /// In en, this message translates to:
  /// **'{number} m'**
  String metersShort(String number);

  /// No description provided for @kilometersShort.
  ///
  /// In en, this message translates to:
  /// **'{number} km'**
  String kilometersShort(String number);

  /// No description provided for @qiblaTooClose.
  ///
  /// In en, this message translates to:
  /// **'Too close to the Kaaba to tell the direction from this.'**
  String get qiblaTooClose;

  /// No description provided for @fastNext.
  ///
  /// In en, this message translates to:
  /// **'Next fast: {date}'**
  String fastNext(String date);

  /// No description provided for @fastNone.
  ///
  /// In en, this message translates to:
  /// **'No days planned'**
  String get fastNone;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @fastDawud.
  ///
  /// In en, this message translates to:
  /// **'Fast of Dawud'**
  String get fastDawud;

  /// No description provided for @fastDawudHint.
  ///
  /// In en, this message translates to:
  /// **'One day fasting, the next day not'**
  String get fastDawudHint;

  /// No description provided for @fastWhiteDaysHint.
  ///
  /// In en, this message translates to:
  /// **'13, 14 and 15 of the Hijri month'**
  String get fastWhiteDaysHint;

  /// No description provided for @fastShawwal.
  ///
  /// In en, this message translates to:
  /// **'Six days of Shawwal'**
  String get fastShawwal;

  /// No description provided for @fastShawwalHint.
  ///
  /// In en, this message translates to:
  /// **'Planned from the 2nd to the 7th. You can move them below.'**
  String get fastShawwalHint;

  /// No description provided for @fastAshura.
  ///
  /// In en, this message translates to:
  /// **'Ashura and the day before'**
  String get fastAshura;

  /// No description provided for @fastDayByDay.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get fastDayByDay;

  /// No description provided for @fastDayByDayHint.
  ///
  /// In en, this message translates to:
  /// **'Your plan is marked. Tap a day to add it or leave it out.'**
  String get fastDayByDayHint;

  /// No description provided for @fastUndoDays.
  ///
  /// In en, this message translates to:
  /// **'Undo changes to single days'**
  String get fastUndoDays;

  /// No description provided for @fastFridayHint.
  ///
  /// In en, this message translates to:
  /// **'A Friday is fasted with the day before or after it.'**
  String get fastFridayHint;

  /// No description provided for @noFastingDay.
  ///
  /// In en, this message translates to:
  /// **'No fasting on this day'**
  String get noFastingDay;

  /// No description provided for @fastBeforeRamadanHint.
  ///
  /// In en, this message translates to:
  /// **'The last day or two before Ramadan are not fasted, except by someone who usually fasts that day.'**
  String get fastBeforeRamadanHint;

  /// No description provided for @fastEveryDayHint.
  ///
  /// In en, this message translates to:
  /// **'Fasting every day is discouraged. The best fast is every other day.'**
  String get fastEveryDayHint;

  /// No description provided for @fastArafahHint.
  ///
  /// In en, this message translates to:
  /// **'For everyone who is not on Hajj'**
  String get fastArafahHint;

  /// No description provided for @sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get sunset;

  /// No description provided for @sunHighest.
  ///
  /// In en, this message translates to:
  /// **'Sun at its highest'**
  String get sunHighest;

  /// No description provided for @afterFajrPrayer.
  ///
  /// In en, this message translates to:
  /// **'After the Fajr prayer'**
  String get afterFajrPrayer;

  /// No description provided for @afterAsrPrayer.
  ///
  /// In en, this message translates to:
  /// **'After the Asr prayer'**
  String get afterAsrPrayer;

  /// No description provided for @forbiddenTimes.
  ///
  /// In en, this message translates to:
  /// **'Forbidden prayer times'**
  String get forbiddenTimes;

  /// No description provided for @noVoluntaryUntil.
  ///
  /// In en, this message translates to:
  /// **'No voluntary prayers until {time}'**
  String noVoluntaryUntil(String time);

  /// No description provided for @noVoluntaryAfter.
  ///
  /// In en, this message translates to:
  /// **'After {prayer}: no voluntary prayers until {time}'**
  String noVoluntaryAfter(String prayer, String time);

  /// No description provided for @forbiddenTimesHint.
  ///
  /// In en, this message translates to:
  /// **'This is about voluntary prayers. Most scholars hold that a late obligatory prayer is still prayed then. They differ on prayers with a reason, such as greeting the mosque.'**
  String get forbiddenTimesHint;

  /// No description provided for @forbiddenMinutesHint.
  ///
  /// In en, this message translates to:
  /// **'The minutes at sunrise, midday and sunset are estimates.'**
  String get forbiddenMinutesHint;

  /// No description provided for @whichPrayersAllowed.
  ///
  /// In en, this message translates to:
  /// **'Which prayers are allowed?'**
  String get whichPrayersAllowed;

  /// No description provided for @isAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get isAllowed;

  /// No description provided for @isNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get isNotAllowed;

  /// No description provided for @notAtThreeTimes.
  ///
  /// In en, this message translates to:
  /// **'Not at sunrise, midday and sunset'**
  String get notAtThreeTimes;

  /// No description provided for @allFourSchools.
  ///
  /// In en, this message translates to:
  /// **'All four schools'**
  String get allFourSchools;

  /// No description provided for @schoolsButHanafi.
  ///
  /// In en, this message translates to:
  /// **'Maliki, Shafi’i and Hanbali schools'**
  String get schoolsButHanafi;

  /// No description provided for @schoolHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi school'**
  String get schoolHanafi;

  /// No description provided for @schoolsButShafii.
  ///
  /// In en, this message translates to:
  /// **'Hanafi, Maliki and Hanbali schools'**
  String get schoolsButShafii;

  /// No description provided for @shafiiAndOthers.
  ///
  /// In en, this message translates to:
  /// **'Shafi’i school, and Ibn Taymiyya, Ibn al-Qayyim, Ibn Baz and Ibn Uthaymin'**
  String get shafiiAndOthers;

  /// No description provided for @todaysAsr.
  ///
  /// In en, this message translates to:
  /// **'Today’s Asr, even while the sun sets'**
  String get todaysAsr;

  /// No description provided for @todaysAsrNote.
  ///
  /// In en, this message translates to:
  /// **'Whoever prays one rak’a of it before sunset has reached it. Do not put it off until then.'**
  String get todaysAsrNote;

  /// No description provided for @funeralAfterFajrAsr.
  ///
  /// In en, this message translates to:
  /// **'The funeral prayer after Fajr and Asr'**
  String get funeralAfterFajrAsr;

  /// No description provided for @funeralNote.
  ///
  /// In en, this message translates to:
  /// **'At sunrise, midday and sunset the schools differ.'**
  String get funeralNote;

  /// No description provided for @missedPrayer.
  ///
  /// In en, this message translates to:
  /// **'A missed obligatory prayer'**
  String get missedPrayer;

  /// No description provided for @missedPrayerNote.
  ///
  /// In en, this message translates to:
  /// **'Whoever forgets a prayer prays it when they remember it.'**
  String get missedPrayerNote;

  /// No description provided for @prayerWithReason.
  ///
  /// In en, this message translates to:
  /// **'A voluntary prayer with a reason'**
  String get prayerWithReason;

  /// No description provided for @prayerWithReasonNote.
  ///
  /// In en, this message translates to:
  /// **'Such as two rak’as on entering a mosque, or the eclipse prayer.'**
  String get prayerWithReasonNote;

  /// No description provided for @otherVoluntary.
  ///
  /// In en, this message translates to:
  /// **'Any other voluntary prayer'**
  String get otherVoluntary;

  /// No description provided for @otherVoluntaryNote.
  ///
  /// In en, this message translates to:
  /// **'Pray it before or after these times.'**
  String get otherVoluntaryNote;

  /// No description provided for @forbiddenExceptions.
  ///
  /// In en, this message translates to:
  /// **'Exceptions'**
  String get forbiddenExceptions;

  /// No description provided for @middayMaliki.
  ///
  /// In en, this message translates to:
  /// **'Midday is not a forbidden time in the Maliki school. In the Shafi’i school it is not one on Fridays.'**
  String get middayMaliki;

  /// No description provided for @meccaExceptions.
  ///
  /// In en, this message translates to:
  /// **'In Mecca the Shafi’i school allows prayer at any time. The Hanbali school allows the two rak’as after circling the Kaaba.'**
  String get meccaExceptions;

  /// No description provided for @whyForbidden.
  ///
  /// In en, this message translates to:
  /// **'Why these times?'**
  String get whyForbidden;

  /// No description provided for @whyForbiddenText.
  ///
  /// In en, this message translates to:
  /// **'When the sun rises and sets, people who worship it bow down to it. At midday Hell is stoked. So the Prophet ﷺ explained it.'**
  String get whyForbiddenText;

  /// No description provided for @forbiddenSummaryNote.
  ///
  /// In en, this message translates to:
  /// **'A short summary of the Kuwaiti Encyclopedia of Fiqh (volume 7) and the fiqh encyclopedia of dorar.net. No scholar has reviewed this page. Follow your school, or ask someone with knowledge.'**
  String get forbiddenSummaryNote;

  /// No description provided for @exportedWithout.
  ///
  /// In en, this message translates to:
  /// **'Backup saved. Too large to include: {names}'**
  String exportedWithout(String names);

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @hijriDays.
  ///
  /// In en, this message translates to:
  /// **'{days} {month}'**
  String hijriDays(String days, String month);

  /// No description provided for @yearDayHint.
  ///
  /// In en, this message translates to:
  /// **'Years when this month has no such day are skipped.'**
  String get yearDayHint;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @settingsLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Some settings were damaged'**
  String get settingsLostTitle;

  /// No description provided for @settingsLostBody.
  ///
  /// In en, this message translates to:
  /// **'They could not be read and are back to their defaults. Your alarms, bookmarks and reading progress were not touched. Please check your city and your reminders.'**
  String get settingsLostBody;

  /// No description provided for @damagedAlarms.
  ///
  /// In en, this message translates to:
  /// **'Some saved alarms are damaged and will not ring. Delete them and set them again.'**
  String get damagedAlarms;

  /// No description provided for @deleteDamagedAlarms.
  ///
  /// In en, this message translates to:
  /// **'Delete damaged alarms'**
  String get deleteDamagedAlarms;

  /// No description provided for @alarmsNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Your alarms could not be loaded. Close Ascend and open it again.'**
  String get alarmsNotLoaded;

  /// No description provided for @planFailed.
  ///
  /// In en, this message translates to:
  /// **'Reminders and alarms could not be updated'**
  String get planFailed;

  /// No description provided for @planFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Those already set still ring. Tap to try again.'**
  String get planFailedHint;

  /// No description provided for @errorLog.
  ///
  /// In en, this message translates to:
  /// **'Share error log'**
  String get errorLog;

  /// No description provided for @errorLogHint.
  ///
  /// In en, this message translates to:
  /// **'Helps to find a problem. It stays on this phone until you share it.'**
  String get errorLogHint;

  /// No description provided for @startFailed.
  ///
  /// In en, this message translates to:
  /// **'Ascend could not start'**
  String get startFailed;

  /// No description provided for @startFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing was deleted. Try again, or restart your phone.'**
  String get startFailedHint;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved.'**
  String get exportFailed;

  /// No description provided for @soundFailed.
  ///
  /// In en, this message translates to:
  /// **'This file could not be added. Try another audio file.'**
  String get soundFailed;

  /// No description provided for @deleteSound.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteSound(String name);

  /// No description provided for @deleteSoundHint.
  ///
  /// In en, this message translates to:
  /// **'Reminders and alarms that use it will play “{sound}” instead.'**
  String deleteSoundHint(String sound);

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @remindersAreOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get remindersAreOff;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @bellOneDay.
  ///
  /// In en, this message translates to:
  /// **'For this day only. After it, your settings apply again.'**
  String get bellOneDay;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @backupFrom.
  ///
  /// In en, this message translates to:
  /// **'This backup is from {date}.'**
  String backupFrom(String date);

  /// No description provided for @undoForDays.
  ///
  /// In en, this message translates to:
  /// **'You can undo this here for 7 days.'**
  String get undoForDays;

  /// No description provided for @resetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your fasting plan, time corrections, iqama times, reminders, the look of the app and all other settings go back to their defaults. Your location, language, alarms, bookmarks, reading progress and counts stay.'**
  String get resetConfirm;

  /// No description provided for @undoReplace.
  ///
  /// In en, this message translates to:
  /// **'Undo restore or reset'**
  String get undoReplace;

  /// No description provided for @backFrom.
  ///
  /// In en, this message translates to:
  /// **'Everything goes back to how it was on {date}.'**
  String backFrom(String date);

  /// No description provided for @undone.
  ///
  /// In en, this message translates to:
  /// **'Everything is back as it was'**
  String get undone;

  /// No description provided for @backupPrivate.
  ///
  /// In en, this message translates to:
  /// **'Anyone who has the file can read it, including your location.'**
  String get backupPrivate;

  /// No description provided for @notSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes not saved'**
  String get notSaved;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @notLoaded.
  ///
  /// In en, this message translates to:
  /// **'This could not be loaded.'**
  String get notLoaded;

  /// No description provided for @timeZoneUnknown.
  ///
  /// In en, this message translates to:
  /// **'Choose a time zone from the list.'**
  String get timeZoneUnknown;

  /// No description provided for @startAgainHint.
  ///
  /// In en, this message translates to:
  /// **'All counts of these athkar are cleared.'**
  String get startAgainHint;

  /// No description provided for @wrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Not right. Try again.'**
  String get wrongAnswer;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get colorOlive;

  /// No description provided for @ownColor.
  ///
  /// In en, this message translates to:
  /// **'Your own color'**
  String get ownColor;

  /// No description provided for @ownPicture.
  ///
  /// In en, this message translates to:
  /// **'Your own picture'**
  String get ownPicture;

  /// No description provided for @pictureFailed.
  ///
  /// In en, this message translates to:
  /// **'This picture could not be opened. Try another one.'**
  String get pictureFailed;

  /// No description provided for @accentShades.
  ///
  /// In en, this message translates to:
  /// **'Ascend takes its light and dark shades from it, so that text stays easy to read.'**
  String get accentShades;

  /// No description provided for @colorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorTeal;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorBrown;

  /// No description provided for @compassOffBy.
  ///
  /// In en, this message translates to:
  /// **'Only approximate: it can be off by {degrees}°.'**
  String compassOffBy(String degrees);

  /// No description provided for @qiblaAhead.
  ///
  /// In en, this message translates to:
  /// **'The Qibla is roughly ahead.'**
  String get qiblaAhead;

  /// No description provided for @searchLimited.
  ///
  /// In en, this message translates to:
  /// **'Only the first {count} verses are shown. Add a word to find fewer.'**
  String searchLimited(String count);

  /// No description provided for @fastDaysUndone.
  ///
  /// In en, this message translates to:
  /// **'Changes to single days were removed'**
  String get fastDaysUndone;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Settings are back to their defaults'**
  String get settingsReset;

  /// No description provided for @resetPage.
  ///
  /// In en, this message translates to:
  /// **'Reset this page'**
  String get resetPage;

  /// No description provided for @pageReset.
  ///
  /// In en, this message translates to:
  /// **'This page is back to its defaults'**
  String get pageReset;

  /// No description provided for @remindersOnHint.
  ///
  /// In en, this message translates to:
  /// **'For prayers, athkar, fasting and other times.'**
  String get remindersOnHint;

  /// No description provided for @remindersOffHint.
  ///
  /// In en, this message translates to:
  /// **'No reminder arrives. Alarms still ring, and the countdown stays.'**
  String get remindersOffHint;

  /// No description provided for @offsetBefore.
  ///
  /// In en, this message translates to:
  /// **'{offset} before'**
  String offsetBefore(String offset);

  /// No description provided for @offsetAfter.
  ///
  /// In en, this message translates to:
  /// **'{offset} after'**
  String offsetAfter(String offset);

  /// No description provided for @silentHint.
  ///
  /// In en, this message translates to:
  /// **'Arrives without sound or vibration.'**
  String get silentHint;

  /// No description provided for @soundHint.
  ///
  /// In en, this message translates to:
  /// **'Stays quiet while your phone is on silent or Do Not Disturb.'**
  String get soundHint;

  /// No description provided for @adhanHint.
  ///
  /// In en, this message translates to:
  /// **'Plays your whole recording at prayer time. You can stop it from the notification.'**
  String get adhanHint;

  /// No description provided for @addAdhanHint.
  ///
  /// In en, this message translates to:
  /// **'To hear the adhan, add your own recording under Sound.'**
  String get addAdhanHint;

  /// No description provided for @ownSoundsHint.
  ///
  /// In en, this message translates to:
  /// **'For the adhan and other sounds you added. 100% is as loud as your phone’s ringtone.'**
  String get ownSoundsHint;

  /// No description provided for @timeLeftHint.
  ///
  /// In en, this message translates to:
  /// **'When off, only the time of the prayer shows.'**
  String get timeLeftHint;

  /// No description provided for @expandHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe down on the notification to see them.'**
  String get expandHint;

  /// No description provided for @removeAfterHint.
  ///
  /// In en, this message translates to:
  /// **'Reminders in advance also disappear when their time comes.'**
  String get removeAfterHint;

  /// No description provided for @changeTo.
  ///
  /// In en, this message translates to:
  /// **'Change to {mode}'**
  String changeTo(String mode);

  /// No description provided for @methodHint.
  ///
  /// In en, this message translates to:
  /// **'Mostly changes Fajr and Isha. Choose the one your mosque uses.'**
  String get methodHint;

  /// No description provided for @madhabHint.
  ///
  /// In en, this message translates to:
  /// **'The schools differ on when Asr begins. With Hanafi it is later.'**
  String get madhabHint;

  /// No description provided for @shortNightsHint.
  ///
  /// In en, this message translates to:
  /// **'Matters far from the equator, where it may not get fully dark in summer.'**
  String get shortNightsHint;

  /// No description provided for @adjustmentsHint.
  ///
  /// In en, this message translates to:
  /// **'For a mosque that is always a few minutes earlier or later. Reminders and alarms move too.'**
  String get adjustmentsHint;

  /// No description provided for @gpsHint.
  ///
  /// In en, this message translates to:
  /// **'Your position stays on this phone.'**
  String get gpsHint;

  /// No description provided for @travelOnHint.
  ///
  /// In en, this message translates to:
  /// **'When you open Ascend in another place, the times follow by themselves.'**
  String get travelOnHint;

  /// No description provided for @travelNeedsGps.
  ///
  /// In en, this message translates to:
  /// **'Works after you tap Use my location.'**
  String get travelNeedsGps;

  /// No description provided for @zoneOf.
  ///
  /// In en, this message translates to:
  /// **'{city} time'**
  String zoneOf(String city);

  /// No description provided for @coordinatesHint.
  ///
  /// In en, this message translates to:
  /// **'For places that are not in the list. South and west are negative.'**
  String get coordinatesHint;

  /// No description provided for @alarmDefaultsShared.
  ///
  /// In en, this message translates to:
  /// **'Volume and quiet start apply to all alarms.'**
  String get alarmDefaultsShared;

  /// No description provided for @volumeRampHint.
  ///
  /// In en, this message translates to:
  /// **'The alarm gets louder over this time instead of starting at full volume.'**
  String get volumeRampHint;

  /// No description provided for @challengeHint.
  ///
  /// In en, this message translates to:
  /// **'Harder to do half asleep. Snoozing needs neither.'**
  String get challengeHint;

  /// No description provided for @anchorHint.
  ///
  /// In en, this message translates to:
  /// **'Moves with this time from day to day.'**
  String get anchorHint;

  /// No description provided for @labelHint.
  ///
  /// In en, this message translates to:
  /// **'Shown while it rings.'**
  String get labelHint;

  /// No description provided for @noSnoozeHint.
  ///
  /// In en, this message translates to:
  /// **'The alarm has no snooze button.'**
  String get noSnoozeHint;

  /// No description provided for @snoozeLimitHint.
  ///
  /// In en, this message translates to:
  /// **'An alarm that nobody stops for 10 minutes snoozes by itself, until these are used up.'**
  String get snoozeLimitHint;

  /// No description provided for @hijriMonthsHint.
  ///
  /// In en, this message translates to:
  /// **'Follows your Hijri calendar settings.'**
  String get hijriMonthsHint;

  /// No description provided for @widgetLook.
  ///
  /// In en, this message translates to:
  /// **'Appearance of both widgets'**
  String get widgetLook;

  /// No description provided for @opacityHint.
  ///
  /// In en, this message translates to:
  /// **'At {percent} your wallpaper shows through.'**
  String opacityHint(String percent);

  /// No description provided for @morningEndsHint.
  ///
  /// In en, this message translates to:
  /// **'Home offers the morning athkar from Fajr until then.'**
  String get morningEndsHint;

  /// No description provided for @eveningHint.
  ///
  /// In en, this message translates to:
  /// **'Home offers the evening athkar between these times.'**
  String get eveningHint;

  /// No description provided for @arrivesAfter.
  ///
  /// In en, this message translates to:
  /// **'Arrives after {prayer}.'**
  String arrivesAfter(String prayer);

  /// No description provided for @tapOpensAthkar.
  ///
  /// In en, this message translates to:
  /// **'A tap opens the athkar.'**
  String get tapOpensAthkar;

  /// No description provided for @athkarSoundHint.
  ///
  /// In en, this message translates to:
  /// **'Sound and vibration are those of “All prayers” in the notification settings.'**
  String get athkarSoundHint;

  /// No description provided for @dailyResetOffHint.
  ///
  /// In en, this message translates to:
  /// **'Counts stay until you choose Start again. The dhikr counter still clears at Fajr.'**
  String get dailyResetOffHint;

  /// No description provided for @counterSettings.
  ///
  /// In en, this message translates to:
  /// **'Counter settings'**
  String get counterSettings;

  /// No description provided for @keepAwakeHint.
  ///
  /// In en, this message translates to:
  /// **'Uses more battery.'**
  String get keepAwakeHint;

  /// No description provided for @goToPageOrJuz.
  ///
  /// In en, this message translates to:
  /// **'Go to a page or juz'**
  String get goToPageOrJuz;

  /// No description provided for @languageHint.
  ///
  /// In en, this message translates to:
  /// **'For the app, notifications and widgets.'**
  String get languageHint;

  /// No description provided for @showsTime.
  ///
  /// In en, this message translates to:
  /// **'Shows {time}.'**
  String showsTime(String time);

  /// No description provided for @firstWeekdayHint.
  ///
  /// In en, this message translates to:
  /// **'For calendars and lists of days.'**
  String get firstWeekdayHint;

  /// No description provided for @thicknessHint.
  ///
  /// In en, this message translates to:
  /// **'For the bars and rings of the athkar and the Quran.'**
  String get thicknessHint;

  /// No description provided for @animationSpeedHint.
  ///
  /// In en, this message translates to:
  /// **'Higher is faster. There is no animation while your phone reduces motion.'**
  String get animationSpeedHint;

  /// No description provided for @calendarSystemHint.
  ///
  /// In en, this message translates to:
  /// **'They can differ by a day or two.'**
  String get calendarSystemHint;

  /// No description provided for @rescheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Try this if something did not arrive. Your settings stay as they are.'**
  String get rescheduleHint;

  /// No description provided for @nothingReplaced.
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed, because the way back could not be saved. Free some storage and try again.'**
  String get nothingReplaced;

  /// No description provided for @undoFailed.
  ///
  /// In en, this message translates to:
  /// **'This could not be undone.'**
  String get undoFailed;

  /// No description provided for @qiblaNeedsPlace.
  ///
  /// In en, this message translates to:
  /// **'Choose your location to see the Qibla.'**
  String get qiblaNeedsPlace;

  /// No description provided for @satellites.
  ///
  /// In en, this message translates to:
  /// **'Satellites'**
  String get satellites;

  /// No description provided for @satellitesSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get satellitesSearching;

  /// No description provided for @satellitesFound.
  ///
  /// In en, this message translates to:
  /// **'Within {distance} · {used} of {inView} used'**
  String satellitesFound(String distance, String used, String inView);

  /// No description provided for @satellitesWithin.
  ///
  /// In en, this message translates to:
  /// **'Within {distance}. This phone does not tell how many satellites it uses.'**
  String satellitesWithin(String distance);

  /// No description provided for @satellitesInView.
  ///
  /// In en, this message translates to:
  /// **'In view: {inView}. It works best outside or near a window.'**
  String satellitesInView(String inView);

  /// No description provided for @satellitesLastPosition.
  ///
  /// In en, this message translates to:
  /// **'Time since the last position: {time}'**
  String satellitesLastPosition(String time);

  /// No description provided for @satellitesWithout.
  ///
  /// In en, this message translates to:
  /// **'Without them, the Qibla can be off by up to {degrees}° here.'**
  String satellitesWithout(String degrees);

  /// No description provided for @satellitesNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allow your exact location to use satellites. It stays on this phone.'**
  String get satellitesNotAllowed;

  /// No description provided for @satellitesOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off on this phone. Tap to turn it on.'**
  String get satellitesOff;

  /// No description provided for @satellitesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot receive satellites. The place you chose is used.'**
  String get satellitesUnavailable;

  /// No description provided for @memorize.
  ///
  /// In en, this message translates to:
  /// **'Memorize'**
  String get memorize;

  /// No description provided for @memorizeIntro.
  ///
  /// In en, this message translates to:
  /// **'Learn a few verses, and Ascend brings them back before you forget them.'**
  String get memorizeIntro;

  /// No description provided for @memorizeTeacher.
  ///
  /// In en, this message translates to:
  /// **'Ascend cannot hear you. Learn the pronunciation with a teacher.'**
  String get memorizeTeacher;

  /// No description provided for @memorizeChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose what to learn'**
  String get memorizeChoose;

  /// No description provided for @memorizeNone.
  ///
  /// In en, this message translates to:
  /// **'Start with a short surah'**
  String get memorizeNone;

  /// No description provided for @ofVerses.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} verses'**
  String ofVerses(String count, String total);

  /// No description provided for @addVerses.
  ///
  /// In en, this message translates to:
  /// **'Add verses'**
  String get addVerses;

  /// No description provided for @someVerses.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get someVerses;

  /// No description provided for @fromVerse.
  ///
  /// In en, this message translates to:
  /// **'From verse'**
  String get fromVerse;

  /// No description provided for @toVerse.
  ///
  /// In en, this message translates to:
  /// **'To verse'**
  String get toVerse;

  /// No description provided for @knowAlready.
  ///
  /// In en, this message translates to:
  /// **'I already know these'**
  String get knowAlready;

  /// No description provided for @knowAlreadyHint.
  ///
  /// In en, this message translates to:
  /// **'They come up for review over the next {count} days.'**
  String knowAlreadyHint(int count);

  /// No description provided for @memorizeFromHere.
  ///
  /// In en, this message translates to:
  /// **'Memorize from here'**
  String get memorizeFromHere;

  /// No description provided for @alreadyOnList.
  ///
  /// In en, this message translates to:
  /// **'These verses are already on your list.'**
  String get alreadyOnList;

  /// No description provided for @versesAdded.
  ///
  /// In en, this message translates to:
  /// **'{place} is on your list'**
  String versesAdded(String place);

  /// No description provided for @stopReviewing.
  ///
  /// In en, this message translates to:
  /// **'Stop reviewing'**
  String get stopReviewing;

  /// No description provided for @stopReviewingAsk.
  ///
  /// In en, this message translates to:
  /// **'Stop reviewing {place}? Its progress is deleted.'**
  String stopReviewingAsk(String place);

  /// No description provided for @stoppedReviewing.
  ///
  /// In en, this message translates to:
  /// **'{place} is no longer reviewed'**
  String stoppedReviewing(String place);

  /// No description provided for @learnRead.
  ///
  /// In en, this message translates to:
  /// **'Read the verse a few times, aloud if you can.'**
  String get learnRead;

  /// No description provided for @learnEveryOther.
  ///
  /// In en, this message translates to:
  /// **'Every other word is covered. Say the whole verse.'**
  String get learnEveryOther;

  /// No description provided for @learnFirstWord.
  ///
  /// In en, this message translates to:
  /// **'Only the first word shows.'**
  String get learnFirstWord;

  /// No description provided for @learnMemory.
  ///
  /// In en, this message translates to:
  /// **'Now from memory.'**
  String get learnMemory;

  /// No description provided for @learnJoined.
  ///
  /// In en, this message translates to:
  /// **'Now together with the verse before it.'**
  String get learnJoined;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get again;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @sayThenUncover.
  ///
  /// In en, this message translates to:
  /// **'Say the verse, then uncover it.'**
  String get sayThenUncover;

  /// No description provided for @showNextWord.
  ///
  /// In en, this message translates to:
  /// **'Show the next word'**
  String get showNextWord;

  /// No description provided for @showVerse.
  ///
  /// In en, this message translates to:
  /// **'Show the verse'**
  String get showVerse;

  /// No description provided for @howDidItGo.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get howDidItGo;

  /// No description provided for @neededHelp.
  ///
  /// In en, this message translates to:
  /// **'Needed help'**
  String get neededHelp;

  /// No description provided for @hesitated.
  ///
  /// In en, this message translates to:
  /// **'Hesitated'**
  String get hesitated;

  /// No description provided for @knewIt.
  ///
  /// In en, this message translates to:
  /// **'Knew it'**
  String get knewIt;

  /// No description provided for @comesBackIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Comes back in {count} days}}'**
  String comesBackIn(int count);

  /// No description provided for @comesBackTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Comes back tomorrow'**
  String get comesBackTomorrow;

  /// No description provided for @verseOf.
  ///
  /// In en, this message translates to:
  /// **'Verse {count} of {total}'**
  String verseOf(String count, String total);

  /// No description provided for @answersSaved.
  ///
  /// In en, this message translates to:
  /// **'Your answers so far are saved.'**
  String get answersSaved;

  /// No description provided for @coveredWord.
  ///
  /// In en, this message translates to:
  /// **'Covered word'**
  String get coveredWord;

  /// No description provided for @coveredVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse {verse}, covered'**
  String coveredVerse(String verse);

  /// No description provided for @doneForToday.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get doneForToday;

  /// No description provided for @versesReviewed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse reviewed} other{{count} verses reviewed}}'**
  String versesReviewed(int count);

  /// No description provided for @versesLearned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse learned} other{{count} verses learned}}'**
  String versesLearned(int count);

  /// No description provided for @nextDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Next: {place}, in {count} days}}'**
  String nextDue(String place, int count);

  /// No description provided for @nextTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Next: {place}, tomorrow'**
  String nextTomorrow(String place);

  /// No description provided for @surahFirm.
  ///
  /// In en, this message translates to:
  /// **'{surah} is firm'**
  String surahFirm(String surah);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @reviewVerses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Review 1 verse} other{Review {count} verses}}'**
  String reviewVerses(int count);

  /// No description provided for @learnVerses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Learn 1 new verse} other{Learn {count} new verses}}'**
  String learnVerses(int count);

  /// No description provided for @nothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due today. You can learn something new.'**
  String get nothingDue;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse is due tomorrow.} other{{count} verses are due tomorrow.}}'**
  String dueTomorrow(int count);

  /// No description provided for @aboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{About 1 minute} other{About {count} minutes}}'**
  String aboutMinutes(int count);

  /// No description provided for @hifzNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get hifzNotStarted;

  /// No description provided for @hifzLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get hifzLearning;

  /// No description provided for @hifzNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get hifzNeedsReview;

  /// No description provided for @hifzFirm.
  ///
  /// In en, this message translates to:
  /// **'Firm'**
  String get hifzFirm;

  /// No description provided for @hifzFirmMeaning.
  ///
  /// In en, this message translates to:
  /// **'Firm: every verse has stayed with you for two weeks.'**
  String get hifzFirmMeaning;

  /// No description provided for @timePerDay.
  ///
  /// In en, this message translates to:
  /// **'Time per day'**
  String get timePerDay;

  /// No description provided for @timePerDayHint.
  ///
  /// In en, this message translates to:
  /// **'When reviews fill this time, new verses wait.'**
  String get timePerDayHint;

  /// No description provided for @reviewEvery.
  ///
  /// In en, this message translates to:
  /// **'Review everything at least every {count} days'**
  String reviewEvery(int count);

  /// No description provided for @helpedBefore.
  ///
  /// In en, this message translates to:
  /// **'Underlined words needed help before.'**
  String get helpedBefore;

  /// No description provided for @hadithAscend.
  ///
  /// In en, this message translates to:
  /// **'The companion of the Quran will be told: “Recite and ascend, and recite with care as you did in the world.”'**
  String get hadithAscend;

  /// No description provided for @hadithAscendSource.
  ///
  /// In en, this message translates to:
  /// **'at-Tirmidhi 2914'**
  String get hadithAscendSource;

  /// No description provided for @hadithConstant.
  ///
  /// In en, this message translates to:
  /// **'The deeds dearest to Allah are the most constant, even if they are few.'**
  String get hadithConstant;

  /// No description provided for @hadithConstantSource.
  ///
  /// In en, this message translates to:
  /// **'al-Bukhari 6464'**
  String get hadithConstantSource;

  /// No description provided for @hadithKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going over the Quran. By Him in whose hand my soul is, it slips away faster than camels from their ropes.'**
  String get hadithKeepGoing;

  /// No description provided for @hadithKeepGoingSource.
  ///
  /// In en, this message translates to:
  /// **'al-Bukhari 5033'**
  String get hadithKeepGoingSource;

  /// No description provided for @zad.
  ///
  /// In en, this message translates to:
  /// **'Zad'**
  String get zad;

  /// No description provided for @zadLine.
  ///
  /// In en, this message translates to:
  /// **'What you read, learn and say'**
  String get zadLine;

  /// No description provided for @zadMeaning.
  ///
  /// In en, this message translates to:
  /// **'Zad means provision for a journey. The Quran says that the best provision is taqwa (al-Baqara 197).'**
  String get zadMeaning;

  /// No description provided for @readVerses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Read 1 verse} other{Read {count} verses}}'**
  String readVerses(int count);

  /// No description provided for @dhikrStep.
  ///
  /// In en, this message translates to:
  /// **'One round of dhikr or your athkar'**
  String get dhikrStep;

  /// No description provided for @carryOn.
  ///
  /// In en, this message translates to:
  /// **'Carry on where you stopped.'**
  String get carryOn;

  /// No description provided for @progressOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String progressOf(String count, String total);

  /// No description provided for @yourSurahs.
  ///
  /// In en, this message translates to:
  /// **'Your 114 surahs'**
  String get yourSurahs;

  /// No description provided for @versesReadLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{verse read} other{verses read}}'**
  String versesReadLabel(int count);

  /// No description provided for @versesKnownLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{verse known} other{verses known}}'**
  String versesKnownLabel(int count);

  /// No description provided for @lastFiveWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last 5 weeks'**
  String get lastFiveWeeks;

  /// No description provided for @restDayHint.
  ///
  /// In en, this message translates to:
  /// **'One missed day a week does not end your days in a row.'**
  String get restDayHint;

  /// No description provided for @showZad.
  ///
  /// In en, this message translates to:
  /// **'Show Zad'**
  String get showZad;

  /// No description provided for @zadHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden everywhere. Your progress is kept.'**
  String get zadHidden;

  /// No description provided for @dhikrThird.
  ///
  /// In en, this message translates to:
  /// **'Dhikr as a third step'**
  String get dhikrThird;

  /// No description provided for @stepsDoneToday.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} steps done today'**
  String stepsDoneToday(String done, String total);

  /// No description provided for @surahState.
  ///
  /// In en, this message translates to:
  /// **'{surah}, {state}, {verses}'**
  String surahState(String surah, String state, String verses);

  /// No description provided for @showOnHome.
  ///
  /// In en, this message translates to:
  /// **'Show on home'**
  String get showOnHome;

  /// No description provided for @showOnHomeHint.
  ///
  /// In en, this message translates to:
  /// **'The row leaves when today is done.'**
  String get showOnHomeHint;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @pauseHint.
  ///
  /// In en, this message translates to:
  /// **'Reviews wait and no reminder arrives. Your days stay.'**
  String get pauseHint;

  /// No description provided for @pauseOpen.
  ///
  /// In en, this message translates to:
  /// **'Until I continue'**
  String get pauseOpen;

  /// No description provided for @pauseUntilDate.
  ///
  /// In en, this message translates to:
  /// **'Until a date'**
  String get pauseUntilDate;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused. Your days stay as they are.'**
  String get paused;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Welcome back. Today starts with 1 verse.} other{Welcome back. Today starts with {count} verses.}}'**
  String welcomeBack(int count);

  /// No description provided for @hadithAway.
  ///
  /// In en, this message translates to:
  /// **'When a servant falls ill or travels, what they used to do at home and in good health is written for them.'**
  String get hadithAway;

  /// No description provided for @hadithAwaySource.
  ///
  /// In en, this message translates to:
  /// **'al-Bukhari 2996'**
  String get hadithAwaySource;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @remindAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'After a prayer'**
  String get remindAfterPrayer;

  /// No description provided for @remindAtTime.
  ///
  /// In en, this message translates to:
  /// **'At a time'**
  String get remindAtTime;

  /// No description provided for @remindOnce.
  ///
  /// In en, this message translates to:
  /// **'Once a day at most, and not when you are done.'**
  String get remindOnce;

  /// No description provided for @remindQuiet.
  ///
  /// In en, this message translates to:
  /// **'This falls in your quiet hours, so no reminder arrives.'**
  String get remindQuiet;

  /// No description provided for @dueForReview.
  ///
  /// In en, this message translates to:
  /// **'{place} is due for review'**
  String dueForReview(String place);

  /// No description provided for @readyToLearn.
  ///
  /// In en, this message translates to:
  /// **'{place} is ready to learn'**
  String readyToLearn(String place);

  /// No description provided for @narrated.
  ///
  /// In en, this message translates to:
  /// **'Narrated'**
  String get narrated;

  /// No description provided for @yourOwnGoal.
  ///
  /// In en, this message translates to:
  /// **'Your own goal'**
  String get yourOwnGoal;

  /// No description provided for @challengeKahf.
  ///
  /// In en, this message translates to:
  /// **'Ten verses of al-Kahf'**
  String get challengeKahf;

  /// No description provided for @challengeKahfTask.
  ///
  /// In en, this message translates to:
  /// **'Learn the first ten.'**
  String get challengeKahfTask;

  /// No description provided for @challengeBaqara.
  ///
  /// In en, this message translates to:
  /// **'The end of al-Baqara'**
  String get challengeBaqara;

  /// No description provided for @challengeBaqaraTask.
  ///
  /// In en, this message translates to:
  /// **'Learn the last two verses.'**
  String get challengeBaqaraTask;

  /// No description provided for @challengeMulk.
  ///
  /// In en, this message translates to:
  /// **'Al-Mulk'**
  String get challengeMulk;

  /// No description provided for @challengeMulkTask.
  ///
  /// In en, this message translates to:
  /// **'Learn its 30 verses, one a day.'**
  String get challengeMulkTask;

  /// No description provided for @challengeJuzAmma.
  ///
  /// In en, this message translates to:
  /// **'Juz Amma'**
  String get challengeJuzAmma;

  /// No description provided for @challengeJuzAmmaTask.
  ///
  /// In en, this message translates to:
  /// **'Learn its 37 surahs, as slowly as you like.'**
  String get challengeJuzAmmaTask;

  /// No description provided for @challengeMonth.
  ///
  /// In en, this message translates to:
  /// **'The Quran in a month'**
  String get challengeMonth;

  /// No description provided for @challengeMonthTask.
  ///
  /// In en, this message translates to:
  /// **'About 20 pages a day.'**
  String get challengeMonthTask;

  /// No description provided for @challengeRamadan.
  ///
  /// In en, this message translates to:
  /// **'The Quran in Ramadan'**
  String get challengeRamadan;

  /// No description provided for @challengeRamadanTask.
  ///
  /// In en, this message translates to:
  /// **'Read it all this month.'**
  String get challengeRamadanTask;

  /// No description provided for @challengeSteady.
  ///
  /// In en, this message translates to:
  /// **'Small and steady'**
  String get challengeSteady;

  /// No description provided for @challengeSteadyTask.
  ///
  /// In en, this message translates to:
  /// **'One step on 30 days.'**
  String get challengeSteadyTask;

  /// No description provided for @challengeFirm.
  ///
  /// In en, this message translates to:
  /// **'Firm again'**
  String get challengeFirm;

  /// No description provided for @challengeFirmTask.
  ///
  /// In en, this message translates to:
  /// **'Review everything that needs it.'**
  String get challengeFirmTask;

  /// No description provided for @challengeMornings.
  ///
  /// In en, this message translates to:
  /// **'A week of mornings'**
  String get challengeMornings;

  /// No description provided for @challengeMorningsTask.
  ///
  /// In en, this message translates to:
  /// **'Your morning athkar on 7 days.'**
  String get challengeMorningsTask;

  /// No description provided for @challengeLengthHint.
  ///
  /// In en, this message translates to:
  /// **'The number of days is a suggestion. You can change it.'**
  String get challengeLengthHint;

  /// No description provided for @stopChallenge.
  ///
  /// In en, this message translates to:
  /// **'Stop challenge'**
  String get stopChallenge;

  /// No description provided for @challengeProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String challengeProgress(int done, int total);

  /// No description provided for @challengeOver.
  ///
  /// In en, this message translates to:
  /// **'The days are over, and what you did stays. Carry on?'**
  String get challengeOver;

  /// No description provided for @carryOnButton.
  ///
  /// In en, this message translates to:
  /// **'Carry on'**
  String get carryOnButton;

  /// No description provided for @finishHere.
  ///
  /// In en, this message translates to:
  /// **'Finish here'**
  String get finishHere;

  /// No description provided for @challengeComplete.
  ///
  /// In en, this message translates to:
  /// **'Challenge complete: {name}'**
  String challengeComplete(String name);

  /// No description provided for @inviteToChallenge.
  ///
  /// In en, this message translates to:
  /// **'Invite someone to this challenge'**
  String get inviteToChallenge;

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}, in Ascend: {link}'**
  String inviteMessage(String name, String link);

  /// No description provided for @inviteHint.
  ///
  /// In en, this message translates to:
  /// **'The link holds only the name of the challenge.'**
  String get inviteHint;

  /// No description provided for @unknownChallenge.
  ///
  /// In en, this message translates to:
  /// **'This challenge is not in your Ascend. An update may help.'**
  String get unknownChallenge;

  /// No description provided for @milestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestones;

  /// No description provided for @milestoneSurahs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{First surah by heart} other{{count} surahs by heart}}'**
  String milestoneSurahs(int count);

  /// No description provided for @milestoneJuzAmma.
  ///
  /// In en, this message translates to:
  /// **'Juz Amma by heart'**
  String get milestoneJuzAmma;

  /// No description provided for @milestoneJuz.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 juz by heart} other{{count} juz by heart}}'**
  String milestoneJuz(int count);

  /// No description provided for @milestoneWholeQuran.
  ///
  /// In en, this message translates to:
  /// **'The whole Quran by heart'**
  String get milestoneWholeQuran;

  /// No description provided for @milestoneTeacher.
  ///
  /// In en, this message translates to:
  /// **'Recite it to a teacher who can confirm it.'**
  String get milestoneTeacher;

  /// No description provided for @milestoneReading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You read the whole Quran} other{You read the whole Quran {count} times}}'**
  String milestoneReading(int count);

  /// No description provided for @noMilestones.
  ///
  /// In en, this message translates to:
  /// **'The first one comes with your first surah.'**
  String get noMilestones;

  /// No description provided for @hadithLastTwo.
  ///
  /// In en, this message translates to:
  /// **'Whoever recites the last two verses of al-Baqara in a night, they suffice them.'**
  String get hadithLastTwo;

  /// No description provided for @hadithLastTwoSource.
  ///
  /// In en, this message translates to:
  /// **'al-Bukhari 5009, Muslim 807'**
  String get hadithLastTwoSource;

  /// No description provided for @hadithKahf.
  ///
  /// In en, this message translates to:
  /// **'Whoever memorizes ten verses from the beginning of al-Kahf is protected from the Dajjal.'**
  String get hadithKahf;

  /// No description provided for @hadithKahfSource.
  ///
  /// In en, this message translates to:
  /// **'Muslim 809'**
  String get hadithKahfSource;

  /// No description provided for @hadithMulk.
  ///
  /// In en, this message translates to:
  /// **'A surah of thirty verses in the Quran interceded for a man until he was forgiven. It is Al-Mulk.'**
  String get hadithMulk;

  /// No description provided for @hadithMulkSource.
  ///
  /// In en, this message translates to:
  /// **'at-Tirmidhi 2891'**
  String get hadithMulkSource;

  /// No description provided for @hadithMonth.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ told Abdullah ibn Amr to recite the Quran in a month. When he said that he could do more, he told him seven days, and not less.'**
  String get hadithMonth;

  /// No description provided for @hadithMonthSource.
  ///
  /// In en, this message translates to:
  /// **'al-Bukhari 5054'**
  String get hadithMonthSource;

  /// No description provided for @hadithRamadan.
  ///
  /// In en, this message translates to:
  /// **'Jibril met the Prophet ﷺ every night of Ramadan and studied the Quran with him.'**
  String get hadithRamadan;

  /// No description provided for @hadithRamadanSource.
  ///
  /// In en, this message translates to:
  /// **'al-Bukhari 1902, Muslim 2308'**
  String get hadithRamadanSource;

  /// No description provided for @challengeLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get challengeLength;

  /// No description provided for @challengeRamadanLater.
  ///
  /// In en, this message translates to:
  /// **'It can be started in Ramadan.'**
  String get challengeRamadanLater;

  /// No description provided for @challengeNothingToReview.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs review now.'**
  String get challengeNothingToReview;

  /// No description provided for @editAlarm.
  ///
  /// In en, this message translates to:
  /// **'Edit alarm'**
  String get editAlarm;

  /// No description provided for @wakeForFajr.
  ///
  /// In en, this message translates to:
  /// **'Wake up for Fajr?'**
  String get wakeForFajr;

  /// No description provided for @wakeForFajrReason.
  ///
  /// In en, this message translates to:
  /// **'An alarm rings until you stop it. The bells on the home screen only send a notification.'**
  String get wakeForFajrReason;

  /// No description provided for @wakeForFajrHint.
  ///
  /// In en, this message translates to:
  /// **'You can change it later under Alarms.'**
  String get wakeForFajrHint;

  /// No description provided for @countAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to count.'**
  String get countAnywhere;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @showNames.
  ///
  /// In en, this message translates to:
  /// **'Show names'**
  String get showNames;

  /// No description provided for @showStars.
  ///
  /// In en, this message translates to:
  /// **'Show stars'**
  String get showStars;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @athkarCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dhikr} other{{count} athkar}}'**
  String athkarCount(int count);

  /// No description provided for @onTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get onTime;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @chooseDays.
  ///
  /// In en, this message translates to:
  /// **'Choose days'**
  String get chooseDays;

  /// No description provided for @wholeMonth.
  ///
  /// In en, this message translates to:
  /// **'Whole month'**
  String get wholeMonth;

  /// No description provided for @firstTenDays.
  ///
  /// In en, this message translates to:
  /// **'First 10 days'**
  String get firstTenDays;

  /// No description provided for @lastTenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 10 days'**
  String get lastTenDays;

  /// No description provided for @firstTenDaysOf.
  ///
  /// In en, this message translates to:
  /// **'First 10 days of {month}'**
  String firstTenDaysOf(String month);

  /// No description provided for @lastTenDaysOf.
  ///
  /// In en, this message translates to:
  /// **'Last 10 days of {month}'**
  String lastTenDaysOf(String month);

  /// No description provided for @arrangeHome.
  ///
  /// In en, this message translates to:
  /// **'Arrange home'**
  String get arrangeHome;

  /// No description provided for @arrangeHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Hold a card on home to move it to another place.'**
  String get arrangeHomeHint;

  /// No description provided for @hideCard.
  ///
  /// In en, this message translates to:
  /// **'Hide {name}'**
  String hideCard(String name);

  /// No description provided for @halfWidth.
  ///
  /// In en, this message translates to:
  /// **'Half width'**
  String get halfWidth;

  /// No description provided for @fullWidth.
  ///
  /// In en, this message translates to:
  /// **'Full width'**
  String get fullWidth;

  /// No description provided for @hiddenCards.
  ///
  /// In en, this message translates to:
  /// **'Hidden cards'**
  String get hiddenCards;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'pt',
    'ru',
    'tr',
    'ur',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

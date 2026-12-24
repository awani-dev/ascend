// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'Gebete';

  @override
  String get navQuran => 'Koran';

  @override
  String get navAthkar => 'Adhkar';

  @override
  String get navAlarms => 'Wecker';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Sonnenaufgang';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get midnight => 'Mitternacht';

  @override
  String get lastThird => 'Letztes Drittel der Nacht';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '$count Minute',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '$count Stunde',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden',
      one: '$count Sekunde',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'Als Nächstes:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer um $time, noch $duration';
  }

  @override
  String atTimeOf(String name) {
    return 'Zum Zeitpunkt: $name';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$offset vor $name';
  }

  @override
  String afterTime(String offset, String name) {
    return '$offset nach $name';
  }

  @override
  String prayerNow(String prayer) {
    return 'Es ist Zeit für $prayer';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day. $month $year n. H.';
  }

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi ath-Thani';

  @override
  String get hijriMonth5 => 'Dschumada al-Ula';

  @override
  String get hijriMonth6 => 'Dschumada al-Achira';

  @override
  String get hijriMonth7 => 'Radschab';

  @override
  String get hijriMonth8 => 'Schaban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Schawwal';

  @override
  String get hijriMonth11 => 'Dhul-Qada';

  @override
  String get hijriMonth12 => 'Dhul-Hiddscha';

  @override
  String get eventNewYear => 'Islamisches Neujahr';

  @override
  String get eventAshura => 'Aschura-Tag';

  @override
  String get eventRamadan => 'Beginn des Ramadan';

  @override
  String get eventArafah => 'Tag von Arafat';

  @override
  String get eventEidFitr => 'Eid al-Fitr';

  @override
  String get eventEidAdha => 'Eid al-Adha';

  @override
  String get eventWhiteDay => 'Weißer Tag';

  @override
  String get today => 'Heute';

  @override
  String get day => 'Tag';

  @override
  String get previousDay => 'Vorheriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get monthTable => 'Ganzen Monat ansehen';

  @override
  String get calendar => 'Kalender';

  @override
  String get chooseLocation => 'Ort wählen';

  @override
  String get locationNeeded => 'Wähle deinen Ort, um Gebetszeiten zu sehen.';

  @override
  String get timesUnavailable =>
      'Für diesen Tag lassen sich hier keine Gebetszeiten berechnen.';

  @override
  String untilTime(String time) {
    return 'Bis $time';
  }

  @override
  String iqamaAt(String time) {
    return 'Iqama $time';
  }

  @override
  String movedTo(String place) {
    return 'Du bist anscheinend in $place.';
  }

  @override
  String get update => 'Aktualisieren';

  @override
  String get qibla => 'Qibla';

  @override
  String degreesFromNorth(int degrees) {
    return '$degrees° von Norden';
  }

  @override
  String get noCompass =>
      'Dieses Handy hat keinen Kompass. Nutze den Winkel von Norden.';

  @override
  String get facingQibla => 'Du blickst zur Qibla.';

  @override
  String get compassHint =>
      'Halte das Handy flach und fern von Metall und Magneten.';

  @override
  String get newAlarm => 'Neuer Wecker';

  @override
  String get noAlarms =>
      'Stelle einen Wecker rund um ein Gebet, etwa 30 Minuten vor Fajr. Er wandert jeden Tag mit der Gebetszeit.';

  @override
  String get alarmDeleted => 'Wecker gelöscht';

  @override
  String get undo => 'Rückgängig';

  @override
  String get once => 'Einmal';

  @override
  String get everyDay => 'Jeden Tag';

  @override
  String get ringsOnce => 'Keine Tage gewählt, also klingelt er einmal.';

  @override
  String nextRings(String date, String time) {
    return 'Klingelt als Nächstes: $date, $time';
  }

  @override
  String get noNextRing => 'Wähle deinen Ort, um zu sehen, wann er klingelt.';

  @override
  String get anchor => 'Ausgehend von';

  @override
  String get before => 'Vorher';

  @override
  String get after => 'Nachher';

  @override
  String get offset => 'Wie lange';

  @override
  String get repeat => 'Wiederholen';

  @override
  String get label => 'Name';

  @override
  String get vibrate => 'Vibrieren';

  @override
  String get snooze => 'Schlummern';

  @override
  String get dismiss => 'Ausschalten';

  @override
  String get stop => 'Stopp';

  @override
  String get snoozeLength => 'Schlummerdauer';

  @override
  String get snoozeLimit => 'Erlaubtes Schlummern';

  @override
  String get challenge => 'Zum Ausschalten';

  @override
  String get challengeNone => 'Taste tippen';

  @override
  String get challengeShake => 'Handy schütteln';

  @override
  String get challengeMath => 'Rechenaufgabe lösen';

  @override
  String get challengeAndroidOnly =>
      'iPhone-Wecker zeigen immer die Stopp-Taste des Systems, daher gilt dies nur auf Android.';

  @override
  String get shakeToDismiss => 'Zum Ausschalten das Handy schütteln';

  @override
  String get solveToDismiss => 'Zum Ausschalten lösen';

  @override
  String get missedAlarm => 'Verpasster Wecker';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get choose => 'Auswählen';

  @override
  String get sound => 'Ton';

  @override
  String get soundChime => 'Glocke';

  @override
  String get soundSoft => 'Sanft';

  @override
  String get soundDawn => 'Morgenröte';

  @override
  String get pickAudio => 'Audio von diesem Gerät hinzufügen';

  @override
  String get iosSoundLimit =>
      'Das iPhone spielt Mitteilungstöne bis 30 Sekunden.';

  @override
  String increase(String label) {
    return '$label erhöhen';
  }

  @override
  String decrease(String label) {
    return '$label verringern';
  }

  @override
  String get morningAthkar => 'Morgen-Adhkar';

  @override
  String get eveningAthkar => 'Abend-Adhkar';

  @override
  String get athkarReminderBody => 'Tippen, um Ascend zu öffnen und zu lesen.';

  @override
  String get searchAthkar => 'Adhkar suchen';

  @override
  String get allAthkar => 'Alle Adhkar';

  @override
  String get timeForThis => 'Jetzt ist die Zeit dafür';

  @override
  String get noResults => 'Nichts gefunden';

  @override
  String get textSize => 'Textgröße';

  @override
  String get startAgain => 'Neu beginnen';

  @override
  String get progress => 'Fortschritt';

  @override
  String get sessionDone => 'Alles geschafft. Möge Allah es annehmen.';

  @override
  String get countRepetition => 'Eine Wiederholung zählen';

  @override
  String get searchQuran => 'Suren und Verse suchen';

  @override
  String get surahs => 'Suren';

  @override
  String get juz => 'Dschuz';

  @override
  String get bookmarks => 'Lesezeichen';

  @override
  String get meccan => 'Mekkanisch';

  @override
  String get medinan => 'Medinensisch';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verse',
      one: '$count Vers',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'Dschuz $number';
  }

  @override
  String hizbNumber(int number) {
    return 'Hizb $number';
  }

  @override
  String pageNumber(int number) {
    return 'Seite $number';
  }

  @override
  String get noBookmarks =>
      'Tippe beim Lesen auf einen Vers, um ein Lesezeichen zu setzen.';

  @override
  String get addBookmark => 'Lesezeichen setzen';

  @override
  String get removeBookmark => 'Lesezeichen entfernen';

  @override
  String get searchSettings => 'Einstellungen durchsuchen';

  @override
  String get location => 'Ort';

  @override
  String get useGps => 'Meinen Standort verwenden';

  @override
  String get locating => 'Standort wird gesucht…';

  @override
  String get searchCity => 'Stadt suchen';

  @override
  String get coordinates => 'Koordinaten';

  @override
  String get enterCoordinates => 'Koordinaten eingeben';

  @override
  String get useCoordinates => 'Diese Koordinaten verwenden';

  @override
  String get latitude => 'Breitengrad';

  @override
  String get longitude => 'Längengrad';

  @override
  String get timeZone => 'Zeitzone';

  @override
  String get invalidCoordinates =>
      'Der Breitengrad muss zwischen −90 und 90 liegen, der Längengrad zwischen −180 und 180.';

  @override
  String get locationDenied =>
      'Ascend hat keinen Standortzugriff. Suche deine Stadt oder erlaube den Zugriff in den Einstellungen.';

  @override
  String get locationOff =>
      'Der Standort ist auf diesem Handy aus. Schalte ihn ein oder suche deine Stadt.';

  @override
  String get locationFailed =>
      'Dein Standort wurde nicht gefunden. Versuche es im Freien oder suche deine Stadt.';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get autoUpdateLocation => 'Auf Reisen aktualisieren';

  @override
  String get autoUpdateLocationHint =>
      'Wenn aus, fragt Ascend, bevor dein Ort geändert wird.';

  @override
  String get checkMethod =>
      'Du bist in einem anderen Land. Prüfe die Berechnungsmethode in den Einstellungen.';

  @override
  String get calculation => 'Methode der Gebetszeiten';

  @override
  String get method => 'Methode';

  @override
  String get madhab => 'Asr-Zeit';

  @override
  String get madhabShafi => 'Standard (Schafii, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafi (später)';

  @override
  String get highLatitude => 'Hohe Breitengrade';

  @override
  String get automatic => 'Automatisch';

  @override
  String get middleOfNight => 'Mitte der Nacht';

  @override
  String get seventhOfNight => 'Ein Siebtel der Nacht';

  @override
  String get twilightAngle => 'Dämmerungswinkel';

  @override
  String get useSuggested => 'Auf Vorschlag für meine Region zurücksetzen';

  @override
  String get adjustments => 'Zeiten anpassen (Minuten)';

  @override
  String get iqama => 'Iqama';

  @override
  String get iqamaHint =>
      'Zeigt die Iqama-Zeit deiner Moschee, gerechnet ab dem Adhan.';

  @override
  String get off => 'Aus';

  @override
  String get display => 'Sprache und Anzeige';

  @override
  String get language => 'Sprache';

  @override
  String get use24Hour => '24-Stunden-Format';

  @override
  String get arabicDigits => 'Arabisch-indische Ziffern';

  @override
  String get firstWeekday => 'Erster Tag der Woche';

  @override
  String get appearance => 'Darstellung';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'Wie Handy';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get pureBlack => 'Reines Schwarz (OLED)';

  @override
  String get pureBlackHint => 'Schaltet im dunklen Design Pixel aus.';

  @override
  String get dynamicColor => 'Farben des Hintergrundbilds';

  @override
  String get dynamicColorHint => 'Ab Android 12.';

  @override
  String get accentColor => 'Akzentfarbe';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get allowReminders => 'Gebetserinnerungen';

  @override
  String get persistentNotification => 'Countdown-Mitteilung';

  @override
  String get persistentAndroidHint =>
      'Eine leise Benachrichtigung mit dem nächsten Gebet, die stehen bleibt. Wischst du sie weg, kommt sie zurück, solange dies an ist.';

  @override
  String get persistentIosHint =>
      'Das iPhone erlaubt keine dauerhafte Mitteilung. Ascend nutzt stattdessen eine Live-Aktivität. iOS beendet sie nach etwa 8 Stunden, und sie kehrt beim Öffnen zurück. Widgets sind immer aktuell.';

  @override
  String get showPersistent => 'Countdown zeigen';

  @override
  String get showLiveActivity => 'Live-Aktivität zeigen';

  @override
  String get showAllPrayers => 'Ausgeklappt alle Gebete zeigen';

  @override
  String get showOnLockScreen => 'Auf dem Sperrbildschirm zeigen';

  @override
  String get reminders => 'Erinnerungen';

  @override
  String get defaultForAll => 'Standard für alle Gebete';

  @override
  String get usesDefault => 'Wie Standard';

  @override
  String get useDefault => 'Standard verwenden';

  @override
  String get enabled => 'Erinnern';

  @override
  String get atTime => 'Zur Gebetszeit';

  @override
  String get delivery => 'Art des Hinweises';

  @override
  String get deliverySilent => 'Lautlos';

  @override
  String get deliveryStandard => 'Ton';

  @override
  String get deliveryAdhan => 'Ganzer Adhan';

  @override
  String get adhanPlaceholderHint =>
      'Ascend enthält keine Adhan-Aufnahme und spielt einen Platzhalterton. Füge unter Ton deine eigene Aufnahme hinzu.';

  @override
  String get quietHours => 'Ruhezeiten';

  @override
  String get quietHoursHint =>
      'Erinnerungen kommen, aber ohne Ton. Wecker klingeln immer.';

  @override
  String get from => 'Von';

  @override
  String get to => 'Bis';

  @override
  String get silenceAdhan => 'Adhan stummschalten';

  @override
  String get silenceAdhanHint => 'Der ganze Adhan kommt lautlos.';

  @override
  String get alarmDefaultsHint =>
      'Gilt für neue Wecker. Die Lautstärke gilt auf Android für alle Wecker.';

  @override
  String get volumeRamp => 'Lautstärke steigern über';

  @override
  String get morningEnds => 'Der Morgen endet mit';

  @override
  String get eveningStarts => 'Der Abend beginnt mit';

  @override
  String get eveningEnds => 'Der Abend endet mit';

  @override
  String reminderAfter(String prayer) {
    return 'Nach $prayer erinnern';
  }

  @override
  String get counter => 'Zähler';

  @override
  String get haptics => 'Beim Zählen vibrieren';

  @override
  String get dailyReset => 'Jeden Tag neu beginnen';

  @override
  String get dailyResetHint => 'Morgen und Abend beginnen bei Fajr von vorn.';

  @override
  String get font => 'Schrift';

  @override
  String get keepAwake => 'Bildschirm beim Lesen anlassen';

  @override
  String get resumeReading => 'Letzte Stelle merken';

  @override
  String get resumeReadingHint =>
      'Zeigt eine Taste, die zu deinem letzten Vers führt.';

  @override
  String get hijriCalendar => 'Hidschri-Kalender';

  @override
  String get maghribRule =>
      'Der Hidschri-Tag beginnt mit Maghrib, dann wechselt das Datum.';

  @override
  String get calendarSystem => 'Kalender';

  @override
  String get ummAlQura => 'Umm al-Qura';

  @override
  String get tabular => 'Fester Kalender';

  @override
  String get dayAdjustment => 'Um Tage anpassen';

  @override
  String get dayAdjustmentHint =>
      'Nutze dies, wenn der Monat bei dir an einem anderen Tag begann.';

  @override
  String get reliability => 'Wecker zuverlässig klingeln lassen';

  @override
  String get reliabilityAndroid =>
      'Erinnerungen und Wecker nutzen Androids exakte Wecker und werden nach einem Neustart wiederhergestellt. Manche Handys stoppen sie, wenn das Folgende nicht erlaubt ist.';

  @override
  String get reliabilityIos =>
      'Das iPhone hält bis zu 64 kommende Mitteilungen. Ascend füllt sie beim Öffnen auf und wenn iOS es im Hintergrund erlaubt. Öffne die App daher alle paar Tage.';

  @override
  String get permissions => 'Berechtigungen';

  @override
  String get permissionNotifications => 'Benachrichtigungen';

  @override
  String get permissionNotificationsWhy =>
      'Nötig für Erinnerungen und den Countdown.';

  @override
  String get permissionExact => 'Exakte Wecker';

  @override
  String get permissionExactWhy =>
      'Damit Erinnerungen auf die Minute genau kommen.';

  @override
  String get permissionFullScreen => 'Wecker im Vollbild';

  @override
  String get permissionFullScreenWhy =>
      'Zeigt einen klingelnden Wecker über dem Sperrbildschirm.';

  @override
  String get permissionSystemAlarms => 'Systemwecker';

  @override
  String get permissionSystemAlarmsWhy =>
      'Ab iOS 26 klingeln Wecker auch im Stummmodus. Ältere Versionen senden wiederholte Hinweise.';

  @override
  String get battery => 'Uneingeschränkter Akku';

  @override
  String get batteryWhy =>
      'Verhindert, dass das Handy Erinnerungen zum Stromsparen verzögert.';

  @override
  String get backgroundRefresh => 'Hintergrundaktualisierung';

  @override
  String get backgroundRefreshWhy =>
      'Damit iOS kommende Erinnerungen auffüllen kann.';

  @override
  String makerSettings(String maker) {
    return 'Hintergrundeinstellungen von $maker';
  }

  @override
  String get makerSettingsWhy =>
      'Dieses Handy kann Apps im Hintergrund stoppen. Erlaube Ascend, selbst zu starten.';

  @override
  String get allow => 'Erlauben';

  @override
  String get allowed => 'Erlaubt';

  @override
  String get open => 'Öffnen';

  @override
  String get rescheduleNow => 'Jetzt alles neu planen';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders Erinnerungen und $alarms Wecker geplant';
  }

  @override
  String get diagnostics => 'Als Nächstes geplant';

  @override
  String scheduledCount(int count) {
    return '$count beim System angemeldet';
  }

  @override
  String get fastingToday => 'Fastest du heute?';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get fasting => 'Fasten';

  @override
  String get notFasting => 'Kein Fasten';

  @override
  String get changeAnswer => 'Antwort ändern';

  @override
  String get northShort => 'N';

  @override
  String get preview => 'Vorschau';

  @override
  String get notificationTextHint =>
      'Der Text in Benachrichtigungen folgt der Schriftgröße deines Handys.';

  @override
  String get notificationIcon => 'Symbol der Benachrichtigung';

  @override
  String get iconMoon => 'Mond von heute Nacht';

  @override
  String get iconPrayer => 'Nächstes Gebet';

  @override
  String get iconSymbol => 'Ascend-Symbol';

  @override
  String get appIcon => 'App-Symbol';

  @override
  String get iconGraphite => 'Graphit';

  @override
  String get iconCobalt => 'Kobalt';

  @override
  String get iconNavy => 'Marine';

  @override
  String get iconWhite => 'Weiß';

  @override
  String get iconBlack => 'Schwarz';

  @override
  String get iconEmerald => 'Smaragd';

  @override
  String get iconDome => 'Kuppel';

  @override
  String get iconCrescent => 'Mondsichel';

  @override
  String get iconGateway => 'Tor';

  @override
  String get iconStar => 'Stern';

  @override
  String get appIconHint =>
      'Das neue Symbol erscheint kurz nach dem Verlassen der App.';

  @override
  String get notificationColor => 'Farbe der Benachrichtigung';

  @override
  String get iftarCountdown => 'Iftar-Countdown';

  @override
  String get iftarCountdownHint => 'An Fastentagen, von Fajr bis Maghrib.';

  @override
  String get showMoon => 'Mond neben dem Datum';

  @override
  String get reminderLook => 'Was Erinnerungen zeigen';

  @override
  String get reminderCountdownHint =>
      'Bei Erinnerungen im Voraus die Zeit bis zum Gebet.';

  @override
  String get popUp => 'Auf dem Bildschirm einblenden';

  @override
  String get popUpHint =>
      'Wenn aus, gehen Erinnerungen direkt in die Leiste. Der ganze Adhan und Wecker erscheinen immer, damit du sie stoppen kannst.';

  @override
  String get removeAfter => 'Entfernen nach';

  @override
  String get keepUntilDismissed => 'Bis sie weggewischt wird';

  @override
  String get colorAmber => 'Bernstein';

  @override
  String get colorNeutral => 'Neutral';

  @override
  String get tryNotification => 'Benachrichtigung testen';

  @override
  String get notificationsBlocked =>
      'Benachrichtigungen sind für Ascend aus. Schalte sie in den Handyeinstellungen ein.';

  @override
  String get phoneNotificationSettings =>
      'Benachrichtigungseinstellungen des Handys';

  @override
  String get phoneNotificationSettingsHint =>
      'Einzelne Arten von Benachrichtigungen ein- oder ausschalten.';

  @override
  String get shownDetails => 'Zeigen';

  @override
  String get showHijriDate => 'Hidschri-Datum';

  @override
  String get showCity => 'Stadt';

  @override
  String get showSunrise => 'Sonnenaufgang in der Liste';

  @override
  String get showCountdown => 'Countdown';

  @override
  String get showPrayerList => 'Alle Gebetszeiten';

  @override
  String get showPrayerListHint =>
      'Braucht ein breites Widget, etwa 4 Spalten.';

  @override
  String get homeWidget => 'Startbildschirm-Widget';

  @override
  String get addWidget => 'Zum Startbildschirm hinzufügen';

  @override
  String get addWidgetFailed =>
      'Dein Startbildschirm kann es von hier nicht hinzufügen. Halte ihn gedrückt und wähle Widgets.';

  @override
  String get background => 'Hintergrund';

  @override
  String get opacity => 'Deckkraft des Hintergrunds';

  @override
  String get askOnHome => 'Auf der Startseite fragen';

  @override
  String get askOnHomeHint =>
      'Fragt an jedem Tag außerhalb deines Plans. An Tagen des Plans läuft der Countdown bis Maghrib ohne Frage.';

  @override
  String get fastingRemindersHint =>
      'Diese Erinnerungen kommen an den Tagen deines Plans. Die zum Iftar kommen auch an anderen Tagen, wenn du Ja antwortest. Ruhezeiten machen auch sie lautlos.';

  @override
  String get suhoorReminder => 'Vor dem Ende von Suhur';

  @override
  String get iftarReminder => 'Vor dem Iftar';

  @override
  String get iftarNowReminder => 'Zum Iftar';

  @override
  String get fastingDays => 'Fastenplan';

  @override
  String get fastingDaysHint =>
      'An diesen Tagen geht Ascend davon aus, dass du fastest, bis du auf der Startseite Nein sagst. Eid und die Taschriq-Tage gehören nie dazu.';

  @override
  String get fastMondayThursday => 'Montags und donnerstags';

  @override
  String get fastWhiteDays => 'Weiße Tage';

  @override
  String get suhoor => 'Suhur';

  @override
  String get iftar => 'Iftar';

  @override
  String suhoorEndsIn(String time) {
    return 'Suhur endet in $time';
  }

  @override
  String iftarIn(String time) {
    return 'Iftar in $time';
  }

  @override
  String get breakFast => 'Zeit zum Fastenbrechen';

  @override
  String get remindersOff =>
      'Gebetserinnerungen sind aus, daher kommen auch diese nicht.';

  @override
  String get fastCompleted => 'Fasten vollendet';

  @override
  String get nextHolidays => 'Nächste Feiertage';

  @override
  String get holidaysHint =>
      'Die Daten sind berechnet. Die örtliche Mondsichtung kann sie um ein bis zwei Tage verschieben.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days Tagen',
      one: 'Morgen',
      zero: 'Heute',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'Countdown wechselt zum nächsten Gebet';

  @override
  String get nothingScheduled => 'Nichts geplant.';

  @override
  String get data => 'Deine Daten';

  @override
  String get exportSettings => 'Sichern';

  @override
  String get exportHint =>
      'Speichert alles in einer Datei: Einstellungen, Ort, Wecker, Fastenplan, Lesezeichen, Lesefortschritt, Zähler, eigene Töne und das App-Symbol.';

  @override
  String get exported => 'Sicherung gespeichert';

  @override
  String get importSettings => 'Sicherung wiederherstellen';

  @override
  String get imported => 'Sicherung wiederhergestellt';

  @override
  String get importFailed => 'Diese Datei ist keine Ascend-Sicherung.';

  @override
  String get resetSettings => 'Einstellungen zurücksetzen';

  @override
  String get resetHint =>
      'Stellt die Standardwerte her. Ort, Sprache, Wecker und Lesezeichen bleiben.';

  @override
  String get about => 'Über';

  @override
  String get version => 'Version';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get credits => 'Mitwirkende';

  @override
  String get offlinePromise =>
      'Ascend arbeitet vollständig auf deinem Handy. Es verbindet sich nie mit dem Internet.';

  @override
  String get welcome => 'Willkommen bei Ascend';

  @override
  String get whereAreYou => 'Wo bist du?';

  @override
  String get locationReason =>
      'Gebetszeiten hängen von deinem Standort ab. Er bleibt auf diesem Handy.';

  @override
  String get howCalculated => 'Wie werden die Zeiten berechnet?';

  @override
  String get methodReason =>
      'Dies ist die übliche Methode in deiner Region. Vergleiche sie mit deiner Moschee und ändere sie bei Bedarf.';

  @override
  String get stayOnTime => 'Pünktlich bleiben';

  @override
  String get permissionsReason =>
      'Erlaube dies, damit Erinnerungen und Wecker nie zu spät kommen. Du kannst es später in den Einstellungen ändern.';

  @override
  String get back => 'Zurück';

  @override
  String get start => 'Starten';

  @override
  String get channelReminders => 'Gebetserinnerungen';

  @override
  String get channelSilent => 'Lautlose Erinnerungen';

  @override
  String get channelAdhan => 'Ganzer Adhan';

  @override
  String get repeatWeekly => 'Wöchentlich';

  @override
  String get repeatInterval => 'Alle paar Tage';

  @override
  String get repeatMonthly => 'Monatlich';

  @override
  String get repeatDates => 'Gewählte Daten';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Wochen',
      one: 'Jede Woche',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Tage',
      one: 'Jeden Tag',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'Wie oft';

  @override
  String get startingOn => 'Ab';

  @override
  String monthlyOn(String days) {
    return 'Jeden Monat: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'Jeden Hidschri-Monat: $days';
  }

  @override
  String get hijriMonths => 'Hidschri-Monate verwenden';

  @override
  String get monthDayHint =>
      'Monate ohne den gewählten Tag werden übersprungen.';

  @override
  String get addDate => 'Datum hinzufügen';

  @override
  String get removeDate => 'Dieses Datum entfernen';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Daten',
      one: '$count Datum',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'Eigene Zeit für jeden Tag';

  @override
  String get noUpcoming => 'Kein kommender Tag. Wähle mindestens einen.';

  @override
  String get clockTime => 'Uhrzeit';

  @override
  String get ringAt => 'Klingelt um';

  @override
  String get duha => 'Duha';

  @override
  String get fajrEnded => 'Die Zeit von Fajr ist vorbei';

  @override
  String get otherTimes => 'Weitere Zeiten';

  @override
  String get duhaHint =>
      'Duha beginnt etwa 15 Minuten nach Sonnenaufgang und endet etwa 10 Minuten bevor die Sonne ihren höchsten Punkt überschreitet.';

  @override
  String get monochrome => 'Monochrom';

  @override
  String get tasbeeh => 'Dhikr-Zähler';

  @override
  String get tasbeehHint => 'Dhikr zählen, mit Quelle';

  @override
  String get afterPrayer => 'Nach dem Gebet';

  @override
  String get beforeSleep => 'Vor dem Schlafen';

  @override
  String get goal => 'Mein Ziel';

  @override
  String get noGoal => 'Kein Ziel';

  @override
  String get noNarratedCount =>
      'Hierfür ist keine Zahl überliefert, ein Ziel ist also deine eigene Wahl.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden geschafft',
      one: '$count Runde geschafft',
      zero: 'Noch keine Runde',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'Heute: $count';
  }

  @override
  String get undoCount => 'Eins zurück';

  @override
  String get moon => 'Mond';

  @override
  String get moonNew => 'Neumond';

  @override
  String get moonWaxingCrescent => 'Zunehmende Sichel';

  @override
  String get moonFirstQuarter => 'Erstes Viertel';

  @override
  String get moonWaxingGibbous => 'Zunehmender Mond';

  @override
  String get moonFull => 'Vollmond';

  @override
  String get moonWaningGibbous => 'Abnehmender Mond';

  @override
  String get moonLastQuarter => 'Letztes Viertel';

  @override
  String get moonWaningCrescent => 'Abnehmende Sichel';

  @override
  String moonLit(String percent) {
    return '$percent beleuchtet';
  }

  @override
  String get nextPhases => 'Nächste Phasen';

  @override
  String get moonHint =>
      'Für deine Zeitzone berechnet. Ein Hidschri-Monat beginnt mit der neuen Sichel, einen Tag oder mehr nach Neumond, daher weichen die Daten etwas ab.';

  @override
  String get chooseDhikr => 'Anderen Dhikr wählen';

  @override
  String get hapticStrength => 'Vibrationsstärke';

  @override
  String get hapticMilestones => 'Nur wenn eine Anzahl voll ist';

  @override
  String get hapticMilestonesHint =>
      'Vibriert am Ende eines Satzes oder einer Runde, nicht bei jedem Zählen.';

  @override
  String get hapticHint => 'Im Stummmodus gibt es keine Vibration.';

  @override
  String get hapticUnsupported => 'Dieses Gerät kann nicht vibrieren.';

  @override
  String resetToDefault(String label) {
    return '$label zurücksetzen';
  }

  @override
  String get motionAndProgress => 'Animation und Fortschritt';

  @override
  String get animationSpeed => 'Animationstempo';

  @override
  String get progressThickness => 'Dicke des Fortschrittsbalkens';

  @override
  String get tapToTry => 'Zum Testen auf die Zahl tippen';

  @override
  String get alarmVolume => 'Weckerlautstärke';

  @override
  String get adhanVolume => 'Adhan-Lautstärke';

  @override
  String get volumeHint =>
      'Ein Anteil der Lautstärke deines Handys, die weiterhin gilt.';

  @override
  String get listen => 'Anhören';

  @override
  String get custom => 'Eigener Wert';

  @override
  String numberRange(String min, String max) {
    return 'Von $min bis $max';
  }

  @override
  String get arabicFont => 'Arabische Schrift';

  @override
  String get interfaceFont => 'App-Schrift';

  @override
  String get phoneFont => 'Handyschrift';

  @override
  String get defaultLabel => 'Standard';

  @override
  String get fontSample => 'Die besten Worte sind das Gedenken an Allah.';

  @override
  String get interfaceFontHint =>
      'Für Menüs und Übersetzungen. Seitentitel behalten ihre Schrift. Schriften ohne arabische Buchstaben nutzen dafür die des Handys.';

  @override
  String get quranFontHint =>
      'Es werden nur Schriften mit allen Zeichen des Uthmani-Texts gezeigt.';

  @override
  String get minutesUnit => 'Minuten';

  @override
  String get hapticFollow => 'Berührungsvibration des Handys folgen';

  @override
  String get hapticFollowHint =>
      'Ist sie in den Handyeinstellungen aus, vibriert auch das Zählen nicht.';

  @override
  String get deliveryVibrate => 'Nur vibrieren';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationBrief => 'Kurz';

  @override
  String get vibrationNormal => 'Normal';

  @override
  String get vibrationLong => 'Lang';

  @override
  String get vibrationPulsing => 'Pulsierend';

  @override
  String get dnd => 'Stille beim Gebet';

  @override
  String get dndSwitch => 'Handy während des Gebets stummschalten';

  @override
  String get dndHint =>
      'Schaltet „Nicht stören“ zu jedem Gebet ein und danach aus. Hast du es selbst eingeschaltet, bleibt es an.';

  @override
  String get dndPrayers => 'Gebete';

  @override
  String get dndTimes => 'Zeiten';

  @override
  String get dndStart => 'Beginnt nach dem Adhan';

  @override
  String get dndLength => 'Dauert';

  @override
  String get dndFriday => 'Das Freitagsgebet dauert';

  @override
  String get dndTimesHint =>
      'Mit einer Iqama-Zeit beginnt es zur Iqama, freitags zu Dhuhr.';

  @override
  String get dndAllows => 'Was weiter durchkommt';

  @override
  String get dndPriority => 'Was mein Handy erlaubt';

  @override
  String get dndAlarmsOnly => 'Nur Wecker';

  @override
  String get dndAllowsHint =>
      'Wähle Personen und Apps in den „Nicht stören“-Einstellungen des Handys. Erinnerungen von Ascend bleiben in dieser Zeit still.';

  @override
  String get permissionDnd => 'Zugriff auf „Nicht stören“';

  @override
  String get permissionDndWhy =>
      'Damit Ascend „Nicht stören“ ein- und ausschalten kann.';

  @override
  String get dndTurnsOn => '„Nicht stören“ geht an';

  @override
  String get dndTurnsOff => '„Nicht stören“ geht aus';

  @override
  String get readingLayout => 'Layout';

  @override
  String get layoutFlowing => 'Fließtext';

  @override
  String get pageColor => 'Seitenfarbe';

  @override
  String get pageApp => 'App';

  @override
  String get pageSepia => 'Sepia';

  @override
  String get pageNight => 'Warmes Dunkel';

  @override
  String get goTo => 'Gehe zu';

  @override
  String get page => 'Seite';

  @override
  String get textAndPage => 'Text und Seite';

  @override
  String get copyVerse => 'Vers kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get continueReading => 'Weiterlesen';

  @override
  String get highLatitudeHint =>
      'Eine andere Einstellung für hohe Breitengrade kann helfen.';

  @override
  String get openCalculation => 'Methode der Gebetszeiten öffnen';

  @override
  String hoursShort(int count) {
    return '$count Std.';
  }

  @override
  String minutesShort(int count) {
    return '$count Min.';
  }

  @override
  String get firstReading => 'Meine Lesung';

  @override
  String get readings => 'Lesungen';

  @override
  String get readingsHint =>
      'Nur „Weiterlesen“ merkt sich deine Stelle und zählt für dein Ziel. Eine Sure, ein Lesezeichen oder ein Suchergebnis zu öffnen ändert nichts.';

  @override
  String get newReading => 'Neue Lesung';

  @override
  String get editReading => 'Lesung bearbeiten';

  @override
  String get readingName => 'Name';

  @override
  String get readingNameHint => 'Zum Beispiel Auswendiglernen';

  @override
  String get startsAt => 'Beginnt bei';

  @override
  String get lastVerseRead => 'Zuletzt gelesener Vers';

  @override
  String get surah => 'Sure';

  @override
  String get verse => 'Vers';

  @override
  String get deleteReading => 'Lesung löschen';

  @override
  String get deleteReadingHint =>
      'Ihre Stelle und ihr Fortschritt werden gelöscht. Dein Ziel und deine Serie bleiben.';

  @override
  String yourPlace(String place) {
    return 'Deine Stelle: $place';
  }

  @override
  String get continueLabel => 'Weiter';

  @override
  String get startReading => 'Mit dem Lesen beginnen';

  @override
  String quartersOf(String juz) {
    return 'Viertel von $juz';
  }

  @override
  String get bookmarkRemoved => 'Lesezeichen entfernt';

  @override
  String get accuracyHigh => 'Hohe Genauigkeit';

  @override
  String get accuracyMedium => 'Mittlere Genauigkeit';

  @override
  String get accuracyLow => 'Geringe Genauigkeit';

  @override
  String get accuracyUnknown => 'Dieses Handy meldet keine Genauigkeit';

  @override
  String accuracyWithin(String degrees) {
    return 'Auf etwa $degrees° genau';
  }

  @override
  String get calibrateHint =>
      'Bewege das Handy ein paar Mal in einer Acht, bis es besser wird.';

  @override
  String get magnetNearby =>
      'Etwas Magnetisches ist in der Nähe. Entferne dich von Metall und Lautsprechern und nimm eine magnetische Hülle ab.';

  @override
  String get compassUnreliable => 'Verlass dich noch nicht auf den Kompass.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'Klingelt: noch $duration';
  }

  @override
  String get vibrateOnlyHint =>
      'Erinnerungen vibrieren, statt einen Ton oder den Adhan zu spielen. Wecker klingeln weiterhin.';

  @override
  String get layoutVerses => 'Versliste';

  @override
  String get layoutAyah => 'Vers für Vers';

  @override
  String get dailyGoal => 'Tagesziel';

  @override
  String get dailyGoalHint =>
      'Jeder Vers zählt einmal am Tag, wenn du kurz bei ihm bleibst. Nur du siehst das.';

  @override
  String versesToday(String count, String goal) {
    return '$count von $goal Versen heute';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '$count Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get startStreak =>
      'Erreiche das heutige Ziel, um eine Serie zu starten';

  @override
  String get goalReached => 'Heutiges Ziel erreicht';

  @override
  String surahFinished(String surah) {
    return '$surah beendet';
  }

  @override
  String get quranFinished => 'Du hast den ganzen Koran gelesen';

  @override
  String get quranFinishedDetail => 'Deine nächste Lesung beginnt jetzt.';

  @override
  String wholeQuran(String count, String total) {
    return 'Ganzer Koran: $count von $total Versen';
  }

  @override
  String get toYourRight => 'nach rechts';

  @override
  String get toYourLeft => 'nach links';

  @override
  String get backToTop => 'Nach oben';

  @override
  String get returnToVerse => 'Zurück';

  @override
  String get gregorian => 'Gregorianisch';

  @override
  String get yourReading => 'Deine Lesung';

  @override
  String get lastSevenDays => 'Letzte 7 Tage';

  @override
  String get hijri => 'Hidschri';

  @override
  String get monthTitle => 'Monatszeiten';

  @override
  String get importHint =>
      'Ersetzt Einstellungen, Wecker, Lesezeichen und Fortschritt auf diesem Handy.';

  @override
  String get prayerTimes => 'Gebetszeiten';

  @override
  String get saveAthkar => 'Merken';

  @override
  String get saved => 'Gemerkt';

  @override
  String get share => 'Teilen';

  @override
  String get suggestions => 'Vorschläge';

  @override
  String get topicDaily => 'Alltag';

  @override
  String get topicFood => 'Essen und Fasten';

  @override
  String get topicHajj => 'Hadsch und Opfer';

  @override
  String get topicHardship => 'Sorge und Schutz';

  @override
  String get topicIllness => 'Krankheit und Tod';

  @override
  String get topicPeople => 'Menschen und Treffen';

  @override
  String get topicPraise => 'Vergebung und Lobpreis';

  @override
  String get topicPrayer => 'Gebet und Moschee';

  @override
  String get topicSleep => 'Schlafen und Aufwachen';

  @override
  String get topicTravel => 'Reise';

  @override
  String get topicWeather => 'Wetter und Neumond';

  @override
  String get unsaveAthkar => 'Nicht mehr merken';

  @override
  String get minutesLeft => 'Minuten übrig';

  @override
  String get hoursLeft => 'Stunden übrig';

  @override
  String get widgetNextHint =>
      'Das nächste Gebet, seine Zeit und wie lange es noch dauert.';

  @override
  String get widgetDay => 'Gebete heute';

  @override
  String get widgetDayHint =>
      'Alle fünf Gebetszeiten, die nächste hervorgehoben.';

  @override
  String get timesNeedUpdate => 'Zeiten müssen aktualisiert werden';

  @override
  String get tapToOpen => 'Tippen, um Ascend zu öffnen';

  @override
  String get chooseCity => 'Wähle deine Stadt';

  @override
  String get deleteAlarm => 'Wecker löschen';

  @override
  String get sortAlarms => 'Wecker sortieren';

  @override
  String get sortNextRing => 'Klingelt als Nächstes';

  @override
  String get sortTimeOfDay => 'Uhrzeit';

  @override
  String get sortName => 'Name';

  @override
  String get sortAdded => 'Hinzugefügt am';

  @override
  String get soonestFirst => 'Nächster zuerst';

  @override
  String get latestFirst => 'Spätester zuerst';

  @override
  String get earliestFirst => 'Frühester zuerst';

  @override
  String get nameUp => 'A bis Z';

  @override
  String get nameDown => 'Z bis A';

  @override
  String get oldestFirst => 'Ältester zuerst';

  @override
  String get newestFirst => 'Neuester zuerst';

  @override
  String get testAlarm => 'Wecker testen';

  @override
  String get testAlarmHint =>
      'Klingelt einmal, genau wie deine Wecker, mit dem Ton und den Einstellungen oben. Deine Wecker bleiben, wie sie sind. Sperre das Handy, um den Sperrbildschirm zu sehen.';

  @override
  String get testDelay => 'Klingelt nach';

  @override
  String get startTest => 'Test starten';

  @override
  String get cancelTest => 'Test abbrechen';

  @override
  String get alarmProblems => 'Was einen Wecker verhindern kann';

  @override
  String get noAlarmProblems => 'Nichts gefunden, was einen Wecker verhindert.';

  @override
  String get alarmVolumeLow => 'Weckerlautstärke ist ganz unten';

  @override
  String get alarmVolumeLowWhy =>
      'Du hörst einen Wecker vielleicht nicht. Erhöhe sie in den Toneinstellungen des Handys.';

  @override
  String get alarmsSilenced => '„Nicht stören“ hält Wecker zurück';

  @override
  String get alarmsSilencedWhy =>
      'Wecker bleiben stumm, solange es so eingeschaltet ist. Erlaube Wecker in den Einstellungen dazu.';

  @override
  String get alarmScreenBlocked =>
      'Wecker-Benachrichtigungen sind eingeschränkt';

  @override
  String get alarmScreenBlockedWhy =>
      'Ein klingelnder Wecker erscheint vielleicht nicht über dem Sperrbildschirm.';

  @override
  String get sharedWithMorning => 'Zählt auch in deinen Morgen-Adhkar.';

  @override
  String get compassName => 'Kompass';

  @override
  String metersShort(String number) {
    return '$number m';
  }

  @override
  String kilometersShort(String number) {
    return '$number km';
  }

  @override
  String locationWithin(String distance) {
    return 'Standort auf $distance genau';
  }

  @override
  String get locationCityCenter => 'Stadtzentrum';

  @override
  String get locationByHand => 'Eingegebene Koordinaten';

  @override
  String get locationFromGps => 'Standort über GPS';

  @override
  String get locationUpdateHint =>
      'Aktualisiere ihn, um die Genauigkeit zu sehen.';

  @override
  String get qiblaUnaffected =>
      'Genau genug: Die Qibla ändert sich hier nicht.';

  @override
  String qiblaAffected(String degrees) {
    return 'Hier kann das die Qibla um bis zu $degrees° verschieben.';
  }

  @override
  String get qiblaTooClose =>
      'Zu nah an der Kaaba, um die Richtung daraus zu bestimmen.';

  @override
  String fastNext(String date) {
    return 'Nächstes Fasten: $date';
  }

  @override
  String get fastNone => 'Keine Tage geplant';

  @override
  String get repeatYearly => 'Jährlich';

  @override
  String get fastDawud => 'Fasten von Dawud';

  @override
  String get fastDawudHint => 'Einen Tag fasten, den nächsten nicht';

  @override
  String get fastWhiteDaysHint => '13., 14. und 15. des Hidschri-Monats';

  @override
  String get fastShawwal => 'Sechs Tage im Schawwal';

  @override
  String get fastShawwalHint =>
      'Geplant vom 2. bis 7. Du kannst sie unten verschieben.';

  @override
  String get fastAshura => 'Aschura und der Tag davor';

  @override
  String get fastDayByDay => 'Tag für Tag';

  @override
  String get fastDayByDayHint =>
      'Dein Plan ist markiert. Tippe auf einen Tag, um ihn hinzuzufügen oder auszulassen.';

  @override
  String get fastUndoDays => 'Änderungen einzelner Tage zurücknehmen';

  @override
  String get fastFridayHint =>
      'Ein Freitag wird mit dem Tag davor oder danach gefastet.';

  @override
  String get noFastingDay => 'An diesem Tag wird nicht gefastet';

  @override
  String get fastBeforeRamadanHint =>
      'Ein oder zwei Tage vor Ramadan wird nicht gefastet, außer man fastet an diesem Tag gewöhnlich.';

  @override
  String get fastEveryDayHint =>
      'Vom täglichen Fasten wird abgeraten. Das beste Fasten ist jeden zweiten Tag.';

  @override
  String get fastArafahHint => 'Für alle, die nicht auf der Hadsch sind';

  @override
  String get sunset => 'Sonnenuntergang';

  @override
  String get sunHighest => 'Höchststand der Sonne';

  @override
  String get afterFajrPrayer => 'Nach dem Fadschr-Gebet';

  @override
  String get afterAsrPrayer => 'Nach dem Asr-Gebet';

  @override
  String get forbiddenTimes => 'Verbotene Gebetszeiten';

  @override
  String noVoluntaryUntil(String time) {
    return 'Keine freiwilligen Gebete bis $time';
  }

  @override
  String get forbiddenTimesHint =>
      'Das gilt für freiwillige Gebete. Nach den meisten Gelehrten wird ein verspätetes Pflichtgebet auch dann verrichtet. Bei Gebeten mit einem Anlass, wie dem Gruß an die Moschee, sind sie sich uneinig. Die Minuten bei Sonnenaufgang, Mittag und Sonnenuntergang sind Schätzungen.';

  @override
  String exportedWithout(String names) {
    return 'Sicherung gespeichert. Zu groß und nicht dabei: $names';
  }

  @override
  String get month => 'Monat';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint =>
      'Jahre, in denen dieser Monat den Tag nicht hat, werden übersprungen.';

  @override
  String get ok => 'OK';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get settingsLostTitle => 'Einige Einstellungen waren beschädigt';

  @override
  String get settingsLostBody =>
      'Sie konnten nicht gelesen werden und stehen wieder auf den Standardwerten. Wecker, Lesezeichen und Lesefortschritt sind unverändert. Bitte prüfe deine Stadt und deine Erinnerungen.';

  @override
  String get damagedAlarms =>
      'Einige gespeicherte Wecker sind beschädigt und klingeln nicht. Lösche sie und stelle sie neu.';

  @override
  String get deleteDamagedAlarms => 'Beschädigte Wecker löschen';

  @override
  String get alarmsNotLoaded =>
      'Deine Wecker konnten nicht geladen werden. Schließe Ascend und öffne es erneut.';

  @override
  String get planFailed =>
      'Erinnerungen und Wecker konnten nicht aktualisiert werden';

  @override
  String get planFailedHint =>
      'Bereits gestellte klingeln weiterhin. Tippe, um es erneut zu versuchen.';

  @override
  String get errorLog => 'Fehlerprotokoll teilen';

  @override
  String get errorLogHint =>
      'Hilft, ein Problem zu finden. Es bleibt auf diesem Telefon, bis du es teilst.';

  @override
  String get startFailed => 'Ascend konnte nicht starten';

  @override
  String get startFailedHint =>
      'Es wurde nichts gelöscht. Versuche es erneut oder starte dein Telefon neu.';

  @override
  String get exportFailed => 'Die Sicherung konnte nicht gespeichert werden.';

  @override
  String get soundFailed => 'Diese Audiodatei konnte nicht hinzugefügt werden.';

  @override
  String deleteSound(String name) {
    return '$name löschen?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'Erinnerungen und Wecker, die ihn verwenden, spielen stattdessen „$sound“.';
  }

  @override
  String get deleteLabel => 'Löschen';

  @override
  String get remindersAreOff => 'Erinnerungen sind aus';

  @override
  String get turnOn => 'Einschalten';

  @override
  String get bellOneDay =>
      'Nur für diesen Tag. Danach gelten wieder deine Einstellungen.';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String backupFrom(String date) {
    return 'Diese Sicherung ist vom $date.';
  }

  @override
  String get undoForDays => 'Du kannst das hier 7 Tage lang rückgängig machen.';

  @override
  String get resetConfirm =>
      'Dein Fastenplan, Zeitkorrekturen, Iqama-Zeiten, Erinnerungen, das Aussehen der App und alle anderen Einstellungen gehen auf den Standard zurück. Ort, Sprache, Wecker, Lesezeichen, Lesefortschritt und Zählstände bleiben.';

  @override
  String get undoReplace =>
      'Wiederherstellen oder Zurücksetzen rückgängig machen';

  @override
  String backFrom(String date) {
    return 'Alles wird wieder so, wie es am $date war.';
  }

  @override
  String get undone => 'Alles ist wieder wie vorher';

  @override
  String get backupPrivate =>
      'Wer die Datei hat, kann sie lesen, auch deinen Ort.';

  @override
  String get notSaved => 'Deine Änderungen wurden nicht gespeichert';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get notLoaded => 'Das konnte nicht geladen werden.';

  @override
  String get timeZoneUnknown => 'Wähle eine Zeitzone aus der Liste.';

  @override
  String get startAgainHint => 'Alle Zählstände dieser Adhkar werden gelöscht.';

  @override
  String get wrongAnswer => 'Das stimmt nicht. Versuch es noch einmal.';

  @override
  String get colorGreen => 'Grün';

  @override
  String get colorBlue => 'Blau';

  @override
  String get colorPurple => 'Lila';

  @override
  String get colorRed => 'Rot';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorOlive => 'Oliv';

  @override
  String get colorGray => 'Grau';

  @override
  String searchLimited(String count) {
    return 'Nur die ersten $count Verse werden gezeigt. Mit einem weiteren Wort findest du genauer.';
  }

  @override
  String get fastDaysUndone => 'Änderungen einzelner Tage wurden entfernt';

  @override
  String get settingsReset => 'Einstellungen sind wieder auf Standard';
}

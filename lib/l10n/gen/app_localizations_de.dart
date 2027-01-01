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
  String get jumuah => 'Jumu’a';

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
  String get wholeDay => 'Ganzen Tag ansehen';

  @override
  String get onlyPrayers => 'Nur die Gebete';

  @override
  String get otherTimesHint =>
      'Sonnenaufgang, Duha, Mitternacht und das letzte Drittel der Nacht, auf der Seite des ganzen Tages.';

  @override
  String get remindersStay => 'Ihre Erinnerungen kommen weiterhin';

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
  String get update => 'Diesen Ort verwenden';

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
  String nextRings(String date, String time) {
    return 'Klingelt als Nächstes: $date, $time';
  }

  @override
  String get noNextRing => 'Wähle deinen Ort, um zu sehen, wann er klingelt.';

  @override
  String get anchor => 'Wann';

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
  String get challenge => 'Herausforderung';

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
  String get choose => 'Diesen Ton verwenden';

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
  String get noResults => 'Nichts gefunden';

  @override
  String get textSize => 'Textgröße';

  @override
  String get progress => 'Fortschritt';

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
      'Wenn du Ascend an einem anderen Ort öffnest, fragt es zuerst.';

  @override
  String get checkMethod =>
      'Du bist in einem anderen Land. Prüfe die Berechnungsmethode in den Einstellungen.';

  @override
  String get calculation => 'Methode der Gebetszeiten';

  @override
  String get method => 'Methode';

  @override
  String get ownAngles => 'Eigene Winkel';

  @override
  String get ownAnglesHint =>
      'Wie weit die Sonne unter dem Horizont steht. Deine Moschee kann dir ihre Winkel nennen.';

  @override
  String get fajrAngle => 'Winkel für Fajr';

  @override
  String get ishaAngle => 'Winkel für Isha';

  @override
  String get madhab => 'Asr-Zeit';

  @override
  String get madhabShafi => 'Standard (Schafii, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafi (später)';

  @override
  String get highLatitude => 'Fajr und Isha in kurzen Nächten';

  @override
  String get automatic => 'Automatisch (empfohlen)';

  @override
  String get middleOfNight => 'Bis zur Mitte der Nacht';

  @override
  String get seventhOfNight => 'Im ersten und letzten Siebtel der Nacht';

  @override
  String get twilightAngle => 'Nach dem Winkel der Methode';

  @override
  String get useSuggested => 'Übliche Methode meines Landes verwenden';

  @override
  String get adjustments => 'Zeiten anpassen (Minuten)';

  @override
  String get iqama => 'Iqama';

  @override
  String get iqamaHint =>
      'Zeigt die Iqama deiner Moschee auf der Startseite unter jedem Gebet, gerechnet ab dem Adhan. Sie erinnert dich nicht.';

  @override
  String sermonAt(String time) {
    return 'Predigt $time';
  }

  @override
  String get hasJumuah => 'Freitags Jumu’a';

  @override
  String get hasJumuahHint =>
      'Freitags steht Jumu’a an der Stelle von Dhuhr, mit eigenen Erinnerungen. Schalte es aus, wenn du Dhuhr zu Hause betest.';

  @override
  String get sermonFixed => 'Predigt zu fester Uhrzeit';

  @override
  String get dhuhrFixed => 'Iqama von Dhuhr zu fester Uhrzeit';

  @override
  String get fixedTime => 'Feste Uhrzeit';

  @override
  String get fixedTimeHint =>
      'Erinnerungen davor und danach zählen ab dieser Zeit. Die zur Gebetszeit kommt weiter, wenn Dhuhr beginnt.';

  @override
  String get dhuhrFixedHint =>
      'An Tagen, an denen Dhuhr später beginnt, gilt sie nicht.';

  @override
  String get off => 'Aus';

  @override
  String get display => 'Sprache und Anzeige';

  @override
  String get language => 'Sprache';

  @override
  String get clockFormat => 'Uhrzeitformat';

  @override
  String get use12Hour => '12-Stunden-Format (AM/PM)';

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
  String get pureBlack => 'Reines Schwarz';

  @override
  String get pureBlackHint =>
      'Für das dunkle Design. Kann auf OLED-Bildschirmen Akku sparen.';

  @override
  String get dynamicColor => 'Farben des Hintergrundbilds';

  @override
  String get dynamicColorHint =>
      'Nimmt die Farben deines Hintergrundbilds statt der Akzentfarbe unten.';

  @override
  String get accentColor => 'Akzentfarbe';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get allowReminders => 'Erinnerungen';

  @override
  String get persistentNotification => 'Countdown-Mitteilung';

  @override
  String get persistentAndroidHint =>
      'Eine leise Benachrichtigung mit dem nächsten Gebet, die stehen bleibt. Wischst du sie weg, kommt sie zurück, solange dies an ist.';

  @override
  String get persistentIosHint =>
      'Das iPhone erlaubt keine dauerhafte Mitteilung. Ascend nutzt stattdessen eine Live-Aktivität. iOS beendet sie nach etwa 8 Stunden, und sie kehrt beim Öffnen zurück. Widgets sind immer aktuell.';

  @override
  String get showPersistent => 'Nächstes Gebet zeigen';

  @override
  String get showLiveActivity => 'Live-Aktivität zeigen';

  @override
  String get showAllPrayers => 'Ausgeklappt alle Gebete zeigen';

  @override
  String get showOnLockScreen => 'Auf dem Sperrbildschirm zeigen';

  @override
  String get reminders => 'Erinnerungen';

  @override
  String get defaultForAll => 'Alle Gebete';

  @override
  String usesRuleOf(String name) {
    return 'Wie „$name“';
  }

  @override
  String useRuleOf(String name) {
    return 'Einstellungen von „$name“ verwenden';
  }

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
      'Wähle deine Aufnahme unter Ton. Bis dahin spielt ein kurzer Ton.';

  @override
  String get quietHours => 'Ruhezeiten';

  @override
  String get quietHoursHint =>
      'In diesen Stunden kommen Erinnerungen ohne Ton und Vibration, auch Fajr, wenn es hineinfällt. Wecker klingeln weiterhin.';

  @override
  String get from => 'Von';

  @override
  String get to => 'Bis';

  @override
  String get silenceAdhan => 'Adhan stummschalten';

  @override
  String get silenceAdhanHint =>
      'Deine Aufnahme spielt nicht. Die Erinnerung kommt ohne Ton.';

  @override
  String get alarmDefaultsHint =>
      'Neue Wecker beginnen mit diesen Einstellungen.';

  @override
  String get volumeRamp => 'Leise beginnen';

  @override
  String get font => 'Schrift';

  @override
  String get addFont => 'Schriftart hinzufügen';

  @override
  String get addFontHint => 'Eine TTF- oder OTF-Datei von diesem Handy.';

  @override
  String get fontFailed =>
      'Diese Schriftart konnte nicht hinzugefügt werden. Wähle eine TTF- oder OTF-Datei.';

  @override
  String get deleteFontHint =>
      'Sie wird aus Ascend entfernt. Die Datei, aus der du sie hinzugefügt hast, bleibt.';

  @override
  String get hijriCalendar => 'Hidschri-Kalender';

  @override
  String get maghribRule =>
      'Der Hidschri-Tag beginnt mit Maghrib, dann wechselt das Datum.';

  @override
  String get calendarSystem => 'Kalender';

  @override
  String get ummAlQura => 'Umm al-Qura (Saudi-Arabien)';

  @override
  String get tabular => 'Festes Muster';

  @override
  String get dayAdjustment => 'Um Tage anpassen';

  @override
  String get dayAdjustmentHint =>
      'Nutze dies, wenn der Monat bei dir an einem anderen Tag begann. Ramadan, Weiße Tage und Hidschri-Wecker ziehen mit.';

  @override
  String get reliability => 'Wecker zuverlässig klingeln lassen';

  @override
  String get reliabilityAndroid =>
      'Manche Handys halten Erinnerungen und Wecker zurück, um Strom zu sparen. Erlaube hier alles, damit sie pünktlich kommen.';

  @override
  String get reliabilityIos =>
      'Das iPhone hält bis zu 64 kommende Mitteilungen. Ascend füllt sie beim Öffnen auf und wenn iOS es im Hintergrund erlaubt. Öffne die App daher alle paar Tage.';

  @override
  String get permissions => 'Berechtigungen';

  @override
  String get permissionNotifications => 'Benachrichtigungen';

  @override
  String get permissionNotificationsWhy =>
      'Ohne dies können keine Erinnerung, kein Countdown und kein Weckerbildschirm erscheinen.';

  @override
  String get permissionExact => 'Exakte Wecker';

  @override
  String get permissionExactWhy =>
      'Ohne dies können Erinnerungen und Wecker zu spät kommen.';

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
  String get rescheduleNow => 'Alles neu stellen';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders Erinnerungen und $alarms Wecker sind gestellt';
  }

  @override
  String get diagnostics => 'Als Nächstes';

  @override
  String scheduledCount(int count) {
    return '$count auf diesem Handy gestellt';
  }

  @override
  String get fasting => 'Fasten';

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
      'Dein Handy kann auch einzelne Arten von Benachrichtigungen stummschalten oder ausblenden.';

  @override
  String get shownDetails => 'Was die Widgets zeigen';

  @override
  String get showHijriDate => 'Hidschri-Datum';

  @override
  String get showCity => 'Stadt';

  @override
  String get showSunrise => 'Sonnenaufgang in der Liste';

  @override
  String get showCountdown => 'Verbleibende Zeit';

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
  String get fastWhiteDays => 'Weiße Tage';

  @override
  String dayEndsIn(String time) {
    return 'Der Tag endet in $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'Die Nacht endet in $time';
  }

  @override
  String get dayAndNight => 'Tag und Nacht';

  @override
  String get remindersOff =>
      'Erinnerungen sind in den Einstellungen der Benachrichtigungen aus, daher kommen diese nicht.';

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
  String get nothingScheduled => 'Nichts ist gestellt.';

  @override
  String get data => 'Deine Daten';

  @override
  String get exportSettings => 'Sichern';

  @override
  String get exportHint =>
      'Speichert alles in einer Datei: Einstellungen, Ort, Wecker, eigene Töne und Schriftarten und das App-Symbol.';

  @override
  String get exported => 'Sicherung gespeichert';

  @override
  String get importSettings => 'Sicherung wiederherstellen';

  @override
  String get imported => 'Sicherung wiederhergestellt';

  @override
  String get importFailed =>
      'Diese Datei kann nicht wiederhergestellt werden. Wähle eine, die mit „Sichern“ erstellt wurde. Stammt sie aus einem neueren Ascend, aktualisiere zuerst.';

  @override
  String get resetSettings => 'Einstellungen zurücksetzen';

  @override
  String get resetHint =>
      'Löscht Zeitkorrekturen, Erinnerungen und alle anderen Einstellungen. Ort, Sprache und Wecker bleiben.';

  @override
  String get about => 'Über';

  @override
  String get support => 'Entwicklung unterstützen';

  @override
  String get supportHint => 'Freiwilliger Beitrag · öffnet patreon.com';

  @override
  String get supportMission =>
      'Ascend ist für alle kostenlos, ohne Werbung und ohne Konto. Wenn es dir hilft, kannst du dich an den Kosten der Entwicklung beteiligen.';

  @override
  String get supportFree =>
      'Alle Funktionen sind kostenlos. Ein Beitrag ist freiwillig und schaltet in der App nichts frei.';

  @override
  String get openPatreon => 'Patreon öffnen';

  @override
  String get supportThanks => 'Schön, dass es heute geholfen hat';

  @override
  String get supportAsk =>
      'Ascend ist für alle kostenlos. Wenn du magst, kannst du helfen, dass es so bleibt.';

  @override
  String get maybeLater => 'Vielleicht später';

  @override
  String get supportLater =>
      'Wir fragen nicht noch einmal. Du findest es jederzeit in den Einstellungen.';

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
  String get privacyPolicy => 'Datenschutz';

  @override
  String get privacyPolicyHint => 'Auf Englisch · öffnet im Browser';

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
  String get channelReminders => 'Erinnerungen';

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
  String get goal => 'Mein Ziel';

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
  String resetToDefault(String label) {
    return '$label zurücksetzen';
  }

  @override
  String get animationSpeed => 'Animationstempo';

  @override
  String get alarmVolume => 'Weckerlautstärke';

  @override
  String get adhanVolume => 'Lautstärke deiner eigenen Töne';

  @override
  String get volumeHint =>
      '100 % ist so laut wie die Wecker-Lautstärke deines Handys.';

  @override
  String get listen => 'Anhören';

  @override
  String get custom => 'Eigener Wert';

  @override
  String numberRange(String min, String max) {
    return 'Von $min bis $max';
  }

  @override
  String get defaultLabel => 'Standard';

  @override
  String get minutesUnit => 'Minuten';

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
  String get dndStart => 'Beginnt nach dem Adhan';

  @override
  String get dndLength => 'Dauert';

  @override
  String dndFromAdhan(String length) {
    return 'Ab dem Adhan, $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return '$minutes nach dem Adhan, $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'Ab der Iqama, $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'Ab der Predigt, $length';
  }

  @override
  String get dndTarawih => 'Isha mit Tarawih dauert';

  @override
  String get dndTarawihHint =>
      'Nur im Ramadan. Aus: so lange wie an anderen Tagen.';

  @override
  String get dndTimesHint =>
      'Mit einer Iqama-Zeit beginnt es zur Iqama. Tippe auf ein Gebet, um ihm eigene Zeiten zu geben.';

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
  String get page => 'Seite';

  @override
  String get highLatitudeHint =>
      'Eine andere Wahl für kurze Nächte kann helfen.';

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
  String secondsShort(int count) {
    return '$count Sek.';
  }

  @override
  String get readings => 'Lesungen';

  @override
  String get continueLabel => 'Weiter';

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
      'Vielleicht ist etwas Magnetisches in der Nähe. Entferne dich von Metall und Lautsprechern und nimm eine magnetische Hülle ab. Bewege das Handy danach in einer Acht.';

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
  String get toYourRight => 'nach rechts';

  @override
  String get toYourLeft => 'nach links';

  @override
  String get backToTop => 'Nach oben';

  @override
  String get gregorian => 'Gregorianisch';

  @override
  String get hijri => 'Hidschri';

  @override
  String get monthTitle => 'Monatszeiten';

  @override
  String get downloadTimes => 'Gebetszeiten herunterladen';

  @override
  String get ownPeriod => 'Anderer Zeitraum';

  @override
  String get filePdf => 'PDF zum Drucken';

  @override
  String get fileCalendar => 'Kalender-App';

  @override
  String get fileCalendarHint =>
      'Trägt jedes Gebet in deinen Kalender ein. Die Einträge ändern sich nicht, wenn du hier Ort oder Methode änderst.';

  @override
  String get importHint => 'Ersetzt Einstellungen und Wecker auf diesem Handy.';

  @override
  String get prayerTimes => 'Gebetszeiten';

  @override
  String get saved => 'Gemerkt';

  @override
  String get share => 'Teilen';

  @override
  String get textColor => 'Textfarbe';

  @override
  String get fileFailed =>
      'Das hat nicht geklappt. Vielleicht ist das Handy voll.';

  @override
  String get gradeSahih => 'Sahih (authentisch)';

  @override
  String get gradeHasan => 'Hasan (gut)';

  @override
  String get openSource => 'Quelle im Browser öffnen';

  @override
  String get noBrowser => 'Keine App auf diesem Handy kann den Link öffnen.';

  @override
  String get suggestions => 'Vorschläge';

  @override
  String untilNext(String prayer) {
    return 'bis $prayer';
  }

  @override
  String inTime(String time) {
    return 'in $time';
  }

  @override
  String beginsAt(String time) {
    return 'Beginnt um $time';
  }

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
  String get qiblaTooClose =>
      'Zu nah an der Kaaba, um die Richtung daraus zu bestimmen.';

  @override
  String get repeatYearly => 'Jährlich';

  @override
  String get fastWhiteDaysHint => '13., 14. und 15. des Hidschri-Monats';

  @override
  String get fastShawwal => 'Sechs Tage im Schawwal';

  @override
  String get fastShawwalHint =>
      'Beliebige sechs Tage des Monats nach dem Eid. Markiert sind die ersten.';

  @override
  String get fastAshura => 'Aschura und der Tag davor';

  @override
  String get noFastingDay => 'An diesem Tag wird nicht gefastet';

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
  String noVoluntaryAfter(String prayer, String time) {
    return 'Nach $prayer: kein freiwilliges Gebet bis $time';
  }

  @override
  String get forbiddenTimesHint =>
      'Das gilt für freiwillige Gebete. Nach den meisten Gelehrten wird ein verspätetes Pflichtgebet auch dann verrichtet. Bei Gebeten mit einem Anlass, wie dem Gruß an die Moschee, sind sie sich uneinig.';

  @override
  String get forbiddenMinutesHint =>
      'Die Minuten bei Sonnenaufgang, Mittag und Sonnenuntergang sind Schätzungen.';

  @override
  String get whichPrayersAllowed => 'Welche Gebete sind erlaubt?';

  @override
  String get isAllowed => 'Erlaubt';

  @override
  String get isNotAllowed => 'Nicht erlaubt';

  @override
  String get notAtThreeTimes =>
      'Nicht bei Sonnenaufgang, Mittag und Sonnenuntergang';

  @override
  String get allFourSchools => 'Alle vier Rechtsschulen';

  @override
  String get schoolsButHanafi => 'Malikiten, Schafiiten und Hanbaliten';

  @override
  String get schoolHanafi => 'Hanafiten';

  @override
  String get schoolsButShafii => 'Hanafiten, Malikiten und Hanbaliten';

  @override
  String get shafiiAndOthers =>
      'Schafiiten, dazu Ibn Taimiyya, Ibn al-Qayyim, Ibn Baz und Ibn Uthaimin';

  @override
  String get todaysAsr => 'Das heutige Asr, auch bei Sonnenuntergang';

  @override
  String get todaysAsrNote =>
      'Wer vor Sonnenuntergang eine Rak’a davon betet, hat es erreicht. Schiebe es nicht so weit auf.';

  @override
  String get funeralAfterFajrAsr => 'Das Totengebet nach Fadschr und Asr';

  @override
  String get funeralNote =>
      'Bei Sonnenaufgang, Mittag und Sonnenuntergang sind sich die Schulen uneinig.';

  @override
  String get missedPrayer => 'Ein versäumtes Pflichtgebet';

  @override
  String get missedPrayerNote =>
      'Wer ein Gebet vergisst, betet es, sobald er sich erinnert.';

  @override
  String get prayerWithReason => 'Ein freiwilliges Gebet mit Anlass';

  @override
  String get prayerWithReasonNote =>
      'Etwa zwei Rak’as beim Betreten einer Moschee oder das Gebet bei einer Finsternis.';

  @override
  String get otherVoluntary => 'Jedes andere freiwillige Gebet';

  @override
  String get otherVoluntaryNote => 'Bete es vor oder nach diesen Zeiten.';

  @override
  String get forbiddenExceptions => 'Ausnahmen';

  @override
  String get middayMaliki =>
      'Der Mittag ist für die Malikiten keine verbotene Zeit, für die Schafiiten freitags nicht.';

  @override
  String get meccaExceptions =>
      'In Mekka erlauben die Schafiiten das Gebet jederzeit. Die Hanbaliten erlauben die zwei Rak’as nach dem Umrunden der Kaaba.';

  @override
  String get whyForbidden => 'Warum diese Zeiten?';

  @override
  String get whyForbiddenText =>
      'Wenn die Sonne auf- und untergeht, werfen sich ihre Anbeter vor ihr nieder. Mittags wird die Hölle angefacht. So erklärte es der Prophet ﷺ.';

  @override
  String get forbiddenSummaryNote =>
      'Eine kurze Zusammenfassung der kuwaitischen Enzyklopädie des Fiqh (Band 7) und der Fiqh-Enzyklopädie von dorar.net. Kein Gelehrter hat diese Seite geprüft. Folge deiner Rechtsschule oder frage jemanden mit Wissen.';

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
  String get tryAgain => 'Erneut versuchen';

  @override
  String get settingsLostTitle => 'Einige Einstellungen waren beschädigt';

  @override
  String get settingsLostBody =>
      'Sie konnten nicht gelesen werden und stehen wieder auf den Standardwerten. Die Wecker sind unverändert. Bitte prüfe deine Stadt und deine Erinnerungen.';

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
  String get soundFailed =>
      'Diese Datei konnte nicht hinzugefügt werden. Versuche eine andere Audiodatei.';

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
      'Zeitkorrekturen, Iqama-Zeiten, Erinnerungen, das Aussehen der App und alle anderen Einstellungen gehen auf den Standard zurück. Ort, Sprache und Wecker bleiben.';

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
  String get notSaved => 'Nicht gespeichert';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get notLoaded => 'Das konnte nicht geladen werden.';

  @override
  String get timeZoneUnknown => 'Wähle eine Zeitzone aus der Liste.';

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
  String get ownColor => 'Eigene Farbe';

  @override
  String get accentShades =>
      'Die App leitet daraus helle und dunkle Töne ab, damit Text gut lesbar bleibt.';

  @override
  String get colorTeal => 'Türkis';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorYellow => 'Gelb';

  @override
  String get colorBrown => 'Braun';

  @override
  String compassOffBy(String degrees) {
    return 'Nur ungefähr: Die Richtung kann um $degrees° abweichen.';
  }

  @override
  String get qiblaAhead => 'Die Qibla liegt ungefähr vor dir.';

  @override
  String get settingsReset => 'Einstellungen sind wieder auf Standard';

  @override
  String get resetPage => 'Diese Seite zurücksetzen';

  @override
  String get pageReset => 'Diese Seite ist wieder auf Standard';

  @override
  String get remindersOnHint => 'Für Gebete und andere Zeiten.';

  @override
  String get remindersOffHint =>
      'Es kommt keine Erinnerung. Wecker klingeln weiterhin, und der Countdown bleibt.';

  @override
  String offsetBefore(String offset) {
    return '$offset vorher';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset danach';
  }

  @override
  String get silentHint => 'Kommt ohne Ton und ohne Vibration.';

  @override
  String get soundHint =>
      'Bleibt stumm, solange dein Handy lautlos oder auf „Bitte nicht stören“ gestellt ist.';

  @override
  String get adhanHint =>
      'Spielt zur Gebetszeit deine ganze Aufnahme. Du kannst sie in der Benachrichtigung stoppen.';

  @override
  String get addAdhanHint =>
      'Um den Adhan zu hören, füge unter Ton deine eigene Aufnahme hinzu.';

  @override
  String get ownSoundsHint =>
      'Für den Adhan und andere Töne, die du hinzugefügt hast. 100 % ist so laut wie der Klingelton deines Handys.';

  @override
  String get timeLeftHint => 'Wenn aus, wird nur die Gebetszeit angezeigt.';

  @override
  String get expandHint =>
      'Wische auf der Benachrichtigung nach unten, um sie zu sehen.';

  @override
  String get removeAfterHint =>
      'Erinnerungen im Voraus verschwinden auch, sobald die Zeit da ist.';

  @override
  String changeTo(String mode) {
    return 'Ändern zu: $mode';
  }

  @override
  String get methodHint =>
      'Ändert vor allem Fajr und Isha. Wähle die, die deine Moschee nutzt.';

  @override
  String get madhabHint =>
      'Die Rechtsschulen sind uneins, wann Asr beginnt. Bei Hanafi ist es später.';

  @override
  String get shortNightsHint =>
      'Wichtig weit weg vom Äquator, wo es im Sommer oft nicht ganz dunkel wird.';

  @override
  String get adjustmentsHint =>
      'Für eine Moschee, die immer ein paar Minuten früher oder später ist. Erinnerungen und Wecker ziehen mit.';

  @override
  String get gpsHint => 'Dein Standort bleibt auf diesem Handy.';

  @override
  String get travelOnHint =>
      'Wenn du Ascend an einem anderen Ort öffnest, passen sich die Zeiten von selbst an.';

  @override
  String get travelNeedsGps =>
      'Wirkt, nachdem du „Meinen Standort verwenden“ getippt hast.';

  @override
  String zoneOf(String city) {
    return 'Zeit von $city';
  }

  @override
  String get coordinatesHint =>
      'Für Orte, die nicht in der Liste stehen. Süden und Westen sind negativ.';

  @override
  String get alarmDefaultsShared =>
      'Lautstärke und leiser Beginn gelten für alle Wecker.';

  @override
  String get volumeRampHint =>
      'Der Wecker wird in dieser Zeit lauter, statt gleich in voller Lautstärke zu beginnen.';

  @override
  String get challengeHint =>
      'Im Halbschlaf schwerer. Zum Schlummern ist es nicht nötig.';

  @override
  String get anchorHint => 'Wandert mit dieser Zeit von Tag zu Tag.';

  @override
  String get labelHint => 'Wird beim Klingeln angezeigt.';

  @override
  String get noSnoozeHint => 'Der Wecker hat keine Schlummertaste.';

  @override
  String get snoozeLimitHint =>
      'Ein Wecker, den 10 Minuten lang niemand ausschaltet, schlummert von selbst, bis die Zahl aufgebraucht ist.';

  @override
  String get hijriMonthsHint =>
      'Richtet sich nach deinen Einstellungen zum Hidschri-Kalender.';

  @override
  String get widgetLook => 'Darstellung beider Widgets';

  @override
  String opacityHint(String percent) {
    return 'Bei $percent scheint dein Hintergrundbild durch.';
  }

  @override
  String get languageHint => 'Für App, Benachrichtigungen und Widgets.';

  @override
  String showsTime(String time) {
    return 'Zeigt $time.';
  }

  @override
  String get firstWeekdayHint => 'Für Kalender und Listen von Tagen.';

  @override
  String get animationSpeedHint =>
      'Höher ist schneller. Ohne Animation, solange dein Handy Bewegungen reduziert.';

  @override
  String get calendarSystemHint => 'Sie können um ein bis zwei Tage abweichen.';

  @override
  String get rescheduleHint =>
      'Versuche dies, wenn etwas nicht gekommen ist. Deine Einstellungen bleiben, wie sie sind.';

  @override
  String get nothingReplaced =>
      'Es wurde nichts geändert, weil der Weg zurück nicht gespeichert werden konnte. Gib Speicher frei und versuche es erneut.';

  @override
  String get undoFailed => 'Das konnte nicht rückgängig gemacht werden.';

  @override
  String get qiblaNeedsPlace => 'Wähle deinen Ort, um die Qibla zu sehen.';

  @override
  String get satellites => 'Satelliten';

  @override
  String get satellitesSearching => 'Suche';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return 'Auf $distance genau · $used von $inView genutzt';
  }

  @override
  String satellitesWithin(String distance) {
    return 'Auf $distance genau. Dieses Handy verrät nicht, wie viele Satelliten es nutzt.';
  }

  @override
  String satellitesInView(String inView) {
    return 'In Sicht: $inView. Am besten klappt es draußen oder am Fenster.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'Zeit seit der letzten Position: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'Ohne sie kann die Qibla hier um bis zu $degrees° abweichen.';
  }

  @override
  String get satellitesNotAllowed =>
      'Erlaube deinen genauen Standort, um Satelliten zu nutzen. Er bleibt auf diesem Handy.';

  @override
  String get satellitesOff =>
      'Der Standort ist auf diesem Handy aus. Tippe, um ihn einzuschalten.';

  @override
  String get satellitesUnavailable =>
      'Dieses Handy kann keine Satelliten empfangen. Der gewählte Ort wird verwendet.';

  @override
  String get nextStep => 'Weiter';

  @override
  String get again => 'Noch einmal';

  @override
  String get skip => 'Überspringen';

  @override
  String get close => 'Schließen';

  @override
  String get narrated => 'Überliefert';

  @override
  String get editAlarm => 'Wecker bearbeiten';

  @override
  String get wakeForFajr => 'Zu Fajr aufwachen?';

  @override
  String get wakeForFajrReason =>
      'Ein Wecker klingelt, bis du ihn ausschaltest. Die Glocken auf der Startseite senden nur eine Benachrichtigung.';

  @override
  String get wakeForFajrHint => 'Du kannst ihn später unter „Wecker“ ändern.';

  @override
  String get done => 'Fertig';

  @override
  String get on => 'An';

  @override
  String get onTime => 'Pünktlich';

  @override
  String get more => 'Mehr';

  @override
  String get chooseDays => 'Tage wählen';

  @override
  String get wholeMonth => 'Ganzer Monat';

  @override
  String get firstTenDays => 'Erste 10 Tage';

  @override
  String get lastTenDays => 'Letzte 10 Tage';

  @override
  String firstTenDaysOf(String month) {
    return 'Erste 10 Tage im $month';
  }

  @override
  String lastTenDaysOf(String month) {
    return 'Letzte 10 Tage im $month';
  }

  @override
  String get arrangeHome => 'Startseite anordnen';

  @override
  String get arrangeHomeHint =>
      'Halte eine Karte auf der Startseite gedrückt, um sie zu verschieben.';

  @override
  String hideCard(String name) {
    return '$name ausblenden';
  }

  @override
  String get halfWidth => 'Halbe Breite';

  @override
  String get hiddenCards => 'Ausgeblendete Karten';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'Prières';

  @override
  String get navQuran => 'Coran';

  @override
  String get navAthkar => 'Athkar';

  @override
  String get navAlarms => 'Alarmes';

  @override
  String get navSettings => 'Réglages';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Lever du soleil';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get jumuah => 'Joumou’a';

  @override
  String get midnight => 'Milieu de la nuit';

  @override
  String get lastThird => 'Dernier tiers de la nuit';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
      zero: '0 minute',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '$count heure',
      zero: '0 heure',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes',
      one: '$count seconde',
      zero: '0 seconde',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'Prochaine :';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer dans $duration, à $time';
  }

  @override
  String atTimeOf(String name) {
    return 'À l’heure : $name';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$offset avant $name';
  }

  @override
  String afterTime(String offset, String name) {
    return '$offset après $name';
  }

  @override
  String prayerNow(String prayer) {
    return 'C’est l’heure de $prayer';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year H';
  }

  @override
  String get hijriMonth1 => 'Mouharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi al-Thani';

  @override
  String get hijriMonth5 => 'Joumada al-Oula';

  @override
  String get hijriMonth6 => 'Joumada al-Akhira';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Chaabane';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Chawwal';

  @override
  String get hijriMonth11 => 'Dhou al-Qi`da';

  @override
  String get hijriMonth12 => 'Dhou al-Hijja';

  @override
  String get eventNewYear => 'Nouvel an hégirien';

  @override
  String get eventAshura => 'Jour d’Achoura';

  @override
  String get eventRamadan => 'Début du Ramadan';

  @override
  String get eventArafah => 'Jour d’Arafat';

  @override
  String get eventEidFitr => 'Aïd al-Fitr';

  @override
  String get eventEidAdha => 'Aïd al-Adha';

  @override
  String get eventWhiteDay => 'Jour blanc';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get day => 'Jour';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get monthTable => 'Voir tout le mois';

  @override
  String get wholeDay => 'Voir toute la journée';

  @override
  String get onlyPrayers => 'Seulement les prières';

  @override
  String get otherTimesHint =>
      'Lever du soleil, Duha, milieu de la nuit et dernier tiers de la nuit, sur la page de la journée entière.';

  @override
  String get allTimesInSky => 'Tous les horaires dans le ciel';

  @override
  String get allTimesInSkyHint =>
      'Lever du soleil, Duha, milieu de la nuit et dernier tiers sur la course du soleil en haut de l’accueil.';

  @override
  String get remindersStay => 'Leurs rappels arrivent toujours';

  @override
  String get doneToday => 'Terminé aujourd’hui';

  @override
  String get calendar => 'Calendrier';

  @override
  String get chooseLocation => 'Choisir le lieu';

  @override
  String get locationNeeded =>
      'Choisissez votre lieu pour voir les heures de prière.';

  @override
  String get timesUnavailable =>
      'Les heures de prière ne peuvent pas être calculées ici pour ce jour.';

  @override
  String untilTime(String time) {
    return 'Jusqu’à $time';
  }

  @override
  String iqamaAt(String time) {
    return 'Iqama $time';
  }

  @override
  String movedTo(String place) {
    return 'Vous semblez être à $place.';
  }

  @override
  String get update => 'Utiliser ce lieu';

  @override
  String get qibla => 'Qibla';

  @override
  String degreesFromNorth(int degrees) {
    return '$degrees° depuis le nord';
  }

  @override
  String get noCompass =>
      'Ce téléphone n’a pas de boussole. Utilisez l’angle depuis le nord.';

  @override
  String get facingQibla => 'Vous êtes face à la Qibla.';

  @override
  String get compassHint =>
      'Tenez le téléphone à plat, loin du métal et des aimants.';

  @override
  String get newAlarm => 'Nouvelle alarme';

  @override
  String get noAlarms =>
      'Réglez une alarme liée à une prière, par exemple 30 minutes avant Fajr. Elle suit l’heure de la prière chaque jour.';

  @override
  String get alarmDeleted => 'Alarme supprimée';

  @override
  String get undo => 'Annuler';

  @override
  String get once => 'Une fois';

  @override
  String get everyDay => 'Tous les jours';

  @override
  String get ringsOnce => 'Aucun jour choisi : elle sonnera une seule fois.';

  @override
  String nextRings(String date, String time) {
    return 'Prochaine sonnerie : $date, $time';
  }

  @override
  String get noNextRing =>
      'Choisissez votre lieu pour voir l’heure de sonnerie.';

  @override
  String get anchor => 'Quand';

  @override
  String get before => 'Avant';

  @override
  String get after => 'Après';

  @override
  String get offset => 'Durée';

  @override
  String get repeat => 'Répéter';

  @override
  String get label => 'Nom';

  @override
  String get vibrate => 'Vibreur';

  @override
  String get snooze => 'Répéter';

  @override
  String get dismiss => 'Arrêter';

  @override
  String get stop => 'Arrêter';

  @override
  String get snoozeLength => 'Durée du rappel';

  @override
  String get snoozeLimit => 'Rappels autorisés';

  @override
  String get challenge => 'Défi';

  @override
  String get challengeNone => 'Toucher un bouton';

  @override
  String get challengeShake => 'Secouer le téléphone';

  @override
  String get challengeMath => 'Résoudre une addition';

  @override
  String get challengeAndroidOnly =>
      'Les alarmes iPhone affichent toujours le bouton d’arrêt du système. Ce choix ne s’applique donc que sur Android.';

  @override
  String get shakeToDismiss => 'Secouez le téléphone pour arrêter';

  @override
  String get solveToDismiss => 'Résolvez l’addition pour arrêter';

  @override
  String get missedAlarm => 'Alarme manquée';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get choose => 'Utiliser ce son';

  @override
  String get sound => 'Son';

  @override
  String get soundChime => 'Carillon';

  @override
  String get soundSoft => 'Doux';

  @override
  String get soundDawn => 'Aube';

  @override
  String get pickAudio => 'Ajouter un son de cet appareil';

  @override
  String get iosSoundLimit =>
      'L’iPhone lit les sons de notification de 30 secondes au plus.';

  @override
  String increase(String label) {
    return 'Augmenter $label';
  }

  @override
  String decrease(String label) {
    return 'Diminuer $label';
  }

  @override
  String get morningAthkar => 'Athkar du matin';

  @override
  String get eveningAthkar => 'Athkar du soir';

  @override
  String get afterPrayerAthkar => 'Athkar après la prière';

  @override
  String get athkarReminderBody => 'Touchez pour ouvrir Ascend et lire.';

  @override
  String get searchAthkar => 'Rechercher dans les athkar';

  @override
  String get allAthkar => 'Tous les athkar';

  @override
  String get timeForThis => 'C’est le moment de les lire';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get startAgain => 'Recommencer';

  @override
  String get progress => 'Progression';

  @override
  String get sessionDone => 'Terminé. Qu’Allah l’accepte.';

  @override
  String get countRepetition => 'Compter une répétition';

  @override
  String get searchQuran => 'Rechercher sourates et versets';

  @override
  String get surahs => 'Sourates';

  @override
  String get juz => 'Juz';

  @override
  String get bookmarks => 'Signets';

  @override
  String get meccan => 'Mecquoise';

  @override
  String get medinan => 'Médinoise';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets',
      one: '$count verset',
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
  String get noBookmarks =>
      'Touchez un verset pendant la lecture pour ajouter un signet.';

  @override
  String get addBookmark => 'Ajouter un signet';

  @override
  String get removeBookmark => 'Retirer le signet';

  @override
  String get searchSettings => 'Rechercher un réglage';

  @override
  String get location => 'Lieu';

  @override
  String get useGps => 'Utiliser ma position';

  @override
  String get locating => 'Recherche de votre position…';

  @override
  String get searchCity => 'Rechercher une ville';

  @override
  String get coordinates => 'Coordonnées';

  @override
  String get enterCoordinates => 'Saisir des coordonnées';

  @override
  String get useCoordinates => 'Utiliser ces coordonnées';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get timeZone => 'Fuseau horaire';

  @override
  String get invalidCoordinates =>
      'La latitude doit être entre −90 et 90, et la longitude entre −180 et 180.';

  @override
  String get locationDenied =>
      'Ascend n’a pas accès à votre position. Cherchez votre ville ou autorisez l’accès dans les réglages.';

  @override
  String get locationOff =>
      'La localisation est désactivée sur ce téléphone. Activez-la ou cherchez votre ville.';

  @override
  String get locationFailed =>
      'Position introuvable. Essayez à l’extérieur ou cherchez votre ville.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get autoUpdateLocation => 'Mettre à jour en voyage';

  @override
  String get autoUpdateLocationHint =>
      'Quand vous ouvrez Ascend ailleurs, il demande d’abord.';

  @override
  String get checkMethod =>
      'Vous avez changé de pays. Vérifiez la méthode de calcul dans les réglages.';

  @override
  String get calculation => 'Méthode de calcul des prières';

  @override
  String get method => 'Méthode';

  @override
  String get ownAngles => 'Angles personnalisés';

  @override
  String get ownAnglesHint =>
      'De combien le soleil est sous l’horizon. Votre mosquée peut vous donner ses angles.';

  @override
  String get fajrAngle => 'Angle du Fajr';

  @override
  String get ishaAngle => 'Angle de l’Isha';

  @override
  String get madhab => 'Heure d’Asr';

  @override
  String get madhabShafi => 'Standard (chaféite, malékite, hanbalite)';

  @override
  String get madhabHanafi => 'Hanafite (plus tard)';

  @override
  String get highLatitude => 'Fajr et Isha lors des nuits courtes';

  @override
  String get automatic => 'Automatique (recommandé)';

  @override
  String get middleOfNight => 'Jusqu’au milieu de la nuit';

  @override
  String get seventhOfNight =>
      'Dans le premier et le dernier septième de la nuit';

  @override
  String get twilightAngle => 'Selon l’angle de la méthode';

  @override
  String get useSuggested => 'Utiliser la méthode habituelle de mon pays';

  @override
  String get adjustments => 'Ajuster les heures (minutes)';

  @override
  String get iqama => 'Iqama';

  @override
  String get iqamaHint =>
      'Affiche l’iqama de votre mosquée sous chaque prière sur l’accueil, comptée depuis l’adhan. Sans rappel.';

  @override
  String sermonAt(String time) {
    return 'Sermon $time';
  }

  @override
  String get hasJumuah => 'Joumou’a le vendredi';

  @override
  String get hasJumuahHint =>
      'Le vendredi, la Joumou’a prend la place du Dhuhr, avec ses propres rappels. Désactivez-le si vous priez le Dhuhr chez vous.';

  @override
  String get sermonFixed => 'Sermon à heure fixe';

  @override
  String get dhuhrFixed => 'Iqama du Dhuhr à heure fixe';

  @override
  String get fixedTime => 'Heure fixe';

  @override
  String get fixedTimeHint =>
      'Les rappels avant et après se comptent à partir d’elle. Celui de l’heure de la prière arrive toujours quand le Dhuhr commence.';

  @override
  String get dhuhrFixedHint =>
      'Elle ne sert pas les jours où le Dhuhr commence plus tard.';

  @override
  String get off => 'Désactivé';

  @override
  String get display => 'Langue et affichage';

  @override
  String get language => 'Langue';

  @override
  String get clockFormat => 'Format de l’heure';

  @override
  String get use12Hour => 'Format 12 heures (AM/PM)';

  @override
  String get use24Hour => 'Format 24 heures';

  @override
  String get arabicDigits => 'Chiffres arabes orientaux';

  @override
  String get firstWeekday => 'Premier jour de la semaine';

  @override
  String get appearance => 'Apparence';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Comme le téléphone';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get pureBlack => 'Noir pur';

  @override
  String get pureBlackHint =>
      'Pour le mode sombre. Peut économiser la batterie sur les écrans OLED.';

  @override
  String get dynamicColor => 'Couleurs du fond d’écran';

  @override
  String get dynamicColorHint =>
      'Prend les couleurs de votre fond d’écran au lieu de la couleur d’accent ci-dessous.';

  @override
  String get accentColor => 'Couleur d’accent';

  @override
  String get notifications => 'Notifications';

  @override
  String get allowReminders => 'Rappels';

  @override
  String get persistentNotification => 'Notification du compte à rebours';

  @override
  String get persistentAndroidHint =>
      'Une notification discrète qui reste en place avec la prochaine prière. Si vous la balayez, elle revient tant que ce réglage est actif.';

  @override
  String get persistentIosHint =>
      'L’iPhone n’autorise pas de notification permanente. Ascend utilise une activité en direct, qu’iOS arrête après environ 8 heures et qui revient à l’ouverture d’Ascend. Les widgets restent toujours à jour.';

  @override
  String get showPersistent => 'Afficher la prochaine prière';

  @override
  String get showLiveActivity => 'Afficher une activité en direct';

  @override
  String get showAllPrayers => 'Lister toutes les prières une fois dépliée';

  @override
  String get showOnLockScreen => 'Afficher sur l’écran verrouillé';

  @override
  String get reminders => 'Rappels';

  @override
  String get defaultForAll => 'Toutes les prières';

  @override
  String usesRuleOf(String name) {
    return 'Comme « $name »';
  }

  @override
  String useRuleOf(String name) {
    return 'Utiliser les réglages de « $name »';
  }

  @override
  String get enabled => 'Me rappeler';

  @override
  String get atTime => 'À l’heure de la prière';

  @override
  String get delivery => 'Façon d’alerter';

  @override
  String get deliverySilent => 'Silencieuse';

  @override
  String get deliveryStandard => 'Son';

  @override
  String get deliveryAdhan => 'Adhan complet';

  @override
  String get adhanPlaceholderHint =>
      'Choisissez votre enregistrement dans Son. D’ici là, un son court est joué.';

  @override
  String get quietHours => 'Heures calmes';

  @override
  String get quietHoursHint =>
      'Pendant ces heures, les rappels arrivent sans son ni vibration, y compris Fajr s’il tombe dedans. Les alarmes sonnent toujours.';

  @override
  String get from => 'De';

  @override
  String get to => 'À';

  @override
  String get silenceAdhan => 'Couper l’adhan';

  @override
  String get silenceAdhanHint =>
      'Votre enregistrement n’est pas joué. Le rappel arrive sans son.';

  @override
  String get alarmDefaultsHint =>
      'Les nouvelles alarmes commencent avec ces réglages.';

  @override
  String get volumeRamp => 'Commencer doucement';

  @override
  String get morningEnds => 'Le matin finit à';

  @override
  String get eveningStarts => 'Le soir commence à';

  @override
  String get eveningEnds => 'Le soir finit à';

  @override
  String get counter => 'Compteur';

  @override
  String get haptics => 'Vibrer pendant le comptage';

  @override
  String get dailyReset => 'Recommencer chaque jour';

  @override
  String get dailyResetHint =>
      'Les compteurs de tous les athkar repartent à zéro à Fajr, ceux d’après la prière à chaque prière.';

  @override
  String get font => 'Police';

  @override
  String get keepAwake => 'Garder l’écran allumé pendant la lecture';

  @override
  String get hijriCalendar => 'Calendrier hégirien';

  @override
  String get maghribRule =>
      'Le jour hégirien commence au Maghrib : la date change à ce moment.';

  @override
  String get calendarSystem => 'Calendrier';

  @override
  String get ummAlQura => 'Umm al-Qura (Arabie saoudite)';

  @override
  String get tabular => 'Schéma fixe';

  @override
  String get dayAdjustment => 'Ajuster de quelques jours';

  @override
  String get dayAdjustmentHint =>
      'Utile si le mois a commencé un autre jour chez vous. Le Ramadan, les Jours blancs et les alarmes hégiriennes suivent.';

  @override
  String get reliability => 'Garantir la sonnerie des alarmes';

  @override
  String get reliabilityAndroid =>
      'Certains téléphones retiennent les rappels et les alarmes pour économiser l’énergie. Autorisez tout ici pour qu’ils arrivent à l’heure.';

  @override
  String get reliabilityIos =>
      'L’iPhone garde au plus 64 notifications à venir. Ascend les complète à chaque ouverture et quand iOS le permet en arrière-plan. Ouvrez donc l’app tous les quelques jours.';

  @override
  String get permissions => 'Autorisations';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionNotificationsWhy =>
      'Sans cela, aucun rappel, compte à rebours ni écran d’alarme ne peut apparaître.';

  @override
  String get permissionExact => 'Alarmes exactes';

  @override
  String get permissionExactWhy =>
      'Sans cela, les rappels et les alarmes peuvent arriver en retard.';

  @override
  String get permissionFullScreen => 'Alarmes plein écran';

  @override
  String get permissionFullScreenWhy =>
      'Affiche l’alarme par-dessus l’écran verrouillé.';

  @override
  String get permissionSystemAlarms => 'Alarmes du système';

  @override
  String get permissionSystemAlarmsWhy =>
      'Sur iOS 26 et ultérieur, les alarmes sonnent même en mode silencieux. Les versions antérieures envoient des alertes répétées.';

  @override
  String get battery => 'Batterie sans restriction';

  @override
  String get batteryWhy =>
      'Évite que le téléphone retarde les rappels pour économiser l’énergie.';

  @override
  String get backgroundRefresh => 'Actualisation en arrière-plan';

  @override
  String get backgroundRefreshWhy =>
      'Permet à iOS de compléter les prochains rappels.';

  @override
  String makerSettings(String maker) {
    return 'Réglages d’arrière-plan $maker';
  }

  @override
  String get makerSettingsWhy =>
      'Ce téléphone peut arrêter les apps en arrière-plan. Autorisez Ascend à démarrer seul.';

  @override
  String get allow => 'Autoriser';

  @override
  String get allowed => 'Autorisé';

  @override
  String get open => 'Ouvrir';

  @override
  String get rescheduleNow => 'Tout remettre en place';

  @override
  String rescheduled(int reminders, int alarms) {
    return 'Rappels en place : $reminders, alarmes : $alarms';
  }

  @override
  String get diagnostics => 'À venir';

  @override
  String scheduledCount(int count) {
    return '$count sur ce téléphone';
  }

  @override
  String get fastingToday => 'Jeûne aujourd’hui ?';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get fasting => 'Jeûne';

  @override
  String get changeAnswer => 'Modifier la réponse';

  @override
  String get northShort => 'N';

  @override
  String get preview => 'Aperçu';

  @override
  String get notificationTextHint =>
      'Le texte des notifications suit la taille de police choisie dans les réglages d’affichage du téléphone.';

  @override
  String get notificationIcon => 'Icône des notifications';

  @override
  String get iconMoon => 'Lune de ce soir';

  @override
  String get iconPrayer => 'Prochaine prière';

  @override
  String get iconSymbol => 'Symbole Ascend';

  @override
  String get appIcon => 'Icône de l’app';

  @override
  String get iconGraphite => 'Graphite';

  @override
  String get iconCobalt => 'Cobalt';

  @override
  String get iconNavy => 'Marine';

  @override
  String get iconWhite => 'Blanc';

  @override
  String get iconBlack => 'Noir';

  @override
  String get iconEmerald => 'Émeraude';

  @override
  String get iconDome => 'Dôme';

  @override
  String get iconCrescent => 'Croissant';

  @override
  String get iconGateway => 'Portail';

  @override
  String get iconStar => 'Étoile';

  @override
  String get appIconHint =>
      'La nouvelle icône apparaît peu après avoir quitté l’app.';

  @override
  String get notificationColor => 'Couleur des notifications';

  @override
  String get iftarCountdown => 'Compte à rebours de l’iftar';

  @override
  String get iftarCountdownHint =>
      'Les jours où vous jeûnez, du Fajr au Maghrib.';

  @override
  String get showMoon => 'Lune à côté de la date';

  @override
  String get reminderLook => 'Contenu des rappels';

  @override
  String get reminderCountdownHint =>
      'Sur les rappels à l’avance, le temps restant jusqu’à la prière.';

  @override
  String get popUp => 'Afficher par-dessus l’écran';

  @override
  String get popUpHint =>
      'Sinon, les rappels vont directement dans le volet des notifications. L’adhan complet et les alarmes s’affichent toujours, pour pouvoir les arrêter.';

  @override
  String get removeAfter => 'Retirer après';

  @override
  String get keepUntilDismissed => 'Jusqu’à fermeture';

  @override
  String get colorAmber => 'Ambre';

  @override
  String get colorNeutral => 'Neutre';

  @override
  String get tryNotification => 'Essayer une notification';

  @override
  String get notificationsBlocked =>
      'Les notifications d’Ascend sont désactivées. Activez-les dans les réglages du téléphone.';

  @override
  String get phoneNotificationSettings =>
      'Réglages de notification du téléphone';

  @override
  String get phoneNotificationSettingsHint =>
      'Votre téléphone peut aussi couper le son de chaque type de notification ou le masquer.';

  @override
  String get shownDetails => 'Ce que les widgets affichent';

  @override
  String get showHijriDate => 'Date hégirienne';

  @override
  String get showCity => 'Ville';

  @override
  String get showSunrise => 'Inclure le lever du soleil dans la liste';

  @override
  String get showCountdown => 'Temps restant';

  @override
  String get showPrayerList => 'Toutes les heures de prière';

  @override
  String get showPrayerListHint =>
      'Demande un widget large, environ 4 colonnes.';

  @override
  String get homeWidget => 'Widget de l’écran d’accueil';

  @override
  String get addWidget => 'Ajouter à l’écran d’accueil';

  @override
  String get addWidgetFailed =>
      'Impossible de l’ajouter d’ici. Appuyez longuement sur l’écran d’accueil et choisissez Widgets.';

  @override
  String get background => 'Arrière-plan';

  @override
  String get opacity => 'Opacité de l’arrière-plan';

  @override
  String get askOnHome => 'Demander si je jeûne';

  @override
  String get askOnHomeHint =>
      'Les jours hors de votre plan, l’accueil vous le demande. Après un oui, il décompte jusqu’à l’iftar.';

  @override
  String get fastingRemindersHint =>
      'Ils arrivent les jours de votre plan. Ceux de l’iftar arrivent aussi quand vous indiquez sur l’accueil que vous jeûnez.';

  @override
  String get suhoorReminder => 'Avant la fin du souhour';

  @override
  String get iftarReminder => 'Avant l’iftar';

  @override
  String get iftarNowReminder => 'À l’iftar';

  @override
  String get fastingDays => 'Plan de jeûne';

  @override
  String get fastingDaysHint =>
      'Ces jours-là, Ascend considère que vous jeûnez, sauf si vous répondez non sur l’accueil. L’Aïd et les jours de Tachriq ne sont jamais inclus.';

  @override
  String get fastMondayThursday => 'Lundis et jeudis';

  @override
  String get fastWhiteDays => 'Jours blancs';

  @override
  String get suhoor => 'Souhour';

  @override
  String get iftar => 'Iftar';

  @override
  String suhoorEndsIn(String time) {
    return 'Fin du souhour dans $time';
  }

  @override
  String iftarIn(String time) {
    return 'Iftar dans $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'Le jour finit dans $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'La nuit finit dans $time';
  }

  @override
  String get breakFast => 'C’est l’heure de rompre le jeûne';

  @override
  String get remindersOff =>
      'Les rappels sont désactivés dans les réglages de notification. Ceux-ci n’arriveront donc pas.';

  @override
  String get fastCompleted => 'Jeûne terminé';

  @override
  String get notFasting => 'Pas de jeûne';

  @override
  String get nextHolidays => 'Prochaines fêtes';

  @override
  String get holidaysHint =>
      'Les dates sont calculées. L’observation locale de la lune peut les décaler d’un jour ou deux.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dans $days jours',
      one: 'Demain',
      zero: 'Aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'Le compte à rebours passe à la prière suivante';

  @override
  String get nothingScheduled => 'Rien n’est en place.';

  @override
  String get data => 'Vos données';

  @override
  String get exportSettings => 'Sauvegarder';

  @override
  String get exportHint =>
      'Enregistre tout dans un seul fichier : réglages, lieu, alarmes, plan de jeûne, signets, progrès de lecture, compteurs, sons ajoutés et icône de l’application.';

  @override
  String get exported => 'Sauvegarde enregistrée';

  @override
  String get importSettings => 'Restaurer une sauvegarde';

  @override
  String get imported => 'Sauvegarde restaurée';

  @override
  String get importFailed =>
      'Ce fichier ne peut pas être restauré. Choisissez-en un créé avec « Sauvegarder ». S’il vient d’un Ascend plus récent, mettez d’abord à jour.';

  @override
  String get resetSettings => 'Réinitialiser les réglages';

  @override
  String get resetHint =>
      'Efface votre plan de jeûne, les corrections d’horaires, les rappels et tous les autres réglages. Lieu, langue, alarmes et signets restent.';

  @override
  String get about => 'À propos';

  @override
  String get support => 'Soutenir le développement';

  @override
  String get supportHint => 'Contribution volontaire · ouvre patreon.com';

  @override
  String get supportMission =>
      'Ascend est gratuit pour tous, sans publicité et sans compte. S’il vous aide, vous pouvez contribuer au coût de son développement.';

  @override
  String get supportFree =>
      'Toutes les fonctions sont gratuites. La contribution est volontaire et ne débloque rien dans l’application.';

  @override
  String get openPatreon => 'Ouvrir Patreon';

  @override
  String get supportThanks => 'Heureux que cela vous ait aidé aujourd’hui';

  @override
  String get supportAsk =>
      'Ascend est gratuit pour tous. Si vous le souhaitez, vous pouvez aider à ce qu’il le reste.';

  @override
  String get maybeLater => 'Peut-être plus tard';

  @override
  String get supportLater =>
      'Nous ne redemanderons pas. Vous le trouverez toujours dans les réglages.';

  @override
  String get version => 'Version';

  @override
  String get licenses => 'Licences';

  @override
  String get credits => 'Crédits';

  @override
  String get offlinePromise =>
      'Ascend fonctionne entièrement sur votre téléphone. Il ne se connecte jamais à Internet.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get privacyPolicyHint => 'En anglais · s’ouvre dans le navigateur';

  @override
  String get welcome => 'Bienvenue dans Ascend';

  @override
  String get whereAreYou => 'Où êtes-vous ?';

  @override
  String get locationReason =>
      'Les heures de prière dépendent de votre position. Elle reste sur ce téléphone.';

  @override
  String get howCalculated => 'Comment calculer les heures ?';

  @override
  String get methodReason =>
      'C’est la méthode habituelle de votre région. Comparez-la avec votre mosquée et changez-la au besoin.';

  @override
  String get stayOnTime => 'Toujours à l’heure';

  @override
  String get permissionsReason =>
      'Autorisez ces éléments pour que rappels et alarmes ne soient jamais en retard. Vous pourrez les modifier dans les réglages.';

  @override
  String get back => 'Retour';

  @override
  String get start => 'Commencer';

  @override
  String get channelReminders => 'Rappels';

  @override
  String get channelSilent => 'Rappels silencieux';

  @override
  String get channelAdhan => 'Adhan complet';

  @override
  String get repeatWeekly => 'Chaque semaine';

  @override
  String get repeatInterval => 'Tous les x jours';

  @override
  String get repeatMonthly => 'Chaque mois';

  @override
  String get repeatDates => 'Dates choisies';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toutes les $count semaines',
      one: 'Chaque semaine',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tous les $count jours',
      one: 'Chaque jour',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'Fréquence';

  @override
  String get startingOn => 'À partir du';

  @override
  String monthlyOn(String days) {
    return 'Chaque mois : $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'Chaque mois hégirien : $days';
  }

  @override
  String get hijriMonths => 'Mois hégiriens';

  @override
  String get monthDayHint => 'Les mois sans le jour choisi sont ignorés.';

  @override
  String get addDate => 'Ajouter une date';

  @override
  String get removeDate => 'Retirer cette date';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dates',
      one: '$count date',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'Heure différente chaque jour';

  @override
  String get noUpcoming => 'Aucun jour à venir. Choisissez-en au moins un.';

  @override
  String get clockTime => 'Heure fixe';

  @override
  String get ringAt => 'Sonne à';

  @override
  String get duha => 'Duha';

  @override
  String get fajrEnded => 'Le temps du Fajr est terminé';

  @override
  String get otherTimes => 'Autres moments';

  @override
  String get duhaHint =>
      'Le Duha commence environ 15 minutes après le lever du soleil et finit environ 10 minutes avant que le soleil quitte le zénith.';

  @override
  String get monochrome => 'Monochrome';

  @override
  String get tasbeeh => 'Compteur de dhikr';

  @override
  String get tasbeehHint => 'Compter le dhikr, avec sa source';

  @override
  String get beforeSleep => 'Avant de dormir';

  @override
  String get goal => 'Mon objectif';

  @override
  String get noGoal => 'Sans objectif';

  @override
  String get noNarratedCount =>
      'Aucun nombre n’est rapporté : l’objectif est votre choix.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries terminées',
      one: '$count série terminée',
      zero: 'Aucune série',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'Aujourd’hui : $count';
  }

  @override
  String get undoCount => 'Annuler une';

  @override
  String get moon => 'Lune';

  @override
  String get moonNew => 'Nouvelle lune';

  @override
  String get moonWaxingCrescent => 'Premier croissant';

  @override
  String get moonFirstQuarter => 'Premier quartier';

  @override
  String get moonWaxingGibbous => 'Gibbeuse croissante';

  @override
  String get moonFull => 'Pleine lune';

  @override
  String get moonWaningGibbous => 'Gibbeuse décroissante';

  @override
  String get moonLastQuarter => 'Dernier quartier';

  @override
  String get moonWaningCrescent => 'Dernier croissant';

  @override
  String moonLit(String percent) {
    return 'Éclairée à $percent';
  }

  @override
  String get nextPhases => 'Prochaines phases';

  @override
  String get moonHint =>
      'Calculées pour votre fuseau horaire. Un mois hégirien commence au nouveau croissant, un jour ou plus après la nouvelle lune : les dates diffèrent donc un peu.';

  @override
  String get chooseDhikr => 'Choisir un autre dhikr';

  @override
  String get hapticStrength => 'Force de la vibration';

  @override
  String get hapticMilestones => 'Seulement aux fins de série';

  @override
  String get hapticMilestonesHint =>
      'Vibre à la fin d’une formule ou d’une série, pas à chaque répétition.';

  @override
  String get hapticHint => 'Aucune vibration en mode silencieux.';

  @override
  String get hapticUnsupported => 'Cet appareil ne peut pas vibrer.';

  @override
  String resetToDefault(String label) {
    return 'Rétablir $label par défaut';
  }

  @override
  String get motionAndProgress => 'Animations et progression';

  @override
  String get animationSpeed => 'Vitesse des animations';

  @override
  String get progressThickness => 'Épaisseur de la barre de progression';

  @override
  String get tapToTry => 'Touchez le nombre pour essayer';

  @override
  String get alarmVolume => 'Volume de l’alarme';

  @override
  String get adhanVolume => 'Volume de vos propres sons';

  @override
  String get volumeHint =>
      '100 % correspond au volume des alarmes du téléphone.';

  @override
  String get listen => 'Écouter';

  @override
  String get custom => 'Personnalisé';

  @override
  String numberRange(String min, String max) {
    return 'De $min à $max';
  }

  @override
  String get arabicFont => 'Police arabe';

  @override
  String get interfaceFont => 'Police de l’application';

  @override
  String get phoneFont => 'Police du téléphone';

  @override
  String get defaultLabel => 'Par défaut';

  @override
  String get fontSample => 'Les meilleures paroles sont le rappel d’Allah.';

  @override
  String get interfaceFontHint =>
      'Pour les menus, les titres et les traductions. L’arabe utilise celle du téléphone si la police choisie ne le contient pas.';

  @override
  String get quranFontHint =>
      'Seules les polices contenant tous les signes du texte uthmani sont proposées.';

  @override
  String get minutesUnit => 'minutes';

  @override
  String get hapticFollow => 'Suivre la vibration tactile du téléphone';

  @override
  String get hapticFollowHint =>
      'Si la vibration tactile est désactivée dans les réglages du téléphone, le comptage ne vibre pas non plus.';

  @override
  String get deliveryVibrate => 'Vibration seule';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationBrief => 'Courte';

  @override
  String get vibrationNormal => 'Normale';

  @override
  String get vibrationLong => 'Longue';

  @override
  String get vibrationPulsing => 'Saccadée';

  @override
  String get dnd => 'Silence pendant la prière';

  @override
  String get dndSwitch => 'Rendre le téléphone silencieux pendant la prière';

  @override
  String get dndHint =>
      'Active le mode Ne pas déranger du téléphone à chaque prière, puis le désactive. Si vous l’avez activé vous-même, il reste actif.';

  @override
  String get dndPrayers => 'Prières';

  @override
  String get dndStart => 'Commence après l’adhan';

  @override
  String get dndLength => 'Durée';

  @override
  String dndFromAdhan(String length) {
    return 'Dès l’adhan, $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return '$minutes après l’adhan, $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'Dès l’iqama, $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'Dès le sermon, $length';
  }

  @override
  String get dndTarawih => 'Durée du Isha avec Tarawih';

  @override
  String get dndTarawihHint =>
      'Pendant le Ramadan seulement. Désactivé : comme les autres jours.';

  @override
  String get dndTimesHint =>
      'Avec une heure d’iqama, il commence à ce moment. Touchez une prière pour lui donner ses propres durées.';

  @override
  String get dndAllows => 'Ce qui reste autorisé';

  @override
  String get dndPriority => 'Ce que mon téléphone autorise';

  @override
  String get dndAlarmsOnly => 'Alarmes seulement';

  @override
  String get dndAllowsHint =>
      'Choisissez les personnes et les applications dans les réglages Ne pas déranger du téléphone. Les rappels d’Ascend restent silencieux pendant ce temps.';

  @override
  String get permissionDnd => 'Accès à Ne pas déranger';

  @override
  String get permissionDndWhy =>
      'Permet à Ascend d’activer et de désactiver Ne pas déranger.';

  @override
  String get dndTurnsOn => 'Ne pas déranger s’active';

  @override
  String get dndTurnsOff => 'Ne pas déranger se désactive';

  @override
  String get readingLayout => 'Présentation';

  @override
  String get layoutFlowing => 'Texte continu';

  @override
  String get pageColor => 'Couleur de la page';

  @override
  String get pageApp => 'Comme l’application';

  @override
  String get pageSepia => 'Sépia';

  @override
  String get pageNight => 'Sombre chaud';

  @override
  String get goTo => 'Aller à';

  @override
  String get page => 'Page';

  @override
  String get textAndPage => 'Texte et page';

  @override
  String get copyVerse => 'Copier le verset';

  @override
  String get copied => 'Copié';

  @override
  String get highLatitudeHint =>
      'Un autre choix pour les nuits courtes peut aider.';

  @override
  String get openCalculation => 'Ouvrir la méthode de calcul';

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
  String get firstReading => 'Ma lecture';

  @override
  String get readings => 'Lectures';

  @override
  String get readingsHint =>
      'Ouvrir le Coran depuis l’accueil garde votre place et compte pour votre objectif. Ouvrir une sourate, un signet ou un résultat de recherche ne change rien.';

  @override
  String get newReading => 'Nouvelle lecture';

  @override
  String get editReading => 'Modifier la lecture';

  @override
  String get readingName => 'Nom';

  @override
  String get readingNameHint => 'Par exemple, Mémorisation';

  @override
  String get startsAt => 'Commence à';

  @override
  String get lastVerseRead => 'Dernier verset lu';

  @override
  String get surah => 'Sourate';

  @override
  String get verse => 'Verset';

  @override
  String get deleteReading => 'Supprimer la lecture';

  @override
  String get deleteReadingHint =>
      'Sa place et sa progression seront supprimées. Votre objectif et votre série restent.';

  @override
  String yourPlace(String place) {
    return 'Votre place : $place';
  }

  @override
  String get continueLabel => 'Continuer';

  @override
  String get startReading => 'Commencer la lecture';

  @override
  String quartersOf(String juz) {
    return 'Quarts de $juz';
  }

  @override
  String get bookmarkRemoved => 'Signet supprimé';

  @override
  String get accuracyHigh => 'Bonne précision';

  @override
  String get accuracyMedium => 'Précision moyenne';

  @override
  String get accuracyLow => 'Faible précision';

  @override
  String get accuracyUnknown => 'Ce téléphone n’indique pas sa précision';

  @override
  String accuracyWithin(String degrees) {
    return 'À environ $degrees° près';
  }

  @override
  String get calibrateHint =>
      'Faites des huit avec le téléphone jusqu’à ce que la précision s’améliore.';

  @override
  String get magnetNearby =>
      'Un objet magnétique est peut-être proche. Éloignez-vous du métal et des haut-parleurs, et retirez une coque magnétique. Faites ensuite des huit avec le téléphone.';

  @override
  String get compassUnreliable => 'Ne vous fiez pas encore à la boussole.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'Sonne dans $duration';
  }

  @override
  String get vibrateOnlyHint =>
      'Les rappels vibrent au lieu de jouer un son ou l’adhan. Les alarmes sonnent toujours.';

  @override
  String get layoutVerses => 'Liste de versets';

  @override
  String get layoutAyah => 'Verset par verset';

  @override
  String get dailyGoal => 'Objectif du jour';

  @override
  String get dailyGoalHint =>
      'Les versets lus en ouvrant le Coran depuis l’accueil comptent, chacun une fois par jour. Vous seul voyez cela.';

  @override
  String versesToday(String count, String goal) {
    return '$count versets sur $goal aujourd’hui';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de suite',
      one: '$count jour de suite',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Objectif du jour atteint';

  @override
  String surahFinished(String surah) {
    return '$surah terminée';
  }

  @override
  String get quranFinished => 'Vous avez terminé tout le Coran';

  @override
  String get quranFinishedDetail =>
      'Votre prochaine lecture commence maintenant.';

  @override
  String get toYourRight => 'à votre droite';

  @override
  String get toYourLeft => 'à votre gauche';

  @override
  String get backToTop => 'Revenir en haut';

  @override
  String get returnToVerse => 'Retour';

  @override
  String get gregorian => 'Grégorien';

  @override
  String get hijri => 'Hégirien';

  @override
  String get monthTitle => 'Horaires du mois';

  @override
  String get downloadTimes => 'Télécharger les horaires de prière';

  @override
  String get ownPeriod => 'Autre période';

  @override
  String get filePdf => 'PDF à imprimer';

  @override
  String get fileCalendar => 'Appli d’agenda';

  @override
  String get fileCalendarHint =>
      'Ajoute chaque prière à votre agenda. Les entrées ne changent pas si vous changez ici de lieu ou de méthode.';

  @override
  String get importHint =>
      'Remplace vos réglages, alarmes, signets et progrès sur ce téléphone.';

  @override
  String get prayerTimes => 'Heures de prière';

  @override
  String get saveAthkar => 'Enregistrer ces athkar';

  @override
  String get saved => 'Enregistrés';

  @override
  String get share => 'Partager';

  @override
  String get asImage => 'Partager ou enregistrer en image';

  @override
  String get imageSquare => 'Carré';

  @override
  String get imagePortrait => 'Portrait';

  @override
  String get imageStory => 'Story';

  @override
  String get translation => 'Traduction';

  @override
  String get translationHint =>
      'En anglais, sous l’arabe du Coran, des athkar et du compteur.';

  @override
  String get translationByTap =>
      'En texte continu, touchez un verset pour la lire.';

  @override
  String get transliteration => 'Translittération';

  @override
  String get reward => 'Mérite';

  @override
  String get transliterationHint =>
      'Le son de l’arabe en lettres latines, pour le compteur et les athkar du matin, du soir et d’après la prière.';

  @override
  String get belowArabic => 'Sous le texte arabe';

  @override
  String get sizeBelowArabic => 'Taille sous le texte arabe';

  @override
  String get rewardHint => 'Ce que promet le hadith, ou une note à son sujet.';

  @override
  String get meaningAndTafsir => 'Sens et tafsir';

  @override
  String get textColor => 'Couleur du texte';

  @override
  String get alignLeft => 'Aligner à gauche';

  @override
  String get alignCenter => 'Centrer';

  @override
  String get alignRight => 'Aligner à droite';

  @override
  String get fileFailed =>
      'Cela n’a pas marché. Le téléphone est peut-être plein.';

  @override
  String get gradeSahih => 'Sahih (authentique)';

  @override
  String get gradeHasan => 'Hassan (bon)';

  @override
  String get companionWords => 'Paroles d’un Compagnon';

  @override
  String get openSource => 'Ouvrir la source dans le navigateur';

  @override
  String get noBrowser =>
      'Aucune application de ce téléphone ne peut ouvrir le lien.';

  @override
  String get narratedIn => 'Où c’est rapporté';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get topicDaily => 'Vie quotidienne';

  @override
  String get topicFood => 'Repas et jeûne';

  @override
  String get topicHajj => 'Hajj et sacrifice';

  @override
  String get topicHardship => 'Soucis et protection';

  @override
  String get topicIllness => 'Maladie et décès';

  @override
  String get topicPeople => 'Relations et réunions';

  @override
  String get topicPraise => 'Pardon et louange';

  @override
  String get topicPrayer => 'Prière et mosquée';

  @override
  String get topicSleep => 'Sommeil et réveil';

  @override
  String get topicTravel => 'Voyage';

  @override
  String get topicWeather => 'Météo et nouvelle lune';

  @override
  String get unsaveAthkar => 'Retirer des enregistrés';

  @override
  String untilNext(String prayer) {
    return 'avant $prayer';
  }

  @override
  String get widgetNextHint =>
      'La prochaine prière, son heure et le temps restant.';

  @override
  String get widgetDay => 'Prières du jour';

  @override
  String get widgetDayHint =>
      'Les heures des cinq prières, la prochaine étant mise en évidence.';

  @override
  String get timesNeedUpdate => 'Heures à actualiser';

  @override
  String get tapToOpen => 'Touchez pour ouvrir Ascend';

  @override
  String get chooseCity => 'Choisissez votre ville';

  @override
  String get deleteAlarm => 'Supprimer l’alarme';

  @override
  String get sortAlarms => 'Trier les alarmes';

  @override
  String get sortNextRing => 'Prochaine sonnerie';

  @override
  String get sortTimeOfDay => 'Heure de la journée';

  @override
  String get sortName => 'Nom';

  @override
  String get sortAdded => 'Date d’ajout';

  @override
  String get soonestFirst => 'La plus proche d’abord';

  @override
  String get latestFirst => 'La plus tardive d’abord';

  @override
  String get earliestFirst => 'La plus tôt d’abord';

  @override
  String get nameUp => 'De A à Z';

  @override
  String get nameDown => 'De Z à A';

  @override
  String get oldestFirst => 'La plus ancienne d’abord';

  @override
  String get newestFirst => 'La plus récente d’abord';

  @override
  String get testAlarm => 'Tester l’alarme';

  @override
  String get testAlarmHint =>
      'Sonne une fois, exactement comme vos alarmes, avec le son et les choix ci-dessus. Vos alarmes ne changent pas. Verrouillez le téléphone pour voir l’écran verrouillé.';

  @override
  String get testDelay => 'Sonne après';

  @override
  String get startTest => 'Lancer le test';

  @override
  String get cancelTest => 'Annuler le test';

  @override
  String get alarmProblems => 'Ce qui peut bloquer une alarme';

  @override
  String get noAlarmProblems => 'Rien ne semble pouvoir bloquer une alarme.';

  @override
  String get alarmVolumeLow => 'Le volume des alarmes est au minimum';

  @override
  String get alarmVolumeLowWhy =>
      'Vous risquez de ne pas entendre une alarme. Augmentez-le dans les réglages du son.';

  @override
  String get alarmsSilenced => 'Ne pas déranger bloque les alarmes';

  @override
  String get alarmsSilencedWhy =>
      'Les alarmes restent muettes tant qu’il est activé ainsi. Autorisez-les dans ses réglages.';

  @override
  String get alarmScreenBlocked => 'Les notifications d’alarme sont réduites';

  @override
  String get alarmScreenBlockedWhy =>
      'L’alarme risque de ne pas s’afficher sur l’écran verrouillé.';

  @override
  String get sharedWithMorning => 'Compte aussi dans vos athkar du matin.';

  @override
  String get compassName => 'Boussole';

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
      'Trop près de la Kaaba pour en déduire la direction.';

  @override
  String fastNext(String date) {
    return 'Prochain jeûne : $date';
  }

  @override
  String get fastNone => 'Aucun jour prévu';

  @override
  String get repeatYearly => 'Chaque année';

  @override
  String get fastDawud => 'Jeûne de Dawoud';

  @override
  String get fastDawudHint => 'Un jour de jeûne, le lendemain sans jeûne';

  @override
  String get fastWhiteDaysHint => 'Les 13, 14 et 15 du mois hégirien';

  @override
  String get fastShawwal => 'Six jours de Chawwal';

  @override
  String get fastShawwalHint =>
      'Prévus du 2 au 7. Vous pouvez les déplacer plus bas.';

  @override
  String get fastAshura => 'Achoura et la veille';

  @override
  String get fastDayByDay => 'Jour par jour';

  @override
  String get fastDayByDayHint =>
      'Votre plan est marqué. Touchez un jour pour l’ajouter ou le retirer.';

  @override
  String get fastUndoDays => 'Annuler les changements de jours isolés';

  @override
  String get fastFridayHint =>
      'Le vendredi se jeûne avec la veille ou le lendemain.';

  @override
  String get noFastingDay => 'Pas de jeûne ce jour-là';

  @override
  String get fastBeforeRamadanHint =>
      'On ne jeûne pas le jour ou les deux jours avant Ramadan, sauf si l’on a l’habitude de jeûner ce jour-là.';

  @override
  String get fastEveryDayHint =>
      'Jeûner tous les jours est déconseillé. Le meilleur jeûne est un jour sur deux.';

  @override
  String get fastArafahHint => 'Pour ceux qui ne sont pas au Hajj';

  @override
  String get sunset => 'Coucher du soleil';

  @override
  String get sunHighest => 'Soleil au zénith';

  @override
  String get afterFajrPrayer => 'Après la prière du Fajr';

  @override
  String get afterAsrPrayer => 'Après la prière du Asr';

  @override
  String get forbiddenTimes => 'Moments où la prière est interdite';

  @override
  String noVoluntaryUntil(String time) {
    return 'Pas de prière surérogatoire jusqu’à $time';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return 'Après $prayer : pas de prière surérogatoire avant $time';
  }

  @override
  String get forbiddenTimesHint =>
      'Cela concerne les prières surérogatoires. Pour la plupart des savants, une prière obligatoire en retard s’accomplit quand même. Ils divergent sur les prières qui ont une cause, comme la salutation de la mosquée.';

  @override
  String get forbiddenMinutesHint =>
      'Les minutes au lever, à midi et au coucher du soleil sont des estimations.';

  @override
  String get whichPrayersAllowed => 'Quelles prières sont permises ?';

  @override
  String get isAllowed => 'Permise';

  @override
  String get isNotAllowed => 'Non permise';

  @override
  String get notAtThreeTimes =>
      'Pas au lever, au zénith ni au coucher du soleil';

  @override
  String get allFourSchools => 'Les quatre écoles';

  @override
  String get schoolsButHanafi => 'Écoles malikite, chaféite et hanbalite';

  @override
  String get schoolHanafi => 'École hanafite';

  @override
  String get schoolsButShafii => 'Écoles hanafite, malikite et hanbalite';

  @override
  String get shafiiAndOthers =>
      'École chaféite, ainsi qu’Ibn Taymiyya, Ibn al-Qayyim, Ibn Baz et Ibn Uthaymin';

  @override
  String get todaysAsr => 'Le Asr du jour, même au coucher du soleil';

  @override
  String get todaysAsrNote =>
      'Qui en prie une rak’a avant le coucher du soleil l’a atteinte. Ne la retardez pas jusque-là.';

  @override
  String get funeralAfterFajrAsr =>
      'La prière funéraire après le Fajr et le Asr';

  @override
  String get funeralNote =>
      'Au lever, au zénith et au coucher du soleil, les écoles divergent.';

  @override
  String get missedPrayer => 'Une prière obligatoire manquée';

  @override
  String get missedPrayerNote =>
      'Qui oublie une prière la fait dès qu’il s’en souvient.';

  @override
  String get prayerWithReason => 'Une prière surérogatoire liée à une cause';

  @override
  String get prayerWithReasonNote =>
      'Comme deux rak’as en entrant dans une mosquée, ou la prière de l’éclipse.';

  @override
  String get otherVoluntary => 'Toute autre prière surérogatoire';

  @override
  String get otherVoluntaryNote => 'Priez-la avant ou après ces moments.';

  @override
  String get forbiddenExceptions => 'Exceptions';

  @override
  String get middayMaliki =>
      'Le zénith n’est pas un moment interdit chez les malikites. Chez les chaféites, il ne l’est pas le vendredi.';

  @override
  String get meccaExceptions =>
      'À La Mecque, les chaféites permettent la prière à tout moment. Les hanbalites permettent les deux rak’as après le tour de la Kaaba.';

  @override
  String get whyForbidden => 'Pourquoi ces moments ?';

  @override
  String get whyForbiddenText =>
      'Au lever et au coucher du soleil, ceux qui l’adorent se prosternent devant lui. Au zénith, l’Enfer est attisé. Ainsi l’a expliqué le Prophète ﷺ.';

  @override
  String get forbiddenSummaryNote =>
      'Résumé de l’Encyclopédie koweïtienne du fiqh (volume 7) et de l’encyclopédie de fiqh de dorar.net. Aucun savant n’a relu cette page. Suivez votre école ou demandez à une personne de science.';

  @override
  String exportedWithout(String names) {
    return 'Sauvegarde enregistrée. Trop volumineux pour être inclus : $names';
  }

  @override
  String get month => 'Mois';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint =>
      'Les années où ce mois n’a pas ce jour sont ignorées.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get settingsLostTitle => 'Certains réglages étaient endommagés';

  @override
  String get settingsLostBody =>
      'Ils n’ont pas pu être lus et sont revenus à leurs valeurs par défaut. Vos alarmes, vos signets et votre lecture n’ont pas été touchés. Vérifiez votre ville et vos rappels.';

  @override
  String get damagedAlarms =>
      'Certaines alarmes enregistrées sont endommagées et ne sonneront pas. Supprimez-les et réglez-les à nouveau.';

  @override
  String get deleteDamagedAlarms => 'Supprimer les alarmes endommagées';

  @override
  String get alarmsNotLoaded =>
      'Vos alarmes n’ont pas pu être chargées. Fermez Ascend et ouvrez-le à nouveau.';

  @override
  String get planFailed =>
      'Les rappels et les alarmes n’ont pas pu être mis à jour';

  @override
  String get planFailedHint =>
      'Ceux déjà réglés sonnent toujours. Touchez pour réessayer.';

  @override
  String get errorLog => 'Partager le journal des erreurs';

  @override
  String get errorLogHint =>
      'Aide à trouver un problème. Il reste sur ce téléphone jusqu’à ce que vous le partagiez.';

  @override
  String get startFailed => 'Ascend n’a pas pu démarrer';

  @override
  String get startFailedHint =>
      'Rien n’a été supprimé. Réessayez ou redémarrez votre téléphone.';

  @override
  String get exportFailed => 'La sauvegarde n’a pas pu être enregistrée.';

  @override
  String get soundFailed =>
      'Ce fichier n’a pas pu être ajouté. Essayez un autre fichier audio.';

  @override
  String deleteSound(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'Les rappels et alarmes qui l’utilisent joueront « $sound » à la place.';
  }

  @override
  String get deleteLabel => 'Supprimer';

  @override
  String get remindersAreOff => 'Les rappels sont désactivés';

  @override
  String get turnOn => 'Activer';

  @override
  String get bellOneDay =>
      'Pour ce jour seulement. Ensuite, vos réglages s\'appliquent à nouveau.';

  @override
  String get restore => 'Restaurer';

  @override
  String backupFrom(String date) {
    return 'Cette sauvegarde date du $date.';
  }

  @override
  String get undoForDays => 'Vous pouvez annuler ici pendant 7 jours.';

  @override
  String get resetConfirm =>
      'Votre plan de jeûne, les corrections d\'horaires, les heures d\'iqama, les rappels, l\'apparence de l\'application et tous les autres réglages reviennent aux valeurs par défaut. Votre lieu, la langue, les alarmes, les signets, la progression de lecture et les compteurs restent.';

  @override
  String get undoReplace => 'Annuler la restauration ou la réinitialisation';

  @override
  String backFrom(String date) {
    return 'Tout redevient comme le $date.';
  }

  @override
  String get undone => 'Tout est redevenu comme avant';

  @override
  String get backupPrivate =>
      'Toute personne qui possède le fichier peut le lire, y compris votre lieu.';

  @override
  String get notSaved => 'Non enregistré';

  @override
  String get keepEditing => 'Continuer';

  @override
  String get notLoaded => 'Impossible de charger ce contenu.';

  @override
  String get timeZoneUnknown => 'Choisissez un fuseau horaire dans la liste.';

  @override
  String get startAgainHint =>
      'Tous les compteurs de ces athkar repartent de zéro.';

  @override
  String get wrongAnswer => 'Ce n\'est pas juste. Réessayez.';

  @override
  String get colorGreen => 'Vert';

  @override
  String get colorBlue => 'Bleu';

  @override
  String get colorPurple => 'Violet';

  @override
  String get colorRed => 'Rouge';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorOlive => 'Olive';

  @override
  String get ownColor => 'Couleur personnalisée';

  @override
  String get ownPicture => 'Image personnalisée';

  @override
  String get pictureFailed =>
      'Cette image n’a pas pu être ouverte. Essayez-en une autre.';

  @override
  String get accentShades =>
      'L’app en tire ses teintes claires et foncées, pour que le texte reste facile à lire.';

  @override
  String get colorTeal => 'Turquoise';

  @override
  String get colorPink => 'Rose';

  @override
  String get colorYellow => 'Jaune';

  @override
  String get colorBrown => 'Marron';

  @override
  String compassOffBy(String degrees) {
    return 'Direction approximative : l’écart peut atteindre $degrees°.';
  }

  @override
  String get qiblaAhead => 'La Qibla est à peu près devant vous.';

  @override
  String searchLimited(String count) {
    return 'Seuls les $count premiers versets sont affichés. Ajoutez un mot pour préciser.';
  }

  @override
  String get fastDaysUndone =>
      'Les changements de jours isolés ont été retirés';

  @override
  String get settingsReset => 'Réglages réinitialisés';

  @override
  String get resetPage => 'Réinitialiser cette page';

  @override
  String get pageReset => 'Page réinitialisée';

  @override
  String get remindersOnHint =>
      'Pour les prières, les athkar, le jeûne et les autres moments.';

  @override
  String get remindersOffHint =>
      'Aucun rappel n’arrive. Les alarmes sonnent toujours et le compte à rebours reste.';

  @override
  String offsetBefore(String offset) {
    return '$offset avant';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset après';
  }

  @override
  String get silentHint => 'Arrive sans son ni vibration.';

  @override
  String get soundHint =>
      'Reste muet quand le téléphone est en silencieux ou en mode Ne pas déranger.';

  @override
  String get adhanHint =>
      'Joue tout votre enregistrement à l’heure de la prière. Vous pouvez l’arrêter depuis la notification.';

  @override
  String get addAdhanHint =>
      'Pour entendre l’adhan, ajoutez votre propre enregistrement dans Son.';

  @override
  String get ownSoundsHint =>
      'Pour l’adhan et les autres sons que vous avez ajoutés. 100 % correspond au volume de la sonnerie du téléphone.';

  @override
  String get timeLeftHint => 'Sinon, seule l’heure de la prière s’affiche.';

  @override
  String get expandHint => 'Balayez la notification vers le bas pour les voir.';

  @override
  String get removeAfterHint =>
      'Les rappels envoyés à l’avance disparaissent aussi quand l’heure arrive.';

  @override
  String changeTo(String mode) {
    return 'Passer à : $mode';
  }

  @override
  String get methodHint =>
      'Change surtout Fajr et Isha. Choisissez celle de votre mosquée.';

  @override
  String get madhabHint =>
      'Les écoles diffèrent sur le début d’Asr. Il est plus tard chez les hanafites.';

  @override
  String get shortNightsHint =>
      'Utile loin de l’équateur, où il ne fait parfois pas tout à fait nuit en été.';

  @override
  String get adjustmentsHint =>
      'Pour une mosquée toujours en avance ou en retard de quelques minutes. Les rappels et les alarmes suivent.';

  @override
  String get gpsHint => 'Votre position reste sur ce téléphone.';

  @override
  String get travelOnHint =>
      'Quand vous ouvrez Ascend ailleurs, les horaires s’adaptent d’eux-mêmes.';

  @override
  String get travelNeedsGps =>
      'Fonctionne après avoir touché « Utiliser ma position ».';

  @override
  String zoneOf(String city) {
    return 'heure de $city';
  }

  @override
  String get coordinatesHint =>
      'Pour les lieux absents de la liste. Le sud et l’ouest sont négatifs.';

  @override
  String get alarmDefaultsShared =>
      'Le volume et le début en douceur valent pour toutes les alarmes.';

  @override
  String get volumeRampHint =>
      'L’alarme monte pendant cette durée au lieu de commencer à plein volume.';

  @override
  String get challengeHint =>
      'Plus difficile à moitié endormi. Répéter l’alarme ne le demande pas.';

  @override
  String get anchorHint => 'Suit cette heure de jour en jour.';

  @override
  String get labelHint => 'Affiché pendant la sonnerie.';

  @override
  String get noSnoozeHint => 'L’alarme n’a pas de bouton pour répéter.';

  @override
  String get snoozeLimitHint =>
      'Une alarme que personne n’arrête pendant 10 minutes se répète d’elle-même, jusqu’à épuisement de ce nombre.';

  @override
  String get hijriMonthsHint => 'Suit vos réglages du calendrier hégirien.';

  @override
  String get widgetLook => 'Apparence des deux widgets';

  @override
  String opacityHint(String percent) {
    return 'À $percent, votre fond d’écran apparaît derrière.';
  }

  @override
  String get morningEndsHint =>
      'L’accueil propose les athkar du matin de Fajr jusqu’à ce moment.';

  @override
  String get eveningHint =>
      'L’accueil propose les athkar du soir entre ces deux moments.';

  @override
  String arrivesAfter(String prayer) {
    return 'Arrive après $prayer.';
  }

  @override
  String get tapOpensAthkar => 'Touchez-le pour ouvrir les athkar.';

  @override
  String get athkarSoundHint =>
      'Le son et la vibration sont ceux de « Toutes les prières » dans les réglages de notification.';

  @override
  String get dailyResetOffHint =>
      'Les compteurs restent jusqu’à ce que vous choisissiez « Recommencer ». Le compteur de dhikr repart toujours à Fajr.';

  @override
  String get counterSettings => 'Réglages du compteur';

  @override
  String get keepAwakeHint => 'Consomme plus de batterie.';

  @override
  String get goToPageOrJuz => 'Aller à une page ou un juz';

  @override
  String get languageHint =>
      'Pour l’application, les notifications et les widgets.';

  @override
  String showsTime(String time) {
    return 'Affiche $time.';
  }

  @override
  String get firstWeekdayHint => 'Pour les calendriers et les listes de jours.';

  @override
  String get thicknessHint =>
      'Pour les barres et les anneaux des athkar et du Coran.';

  @override
  String get animationSpeedHint =>
      'Plus c’est élevé, plus c’est rapide. Pas d’animation si votre téléphone réduit les mouvements.';

  @override
  String get calendarSystemHint => 'Ils peuvent différer d’un jour ou deux.';

  @override
  String get rescheduleHint =>
      'Essayez ceci si quelque chose n’est pas arrivé. Vos réglages restent tels quels.';

  @override
  String get nothingReplaced =>
      'Rien n’a été modifié, car le retour en arrière n’a pas pu être enregistré. Libérez de l’espace et réessayez.';

  @override
  String get undoFailed => 'Impossible d’annuler ceci.';

  @override
  String get qiblaNeedsPlace => 'Choisissez votre lieu pour voir la Qibla.';

  @override
  String get satellites => 'Satellites';

  @override
  String get satellitesSearching => 'Recherche';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return 'À $distance près · $used sur $inView utilisés';
  }

  @override
  String satellitesWithin(String distance) {
    return 'À $distance près. Ce téléphone n’indique pas combien de satellites il utilise.';
  }

  @override
  String satellitesInView(String inView) {
    return 'Visibles : $inView. Cela marche mieux dehors ou près d’une fenêtre.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'Temps depuis la dernière position : $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'Sans eux, la Qibla peut être décalée de $degrees° au plus ici.';
  }

  @override
  String get satellitesNotAllowed =>
      'Autorisez votre position exacte pour utiliser les satellites. Elle reste sur ce téléphone.';

  @override
  String get satellitesOff =>
      'La localisation est désactivée sur ce téléphone. Touchez pour l’activer.';

  @override
  String get satellitesUnavailable =>
      'Ce téléphone ne capte pas les satellites. Le lieu que vous avez choisi est utilisé.';

  @override
  String get memorize => 'Mémoriser';

  @override
  String get memorizeIntro =>
      'Apprenez quelques versets, et Ascend vous les ramène avant que vous ne les oubliiez.';

  @override
  String get memorizeTeacher =>
      'Ascend ne peut pas vous entendre. Apprenez la prononciation avec un enseignant.';

  @override
  String get memorizeChoose => 'Choisir quoi apprendre';

  @override
  String get memorizeNone => 'Commencez par une sourate courte';

  @override
  String ofVerses(String count, String total) {
    return '$count versets sur $total';
  }

  @override
  String get addVerses => 'Ajouter des versets';

  @override
  String get someVerses => 'Versets';

  @override
  String get fromVerse => 'Du verset';

  @override
  String get toVerse => 'Au verset';

  @override
  String get knowAlready => 'Je les connais déjà';

  @override
  String knowAlreadyHint(int count) {
    return 'Ils reviennent en révision au cours des $count prochains jours.';
  }

  @override
  String get memorizeFromHere => 'Mémoriser à partir d’ici';

  @override
  String get alreadyOnList => 'Ces versets sont déjà dans votre liste.';

  @override
  String versesAdded(String place) {
    return '$place est dans votre liste';
  }

  @override
  String get stopReviewing => 'Arrêter la révision';

  @override
  String stopReviewingAsk(String place) {
    return 'Arrêter la révision de $place ? Sa progression sera supprimée.';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place n’est plus en révision';
  }

  @override
  String get learnRead =>
      'Lisez le verset plusieurs fois, à voix haute si possible.';

  @override
  String get learnEveryOther =>
      'Un mot sur deux est caché. Dites le verset en entier.';

  @override
  String get learnFirstWord => 'Seul le premier mot est visible.';

  @override
  String get learnMemory => 'Maintenant de mémoire.';

  @override
  String get learnJoined => 'Maintenant avec le verset qui précède.';

  @override
  String get nextStep => 'Suivant';

  @override
  String get again => 'Encore';

  @override
  String get skip => 'Passer';

  @override
  String get sayThenUncover => 'Dites le verset, puis découvrez-le.';

  @override
  String get showNextWord => 'Montrer le mot suivant';

  @override
  String get showVerse => 'Montrer le verset';

  @override
  String get howDidItGo => 'Comment ça s’est passé ?';

  @override
  String get neededHelp => 'Besoin d’aide';

  @override
  String get hesitated => 'Hésité';

  @override
  String get knewIt => 'Je savais';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revient dans $count jours',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'Revient demain';

  @override
  String verseOf(String count, String total) {
    return 'Verset $count sur $total';
  }

  @override
  String get answersSaved => 'Vos réponses jusqu’ici sont enregistrées.';

  @override
  String get coveredWord => 'Mot caché';

  @override
  String coveredVerse(String verse) {
    return 'Verset $verse, caché';
  }

  @override
  String get doneForToday => 'C’est tout pour aujourd’hui';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets révisés',
      one: '$count verset révisé',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets appris',
      one: '$count verset appris',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ensuite : $place, dans $count jours',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'Ensuite : $place, demain';
  }

  @override
  String surahFirm(String surah) {
    return '$surah est bien ancrée';
  }

  @override
  String get close => 'Fermer';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Réviser $count versets',
      one: 'Réviser $count verset',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apprendre $count nouveaux versets',
      one: 'Apprendre $count nouveau verset',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue =>
      'Rien à réviser aujourd’hui. Vous pouvez apprendre du nouveau.';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets sont à réviser demain.',
      one: '$count verset est à réviser demain.',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Environ $count minutes',
      one: 'Environ $count minute',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'Pas commencée';

  @override
  String get hifzLearning => 'En cours';

  @override
  String get hifzNeedsReview => 'À réviser';

  @override
  String get hifzFirm => 'Ancrée';

  @override
  String get hifzFirmMeaning =>
      'Ancrée : chaque verset est resté avec vous pendant deux semaines.';

  @override
  String get timePerDay => 'Temps par jour';

  @override
  String get timePerDayHint =>
      'Quand les révisions remplissent ce temps, les nouveaux versets attendent.';

  @override
  String reviewEvery(int count) {
    return 'Tout réviser au moins tous les $count jours';
  }

  @override
  String get helpedBefore => 'Les mots soulignés ont déjà demandé de l’aide.';

  @override
  String get hadithAscend =>
      'On dira au compagnon du Coran : « Récite et élève-toi, et récite posément comme tu le faisais dans ce monde. »';

  @override
  String get hadithAscendSource => 'at-Tirmidhi 2914';

  @override
  String get hadithConstant =>
      'Les œuvres les plus aimées d’Allah sont les plus constantes, même si elles sont peu nombreuses.';

  @override
  String get hadithConstantSource => 'al-Bukhari 6464';

  @override
  String get hadithKeepGoing =>
      'Révisez régulièrement le Coran. Par Celui qui tient mon âme dans Sa main, il s’échappe plus vite que les chameaux de leurs entraves.';

  @override
  String get hadithKeepGoingSource => 'al-Bukhari 5033';

  @override
  String get zad => 'Zad';

  @override
  String get zadLine => 'Ce que vous lisez, apprenez et dites';

  @override
  String get zadMeaning =>
      'Zad signifie les provisions d’un voyage. Le Coran dit que la meilleure provision est la taqwa (al-Baqara 197).';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lire $count versets',
      one: 'Lire $count verset',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'Une série de dhikr ou vos athkar';

  @override
  String get carryOn => 'Reprenez là où vous vous êtes arrêté.';

  @override
  String progressOf(String count, String total) {
    return '$count sur $total';
  }

  @override
  String get yourSurahs => 'Vos 114 sourates';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'versets lus',
      one: 'verset lu',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'versets sus',
      one: 'verset su',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => '5 dernières semaines';

  @override
  String get restDayHint =>
      'Un jour manqué par semaine n’interrompt pas vos jours d’affilée.';

  @override
  String get showZad => 'Afficher Zad';

  @override
  String get zadHidden => 'Masqué partout. Votre progression est conservée.';

  @override
  String get dhikrThird => 'Le dhikr comme troisième étape';

  @override
  String stepsDoneToday(String done, String total) {
    return '$done étapes sur $total faites aujourd’hui';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'Afficher sur l’accueil';

  @override
  String get showOnHomeHint => 'La ligne disparaît quand la journée est faite.';

  @override
  String get pause => 'Pause';

  @override
  String get pauseHint =>
      'Les révisions attendent et aucun rappel n’arrive. Vos jours restent.';

  @override
  String get pauseOpen => 'Jusqu’à ce que je reprenne';

  @override
  String get pauseUntilDate => 'Jusqu’à une date';

  @override
  String get paused => 'En pause. Vos jours restent tels quels.';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bon retour. Aujourd’hui commence avec $count versets.',
      one: 'Bon retour. Aujourd’hui commence avec 1 verset.',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'Quand le serviteur tombe malade ou voyage, il lui est inscrit ce qu’il faisait chez lui et en bonne santé.';

  @override
  String get hadithAwaySource => 'al-Bukhari 2996';

  @override
  String get remindMe => 'Me le rappeler';

  @override
  String get remindAfterPrayer => 'Après une prière';

  @override
  String get remindAtTime => 'À une heure précise';

  @override
  String get remindOnce =>
      'Une fois par jour au plus, et pas quand vous avez fini.';

  @override
  String get remindQuiet =>
      'Ce moment tombe dans vos heures calmes : aucun rappel n’arrive.';

  @override
  String dueForReview(String place) {
    return '$place est à réviser';
  }

  @override
  String readyToLearn(String place) {
    return '$place est à apprendre';
  }

  @override
  String get narrated => 'Rapporté';

  @override
  String get yourOwnGoal => 'Votre propre objectif';

  @override
  String get challengeKahf => 'Dix versets d’al-Kahf';

  @override
  String get challengeKahfTask => 'Apprenez les dix premiers.';

  @override
  String get challengeBaqara => 'La fin d’al-Baqara';

  @override
  String get challengeBaqaraTask => 'Apprenez les deux derniers versets.';

  @override
  String get challengeMulk => 'Al-Mulk';

  @override
  String get challengeMulkTask => 'Apprenez ses 30 versets, un par jour.';

  @override
  String get challengeJuzAmma => 'Juz Amma';

  @override
  String get challengeJuzAmmaTask =>
      'Apprenez ses 37 sourates, aussi lentement que vous voulez.';

  @override
  String get challengeMonth => 'Le Coran en un mois';

  @override
  String get challengeMonthTask => 'Environ 20 pages par jour.';

  @override
  String get challengeRamadan => 'Le Coran pendant le Ramadan';

  @override
  String get challengeRamadanTask => 'Lisez-le en entier ce mois-ci.';

  @override
  String get challengeSteady => 'Peu mais régulier';

  @override
  String get challengeSteadyTask => 'Une étape sur 30 jours.';

  @override
  String get challengeFirm => 'De nouveau solide';

  @override
  String get challengeFirmTask => 'Révisez tout ce qui en a besoin.';

  @override
  String get challengeMornings => 'Une semaine de matins';

  @override
  String get challengeMorningsTask => 'Vos adhkar du matin pendant 7 jours.';

  @override
  String get challengeLengthHint =>
      'Le nombre de jours est une suggestion. Vous pouvez le changer.';

  @override
  String get stopChallenge => 'Arrêter le défi';

  @override
  String challengeProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get challengeOver =>
      'Les jours sont passés, et ce que vous avez fait reste. Continuer ?';

  @override
  String get carryOnButton => 'Continuer';

  @override
  String get finishHere => 'Terminer ici';

  @override
  String challengeComplete(String name) {
    return 'Défi accompli : $name';
  }

  @override
  String get inviteToChallenge => 'Inviter quelqu’un à ce défi';

  @override
  String inviteMessage(String name, String link) {
    return '$name, dans Ascend : $link';
  }

  @override
  String get inviteHint => 'Le lien ne contient que le nom du défi.';

  @override
  String get unknownChallenge =>
      'Ce défi n’existe pas dans votre Ascend. Une mise à jour pourrait aider.';

  @override
  String get milestones => 'Jalons';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sourates par cœur',
      one: 'Première sourate par cœur',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'Juz Amma par cœur';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juz par cœur',
      one: '1 juz par cœur',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'Tout le Coran par cœur';

  @override
  String get milestoneTeacher =>
      'Récitez-le à un enseignant qui peut le confirmer.';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez lu tout le Coran $count fois',
      one: 'Vous avez lu tout le Coran',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'Le premier arrive avec votre première sourate.';

  @override
  String get hadithLastTwo =>
      'Celui qui récite les deux derniers versets d’al-Baqara dans une nuit, ils lui suffisent.';

  @override
  String get hadithLastTwoSource => 'al-Bukhari 5009, Muslim 807';

  @override
  String get hadithKahf =>
      'Celui qui mémorise dix versets du début d’al-Kahf est protégé du Dajjal.';

  @override
  String get hadithKahfSource => 'Muslim 809';

  @override
  String get hadithMulk =>
      'Une sourate de trente versets du Coran a intercédé pour un homme jusqu’à ce qu’il soit pardonné. C’est al-Mulk.';

  @override
  String get hadithMulkSource => 'at-Tirmidhi 2891';

  @override
  String get hadithMonth =>
      'Le Prophète ﷺ demanda à Abdullah ibn Amr de réciter le Coran en un mois. Quand il dit pouvoir faire davantage, il lui dit : en sept jours, et pas moins.';

  @override
  String get hadithMonthSource => 'al-Bukhari 5054';

  @override
  String get hadithRamadan =>
      'Jibril rencontrait le Prophète ﷺ chaque nuit de Ramadan et étudiait le Coran avec lui.';

  @override
  String get hadithRamadanSource => 'al-Bukhari 1902, Muslim 2308';

  @override
  String get challengeLength => 'Durée';

  @override
  String get challengeRamadanLater => 'Il peut commencer pendant le Ramadan.';

  @override
  String get challengeNothingToReview =>
      'Rien n’a besoin d’être révisé pour l’instant.';

  @override
  String get editAlarm => 'Modifier l’alarme';

  @override
  String get wakeForFajr => 'Se réveiller pour Fajr ?';

  @override
  String get wakeForFajrReason =>
      'Une alarme sonne jusqu’à ce que vous l’arrêtiez. Les cloches de l’accueil n’envoient qu’une notification.';

  @override
  String get wakeForFajrHint =>
      'Vous pourrez la modifier plus tard dans « Alarmes ».';

  @override
  String get countAnywhere => 'Touchez n’importe où pour compter.';

  @override
  String get done => 'Terminé';

  @override
  String get showNames => 'Afficher les noms';

  @override
  String get showStars => 'Afficher les étoiles';

  @override
  String get on => 'Activé';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count athkar',
      one: '$count dhikr',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'À l’heure';

  @override
  String get more => 'Plus';

  @override
  String get chooseDays => 'Choisir les jours';

  @override
  String get wholeMonth => 'Tout le mois';

  @override
  String get firstTenDays => '10 premiers jours';

  @override
  String get lastTenDays => '10 derniers jours';

  @override
  String firstTenDaysOf(String month) {
    return '10 premiers jours de $month';
  }

  @override
  String lastTenDaysOf(String month) {
    return '10 derniers jours de $month';
  }

  @override
  String get arrangeHome => 'Organiser l’accueil';

  @override
  String get arrangeHomeHint =>
      'Maintenez une carte de l’accueil appuyée pour la déplacer.';

  @override
  String hideCard(String name) {
    return 'Masquer $name';
  }

  @override
  String get halfWidth => 'Demi-largeur';

  @override
  String get fullWidth => 'Pleine largeur';

  @override
  String get hiddenCards => 'Cartes masquées';
}

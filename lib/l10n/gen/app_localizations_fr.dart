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
  String get remindersStay => 'Leurs rappels arrivent toujours';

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
  String get noResults => 'Aucun résultat';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get progress => 'Progression';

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
  String get font => 'Police';

  @override
  String get addFont => 'Ajouter une police';

  @override
  String get addFontHint => 'Un fichier TTF ou OTF de ce téléphone.';

  @override
  String get fontFailed =>
      'Cette police n’a pas pu être ajoutée. Choisissez un fichier TTF ou OTF.';

  @override
  String get deleteFontHint =>
      'Elle est retirée d’Ascend. Le fichier d’origine reste.';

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
  String get fasting => 'Jeûne';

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
  String get fastWhiteDays => 'Jours blancs';

  @override
  String dayEndsIn(String time) {
    return 'Le jour finit dans $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'La nuit finit dans $time';
  }

  @override
  String get dayAndNight => 'Jour et nuit';

  @override
  String get remindersOff =>
      'Les rappels sont désactivés dans les réglages de notification. Ceux-ci n’arriveront donc pas.';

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
      'Enregistre tout dans un seul fichier : réglages, lieu, alarmes, sons et polices ajoutés et icône de l’application.';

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
      'Efface les corrections d’horaires, les rappels et tous les autres réglages. Lieu, langue et alarmes restent.';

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
  String get goal => 'Mon objectif';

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
  String resetToDefault(String label) {
    return 'Rétablir $label par défaut';
  }

  @override
  String get animationSpeed => 'Vitesse des animations';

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
  String get defaultLabel => 'Par défaut';

  @override
  String get minutesUnit => 'minutes';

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
  String get page => 'Page';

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
  String get readings => 'Lectures';

  @override
  String get continueLabel => 'Continuer';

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
  String get toYourRight => 'à votre droite';

  @override
  String get toYourLeft => 'à votre gauche';

  @override
  String get backToTop => 'Revenir en haut';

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
  String get importHint => 'Remplace vos réglages et alarmes sur ce téléphone.';

  @override
  String get prayerTimes => 'Heures de prière';

  @override
  String get saved => 'Enregistrés';

  @override
  String get share => 'Partager';

  @override
  String get textColor => 'Couleur du texte';

  @override
  String get fileFailed =>
      'Cela n’a pas marché. Le téléphone est peut-être plein.';

  @override
  String get gradeSahih => 'Sahih (authentique)';

  @override
  String get gradeHasan => 'Hassan (bon)';

  @override
  String get openSource => 'Ouvrir la source dans le navigateur';

  @override
  String get noBrowser =>
      'Aucune application de ce téléphone ne peut ouvrir le lien.';

  @override
  String get suggestions => 'Suggestions';

  @override
  String untilNext(String prayer) {
    return 'avant $prayer';
  }

  @override
  String inTime(String time) {
    return 'dans $time';
  }

  @override
  String beginsAt(String time) {
    return 'Commence à $time';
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
  String get repeatYearly => 'Chaque année';

  @override
  String get fastWhiteDaysHint => 'Les 13, 14 et 15 du mois hégirien';

  @override
  String get fastShawwal => 'Six jours de Chawwal';

  @override
  String get fastShawwalHint =>
      'Six jours au choix du mois, après l’Aïd. Les premiers sont marqués.';

  @override
  String get fastAshura => 'Achoura et la veille';

  @override
  String get noFastingDay => 'Pas de jeûne ce jour-là';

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
      'Ils n’ont pas pu être lus et sont revenus à leurs valeurs par défaut. Vos alarmes n’ont pas été touchées. Vérifiez votre ville et vos rappels.';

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
      'Les corrections d\'horaires, les heures d\'iqama, les rappels, l\'apparence de l\'application et tous les autres réglages reviennent aux valeurs par défaut. Votre lieu, la langue et les alarmes restent.';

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
  String get settingsReset => 'Réglages réinitialisés';

  @override
  String get resetPage => 'Réinitialiser cette page';

  @override
  String get pageReset => 'Page réinitialisée';

  @override
  String get remindersOnHint => 'Pour les prières et les autres moments.';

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
  String get languageHint =>
      'Pour l’application, les notifications et les widgets.';

  @override
  String showsTime(String time) {
    return 'Affiche $time.';
  }

  @override
  String get firstWeekdayHint => 'Pour les calendriers et les listes de jours.';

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
  String get nextStep => 'Suivant';

  @override
  String get again => 'Encore';

  @override
  String get skip => 'Passer';

  @override
  String get close => 'Fermer';

  @override
  String get narrated => 'Rapporté';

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
  String get done => 'Terminé';

  @override
  String get on => 'Activé';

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
  String get hiddenCards => 'Cartes masquées';
}

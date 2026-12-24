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
  String get update => 'Mettre à jour';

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
  String get anchor => 'Par rapport à';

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
  String get challenge => 'Pour arrêter';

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
  String get choose => 'Choisir';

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
      'Sinon, Ascend demande avant de changer votre lieu.';

  @override
  String get checkMethod =>
      'Vous avez changé de pays. Vérifiez la méthode de calcul dans les réglages.';

  @override
  String get calculation => 'Méthode de calcul des prières';

  @override
  String get method => 'Méthode';

  @override
  String get madhab => 'Heure d’Asr';

  @override
  String get madhabShafi => 'Standard (chaféite, malékite, hanbalite)';

  @override
  String get madhabHanafi => 'Hanafite (plus tard)';

  @override
  String get highLatitude => 'Hautes latitudes';

  @override
  String get automatic => 'Automatique';

  @override
  String get middleOfNight => 'Milieu de la nuit';

  @override
  String get seventhOfNight => 'Un septième de la nuit';

  @override
  String get twilightAngle => 'Angle du crépuscule';

  @override
  String get useSuggested => 'Rétablir la suggestion pour ma région';

  @override
  String get adjustments => 'Ajuster les heures (minutes)';

  @override
  String get iqama => 'Iqama';

  @override
  String get iqamaHint =>
      'Affiche l’heure de l’iqama dans votre mosquée, comptée depuis l’adhan.';

  @override
  String get off => 'Désactivé';

  @override
  String get display => 'Langue et affichage';

  @override
  String get language => 'Langue';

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
  String get pureBlack => 'Noir pur (OLED)';

  @override
  String get pureBlackHint => 'Éteint les pixels en mode sombre.';

  @override
  String get dynamicColor => 'Couleurs du fond d’écran';

  @override
  String get dynamicColorHint => 'Sur Android 12 et versions ultérieures.';

  @override
  String get accentColor => 'Couleur d’accent';

  @override
  String get notifications => 'Notifications';

  @override
  String get allowReminders => 'Rappels de prière';

  @override
  String get persistentNotification => 'Notification du compte à rebours';

  @override
  String get persistentAndroidHint =>
      'Une notification discrète qui reste en place avec la prochaine prière. Si vous la balayez, elle revient tant que ce réglage est actif.';

  @override
  String get persistentIosHint =>
      'L’iPhone n’autorise pas de notification permanente. Ascend utilise une activité en direct, qu’iOS arrête après environ 8 heures et qui revient à l’ouverture d’Ascend. Les widgets restent toujours à jour.';

  @override
  String get showPersistent => 'Afficher le compte à rebours';

  @override
  String get showLiveActivity => 'Afficher une activité en direct';

  @override
  String get showAllPrayers => 'Lister toutes les prières une fois dépliée';

  @override
  String get showOnLockScreen => 'Afficher sur l’écran verrouillé';

  @override
  String get reminders => 'Rappels';

  @override
  String get defaultForAll => 'Par défaut pour toutes les prières';

  @override
  String get usesDefault => 'Comme par défaut';

  @override
  String get useDefault => 'Utiliser le réglage par défaut';

  @override
  String get enabled => 'Me rappeler';

  @override
  String get atTime => 'À l’heure de la prière';

  @override
  String get delivery => 'Type d’alerte';

  @override
  String get deliverySilent => 'Silencieuse';

  @override
  String get deliveryStandard => 'Son';

  @override
  String get deliveryAdhan => 'Adhan complet';

  @override
  String get adhanPlaceholderHint =>
      'Ascend ne contient pas d’enregistrement de l’adhan et joue un son provisoire. Ajoutez le vôtre dans Son.';

  @override
  String get quietHours => 'Heures calmes';

  @override
  String get quietHoursHint =>
      'Les rappels arrivent sans son. Les alarmes sonnent toujours.';

  @override
  String get from => 'De';

  @override
  String get to => 'À';

  @override
  String get silenceAdhan => 'Couper l’adhan';

  @override
  String get silenceAdhanHint =>
      'Les alertes avec adhan complet arrivent sans son.';

  @override
  String get alarmDefaultsHint =>
      'Pour les nouvelles alarmes. Le volume progressif s’applique à toutes les alarmes sur Android.';

  @override
  String get volumeRamp => 'Monter le volume en';

  @override
  String get morningEnds => 'Le matin finit à';

  @override
  String get eveningStarts => 'Le soir commence à';

  @override
  String get eveningEnds => 'Le soir finit à';

  @override
  String reminderAfter(String prayer) {
    return 'Me rappeler après $prayer';
  }

  @override
  String get counter => 'Compteur';

  @override
  String get haptics => 'Vibrer pendant le comptage';

  @override
  String get dailyReset => 'Recommencer chaque jour';

  @override
  String get dailyResetHint =>
      'Les compteurs du matin et du soir repartent à Fajr.';

  @override
  String get font => 'Police';

  @override
  String get keepAwake => 'Garder l’écran allumé pendant la lecture';

  @override
  String get resumeReading => 'Retenir où je me suis arrêté';

  @override
  String get resumeReadingHint =>
      'Affiche un bouton vers votre dernier verset.';

  @override
  String get hijriCalendar => 'Calendrier hégirien';

  @override
  String get maghribRule =>
      'Le jour hégirien commence au Maghrib : la date change à ce moment.';

  @override
  String get calendarSystem => 'Calendrier';

  @override
  String get ummAlQura => 'Umm al-Qura';

  @override
  String get tabular => 'Calendrier fixe';

  @override
  String get dayAdjustment => 'Ajuster de quelques jours';

  @override
  String get dayAdjustmentHint =>
      'Utile si le mois a commencé un autre jour chez vous.';

  @override
  String get reliability => 'Garantir la sonnerie des alarmes';

  @override
  String get reliabilityAndroid =>
      'Rappels et alarmes utilisent les alarmes exactes d’Android et sont rétablis après un redémarrage. Certains téléphones les bloquent sans les autorisations ci-dessous.';

  @override
  String get reliabilityIos =>
      'L’iPhone garde au plus 64 notifications à venir. Ascend les complète à chaque ouverture et quand iOS le permet en arrière-plan. Ouvrez donc l’app tous les quelques jours.';

  @override
  String get permissions => 'Autorisations';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionNotificationsWhy =>
      'Nécessaires pour les rappels et le compte à rebours.';

  @override
  String get permissionExact => 'Alarmes exactes';

  @override
  String get permissionExactWhy =>
      'Pour que les rappels arrivent à la minute près.';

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
  String get rescheduleNow => 'Tout reprogrammer maintenant';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders rappels et $alarms alarmes programmés';
  }

  @override
  String get diagnostics => 'Prochains événements';

  @override
  String scheduledCount(int count) {
    return '$count enregistrés auprès du système';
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
  String get notFasting => 'Pas de jeûne';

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
      'Activer ou désactiver chaque type de notification.';

  @override
  String get shownDetails => 'Afficher';

  @override
  String get showHijriDate => 'Date hégirienne';

  @override
  String get showCity => 'Ville';

  @override
  String get showSunrise => 'Inclure le lever du soleil dans la liste';

  @override
  String get showCountdown => 'Compte à rebours';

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
  String get askOnHome => 'Demander sur l’accueil';

  @override
  String get askOnHomeHint =>
      'Demande chaque jour hors de votre plan. Les jours du plan affichent le décompte jusqu’au Maghrib sans question.';

  @override
  String get fastingRemindersHint =>
      'Ces rappels arrivent les jours de votre plan. Ceux de l’iftar arrivent aussi les autres jours où vous répondez oui. Les heures calmes les rendent silencieux.';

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
  String get breakFast => 'C’est l’heure de rompre le jeûne';

  @override
  String get remindersOff =>
      'Les rappels de prière sont désactivés dans les réglages de notification. Ces rappels n’arriveront donc pas.';

  @override
  String get fastCompleted => 'Jeûne terminé';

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
  String get nothingScheduled => 'Rien n’est programmé.';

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
  String get importFailed => 'Ce fichier n’est pas une sauvegarde Ascend.';

  @override
  String get resetSettings => 'Réinitialiser les réglages';

  @override
  String get resetHint =>
      'Rétablit les valeurs par défaut. Lieu, langue, alarmes et signets sont conservés.';

  @override
  String get about => 'À propos';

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
  String get channelReminders => 'Rappels de prière';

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
  String get afterPrayer => 'Après la prière';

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
  String get adhanVolume => 'Volume de l’adhan';

  @override
  String get volumeHint =>
      'Une part du volume du téléphone, qui reste appliqué.';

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
      'Pour les menus et les traductions. Les titres gardent leur police. L’arabe utilise celle du téléphone si la police choisie ne le contient pas.';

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
  String get dndTimes => 'Horaires';

  @override
  String get dndStart => 'Commence après l’adhan';

  @override
  String get dndLength => 'Durée';

  @override
  String get dndFriday => 'Durée de la prière du vendredi';

  @override
  String get dndTimesHint =>
      'Si vous avez défini l’iqama d’une prière, il commence à l’iqama. Le vendredi, il commence au Dhuhr.';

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
  String get pageApp => 'Application';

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
  String get continueReading => 'Continuer la lecture';

  @override
  String get highLatitudeHint =>
      'Un autre réglage pour les hautes latitudes peut aider.';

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
  String get firstReading => 'Ma lecture';

  @override
  String get readings => 'Lectures';

  @override
  String get readingsHint =>
      'Seul « Continuer la lecture » garde votre place et compte pour votre objectif. Ouvrir une sourate, un signet ou un résultat de recherche ne change rien.';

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
      'Un objet magnétique est proche. Éloignez-vous du métal et des haut-parleurs, et retirez une coque magnétique.';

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
      'Chaque verset compte une fois par jour, après y être resté un instant. Vous seul voyez cela.';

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
  String get startStreak =>
      'Atteignez l’objectif du jour pour commencer une série';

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
  String wholeQuran(String count, String total) {
    return 'Coran entier : $count versets sur $total';
  }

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
  String get yourReading => 'Votre lecture';

  @override
  String get lastSevenDays => '7 derniers jours';

  @override
  String get hijri => 'Hégirien';

  @override
  String get monthTitle => 'Horaires du mois';

  @override
  String get importHint =>
      'Remplace vos réglages, alarmes, signets et progrès sur ce téléphone.';

  @override
  String get prayerTimes => 'Heures de prière';

  @override
  String get saveAthkar => 'Enregistrer';

  @override
  String get saved => 'Enregistrés';

  @override
  String get share => 'Partager';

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
  String get minutesLeft => 'minutes restantes';

  @override
  String get hoursLeft => 'heures restantes';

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
  String locationWithin(String distance) {
    return 'Position à $distance près';
  }

  @override
  String get locationCityCenter => 'Centre de la ville';

  @override
  String get locationByHand => 'Coordonnées saisies';

  @override
  String get locationFromGps => 'Position GPS';

  @override
  String get locationUpdateHint => 'Actualisez-la pour connaître sa précision.';

  @override
  String get qiblaUnaffected =>
      'Assez précis : cela ne change pas la Qibla ici.';

  @override
  String qiblaAffected(String degrees) {
    return 'Ici, cela peut décaler la Qibla jusqu’à $degrees°.';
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
  String get forbiddenTimesHint =>
      'Cela concerne les prières surérogatoires. Pour la plupart des savants, une prière obligatoire en retard s’accomplit quand même. Ils divergent sur les prières qui ont une cause, comme la salutation de la mosquée. Les minutes au lever, à midi et au coucher du soleil sont des estimations.';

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
  String get ok => 'OK';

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
  String get soundFailed => 'Ce fichier audio n’a pas pu être ajouté.';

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
  String get notSaved => 'Vos modifications n\'ont pas été enregistrées';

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
  String get colorGray => 'Gris';

  @override
  String searchLimited(String count) {
    return 'Seuls les $count premiers versets sont affichés. Ajoutez un mot pour préciser.';
  }

  @override
  String get fastDaysUndone =>
      'Les changements de jours isolés ont été retirés';

  @override
  String get settingsReset => 'Réglages réinitialisés';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'Oraciones';

  @override
  String get navQuran => 'Corán';

  @override
  String get navAthkar => 'Adhkar';

  @override
  String get navAlarms => 'Alarmas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get am => 'a. m.';

  @override
  String get pm => 'p. m.';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Amanecer';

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
  String get midnight => 'Medianoche';

  @override
  String get lastThird => 'Último tercio de la noche';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '$count hora',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '$count segundo',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'Siguiente:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer en $duration, a las $time';
  }

  @override
  String atTimeOf(String name) {
    return 'A la hora: $name';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$offset antes de $name';
  }

  @override
  String afterTime(String offset, String name) {
    return '$offset después de $name';
  }

  @override
  String prayerNow(String prayer) {
    return 'Es la hora de $prayer';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day de $month de $year H';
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
  String get hijriMonth5 => 'Yumada al-Ula';

  @override
  String get hijriMonth6 => 'Yumada al-Ajira';

  @override
  String get hijriMonth7 => 'Rayab';

  @override
  String get hijriMonth8 => 'Shaban';

  @override
  String get hijriMonth9 => 'Ramadán';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Dhul-Qaada';

  @override
  String get hijriMonth12 => 'Dhul-Hiyya';

  @override
  String get eventNewYear => 'Año Nuevo islámico';

  @override
  String get eventAshura => 'Día de Ashura';

  @override
  String get eventRamadan => 'Inicio de Ramadán';

  @override
  String get eventArafah => 'Día de Arafah';

  @override
  String get eventEidFitr => 'Eid al-Fitr';

  @override
  String get eventEidAdha => 'Eid al-Adha';

  @override
  String get eventWhiteDay => 'Día Blanco';

  @override
  String get today => 'Hoy';

  @override
  String get day => 'Día';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get monthTable => 'Ver todo el mes';

  @override
  String get wholeDay => 'Ver todo el día';

  @override
  String get onlyPrayers => 'Solo las oraciones';

  @override
  String get otherTimesHint =>
      'Amanecer, Duha, medianoche y el último tercio de la noche, en la página del día completo.';

  @override
  String get allTimesInSky => 'Todos los horarios en el cielo';

  @override
  String get allTimesInSkyHint =>
      'Amanecer, Duha, medianoche y último tercio en el recorrido del sol, arriba en el inicio.';

  @override
  String get remindersStay => 'Sus recordatorios siguen llegando';

  @override
  String get doneToday => 'Hecho por hoy';

  @override
  String get calendar => 'Calendario';

  @override
  String get chooseLocation => 'Elegir ubicación';

  @override
  String get locationNeeded =>
      'Elige tu ubicación para ver los horarios de oración.';

  @override
  String get timesUnavailable =>
      'No se pueden calcular los horarios de este día aquí.';

  @override
  String untilTime(String time) {
    return 'Hasta $time';
  }

  @override
  String iqamaAt(String time) {
    return 'Iqama $time';
  }

  @override
  String movedTo(String place) {
    return 'Parece que estás en $place.';
  }

  @override
  String get update => 'Usar este lugar';

  @override
  String get qibla => 'Qibla';

  @override
  String degreesFromNorth(int degrees) {
    return '$degrees° desde el norte';
  }

  @override
  String get noCompass =>
      'Este teléfono no tiene lectura de brújula. Usa el ángulo desde el norte.';

  @override
  String get facingQibla => 'Estás orientado hacia la Qibla.';

  @override
  String get compassHint =>
      'Sostén el teléfono en horizontal y lejos de metales e imanes.';

  @override
  String get newAlarm => 'Nueva alarma';

  @override
  String get noAlarms =>
      'Pon una alarma en torno a una oración, por ejemplo 30 minutos antes de Fajr. Se mueve cada día con la hora de la oración.';

  @override
  String get alarmDeleted => 'Alarma eliminada';

  @override
  String get undo => 'Deshacer';

  @override
  String get once => 'Una vez';

  @override
  String get everyDay => 'Todos los días';

  @override
  String get ringsOnce => 'Sin días elegidos, suena una sola vez.';

  @override
  String nextRings(String date, String time) {
    return 'Próximos toques: $date, $time';
  }

  @override
  String get noNextRing => 'Elige tu ubicación para ver cuándo suena.';

  @override
  String get anchor => 'Cuándo';

  @override
  String get before => 'Antes';

  @override
  String get after => 'Después';

  @override
  String get offset => 'Cuánto tiempo';

  @override
  String get repeat => 'Repetir';

  @override
  String get label => 'Nombre';

  @override
  String get vibrate => 'Vibrar';

  @override
  String get snooze => 'Posponer';

  @override
  String get dismiss => 'Descartar';

  @override
  String get stop => 'Detener';

  @override
  String get snoozeLength => 'Duración de la pausa';

  @override
  String get snoozeLimit => 'Pausas permitidas';

  @override
  String get challenge => 'Reto';

  @override
  String get challengeNone => 'Tocar un botón';

  @override
  String get challengeShake => 'Agitar el teléfono';

  @override
  String get challengeMath => 'Resolver una suma';

  @override
  String get challengeAndroidOnly =>
      'Las alarmas del iPhone siempre muestran el botón de parada del sistema, así que esto solo se aplica en Android.';

  @override
  String get shakeToDismiss => 'Agita el teléfono para descartar';

  @override
  String get solveToDismiss => 'Resuelve esto para descartar';

  @override
  String get missedAlarm => 'Alarma perdida';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get choose => 'Usar este sonido';

  @override
  String get sound => 'Sonido';

  @override
  String get soundChime => 'Campanilla';

  @override
  String get soundSoft => 'Suave';

  @override
  String get soundDawn => 'Alba';

  @override
  String get pickAudio => 'Añadir audio de este dispositivo';

  @override
  String get iosSoundLimit =>
      'El iPhone reproduce sonidos de notificación de 30 segundos o menos.';

  @override
  String increase(String label) {
    return 'Aumentar $label';
  }

  @override
  String decrease(String label) {
    return 'Reducir $label';
  }

  @override
  String get morningAthkar => 'Adhkar de la mañana';

  @override
  String get eveningAthkar => 'Adhkar de la tarde';

  @override
  String get afterPrayerAthkar => 'Adhkar tras la oración';

  @override
  String get athkarReminderBody => 'Toca para abrir Ascend y leer.';

  @override
  String get searchAthkar => 'Buscar adhkar';

  @override
  String get allAthkar => 'Todos los adhkar';

  @override
  String get timeForThis => 'Ahora es su momento';

  @override
  String get noResults => 'No se encontró nada';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String get startAgain => 'Empezar de nuevo';

  @override
  String get progress => 'Progreso';

  @override
  String get sessionDone => 'Todo listo. Que Allah lo acepte.';

  @override
  String get countRepetition => 'Contar una repetición';

  @override
  String get searchQuran => 'Buscar suras y versículos';

  @override
  String get surahs => 'Suras';

  @override
  String get juz => 'Yuz';

  @override
  String get bookmarks => 'Marcadores';

  @override
  String get meccan => 'Mequí';

  @override
  String get medinan => 'Mediní';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos',
      one: '$count versículo',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'Yuz $number';
  }

  @override
  String hizbNumber(int number) {
    return 'Hizb $number';
  }

  @override
  String pageNumber(int number) {
    return 'Página $number';
  }

  @override
  String get noBookmarks => 'Toca un versículo al leer para marcarlo.';

  @override
  String get addBookmark => 'Añadir marcador';

  @override
  String get removeBookmark => 'Quitar marcador';

  @override
  String get searchSettings => 'Buscar ajustes';

  @override
  String get location => 'Ubicación';

  @override
  String get useGps => 'Usar mi ubicación';

  @override
  String get locating => 'Buscando tu ubicación…';

  @override
  String get searchCity => 'Buscar una ciudad';

  @override
  String get coordinates => 'Coordenadas';

  @override
  String get enterCoordinates => 'Introducir coordenadas';

  @override
  String get useCoordinates => 'Usar estas coordenadas';

  @override
  String get latitude => 'Latitud';

  @override
  String get longitude => 'Longitud';

  @override
  String get timeZone => 'Zona horaria';

  @override
  String get invalidCoordinates =>
      'La latitud debe estar entre −90 y 90, y la longitud entre −180 y 180.';

  @override
  String get locationDenied =>
      'Ascend no tiene acceso a la ubicación. Busca tu ciudad o permite el acceso en los ajustes.';

  @override
  String get locationOff =>
      'La ubicación está desactivada en este teléfono. Actívala o busca tu ciudad.';

  @override
  String get locationFailed =>
      'No se pudo encontrar tu ubicación. Prueba al aire libre o busca tu ciudad.';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get autoUpdateLocation => 'Actualizar cuando viajo';

  @override
  String get autoUpdateLocationHint =>
      'Al abrir Ascend en otro lugar, pregunta primero.';

  @override
  String get checkMethod =>
      'Has cambiado de país. Revisa el método de cálculo en los ajustes.';

  @override
  String get calculation => 'Método de los horarios';

  @override
  String get method => 'Método';

  @override
  String get ownAngles => 'Ángulos propios';

  @override
  String get ownAnglesHint =>
      'Cuánto está el sol por debajo del horizonte. Tu mezquita puede decirte sus ángulos.';

  @override
  String get fajrAngle => 'Ángulo del Fajr';

  @override
  String get ishaAngle => 'Ángulo del Isha';

  @override
  String get madhab => 'Hora de Asr';

  @override
  String get madhabShafi => 'Estándar (shafií, malikí, hanbalí)';

  @override
  String get madhabHanafi => 'Hanafí (más tarde)';

  @override
  String get highLatitude => 'Fajr e Isha en noches cortas';

  @override
  String get automatic => 'Automático (recomendado)';

  @override
  String get middleOfNight => 'Hasta la mitad de la noche';

  @override
  String get seventhOfNight => 'En el primer y el último séptimo de la noche';

  @override
  String get twilightAngle => 'Según el ángulo del método';

  @override
  String get useSuggested => 'Usar el método habitual de mi país';

  @override
  String get adjustments => 'Ajustar horarios (minutos)';

  @override
  String get iqama => 'Iqama';

  @override
  String get iqamaHint =>
      'Muestra la iqama de tu mezquita debajo de cada oración en la pantalla de inicio, contada desde el adhan. No te avisa.';

  @override
  String sermonAt(String time) {
    return 'Sermón $time';
  }

  @override
  String get hasJumuah => 'Jumu’ah los viernes';

  @override
  String get hasJumuahHint =>
      'Los viernes, Jumu’ah ocupa el lugar de Dhuhr, con sus propios recordatorios. Desactívalo si rezas Dhuhr en casa.';

  @override
  String get sermonFixed => 'Sermón a una hora fija';

  @override
  String get dhuhrFixed => 'Iqama de Dhuhr a una hora fija';

  @override
  String get fixedTime => 'Hora fija';

  @override
  String get fixedTimeHint =>
      'Los recordatorios de antes y después cuentan desde ella. El de la hora de la oración sigue llegando cuando empieza Dhuhr.';

  @override
  String get dhuhrFixedHint =>
      'No se usa los días en que Dhuhr empieza más tarde.';

  @override
  String get off => 'Desactivado';

  @override
  String get display => 'Idioma y pantalla';

  @override
  String get language => 'Idioma';

  @override
  String get clockFormat => 'Formato de hora';

  @override
  String get use12Hour => 'Reloj de 12 horas (a. m./p. m.)';

  @override
  String get use24Hour => 'Reloj de 24 horas';

  @override
  String get arabicDigits => 'Números arábigo-índicos';

  @override
  String get firstWeekday => 'Primer día de la semana';

  @override
  String get appearance => 'Apariencia';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Como el teléfono';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get pureBlack => 'Negro puro';

  @override
  String get pureBlackHint =>
      'Para el modo oscuro. Puede ahorrar batería en pantallas OLED.';

  @override
  String get dynamicColor => 'Colores del fondo de pantalla';

  @override
  String get dynamicColorHint =>
      'Toma los colores de tu fondo de pantalla en vez del color de acento de abajo.';

  @override
  String get accentColor => 'Color de acento';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get allowReminders => 'Recordatorios';

  @override
  String get persistentNotification => 'Notificación de cuenta atrás';

  @override
  String get persistentAndroidHint =>
      'Una notificación discreta que permanece con la próxima oración. Si la deslizas, vuelve mientras esto esté activado.';

  @override
  String get persistentIosHint =>
      'El iPhone no permite notificaciones permanentes. Ascend usa una actividad en directo. iOS la termina tras unas 8 horas y vuelve al abrir Ascend. Los widgets siempre están al día.';

  @override
  String get showPersistent => 'Mostrar la próxima oración';

  @override
  String get showLiveActivity => 'Mostrar una actividad en directo';

  @override
  String get showAllPrayers => 'Mostrar todas las oraciones al desplegar';

  @override
  String get showOnLockScreen => 'Mostrar en la pantalla de bloqueo';

  @override
  String get reminders => 'Recordatorios';

  @override
  String get defaultForAll => 'Todas las oraciones';

  @override
  String usesRuleOf(String name) {
    return 'Igual que «$name»';
  }

  @override
  String useRuleOf(String name) {
    return 'Usar los ajustes de «$name»';
  }

  @override
  String get enabled => 'Recordarme';

  @override
  String get atTime => 'A la hora de la oración';

  @override
  String get delivery => 'Cómo avisa';

  @override
  String get deliverySilent => 'Silencioso';

  @override
  String get deliveryStandard => 'Sonido';

  @override
  String get deliveryAdhan => 'Adhan completo';

  @override
  String get adhanPlaceholderHint =>
      'Elige tu grabación en Sonido. Hasta entonces suena un tono corto.';

  @override
  String get quietHours => 'Horas de silencio';

  @override
  String get quietHoursHint =>
      'En estas horas los recordatorios llegan sin sonido ni vibración, también Fajr si cae en ellas. Las alarmas siguen sonando.';

  @override
  String get from => 'Desde';

  @override
  String get to => 'Hasta';

  @override
  String get silenceAdhan => 'Silenciar el adhan';

  @override
  String get silenceAdhanHint =>
      'Tu grabación no se reproduce. El recordatorio llega sin sonido.';

  @override
  String get alarmDefaultsHint =>
      'Las alarmas nuevas empiezan con estos ajustes.';

  @override
  String get volumeRamp => 'Empezar suave';

  @override
  String get morningEnds => 'La mañana termina en';

  @override
  String get eveningStarts => 'La tarde empieza en';

  @override
  String get eveningEnds => 'La tarde termina en';

  @override
  String get counter => 'Contador';

  @override
  String get haptics => 'Vibrar al contar';

  @override
  String get dailyReset => 'Empezar de nuevo cada día';

  @override
  String get dailyResetHint =>
      'Las cuentas de todos los adhkar se borran en Fajr. Las de después de la oración, en cada oración.';

  @override
  String get font => 'Fuente';

  @override
  String get keepAwake => 'Mantener la pantalla encendida al leer';

  @override
  String get hijriCalendar => 'Calendario hiyri';

  @override
  String get maghribRule =>
      'El día hiyri empieza en Maghrib, y entonces cambia la fecha.';

  @override
  String get calendarSystem => 'Calendario';

  @override
  String get ummAlQura => 'Umm al-Qura (Arabia Saudí)';

  @override
  String get tabular => 'Patrón fijo';

  @override
  String get dayAdjustment => 'Ajustar por días';

  @override
  String get dayAdjustmentHint =>
      'Úsalo si el mes empezó otro día donde vives. Ramadán, los Días Blancos y las alarmas hijri también se mueven.';

  @override
  String get reliability => 'Asegurar que suenen las alarmas';

  @override
  String get reliabilityAndroid =>
      'Algunos teléfonos retienen recordatorios y alarmas para ahorrar energía. Permite todo lo de aquí para que lleguen a tiempo.';

  @override
  String get reliabilityIos =>
      'El iPhone guarda hasta 64 notificaciones pendientes. Ascend las repone al abrirlo y cuando iOS permite actualizar en segundo plano, así que abre la app cada pocos días.';

  @override
  String get permissions => 'Permisos';

  @override
  String get permissionNotifications => 'Notificaciones';

  @override
  String get permissionNotificationsWhy =>
      'Sin esto no puede aparecer ningún recordatorio, cuenta atrás ni pantalla de alarma.';

  @override
  String get permissionExact => 'Alarmas exactas';

  @override
  String get permissionExactWhy =>
      'Sin esto, los recordatorios y las alarmas pueden llegar tarde.';

  @override
  String get permissionFullScreen => 'Alarmas a pantalla completa';

  @override
  String get permissionFullScreenWhy =>
      'Muestra la alarma sobre la pantalla de bloqueo.';

  @override
  String get permissionSystemAlarms => 'Alarmas del sistema';

  @override
  String get permissionSystemAlarmsWhy =>
      'En iOS 26 y posteriores, las alarmas suenan incluso en silencio. Las versiones anteriores envían avisos repetidos.';

  @override
  String get battery => 'Batería sin restricciones';

  @override
  String get batteryWhy =>
      'Evita que el teléfono retrase los recordatorios para ahorrar energía.';

  @override
  String get backgroundRefresh => 'Actualización en segundo plano';

  @override
  String get backgroundRefreshWhy =>
      'Permite que iOS reponga los próximos recordatorios.';

  @override
  String makerSettings(String maker) {
    return 'Ajustes de segundo plano de $maker';
  }

  @override
  String get makerSettingsWhy =>
      'Este teléfono puede detener apps en segundo plano. Permite que Ascend se inicie por sí solo.';

  @override
  String get allow => 'Permitir';

  @override
  String get allowed => 'Permitido';

  @override
  String get open => 'Abrir';

  @override
  String get rescheduleNow => 'Volver a poner todo';

  @override
  String rescheduled(int reminders, int alarms) {
    return 'Recordatorios puestos: $reminders, alarmas: $alarms';
  }

  @override
  String get diagnostics => 'Lo que viene';

  @override
  String scheduledCount(int count) {
    return '$count en este teléfono';
  }

  @override
  String get fastingToday => '¿Ayunas hoy?';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get fasting => 'Ayunando';

  @override
  String get changeAnswer => 'Cambiar respuesta';

  @override
  String get northShort => 'N';

  @override
  String get preview => 'Vista previa';

  @override
  String get notificationTextHint =>
      'El texto de las notificaciones sigue el tamaño de letra de la pantalla de tu teléfono.';

  @override
  String get notificationIcon => 'Icono de notificación';

  @override
  String get iconMoon => 'La luna de esta noche';

  @override
  String get iconPrayer => 'Próxima oración';

  @override
  String get iconSymbol => 'Símbolo de Ascend';

  @override
  String get appIcon => 'Icono de la app';

  @override
  String get iconGraphite => 'Grafito';

  @override
  String get iconCobalt => 'Cobalto';

  @override
  String get iconNavy => 'Marino';

  @override
  String get iconWhite => 'Blanco';

  @override
  String get iconBlack => 'Negro';

  @override
  String get iconEmerald => 'Esmeralda';

  @override
  String get iconDome => 'Cúpula';

  @override
  String get iconCrescent => 'Luna creciente';

  @override
  String get iconGateway => 'Portal';

  @override
  String get iconStar => 'Estrella';

  @override
  String get appIconHint =>
      'El nuevo icono aparece poco después de salir de la app.';

  @override
  String get notificationColor => 'Color de notificación';

  @override
  String get iftarCountdown => 'Cuenta atrás del iftar';

  @override
  String get iftarCountdownHint => 'Los días que ayunas, de Fajr a Maghrib.';

  @override
  String get showMoon => 'Luna junto a la fecha';

  @override
  String get reminderLook => 'Qué muestran los recordatorios';

  @override
  String get reminderCountdownHint =>
      'En los recordatorios previos, el tiempo que falta para la oración.';

  @override
  String get popUp => 'Aparecer en pantalla';

  @override
  String get popUpHint =>
      'Si está desactivado, los recordatorios van directos al panel. El adhan completo y las alarmas siempre aparecen para que puedas detenerlos.';

  @override
  String get removeAfter => 'Quitar después de';

  @override
  String get keepUntilDismissed => 'Hasta descartarla';

  @override
  String get colorAmber => 'Ámbar';

  @override
  String get colorNeutral => 'Neutro';

  @override
  String get tryNotification => 'Probar una notificación';

  @override
  String get notificationsBlocked =>
      'Las notificaciones de Ascend están desactivadas. Actívalas en los ajustes del teléfono.';

  @override
  String get phoneNotificationSettings =>
      'Ajustes de notificaciones del teléfono';

  @override
  String get phoneNotificationSettingsHint =>
      'Tu teléfono también puede silenciar u ocultar cada tipo de notificación.';

  @override
  String get shownDetails => 'Lo que muestran los widgets';

  @override
  String get showHijriDate => 'Fecha hiyri';

  @override
  String get showCity => 'Ciudad';

  @override
  String get showSunrise => 'Incluir el amanecer en la lista';

  @override
  String get showCountdown => 'Tiempo restante';

  @override
  String get showPrayerList => 'Todos los horarios de oración';

  @override
  String get showPrayerListHint =>
      'Necesita un widget ancho, de unas 4 columnas.';

  @override
  String get homeWidget => 'Widget de inicio';

  @override
  String get addWidget => 'Añadir a la pantalla de inicio';

  @override
  String get addWidgetFailed =>
      'Tu pantalla de inicio no permite añadirlo desde aquí. Mantenla pulsada y elige Widgets.';

  @override
  String get background => 'Fondo';

  @override
  String get opacity => 'Opacidad del fondo';

  @override
  String get askOnHome => 'Preguntar si estoy ayunando';

  @override
  String get askOnHomeHint =>
      'Los días fuera de tu plan, la pantalla de inicio te pregunta. Tras un sí, cuenta atrás hasta el iftar.';

  @override
  String get fastingRemindersHint =>
      'Llegan los días de tu plan. Los del iftar llegan también cuando dices en la pantalla de inicio que estás ayunando.';

  @override
  String get suhoorReminder => 'Antes de que acabe el suhur';

  @override
  String get iftarReminder => 'Antes del iftar';

  @override
  String get iftarNowReminder => 'A la hora del iftar';

  @override
  String get fastingDays => 'Plan de ayuno';

  @override
  String get fastingDaysHint =>
      'En estos días Ascend cuenta que ayunas, salvo que respondas que no en la pantalla de inicio. Eid y los días de Tashriq nunca se incluyen.';

  @override
  String get fastMondayThursday => 'Lunes y jueves';

  @override
  String get fastWhiteDays => 'Días Blancos';

  @override
  String get suhoor => 'Suhur';

  @override
  String get iftar => 'Iftar';

  @override
  String suhoorEndsIn(String time) {
    return 'El suhur termina en $time';
  }

  @override
  String iftarIn(String time) {
    return 'Iftar en $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'El día termina en $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'La noche termina en $time';
  }

  @override
  String get breakFast => 'Es hora de romper el ayuno';

  @override
  String get remindersOff =>
      'Los recordatorios están desactivados en los ajustes de notificaciones, así que estos no llegarán.';

  @override
  String get fastCompleted => 'Ayuno completado';

  @override
  String get notFasting => 'Sin ayuno';

  @override
  String get nextHolidays => 'Próximas festividades';

  @override
  String get holidaysHint =>
      'Las fechas son calculadas. El avistamiento local de la luna puede moverlas uno o dos días.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'En $days días',
      one: 'Mañana',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'La cuenta atrás pasa a la siguiente oración';

  @override
  String get nothingScheduled => 'No hay nada puesto.';

  @override
  String get data => 'Tus datos';

  @override
  String get exportSettings => 'Hacer copia de seguridad';

  @override
  String get exportHint =>
      'Guarda todo lo tuyo en un archivo: ajustes, ubicación, alarmas, plan de ayuno, marcadores, progreso de lectura, cuentas, los sonidos que añadiste y el icono de la app.';

  @override
  String get exported => 'Copia guardada';

  @override
  String get importSettings => 'Restaurar una copia';

  @override
  String get imported => 'Copia restaurada';

  @override
  String get importFailed =>
      'Este archivo no se puede restaurar. Elige uno hecho con «Hacer copia de seguridad». Si viene de un Ascend más nuevo, actualiza primero.';

  @override
  String get resetSettings => 'Restablecer ajustes';

  @override
  String get resetHint =>
      'Borra tu plan de ayuno, las correcciones de horarios, los recordatorios y los demás ajustes. Ubicación, idioma, alarmas y marcadores se quedan.';

  @override
  String get about => 'Acerca de';

  @override
  String get support => 'Apoyar el desarrollo';

  @override
  String get supportHint => 'Aportación voluntaria · abre patreon.com';

  @override
  String get supportMission =>
      'Ascend es gratis para todos, sin anuncios y sin cuenta. Si te ayuda, puedes contribuir a pagar su desarrollo.';

  @override
  String get supportFree =>
      'Todas las funciones son gratis. La aportación es voluntaria y no desbloquea nada en la aplicación.';

  @override
  String get openPatreon => 'Abrir Patreon';

  @override
  String get supportThanks => 'Nos alegra que hoy te haya ayudado';

  @override
  String get supportAsk =>
      'Ascend es gratis para todos. Si quieres, puedes ayudar a que siga siéndolo.';

  @override
  String get maybeLater => 'Quizá más tarde';

  @override
  String get supportLater =>
      'No volveremos a preguntar. Siempre lo encontrarás en los ajustes.';

  @override
  String get version => 'Versión';

  @override
  String get licenses => 'Licencias';

  @override
  String get credits => 'Créditos';

  @override
  String get offlinePromise =>
      'Ascend funciona por completo en tu teléfono. Nunca se conecta a internet.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicyHint => 'En inglés · se abre en el navegador';

  @override
  String get welcome => 'Bienvenido a Ascend';

  @override
  String get whereAreYou => '¿Dónde estás?';

  @override
  String get locationReason =>
      'Los horarios dependen de tu posición. Se queda en este teléfono.';

  @override
  String get howCalculated => '¿Cómo se calculan los horarios?';

  @override
  String get methodReason =>
      'Es el método habitual en tu región. Compáralo con tu mezquita y cámbialo si hace falta.';

  @override
  String get stayOnTime => 'Llega a tiempo';

  @override
  String get permissionsReason =>
      'Permite esto para que los recordatorios y alarmas no lleguen tarde. Puedes cambiarlo después en los ajustes.';

  @override
  String get back => 'Atrás';

  @override
  String get start => 'Empezar';

  @override
  String get channelReminders => 'Recordatorios';

  @override
  String get channelSilent => 'Recordatorios silenciosos';

  @override
  String get channelAdhan => 'Adhan completo';

  @override
  String get repeatWeekly => 'Semanal';

  @override
  String get repeatInterval => 'Cada varios días';

  @override
  String get repeatMonthly => 'Mensual';

  @override
  String get repeatDates => 'Fechas elegidas';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count semanas',
      one: 'Cada semana',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count días',
      one: 'Cada día',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'Con qué frecuencia';

  @override
  String get startingOn => 'A partir de';

  @override
  String monthlyOn(String days) {
    return 'Cada mes: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'Cada mes hiyri: $days';
  }

  @override
  String get hijriMonths => 'Usar meses hiyri';

  @override
  String get monthDayHint => 'Se omiten los meses sin el día elegido.';

  @override
  String get addDate => 'Añadir una fecha';

  @override
  String get removeDate => 'Quitar esta fecha';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fechas',
      one: '$count fecha',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'Hora distinta para cada día';

  @override
  String get noUpcoming => 'No hay ningún día próximo. Elige al menos uno.';

  @override
  String get clockTime => 'Hora del reloj';

  @override
  String get ringAt => 'Suena a las';

  @override
  String get duha => 'Duha';

  @override
  String get fajrEnded => 'El tiempo de Fajr ha terminado';

  @override
  String get otherTimes => 'Otros horarios';

  @override
  String get duhaHint =>
      'Duha empieza unos 15 minutos después del amanecer y termina unos 10 minutos antes de que el sol pase su punto más alto.';

  @override
  String get monochrome => 'Monocromo';

  @override
  String get tasbeeh => 'Contador de dhikr';

  @override
  String get tasbeehHint => 'Cuenta el dhikr, con su fuente';

  @override
  String get beforeSleep => 'Antes de dormir';

  @override
  String get goal => 'Mi meta';

  @override
  String get noGoal => 'Sin meta';

  @override
  String get noNarratedCount =>
      'No se narra ningún número para esto, así que la meta es elección tuya.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rondas completadas',
      one: '$count ronda completada',
      zero: 'Ninguna ronda aún',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'Hoy: $count';
  }

  @override
  String get undoCount => 'Deshacer uno';

  @override
  String get moon => 'Luna';

  @override
  String get moonNew => 'Luna nueva';

  @override
  String get moonWaxingCrescent => 'Creciente';

  @override
  String get moonFirstQuarter => 'Cuarto creciente';

  @override
  String get moonWaxingGibbous => 'Gibosa creciente';

  @override
  String get moonFull => 'Luna llena';

  @override
  String get moonWaningGibbous => 'Gibosa menguante';

  @override
  String get moonLastQuarter => 'Cuarto menguante';

  @override
  String get moonWaningCrescent => 'Menguante';

  @override
  String moonLit(String percent) {
    return '$percent iluminada';
  }

  @override
  String get nextPhases => 'Próximas fases';

  @override
  String get moonHint =>
      'Calculado para tu zona horaria. El mes hiyri empieza con el nuevo creciente, un día o más después de la luna nueva, así que las fechas difieren un poco.';

  @override
  String get chooseDhikr => 'Elegir otro dhikr';

  @override
  String get hapticStrength => 'Fuerza de la vibración';

  @override
  String get hapticMilestones => 'Solo al completar una cuenta';

  @override
  String get hapticMilestonesHint =>
      'Vibra al terminar una frase o una ronda, no en cada cuenta.';

  @override
  String get hapticHint => 'En modo silencioso no hay vibración.';

  @override
  String get hapticUnsupported => 'Este dispositivo no puede vibrar.';

  @override
  String resetToDefault(String label) {
    return 'Restablecer $label';
  }

  @override
  String get motionAndProgress => 'Animación y progreso';

  @override
  String get animationSpeed => 'Velocidad de animación';

  @override
  String get progressThickness => 'Grosor de la barra de progreso';

  @override
  String get tapToTry => 'Toca el número para probar';

  @override
  String get alarmVolume => 'Volumen de alarma';

  @override
  String get adhanVolume => 'Volumen de tus propios sonidos';

  @override
  String get volumeHint =>
      'El 100 % suena tan alto como el volumen de alarma del teléfono.';

  @override
  String get listen => 'Escuchar';

  @override
  String get custom => 'Personalizado';

  @override
  String numberRange(String min, String max) {
    return 'De $min a $max';
  }

  @override
  String get arabicFont => 'Fuente árabe';

  @override
  String get interfaceFont => 'Fuente de la app';

  @override
  String get phoneFont => 'Fuente del teléfono';

  @override
  String get defaultLabel => 'Predeterminado';

  @override
  String get fontSample => 'Las mejores palabras son el recuerdo de Allah.';

  @override
  String get interfaceFontHint =>
      'Para menús, títulos y traducciones. Las fuentes sin letras árabes usan la del teléfono para el árabe.';

  @override
  String get quranFontHint =>
      'Solo se muestran fuentes con todos los signos del texto uthmani.';

  @override
  String get minutesUnit => 'minutos';

  @override
  String get hapticFollow => 'Seguir la vibración táctil del teléfono';

  @override
  String get hapticFollowHint =>
      'Si la vibración táctil está desactivada en el teléfono, contar tampoco vibra.';

  @override
  String get deliveryVibrate => 'Solo vibrar';

  @override
  String get vibration => 'Vibración';

  @override
  String get vibrationBrief => 'Corta';

  @override
  String get vibrationNormal => 'Normal';

  @override
  String get vibrationLong => 'Larga';

  @override
  String get vibrationPulsing => 'Pulsante';

  @override
  String get dnd => 'Silencio durante la oración';

  @override
  String get dndSwitch => 'Silenciar el teléfono durante la oración';

  @override
  String get dndHint =>
      'Activa No molestar en cada oración y luego lo desactiva. Si lo activaste tú, sigue activado.';

  @override
  String get dndPrayers => 'Oraciones';

  @override
  String get dndStart => 'Empieza tras el adhan';

  @override
  String get dndLength => 'Dura';

  @override
  String dndFromAdhan(String length) {
    return 'Desde el adhan, $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return '$minutes tras el adhan, $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'Desde la iqama, $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'Desde el sermón, $length';
  }

  @override
  String get dndTarawih => 'Isha con Tarawih dura';

  @override
  String get dndTarawihHint =>
      'Solo en Ramadán. Desactivado: como los demás días.';

  @override
  String get dndTimesHint =>
      'Con una hora de iqama, empieza entonces. Toca una oración para darle sus propios tiempos.';

  @override
  String get dndAllows => 'Qué se sigue oyendo';

  @override
  String get dndPriority => 'Lo que permite mi teléfono';

  @override
  String get dndAlarmsOnly => 'Solo alarmas';

  @override
  String get dndAllowsHint =>
      'Elige personas y apps en los ajustes de No molestar del teléfono. Los recordatorios de Ascend callan durante este tiempo.';

  @override
  String get permissionDnd => 'Acceso a No molestar';

  @override
  String get permissionDndWhy =>
      'Permite que Ascend active y desactive No molestar.';

  @override
  String get dndTurnsOn => 'Se activa No molestar';

  @override
  String get dndTurnsOff => 'Se desactiva No molestar';

  @override
  String get readingLayout => 'Diseño';

  @override
  String get layoutFlowing => 'Texto continuo';

  @override
  String get pageColor => 'Color de página';

  @override
  String get pageApp => 'Igual que la app';

  @override
  String get pageSepia => 'Sepia';

  @override
  String get pageNight => 'Oscuro cálido';

  @override
  String get goTo => 'Ir a';

  @override
  String get page => 'Página';

  @override
  String get textAndPage => 'Texto y página';

  @override
  String get copyVerse => 'Copiar versículo';

  @override
  String get copied => 'Copiado';

  @override
  String get highLatitudeHint =>
      'Otra opción para las noches cortas puede ayudar.';

  @override
  String get openCalculation => 'Abrir el método de los horarios';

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
  String get firstReading => 'Mi lectura';

  @override
  String get readings => 'Lecturas';

  @override
  String get readingsHint =>
      'Abrir el Corán desde el inicio guarda tu lugar y cuenta para tu objetivo. Abrir una sura, un marcador o un resultado de búsqueda no cambia nada.';

  @override
  String get newReading => 'Nueva lectura';

  @override
  String get editReading => 'Editar lectura';

  @override
  String get readingName => 'Nombre';

  @override
  String get readingNameHint => 'Por ejemplo, Memorización';

  @override
  String get startsAt => 'Empieza en';

  @override
  String get lastVerseRead => 'Último versículo leído';

  @override
  String get surah => 'Sura';

  @override
  String get verse => 'Versículo';

  @override
  String get deleteReading => 'Eliminar lectura';

  @override
  String get deleteReadingHint =>
      'Se eliminarán su lugar y su progreso. Tu objetivo y tu racha se mantienen.';

  @override
  String yourPlace(String place) {
    return 'Tu lugar: $place';
  }

  @override
  String get continueLabel => 'Continuar';

  @override
  String get startReading => 'Empezar a leer';

  @override
  String quartersOf(String juz) {
    return 'Cuartos de $juz';
  }

  @override
  String get bookmarkRemoved => 'Marcador eliminado';

  @override
  String get accuracyHigh => 'Precisión alta';

  @override
  String get accuracyMedium => 'Precisión media';

  @override
  String get accuracyLow => 'Precisión baja';

  @override
  String get accuracyUnknown => 'Este teléfono no indica su precisión';

  @override
  String accuracyWithin(String degrees) {
    return 'Con un margen de unos $degrees°';
  }

  @override
  String get calibrateHint =>
      'Mueve el teléfono en forma de ocho varias veces hasta que mejore.';

  @override
  String get magnetNearby =>
      'Puede que haya algo magnético cerca. Aléjate de metales y altavoces y quita la funda magnética. Luego mueve el teléfono en forma de ocho.';

  @override
  String get compassUnreliable => 'Aún no te fíes de la brújula.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'Suena en $duration';
  }

  @override
  String get vibrateOnlyHint =>
      'Los recordatorios vibran en vez de sonar o reproducir el adhan. Las alarmas siguen sonando.';

  @override
  String get layoutVerses => 'Lista de versículos';

  @override
  String get layoutAyah => 'Versículo a versículo';

  @override
  String get dailyGoal => 'Meta diaria';

  @override
  String get dailyGoalHint =>
      'Cuentan los versículos que lees al abrir el Corán desde el inicio, cada uno una vez al día. Solo tú ves esto.';

  @override
  String versesToday(String count, String goal) {
    return '$count de $goal versículos hoy';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días seguidos',
      one: '$count día seguido',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Meta de hoy completada';

  @override
  String surahFinished(String surah) {
    return '$surah terminada';
  }

  @override
  String get quranFinished => 'Has terminado todo el Corán';

  @override
  String get quranFinishedDetail => 'Tu próxima lectura empieza ahora.';

  @override
  String get toYourRight => 'a tu derecha';

  @override
  String get toYourLeft => 'a tu izquierda';

  @override
  String get backToTop => 'Volver arriba';

  @override
  String get returnToVerse => 'Volver';

  @override
  String get gregorian => 'Gregoriano';

  @override
  String get hijri => 'Hiyri';

  @override
  String get monthTitle => 'Horarios del mes';

  @override
  String get downloadTimes => 'Descargar los horarios de oración';

  @override
  String get ownPeriod => 'Otro período';

  @override
  String get filePdf => 'PDF para imprimir';

  @override
  String get fileCalendar => 'App de calendario';

  @override
  String get fileCalendarHint =>
      'Añade cada oración a tu calendario. Las entradas no cambian si aquí cambias de lugar o de método.';

  @override
  String get importHint =>
      'Reemplaza tus ajustes, alarmas, marcadores y progreso en este teléfono.';

  @override
  String get prayerTimes => 'Horarios de oración';

  @override
  String get saveAthkar => 'Guardar estos adhkar';

  @override
  String get saved => 'Guardados';

  @override
  String get share => 'Compartir';

  @override
  String get asImage => 'Compartir o guardar como imagen';

  @override
  String get imageSquare => 'Cuadrado';

  @override
  String get imagePortrait => 'Vertical';

  @override
  String get imageStory => 'Historia';

  @override
  String get translation => 'Traducción';

  @override
  String get translationHint =>
      'En inglés, bajo el árabe del Corán, los adhkar y el contador.';

  @override
  String get translationByTap =>
      'En el texto continuo, toca un versículo para leerla.';

  @override
  String get transliteration => 'Transliteración';

  @override
  String get reward => 'Recompensa';

  @override
  String get transliterationHint =>
      'El sonido del árabe en letras latinas, para el contador y los adhkar de la mañana, de la tarde y tras la oración.';

  @override
  String get belowArabic => 'Bajo el texto árabe';

  @override
  String get sizeBelowArabic => 'Tamaño bajo el texto árabe';

  @override
  String get rewardHint => 'Lo que promete el hadiz, o una nota sobre él.';

  @override
  String get meaningAndTafsir => 'Significado y tafsir';

  @override
  String get textColor => 'Color del texto';

  @override
  String get alignLeft => 'Alinear a la izquierda';

  @override
  String get alignCenter => 'Centrar';

  @override
  String get alignRight => 'Alinear a la derecha';

  @override
  String get fileFailed => 'No ha funcionado. Quizá el teléfono esté lleno.';

  @override
  String get gradeSahih => 'Sahih (auténtico)';

  @override
  String get gradeHasan => 'Hasan (bueno)';

  @override
  String get companionWords => 'Palabras de un compañero del Profeta';

  @override
  String get openSource => 'Abrir la fuente en el navegador';

  @override
  String get noBrowser =>
      'Ninguna aplicación de este teléfono puede abrir el enlace.';

  @override
  String get narratedIn => 'Dónde se narra';

  @override
  String get suggestions => 'Sugerencias';

  @override
  String get topicDaily => 'Vida diaria';

  @override
  String get topicFood => 'Comida y ayuno';

  @override
  String get topicHajj => 'Hayy y sacrificio';

  @override
  String get topicHardship => 'Angustia y protección';

  @override
  String get topicIllness => 'Enfermedad y muerte';

  @override
  String get topicPeople => 'Personas y reuniones';

  @override
  String get topicPraise => 'Perdón y alabanza';

  @override
  String get topicPrayer => 'Oración y mezquita';

  @override
  String get topicSleep => 'Dormir y despertar';

  @override
  String get topicTravel => 'Viaje';

  @override
  String get topicWeather => 'Tiempo y luna nueva';

  @override
  String get unsaveAthkar => 'Quitar de guardados';

  @override
  String untilNext(String prayer) {
    return 'hasta $prayer';
  }

  @override
  String get widgetNextHint => 'La próxima oración, su hora y cuánto falta.';

  @override
  String get widgetDay => 'Oraciones de hoy';

  @override
  String get widgetDayHint => 'Las cinco oraciones, con la próxima destacada.';

  @override
  String get timesNeedUpdate => 'Hay que actualizar los horarios';

  @override
  String get tapToOpen => 'Toca para abrir Ascend';

  @override
  String get chooseCity => 'Elige tu ciudad';

  @override
  String get deleteAlarm => 'Eliminar alarma';

  @override
  String get sortAlarms => 'Ordenar alarmas';

  @override
  String get sortNextRing => 'Próxima en sonar';

  @override
  String get sortTimeOfDay => 'Hora del día';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortAdded => 'Fecha de creación';

  @override
  String get soonestFirst => 'La más próxima primero';

  @override
  String get latestFirst => 'La más tardía primero';

  @override
  String get earliestFirst => 'La más temprana primero';

  @override
  String get nameUp => 'De la A a la Z';

  @override
  String get nameDown => 'De la Z a la A';

  @override
  String get oldestFirst => 'La más antigua primero';

  @override
  String get newestFirst => 'La más nueva primero';

  @override
  String get testAlarm => 'Probar alarma';

  @override
  String get testAlarmHint =>
      'Suena una vez, igual que tus alarmas, con el sonido y las opciones de arriba. Tus alarmas no cambian. Bloquea el teléfono para ver la pantalla de bloqueo.';

  @override
  String get testDelay => 'Suena después de';

  @override
  String get startTest => 'Iniciar prueba';

  @override
  String get cancelTest => 'Cancelar prueba';

  @override
  String get alarmProblems => 'Qué podría impedir una alarma';

  @override
  String get noAlarmProblems => 'No se encontró nada que impida una alarma.';

  @override
  String get alarmVolumeLow => 'El volumen de alarma está al mínimo';

  @override
  String get alarmVolumeLowWhy =>
      'Quizá no oigas una alarma. Súbelo en los ajustes de sonido del teléfono.';

  @override
  String get alarmsSilenced => 'No molestar bloquea las alarmas';

  @override
  String get alarmsSilencedWhy =>
      'Las alarmas no suenan mientras esté así activado. Permítelas en sus ajustes.';

  @override
  String get alarmScreenBlocked =>
      'Las notificaciones de alarma están reducidas';

  @override
  String get alarmScreenBlockedWhy =>
      'Es posible que la alarma no aparezca sobre la pantalla de bloqueo.';

  @override
  String get sharedWithMorning => 'También cuenta en tus adhkar de la mañana.';

  @override
  String get compassName => 'Brújula';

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
      'Demasiado cerca de la Kaaba para saber la dirección con esto.';

  @override
  String fastNext(String date) {
    return 'Próximo ayuno: $date';
  }

  @override
  String get fastNone => 'Ningún día planeado';

  @override
  String get repeatYearly => 'Anual';

  @override
  String get fastDawud => 'Ayuno de Dawud';

  @override
  String get fastDawudHint => 'Un día de ayuno y el siguiente no';

  @override
  String get fastWhiteDaysHint => 'Días 13, 14 y 15 del mes hijri';

  @override
  String get fastShawwal => 'Seis días de Shawwal';

  @override
  String get fastShawwalHint =>
      'Planeados del 2 al 7. Puedes moverlos más abajo.';

  @override
  String get fastAshura => 'Ashura y el día anterior';

  @override
  String get fastDayByDay => 'Día a día';

  @override
  String get fastDayByDayHint =>
      'Tu plan está marcado. Toca un día para añadirlo o quitarlo.';

  @override
  String get fastUndoDays => 'Deshacer los cambios de días sueltos';

  @override
  String get fastFridayHint =>
      'El viernes se ayuna junto con el día anterior o el siguiente.';

  @override
  String get noFastingDay => 'Este día no se ayuna';

  @override
  String get fastBeforeRamadanHint =>
      'No se ayuna el día o los dos días antes de Ramadán, salvo quien suele ayunar ese día.';

  @override
  String get fastEveryDayHint =>
      'Ayunar todos los días está desaconsejado. El mejor ayuno es un día sí y otro no.';

  @override
  String get fastArafahHint => 'Para quienes no están en el Hajj';

  @override
  String get sunset => 'Puesta de sol';

  @override
  String get sunHighest => 'Sol en lo más alto';

  @override
  String get afterFajrPrayer => 'Después de la oración del Fajr';

  @override
  String get afterAsrPrayer => 'Después de la oración del Asr';

  @override
  String get forbiddenTimes => 'Horas en que no se reza';

  @override
  String noVoluntaryUntil(String time) {
    return 'Sin oraciones voluntarias hasta las $time';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return 'Tras $prayer: sin oración voluntaria hasta las $time';
  }

  @override
  String get forbiddenTimesHint =>
      'Se refiere a las oraciones voluntarias. Para la mayoría de los sabios, una oración obligatoria atrasada se reza igualmente. Difieren sobre las oraciones con un motivo, como el saludo a la mezquita.';

  @override
  String get forbiddenMinutesHint =>
      'Los minutos de la salida del sol, el mediodía y la puesta son estimaciones.';

  @override
  String get whichPrayersAllowed => '¿Qué oraciones se permiten?';

  @override
  String get isAllowed => 'Permitida';

  @override
  String get isNotAllowed => 'No permitida';

  @override
  String get notAtThreeTimes => 'No al amanecer, a mediodía ni al ocaso';

  @override
  String get allFourSchools => 'Las cuatro escuelas';

  @override
  String get schoolsButHanafi => 'Escuelas malikí, shafií y hanbalí';

  @override
  String get schoolHanafi => 'Escuela hanafí';

  @override
  String get schoolsButShafii => 'Escuelas hanafí, malikí y hanbalí';

  @override
  String get shafiiAndOthers =>
      'Escuela shafií, y también Ibn Taymiyya, Ibn al-Qayyim, Ibn Baz e Ibn Uthaymin';

  @override
  String get todaysAsr => 'El Asr de hoy, incluso al ponerse el sol';

  @override
  String get todaysAsrNote =>
      'Quien reza una rak’a antes del ocaso la ha alcanzado. No la dejes para entonces.';

  @override
  String get funeralAfterFajrAsr =>
      'La oración fúnebre después del Fajr y del Asr';

  @override
  String get funeralNote =>
      'Al amanecer, a mediodía y al ocaso las escuelas difieren.';

  @override
  String get missedPrayer => 'Una oración obligatoria perdida';

  @override
  String get missedPrayerNote =>
      'Quien olvida una oración la reza cuando se acuerda.';

  @override
  String get prayerWithReason => 'Una oración voluntaria con motivo';

  @override
  String get prayerWithReasonNote =>
      'Como dos rak’as al entrar en una mezquita, o la oración del eclipse.';

  @override
  String get otherVoluntary => 'Cualquier otra oración voluntaria';

  @override
  String get otherVoluntaryNote => 'Rézala antes o después de estas horas.';

  @override
  String get forbiddenExceptions => 'Excepciones';

  @override
  String get middayMaliki =>
      'El mediodía no es hora prohibida en la escuela malikí. En la shafií no lo es los viernes.';

  @override
  String get meccaExceptions =>
      'En La Meca, la escuela shafií permite rezar a cualquier hora. La hanbalí permite las dos rak’as tras rodear la Kaaba.';

  @override
  String get whyForbidden => '¿Por qué estas horas?';

  @override
  String get whyForbiddenText =>
      'Cuando el sol sale y se pone, quienes lo adoran se postran ante él. A mediodía se aviva el Infierno. Así lo explicó el Profeta ﷺ.';

  @override
  String get forbiddenSummaryNote =>
      'Resumen breve de la Enciclopedia Kuwaití de Fiqh (volumen 7) y la enciclopedia de fiqh de dorar.net. Ningún erudito ha revisado esta página. Sigue tu escuela o pregunta a alguien con conocimiento.';

  @override
  String exportedWithout(String names) {
    return 'Copia guardada. Demasiado grandes para incluirse: $names';
  }

  @override
  String get month => 'Mes';

  @override
  String hijriDays(String days, String month) {
    return '$days de $month';
  }

  @override
  String get yearDayHint =>
      'Se omiten los años en que este mes no tiene ese día.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get settingsLostTitle => 'Algunos ajustes estaban dañados';

  @override
  String get settingsLostBody =>
      'No se pudieron leer y han vuelto a sus valores predeterminados. Tus alarmas, marcadores y progreso de lectura no han cambiado. Revisa tu ciudad y tus recordatorios.';

  @override
  String get damagedAlarms =>
      'Algunas alarmas guardadas están dañadas y no sonarán. Elimínalas y vuelve a crearlas.';

  @override
  String get deleteDamagedAlarms => 'Eliminar las alarmas dañadas';

  @override
  String get alarmsNotLoaded =>
      'No se pudieron cargar tus alarmas. Cierra Ascend y ábrelo de nuevo.';

  @override
  String get planFailed =>
      'No se pudieron actualizar los recordatorios y las alarmas';

  @override
  String get planFailedHint =>
      'Los que ya estaban programados siguen sonando. Toca para reintentar.';

  @override
  String get errorLog => 'Compartir el registro de errores';

  @override
  String get errorLogHint =>
      'Ayuda a encontrar un problema. Se queda en este teléfono hasta que lo compartas.';

  @override
  String get startFailed => 'Ascend no pudo iniciarse';

  @override
  String get startFailedHint =>
      'No se ha borrado nada. Vuelve a intentarlo o reinicia el teléfono.';

  @override
  String get exportFailed => 'No se pudo guardar la copia de seguridad.';

  @override
  String get soundFailed =>
      'No se pudo añadir este archivo. Prueba con otro archivo de audio.';

  @override
  String deleteSound(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'Los recordatorios y alarmas que lo usan sonarán con «$sound».';
  }

  @override
  String get deleteLabel => 'Eliminar';

  @override
  String get remindersAreOff => 'Los recordatorios están desactivados';

  @override
  String get turnOn => 'Activar';

  @override
  String get bellOneDay =>
      'Solo para este día. Después vuelven a valer tus ajustes.';

  @override
  String get restore => 'Restaurar';

  @override
  String backupFrom(String date) {
    return 'Esta copia es del $date.';
  }

  @override
  String get undoForDays => 'Puedes deshacerlo aquí durante 7 días.';

  @override
  String get resetConfirm =>
      'Tu plan de ayuno, las correcciones de horas, las horas de iqama, los recordatorios, el aspecto de la app y todos los demás ajustes vuelven a los valores iniciales. Se conservan tu ubicación, idioma, alarmas, marcadores, progreso de lectura y cuentas.';

  @override
  String get undoReplace => 'Deshacer la restauración o el restablecimiento';

  @override
  String backFrom(String date) {
    return 'Todo vuelve a como estaba el $date.';
  }

  @override
  String get undone => 'Todo está como antes';

  @override
  String get backupPrivate =>
      'Cualquiera que tenga el archivo puede leerlo, incluida tu ubicación.';

  @override
  String get notSaved => 'Cambios sin guardar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get notLoaded => 'No se pudo cargar.';

  @override
  String get timeZoneUnknown => 'Elige una zona horaria de la lista.';

  @override
  String get startAgainHint => 'Se borran todas las cuentas de estos adhkar.';

  @override
  String get wrongAnswer => 'No es correcto. Inténtalo de nuevo.';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorPurple => 'Morado';

  @override
  String get colorRed => 'Rojo';

  @override
  String get colorOrange => 'Naranja';

  @override
  String get colorOlive => 'Oliva';

  @override
  String get ownColor => 'Color personalizado';

  @override
  String get ownPicture => 'Imagen personalizada';

  @override
  String get pictureFailed => 'No se pudo abrir esta imagen. Prueba con otra.';

  @override
  String get accentShades =>
      'La app saca de él sus tonos claros y oscuros, para que el texto se lea bien.';

  @override
  String get colorTeal => 'Turquesa';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorYellow => 'Amarillo';

  @override
  String get colorBrown => 'Marrón';

  @override
  String compassOffBy(String degrees) {
    return 'Dirección aproximada: puede desviarse unos $degrees°.';
  }

  @override
  String get qiblaAhead => 'La Qibla está más o menos delante de ti.';

  @override
  String searchLimited(String count) {
    return 'Solo se muestran los primeros $count versículos. Añade una palabra para afinar.';
  }

  @override
  String get fastDaysUndone => 'Se quitaron los cambios de días sueltos';

  @override
  String get settingsReset => 'Ajustes restablecidos';

  @override
  String get resetPage => 'Restablecer esta página';

  @override
  String get pageReset => 'Página restablecida';

  @override
  String get remindersOnHint =>
      'Para las oraciones, los adhkar, el ayuno y otros momentos.';

  @override
  String get remindersOffHint =>
      'No llega ningún recordatorio. Las alarmas siguen sonando y la cuenta atrás se mantiene.';

  @override
  String offsetBefore(String offset) {
    return '$offset antes';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset después';
  }

  @override
  String get silentHint => 'Llega sin sonido ni vibración.';

  @override
  String get soundHint =>
      'No suena si el teléfono está en silencio o en No molestar.';

  @override
  String get adhanHint =>
      'Reproduce toda tu grabación a la hora de la oración. Puedes pararla desde la notificación.';

  @override
  String get addAdhanHint =>
      'Para oír el adhan, añade tu propia grabación en Sonido.';

  @override
  String get ownSoundsHint =>
      'Para el adhan y otros sonidos que añadiste. El 100 % suena tan alto como el tono de llamada del teléfono.';

  @override
  String get timeLeftHint =>
      'Si está desactivado, solo se muestra la hora de la oración.';

  @override
  String get expandHint => 'Desliza la notificación hacia abajo para verlas.';

  @override
  String get removeAfterHint =>
      'Los avisos anticipados también desaparecen cuando llega la hora.';

  @override
  String changeTo(String mode) {
    return 'Cambiar a: $mode';
  }

  @override
  String get methodHint =>
      'Cambia sobre todo Fajr e Isha. Elige el que usa tu mezquita.';

  @override
  String get madhabHint =>
      'Las escuelas difieren sobre cuándo empieza Asr. Con la hanafí es más tarde.';

  @override
  String get shortNightsHint =>
      'Importa lejos del ecuador, donde en verano puede no oscurecer del todo.';

  @override
  String get adjustmentsHint =>
      'Para una mezquita que siempre va unos minutos antes o después. Los recordatorios y las alarmas también se mueven.';

  @override
  String get gpsHint => 'Tu posición se queda en este teléfono.';

  @override
  String get travelOnHint =>
      'Al abrir Ascend en otro lugar, los horarios se adaptan solos.';

  @override
  String get travelNeedsGps => 'Funciona después de tocar «Usar mi ubicación».';

  @override
  String zoneOf(String city) {
    return 'hora de $city';
  }

  @override
  String get coordinatesHint =>
      'Para lugares que no están en la lista. El sur y el oeste son negativos.';

  @override
  String get alarmDefaultsShared =>
      'El volumen y el inicio suave valen para todas las alarmas.';

  @override
  String get volumeRampHint =>
      'La alarma sube durante este tiempo en vez de empezar a todo volumen.';

  @override
  String get challengeHint =>
      'Más difícil medio dormido. Para posponer no hace falta.';

  @override
  String get anchorHint => 'Se mueve con esta hora de un día a otro.';

  @override
  String get labelHint => 'Se muestra mientras suena.';

  @override
  String get noSnoozeHint => 'La alarma no tiene botón para posponer.';

  @override
  String get snoozeLimitHint =>
      'Una alarma que nadie para en 10 minutos se pospone sola, hasta agotar estas pausas.';

  @override
  String get hijriMonthsHint => 'Sigue tus ajustes del calendario hijri.';

  @override
  String get widgetLook => 'Apariencia de ambos widgets';

  @override
  String opacityHint(String percent) {
    return 'Con $percent se ve tu fondo de pantalla.';
  }

  @override
  String get morningEndsHint =>
      'La pantalla de inicio ofrece los adhkar de la mañana desde Fajr hasta entonces.';

  @override
  String get eveningHint =>
      'La pantalla de inicio ofrece los adhkar de la tarde entre estas horas.';

  @override
  String arrivesAfter(String prayer) {
    return 'Llega después de $prayer.';
  }

  @override
  String get tapOpensAthkar => 'Tócalo para abrir los adhkar.';

  @override
  String get athkarSoundHint =>
      'El sonido y la vibración son los de «Todas las oraciones» en los ajustes de notificaciones.';

  @override
  String get dailyResetOffHint =>
      'Las cuentas se quedan hasta que elijas «Empezar de nuevo». El contador de dhikr se borra igualmente en Fajr.';

  @override
  String get counterSettings => 'Ajustes del contador';

  @override
  String get keepAwakeHint => 'Gasta más batería.';

  @override
  String get goToPageOrJuz => 'Ir a una página o un yuz';

  @override
  String get languageHint => 'Para la app, las notificaciones y los widgets.';

  @override
  String showsTime(String time) {
    return 'Muestra $time.';
  }

  @override
  String get firstWeekdayHint => 'Para calendarios y listas de días.';

  @override
  String get thicknessHint =>
      'Para las barras y anillos de los adhkar y del Corán.';

  @override
  String get animationSpeedHint =>
      'Cuanto más alto, más rápido. No hay animación si tu teléfono reduce el movimiento.';

  @override
  String get calendarSystemHint => 'Pueden diferir en uno o dos días.';

  @override
  String get rescheduleHint =>
      'Pruébalo si algo no llegó. Tus ajustes se quedan como están.';

  @override
  String get nothingReplaced =>
      'No se cambió nada, porque no se pudo guardar la forma de volver atrás. Libera espacio e inténtalo de nuevo.';

  @override
  String get undoFailed => 'No se pudo deshacer.';

  @override
  String get qiblaNeedsPlace => 'Elige tu ubicación para ver la Qibla.';

  @override
  String get satellites => 'Satélites';

  @override
  String get satellitesSearching => 'Buscando';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return 'Con un margen de $distance · $used de $inView en uso';
  }

  @override
  String satellitesWithin(String distance) {
    return 'Con un margen de $distance. Este teléfono no indica cuántos satélites usa.';
  }

  @override
  String satellitesInView(String inView) {
    return 'A la vista: $inView. Funciona mejor al aire libre o junto a una ventana.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'Tiempo desde la última posición: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'Sin ellos, la Qibla puede desviarse aquí hasta $degrees°.';
  }

  @override
  String get satellitesNotAllowed =>
      'Permite tu ubicación exacta para usar los satélites. Se queda en este teléfono.';

  @override
  String get satellitesOff =>
      'La ubicación está desactivada en este teléfono. Toca para activarla.';

  @override
  String get satellitesUnavailable =>
      'Este teléfono no puede recibir satélites. Se usa el lugar que elegiste.';

  @override
  String get memorize => 'Memorizar';

  @override
  String get memorizeIntro =>
      'Aprende unos pocos versículos y Ascend te los trae de vuelta antes de que los olvides.';

  @override
  String get memorizeTeacher =>
      'Ascend no puede oírte. Aprende la pronunciación con un maestro.';

  @override
  String get memorizeChoose => 'Elegir qué aprender';

  @override
  String get memorizeNone => 'Empieza con una sura corta';

  @override
  String ofVerses(String count, String total) {
    return '$count de $total versículos';
  }

  @override
  String get addVerses => 'Añadir versículos';

  @override
  String get someVerses => 'Versículos';

  @override
  String get fromVerse => 'Desde el versículo';

  @override
  String get toVerse => 'Hasta el versículo';

  @override
  String get knowAlready => 'Ya me los sé';

  @override
  String knowAlreadyHint(int count) {
    return 'Aparecerán para repasar durante los próximos $count días.';
  }

  @override
  String get memorizeFromHere => 'Memorizar desde aquí';

  @override
  String get alreadyOnList => 'Estos versículos ya están en tu lista.';

  @override
  String versesAdded(String place) {
    return '$place está en tu lista';
  }

  @override
  String get stopReviewing => 'Dejar de repasar';

  @override
  String stopReviewingAsk(String place) {
    return '¿Dejar de repasar $place? Se borrará su progreso.';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place ya no se repasa';
  }

  @override
  String get learnRead =>
      'Lee el versículo varias veces, en voz alta si puedes.';

  @override
  String get learnEveryOther =>
      'Una de cada dos palabras está tapada. Di el versículo entero.';

  @override
  String get learnFirstWord => 'Solo se ve la primera palabra.';

  @override
  String get learnMemory => 'Ahora de memoria.';

  @override
  String get learnJoined => 'Ahora junto con el versículo anterior.';

  @override
  String get nextStep => 'Siguiente';

  @override
  String get again => 'Otra vez';

  @override
  String get skip => 'Saltar';

  @override
  String get sayThenUncover => 'Di el versículo y luego descúbrelo.';

  @override
  String get showNextWord => 'Mostrar la palabra siguiente';

  @override
  String get showVerse => 'Mostrar el versículo';

  @override
  String get howDidItGo => '¿Qué tal ha ido?';

  @override
  String get neededHelp => 'Necesité ayuda';

  @override
  String get hesitated => 'Dudé';

  @override
  String get knewIt => 'Lo sabía';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vuelve en $count días',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'Vuelve mañana';

  @override
  String verseOf(String count, String total) {
    return 'Versículo $count de $total';
  }

  @override
  String get answersSaved => 'Tus respuestas hasta ahora están guardadas.';

  @override
  String get coveredWord => 'Palabra tapada';

  @override
  String coveredVerse(String verse) {
    return 'Versículo $verse, tapado';
  }

  @override
  String get doneForToday => 'Listo por hoy';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos repasados',
      one: '$count versículo repasado',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos aprendidos',
      one: '$count versículo aprendido',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Siguiente: $place, en $count días',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'Siguiente: $place, mañana';
  }

  @override
  String surahFirm(String surah) {
    return '$surah está firme';
  }

  @override
  String get close => 'Cerrar';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Repasar $count versículos',
      one: 'Repasar $count versículo',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aprender $count versículos nuevos',
      one: 'Aprender $count versículo nuevo',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue => 'Hoy no toca nada. Puedes aprender algo nuevo.';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mañana tocan $count versículos.',
      one: 'Mañana toca $count versículo.',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unos $count minutos',
      one: 'Alrededor de $count minuto',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'Sin empezar';

  @override
  String get hifzLearning => 'Aprendiendo';

  @override
  String get hifzNeedsReview => 'Necesita repaso';

  @override
  String get hifzFirm => 'Firme';

  @override
  String get hifzFirmMeaning =>
      'Firme: cada versículo se ha quedado contigo dos semanas.';

  @override
  String get timePerDay => 'Tiempo al día';

  @override
  String get timePerDayHint =>
      'Cuando los repasos llenan este tiempo, los versículos nuevos esperan.';

  @override
  String reviewEvery(int count) {
    return 'Repasar todo al menos cada $count días';
  }

  @override
  String get helpedBefore => 'Las palabras subrayadas ya necesitaron ayuda.';

  @override
  String get hadithAscend =>
      'Al compañero del Corán se le dirá: «Recita y asciende, y recita con calma como lo hacías en el mundo».';

  @override
  String get hadithAscendSource => 'at-Tirmidhi 2914';

  @override
  String get hadithConstant =>
      'Las obras más amadas por Allah son las más constantes, aunque sean pocas.';

  @override
  String get hadithConstantSource => 'al-Bujari 6464';

  @override
  String get hadithKeepGoing =>
      'Repasad el Corán con constancia. Por Aquel en cuya mano está mi alma, se escapa más rápido que los camellos de sus cuerdas.';

  @override
  String get hadithKeepGoingSource => 'al-Bujari 5033';

  @override
  String get zad => 'Zad';

  @override
  String get zadLine => 'Lo que lees, aprendes y dices';

  @override
  String get zadMeaning =>
      'Zad significa las provisiones para un viaje. El Corán dice que la mejor provisión es la taqwa (al-Baqara 197).';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leer $count versículos',
      one: 'Leer $count versículo',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'Una ronda de dhikr o tus adhkar';

  @override
  String get carryOn => 'Sigue donde lo dejaste.';

  @override
  String progressOf(String count, String total) {
    return '$count de $total';
  }

  @override
  String get yourSurahs => 'Tus 114 suras';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'versículos leídos',
      one: 'versículo leído',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'versículos sabidos',
      one: 'versículo sabido',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'Últimas 5 semanas';

  @override
  String get restDayHint =>
      'Un día perdido a la semana no corta tus días seguidos.';

  @override
  String get showZad => 'Mostrar Zad';

  @override
  String get zadHidden => 'Oculto en todas partes. Tu progreso se conserva.';

  @override
  String get dhikrThird => 'El dhikr como tercer paso';

  @override
  String stepsDoneToday(String done, String total) {
    return '$done de $total pasos hechos hoy';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'Mostrar en el inicio';

  @override
  String get showOnHomeHint => 'La fila desaparece cuando el día está hecho.';

  @override
  String get pause => 'Pausa';

  @override
  String get pauseHint =>
      'Los repasos esperan y no llega ningún aviso. Tus días se mantienen.';

  @override
  String get pauseOpen => 'Hasta que yo continúe';

  @override
  String get pauseUntilDate => 'Hasta una fecha';

  @override
  String get paused => 'En pausa. Tus días se quedan como están.';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Qué bueno verte de nuevo. Hoy empieza con $count versículos.',
      one: 'Qué bueno verte de nuevo. Hoy empieza con 1 versículo.',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'Cuando el siervo enferma o viaja, se le anota lo que solía hacer en casa y con salud.';

  @override
  String get hadithAwaySource => 'al-Bujari 2996';

  @override
  String get remindMe => 'Recordármelo';

  @override
  String get remindAfterPrayer => 'Después de una oración';

  @override
  String get remindAtTime => 'A una hora fija';

  @override
  String get remindOnce =>
      'Una vez al día como mucho, y no cuando ya has terminado.';

  @override
  String get remindQuiet =>
      'Cae en tus horas de silencio, así que no llega ningún aviso.';

  @override
  String dueForReview(String place) {
    return 'Toca repasar $place';
  }

  @override
  String readyToLearn(String place) {
    return '$place te espera para aprender';
  }

  @override
  String get narrated => 'Narrado';

  @override
  String get yourOwnGoal => 'Tu propia meta';

  @override
  String get challengeKahf => 'Diez aleyas de al-Kahf';

  @override
  String get challengeKahfTask => 'Aprende las diez primeras.';

  @override
  String get challengeBaqara => 'El final de al-Baqara';

  @override
  String get challengeBaqaraTask => 'Aprende las dos últimas aleyas.';

  @override
  String get challengeMulk => 'Al-Mulk';

  @override
  String get challengeMulkTask => 'Aprende sus 30 aleyas, una al día.';

  @override
  String get challengeJuzAmma => 'Juz Amma';

  @override
  String get challengeJuzAmmaTask =>
      'Aprende sus 37 suras, tan despacio como quieras.';

  @override
  String get challengeMonth => 'El Corán en un mes';

  @override
  String get challengeMonthTask => 'Unas 20 páginas al día.';

  @override
  String get challengeRamadan => 'El Corán en Ramadán';

  @override
  String get challengeRamadanTask => 'Léelo entero este mes.';

  @override
  String get challengeSteady => 'Poco y constante';

  @override
  String get challengeSteadyTask => 'Un paso en 30 días.';

  @override
  String get challengeFirm => 'Firme otra vez';

  @override
  String get challengeFirmTask => 'Repasa todo lo que lo necesita.';

  @override
  String get challengeMornings => 'Una semana de mañanas';

  @override
  String get challengeMorningsTask => 'Tus adhkar de la mañana en 7 días.';

  @override
  String get challengeLengthHint =>
      'El número de días es una sugerencia. Puedes cambiarlo.';

  @override
  String get stopChallenge => 'Terminar el reto';

  @override
  String challengeProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get challengeOver =>
      'Los días han terminado y lo que hiciste se queda. ¿Sigues?';

  @override
  String get carryOnButton => 'Seguir';

  @override
  String get finishHere => 'Terminar aquí';

  @override
  String challengeComplete(String name) {
    return 'Reto cumplido: $name';
  }

  @override
  String get inviteToChallenge => 'Invita a alguien a este reto';

  @override
  String inviteMessage(String name, String link) {
    return '$name, en Ascend: $link';
  }

  @override
  String get inviteHint => 'El enlace solo lleva el nombre del reto.';

  @override
  String get unknownChallenge =>
      'Este reto no está en tu Ascend. Una actualización puede ayudar.';

  @override
  String get milestones => 'Hitos';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suras de memoria',
      one: 'Primera sura de memoria',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'Juz Amma de memoria';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juz de memoria',
      one: '1 juz de memoria',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'Todo el Corán de memoria';

  @override
  String get milestoneTeacher =>
      'Recítalo ante un maestro que pueda confirmarlo.';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Has leído todo el Corán $count veces',
      one: 'Has leído todo el Corán',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'El primero llega con tu primera sura.';

  @override
  String get hadithLastTwo =>
      'A quien recite las dos últimas aleyas de al-Baqara en una noche, le bastan.';

  @override
  String get hadithLastTwoSource => 'al-Bujari 5009, Muslim 807';

  @override
  String get hadithKahf =>
      'Quien memorice diez aleyas del principio de al-Kahf queda protegido del Dayyal.';

  @override
  String get hadithKahfSource => 'Muslim 809';

  @override
  String get hadithMulk =>
      'Una sura de treinta aleyas del Corán intercedió por un hombre hasta que fue perdonado. Es al-Mulk.';

  @override
  String get hadithMulkSource => 'at-Tirmidhi 2891';

  @override
  String get hadithMonth =>
      'El Profeta ﷺ dijo a Abdullah ibn Amr que recitara el Corán en un mes. Cuando él dijo que podía más, le dijo que en siete días, y no en menos.';

  @override
  String get hadithMonthSource => 'al-Bujari 5054';

  @override
  String get hadithRamadan =>
      'Yibril se reunía con el Profeta ﷺ cada noche de Ramadán y estudiaba con él el Corán.';

  @override
  String get hadithRamadanSource => 'al-Bujari 1902, Muslim 2308';

  @override
  String get challengeLength => 'Duración';

  @override
  String get challengeRamadanLater => 'Se puede empezar en Ramadán.';

  @override
  String get challengeNothingToReview => 'Ahora no hay nada que repasar.';

  @override
  String get editAlarm => 'Editar alarma';

  @override
  String get wakeForFajr => '¿Quieres despertarte para Fajr?';

  @override
  String get wakeForFajrReason =>
      'Una alarma suena hasta que la detienes. Las campanas de la pantalla de inicio solo envían una notificación.';

  @override
  String get wakeForFajrHint => 'Puedes cambiarla después en «Alarmas».';

  @override
  String get countAnywhere => 'Toca en cualquier lugar para contar.';

  @override
  String get done => 'Listo';

  @override
  String get showNames => 'Mostrar nombres';

  @override
  String get showStars => 'Mostrar estrellas';

  @override
  String get on => 'Activado';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adhkar',
      one: '$count dhikr',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'A la hora';

  @override
  String get more => 'Más';

  @override
  String get chooseDays => 'Elegir días';

  @override
  String get wholeMonth => 'Todo el mes';

  @override
  String get firstTenDays => 'Primeros 10 días';

  @override
  String get lastTenDays => 'Últimos 10 días';

  @override
  String firstTenDaysOf(String month) {
    return 'Primeros 10 días de $month';
  }

  @override
  String lastTenDaysOf(String month) {
    return 'Últimos 10 días de $month';
  }

  @override
  String get arrangeHome => 'Organizar inicio';

  @override
  String get arrangeHomeHint =>
      'Mantén pulsada una tarjeta de inicio para moverla a otro lugar.';

  @override
  String hideCard(String name) {
    return 'Ocultar $name';
  }

  @override
  String get halfWidth => 'Media anchura';

  @override
  String get fullWidth => 'Anchura completa';

  @override
  String get hiddenCards => 'Tarjetas ocultas';
}

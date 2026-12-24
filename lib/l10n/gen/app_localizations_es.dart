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
  String get update => 'Actualizar';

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
  String get anchor => 'Según';

  @override
  String get before => 'Antes';

  @override
  String get after => 'Después';

  @override
  String get offset => 'Cuánto tiempo';

  @override
  String get repeat => 'Repetir';

  @override
  String get label => 'Etiqueta';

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
  String get challenge => 'Para descartar';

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
  String get choose => 'Elegir';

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
      'Si está desactivado, Ascend pregunta antes de cambiar tu ubicación.';

  @override
  String get checkMethod =>
      'Has cambiado de país. Revisa el método de cálculo en los ajustes.';

  @override
  String get calculation => 'Método de los horarios';

  @override
  String get method => 'Método';

  @override
  String get madhab => 'Hora de Asr';

  @override
  String get madhabShafi => 'Estándar (shafií, malikí, hanbalí)';

  @override
  String get madhabHanafi => 'Hanafí (más tarde)';

  @override
  String get highLatitude => 'Latitudes altas';

  @override
  String get automatic => 'Automático';

  @override
  String get middleOfNight => 'Mitad de la noche';

  @override
  String get seventhOfNight => 'Un séptimo de la noche';

  @override
  String get twilightAngle => 'Ángulo del crepúsculo';

  @override
  String get useSuggested => 'Restablecer lo sugerido para mi región';

  @override
  String get adjustments => 'Ajustar horarios (minutos)';

  @override
  String get iqama => 'Iqama';

  @override
  String get iqamaHint =>
      'Muestra la hora de la iqama en tu mezquita, contada desde el adhan.';

  @override
  String get off => 'Desactivado';

  @override
  String get display => 'Idioma y pantalla';

  @override
  String get language => 'Idioma';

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
  String get pureBlack => 'Negro puro (OLED)';

  @override
  String get pureBlackHint => 'Apaga píxeles en modo oscuro.';

  @override
  String get dynamicColor => 'Colores del fondo de pantalla';

  @override
  String get dynamicColorHint => 'En Android 12 y posteriores.';

  @override
  String get accentColor => 'Color de acento';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get allowReminders => 'Recordatorios de oración';

  @override
  String get persistentNotification => 'Notificación de cuenta atrás';

  @override
  String get persistentAndroidHint =>
      'Una notificación discreta que permanece con la próxima oración. Si la deslizas, vuelve mientras esto esté activado.';

  @override
  String get persistentIosHint =>
      'El iPhone no permite notificaciones permanentes. Ascend usa una actividad en directo. iOS la termina tras unas 8 horas y vuelve al abrir Ascend. Los widgets siempre están al día.';

  @override
  String get showPersistent => 'Mostrar la cuenta atrás';

  @override
  String get showLiveActivity => 'Mostrar una actividad en directo';

  @override
  String get showAllPrayers => 'Mostrar todas las oraciones al desplegar';

  @override
  String get showOnLockScreen => 'Mostrar en la pantalla de bloqueo';

  @override
  String get reminders => 'Recordatorios';

  @override
  String get defaultForAll => 'Predeterminado para todas las oraciones';

  @override
  String get usesDefault => 'Igual que el predeterminado';

  @override
  String get useDefault => 'Usar el predeterminado';

  @override
  String get enabled => 'Recordarme';

  @override
  String get atTime => 'A la hora de la oración';

  @override
  String get delivery => 'Tipo de aviso';

  @override
  String get deliverySilent => 'Silencioso';

  @override
  String get deliveryStandard => 'Sonido';

  @override
  String get deliveryAdhan => 'Adhan completo';

  @override
  String get adhanPlaceholderHint =>
      'Ascend no incluye una grabación del adhan y reproduce un tono provisional. Añade tu propia grabación en Sonido.';

  @override
  String get quietHours => 'Horas de silencio';

  @override
  String get quietHoursHint =>
      'Los recordatorios llegan, pero sin sonido. Las alarmas siempre suenan.';

  @override
  String get from => 'Desde';

  @override
  String get to => 'Hasta';

  @override
  String get silenceAdhan => 'Silenciar el adhan';

  @override
  String get silenceAdhanHint =>
      'Los avisos de adhan completo llegan en silencio.';

  @override
  String get alarmDefaultsHint =>
      'Se usa para las alarmas nuevas. El volumen se aplica a todas las alarmas en Android.';

  @override
  String get volumeRamp => 'Subir el volumen durante';

  @override
  String get morningEnds => 'La mañana termina en';

  @override
  String get eveningStarts => 'La tarde empieza en';

  @override
  String get eveningEnds => 'La tarde termina en';

  @override
  String reminderAfter(String prayer) {
    return 'Recordarme después de $prayer';
  }

  @override
  String get counter => 'Contador';

  @override
  String get haptics => 'Vibrar al contar';

  @override
  String get dailyReset => 'Empezar de nuevo cada día';

  @override
  String get dailyResetHint =>
      'Las cuentas de la mañana y de la tarde se borran en Fajr.';

  @override
  String get font => 'Fuente';

  @override
  String get keepAwake => 'Mantener la pantalla encendida al leer';

  @override
  String get resumeReading => 'Recordar dónde me quedé';

  @override
  String get resumeReadingHint =>
      'Muestra un botón que vuelve a tu último versículo.';

  @override
  String get hijriCalendar => 'Calendario hiyri';

  @override
  String get maghribRule =>
      'El día hiyri empieza en Maghrib, y entonces cambia la fecha.';

  @override
  String get calendarSystem => 'Calendario';

  @override
  String get ummAlQura => 'Umm al-Qura';

  @override
  String get tabular => 'Calendario fijo';

  @override
  String get dayAdjustment => 'Ajustar por días';

  @override
  String get dayAdjustmentHint =>
      'Úsalo si el mes empezó otro día donde vives.';

  @override
  String get reliability => 'Asegurar que suenen las alarmas';

  @override
  String get reliabilityAndroid =>
      'Los recordatorios y alarmas usan las alarmas exactas de Android y se restauran tras reiniciar. Algunos teléfonos los detienen si no se permite lo siguiente.';

  @override
  String get reliabilityIos =>
      'El iPhone guarda hasta 64 notificaciones pendientes. Ascend las repone al abrirlo y cuando iOS permite actualizar en segundo plano, así que abre la app cada pocos días.';

  @override
  String get permissions => 'Permisos';

  @override
  String get permissionNotifications => 'Notificaciones';

  @override
  String get permissionNotificationsWhy =>
      'Necesario para los recordatorios y la cuenta atrás.';

  @override
  String get permissionExact => 'Alarmas exactas';

  @override
  String get permissionExactWhy =>
      'Permite que los recordatorios lleguen en el minuto exacto.';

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
  String get rescheduleNow => 'Reprogramar todo ahora';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders recordatorios y $alarms alarmas programados';
  }

  @override
  String get diagnostics => 'Próximos avisos programados';

  @override
  String scheduledCount(int count) {
    return '$count registrados en el sistema';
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
  String get notFasting => 'Sin ayuno';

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
      'Activa o desactiva cada tipo de notificación.';

  @override
  String get shownDetails => 'Mostrar';

  @override
  String get showHijriDate => 'Fecha hiyri';

  @override
  String get showCity => 'Ciudad';

  @override
  String get showSunrise => 'Incluir el amanecer en la lista';

  @override
  String get showCountdown => 'Cuenta atrás';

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
  String get askOnHome => 'Preguntar en la pantalla de inicio';

  @override
  String get askOnHomeHint =>
      'Pregunta cada día fuera de tu plan. Los días del plan muestran la cuenta atrás hasta el Magrib sin preguntar.';

  @override
  String get fastingRemindersHint =>
      'Estos recordatorios llegan los días de tu plan. Los del iftar llegan también otros días si respondes que sí. Las horas de silencio también los silencian.';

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
  String get breakFast => 'Es hora de romper el ayuno';

  @override
  String get remindersOff =>
      'Los recordatorios de oración están desactivados, así que estos no llegarán.';

  @override
  String get fastCompleted => 'Ayuno completado';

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
  String get nothingScheduled => 'No hay nada programado.';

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
  String get importFailed => 'Ese archivo no es una copia de Ascend.';

  @override
  String get resetSettings => 'Restablecer ajustes';

  @override
  String get resetHint =>
      'Vuelve a los valores iniciales. Se conservan ubicación, idioma, alarmas y marcadores.';

  @override
  String get about => 'Acerca de';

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
  String get channelReminders => 'Recordatorios de oración';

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
  String get afterPrayer => 'Después de la oración';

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
  String get adhanVolume => 'Volumen del adhan';

  @override
  String get volumeHint =>
      'Una parte del volumen de tu teléfono, que también se aplica.';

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
      'Para menús y traducciones. Los títulos conservan su fuente. Las fuentes sin letras árabes usan la del teléfono para el árabe.';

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
  String get dndTimes => 'Horarios';

  @override
  String get dndStart => 'Empieza tras el adhan';

  @override
  String get dndLength => 'Dura';

  @override
  String get dndFriday => 'La oración del viernes dura';

  @override
  String get dndTimesHint =>
      'Si pusiste una hora de iqama, empieza en la iqama. El viernes empieza en Dhuhr.';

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
  String get pageApp => 'App';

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
  String get continueReading => 'Seguir leyendo';

  @override
  String get highLatitudeHint =>
      'Otro ajuste para latitudes altas puede ayudar.';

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
  String get firstReading => 'Mi lectura';

  @override
  String get readings => 'Lecturas';

  @override
  String get readingsHint =>
      'Solo «Seguir leyendo» guarda tu lugar y cuenta para tu objetivo. Abrir una sura, un marcador o un resultado de búsqueda no cambia nada.';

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
      'Hay algo magnético cerca. Aléjate de metales y altavoces y quita la funda magnética.';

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
      'Cada versículo cuenta una vez al día, tras quedarte un momento en él. Solo tú lo ves.';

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
  String get startStreak => 'Alcanza la meta de hoy para empezar una racha';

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
  String wholeQuran(String count, String total) {
    return 'Todo el Corán: $count de $total versículos';
  }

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
  String get yourReading => 'Tu lectura';

  @override
  String get lastSevenDays => 'Últimos 7 días';

  @override
  String get hijri => 'Hiyri';

  @override
  String get monthTitle => 'Horarios del mes';

  @override
  String get importHint =>
      'Reemplaza tus ajustes, alarmas, marcadores y progreso en este teléfono.';

  @override
  String get prayerTimes => 'Horarios de oración';

  @override
  String get saveAthkar => 'Guardar';

  @override
  String get saved => 'Guardados';

  @override
  String get share => 'Compartir';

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
  String get minutesLeft => 'minutos restantes';

  @override
  String get hoursLeft => 'horas restantes';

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
  String locationWithin(String distance) {
    return 'Ubicación con un margen de $distance';
  }

  @override
  String get locationCityCenter => 'Centro de la ciudad';

  @override
  String get locationByHand => 'Coordenadas introducidas';

  @override
  String get locationFromGps => 'Ubicación por GPS';

  @override
  String get locationUpdateHint => 'Actualízala para ver su precisión.';

  @override
  String get qiblaUnaffected => 'Suficiente: aquí no cambia la Qibla.';

  @override
  String qiblaAffected(String degrees) {
    return 'Aquí puede desviar la Qibla hasta $degrees°.';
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
  String get forbiddenTimesHint =>
      'Se refiere a las oraciones voluntarias. Para la mayoría de los sabios, una oración obligatoria atrasada se reza igualmente. Difieren sobre las oraciones con un motivo, como el saludo a la mezquita. Los minutos de la salida del sol, el mediodía y la puesta son estimaciones.';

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
  String get ok => 'Aceptar';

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
  String get soundFailed => 'No se pudo añadir este archivo de audio.';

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
  String get notSaved => 'No se guardaron tus cambios';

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
  String get colorGray => 'Gris';

  @override
  String searchLimited(String count) {
    return 'Solo se muestran los primeros $count versículos. Añade una palabra para afinar.';
  }

  @override
  String get fastDaysUndone => 'Se quitaron los cambios de días sueltos';

  @override
  String get settingsReset => 'Ajustes restablecidos';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'Намаз';

  @override
  String get navAlarms => 'Будильники';

  @override
  String get navSettings => 'Настройки';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'Фаджр';

  @override
  String get sunrise => 'Восход';

  @override
  String get dhuhr => 'Зухр';

  @override
  String get asr => 'Аср';

  @override
  String get maghrib => 'Магриб';

  @override
  String get isha => 'Иша';

  @override
  String get jumuah => 'Джума';

  @override
  String get midnight => 'Полночь';

  @override
  String get lastThird => 'Последняя треть ночи';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунды',
      many: '$count секунд',
      few: '$count секунды',
      one: '$count секунда',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'Далее:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer через $duration, в $time';
  }

  @override
  String atTimeOf(String name) {
    return '$name: в это время';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$name: за $offset';
  }

  @override
  String afterTime(String offset, String name) {
    return '$name: спустя $offset';
  }

  @override
  String prayerNow(String prayer) {
    return 'Наступило время: $prayer';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year г. х.';
  }

  @override
  String get hijriMonth1 => 'Мухаррам';

  @override
  String get hijriMonth2 => 'Сафар';

  @override
  String get hijriMonth3 => 'Раби аль-авваль';

  @override
  String get hijriMonth4 => 'Раби ас-сани';

  @override
  String get hijriMonth5 => 'Джумада аль-уля';

  @override
  String get hijriMonth6 => 'Джумада аль-ахира';

  @override
  String get hijriMonth7 => 'Раджаб';

  @override
  String get hijriMonth8 => 'Шабан';

  @override
  String get hijriMonth9 => 'Рамадан';

  @override
  String get hijriMonth10 => 'Шавваль';

  @override
  String get hijriMonth11 => 'Зуль-каада';

  @override
  String get hijriMonth12 => 'Зуль-хиджа';

  @override
  String get eventNewYear => 'Исламский Новый год';

  @override
  String get eventAshura => 'День Ашура';

  @override
  String get eventRamadan => 'Начало Рамадана';

  @override
  String get eventArafah => 'День Арафа';

  @override
  String get eventEidFitr => 'Ид аль-Фитр';

  @override
  String get eventEidAdha => 'Ид аль-Адха';

  @override
  String get today => 'Сегодня';

  @override
  String get day => 'День';

  @override
  String get previousDay => 'Предыдущий день';

  @override
  String get nextDay => 'Следующий день';

  @override
  String get previousMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String get monthTable => 'Весь месяц';

  @override
  String get wholeDay => 'Весь день';

  @override
  String get onlyPrayers => 'Только намазы';

  @override
  String get otherTimesHint =>
      'Восход, Духа, полночь и последняя треть ночи на странице всего дня.';

  @override
  String get remindersStay => 'Напоминания о них приходят по-прежнему';

  @override
  String get calendar => 'Календарь';

  @override
  String get chooseLocation => 'Выбрать место';

  @override
  String get locationNeeded => 'Выберите место, чтобы видеть время намаза.';

  @override
  String get timesUnavailable =>
      'Для этого дня здесь нельзя рассчитать время намаза.';

  @override
  String untilTime(String time) {
    return 'До $time';
  }

  @override
  String iqamaAt(String time) {
    return 'Икамат $time';
  }

  @override
  String movedTo(String place) {
    return 'Похоже, вы сейчас здесь: $place.';
  }

  @override
  String get update => 'Использовать это место';

  @override
  String get qibla => 'Кибла';

  @override
  String degreesFromNorth(int degrees) {
    return '$degrees° от севера';
  }

  @override
  String get noCompass =>
      'В этом телефоне нет компаса. Используйте угол от севера.';

  @override
  String get facingQibla => 'Вы стоите лицом к кибле.';

  @override
  String get compassHint =>
      'Держите телефон горизонтально, подальше от металла и магнитов.';

  @override
  String get newAlarm => 'Новый будильник';

  @override
  String get noAlarms =>
      'Поставьте будильник относительно намаза, например за 30 минут до фаджра. Он сдвигается каждый день вместе со временем намаза.';

  @override
  String get alarmDeleted => 'Будильник удалён';

  @override
  String get undo => 'Отменить';

  @override
  String get once => 'Один раз';

  @override
  String get everyDay => 'Каждый день';

  @override
  String nextRings(String date, String time) {
    return 'Следующие сигналы: $date, $time';
  }

  @override
  String get noNextRing => 'Выберите место, чтобы увидеть, когда он прозвонит.';

  @override
  String get anchor => 'Когда';

  @override
  String get before => 'До';

  @override
  String get after => 'После';

  @override
  String get offset => 'На сколько';

  @override
  String get repeat => 'Повтор';

  @override
  String get label => 'Название';

  @override
  String get vibrate => 'Вибрация';

  @override
  String get snooze => 'Отложить';

  @override
  String get dismiss => 'Выключить';

  @override
  String get stop => 'Стоп';

  @override
  String get snoozeLength => 'Отложить на';

  @override
  String get snoozeLimit => 'Сколько раз отложить';

  @override
  String get challenge => 'Испытание';

  @override
  String get challengeNone => 'Нажать кнопку';

  @override
  String get challengeShake => 'Потрясти телефон';

  @override
  String get challengeMath => 'Решить пример';

  @override
  String get challengeAndroidOnly =>
      'Будильники iPhone всегда показывают системную кнопку «Стоп», поэтому это работает только на Android.';

  @override
  String get shakeToDismiss => 'Потрясите телефон, чтобы выключить';

  @override
  String get solveToDismiss => 'Решите пример, чтобы выключить';

  @override
  String get missedAlarm => 'Пропущенный будильник';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get choose => 'Использовать этот звук';

  @override
  String get sound => 'Звук';

  @override
  String get soundChime => 'Колокольчик';

  @override
  String get soundSoft => 'Мягкий';

  @override
  String get soundDawn => 'Рассвет';

  @override
  String get pickAudio => 'Добавить аудио с устройства';

  @override
  String get iosSoundLimit =>
      'iPhone воспроизводит звуки уведомлений не длиннее 30 секунд.';

  @override
  String increase(String label) {
    return 'Увеличить: $label';
  }

  @override
  String decrease(String label) {
    return 'Уменьшить: $label';
  }

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get textSize => 'Размер текста';

  @override
  String get progress => 'Прогресс';

  @override
  String get searchSettings => 'Поиск в настройках';

  @override
  String get location => 'Место';

  @override
  String get useGps => 'Использовать моё местоположение';

  @override
  String get locating => 'Определяем местоположение…';

  @override
  String get searchCity => 'Поиск города';

  @override
  String get coordinates => 'Координаты';

  @override
  String get enterCoordinates => 'Ввести координаты';

  @override
  String get useCoordinates => 'Использовать эти координаты';

  @override
  String get latitude => 'Широта';

  @override
  String get longitude => 'Долгота';

  @override
  String get timeZone => 'Часовой пояс';

  @override
  String get invalidCoordinates =>
      'Широта должна быть от −90 до 90, долгота от −180 до 180.';

  @override
  String get locationDenied =>
      'У Ascend нет доступа к местоположению. Найдите свой город или разрешите доступ в настройках.';

  @override
  String get locationOff =>
      'Геолокация на телефоне выключена. Включите её или найдите свой город.';

  @override
  String get locationFailed =>
      'Не удалось определить местоположение. Попробуйте на улице или найдите свой город.';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get autoUpdateLocation => 'Обновлять в поездках';

  @override
  String get autoUpdateLocationHint =>
      'Когда вы открываете Ascend в другом месте, он сначала спрашивает.';

  @override
  String get checkMethod =>
      'Вы в другой стране. Проверьте метод расчёта в настройках.';

  @override
  String get calculation => 'Метод расчёта намаза';

  @override
  String get method => 'Метод';

  @override
  String get ownAngles => 'Свои углы';

  @override
  String get ownAnglesHint =>
      'Насколько солнце ниже горизонта. Свои углы вам может назвать ваша мечеть.';

  @override
  String get fajrAngle => 'Угол Фаджра';

  @override
  String get ishaAngle => 'Угол Иша';

  @override
  String get madhab => 'Время асра';

  @override
  String get madhabShafi =>
      'Стандартное (шафиитский, маликитский, ханбалитский)';

  @override
  String get madhabHanafi => 'Ханафитское (позже)';

  @override
  String get highLatitude => 'Фаджр и иша в короткие ночи';

  @override
  String get automatic => 'Автоматически (рекомендуется)';

  @override
  String get middleOfNight => 'До середины ночи';

  @override
  String get seventhOfNight => 'В первой и последней седьмой части ночи';

  @override
  String get twilightAngle => 'По углу метода';

  @override
  String get useSuggested => 'Использовать обычный метод моей страны';

  @override
  String get adjustments => 'Поправка времени (минуты)';

  @override
  String get iqama => 'Икамат';

  @override
  String get iqamaHint =>
      'Показывает икамат вашей мечети под каждым намазом на главной, считая от азана. Не напоминает.';

  @override
  String sermonAt(String time) {
    return 'Хутба $time';
  }

  @override
  String get hasJumuah => 'Джума по пятницам';

  @override
  String get hasJumuahHint =>
      'По пятницам вместо зухра стоит джума со своими напоминаниями. Выключите, если читаете зухр дома.';

  @override
  String get sermonFixed => 'Хутба в постоянное время';

  @override
  String get dhuhrFixed => 'Икамат зухра в постоянное время';

  @override
  String get fixedTime => 'Постоянное время';

  @override
  String get fixedTimeHint =>
      'Напоминания до и после считаются от него. Напоминание ко времени намаза по-прежнему приходит с началом зухра.';

  @override
  String get dhuhrFixedHint =>
      'Не действует в дни, когда зухр начинается позже.';

  @override
  String get off => 'Выкл.';

  @override
  String get display => 'Язык и отображение';

  @override
  String get language => 'Язык';

  @override
  String get clockFormat => 'Формат времени';

  @override
  String get use12Hour => '12-часовой формат (AM/PM)';

  @override
  String get use24Hour => '24-часовой формат';

  @override
  String get arabicDigits => 'Арабо-индийские цифры';

  @override
  String get firstWeekday => 'Первый день недели';

  @override
  String get appearance => 'Оформление';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Как в телефоне';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get pureBlack => 'Чистый чёрный';

  @override
  String get pureBlackHint =>
      'Для тёмной темы. Может экономить заряд на экранах OLED.';

  @override
  String get dynamicColor => 'Цвета обоев';

  @override
  String get dynamicColorHint =>
      'Берёт цвета ваших обоев вместо акцентного цвета ниже.';

  @override
  String get accentColor => 'Акцентный цвет';

  @override
  String get notifications => 'Уведомления';

  @override
  String get allowReminders => 'Напоминания';

  @override
  String get persistentNotification => 'Уведомление с отсчётом';

  @override
  String get persistentAndroidHint =>
      'Тихое уведомление со следующим намазом, которое остаётся на месте. Если смахнуть его, оно вернётся, пока это включено.';

  @override
  String get persistentIosHint =>
      'iPhone не допускает постоянных уведомлений. Ascend использует «Эфир активности». iOS завершает его примерно через 8 часов, он вернётся при открытии Ascend. Виджеты всегда актуальны.';

  @override
  String get showPersistent => 'Показывать следующий намаз';

  @override
  String get showLiveActivity => 'Показывать «Эфир активности»';

  @override
  String get showAllPrayers => 'Все намазы в развёрнутом виде';

  @override
  String get showOnLockScreen => 'Показывать на экране блокировки';

  @override
  String get reminders => 'Напоминания';

  @override
  String get defaultForAll => 'Все намазы';

  @override
  String usesRuleOf(String name) {
    return 'Как «$name»';
  }

  @override
  String useRuleOf(String name) {
    return 'Использовать настройки «$name»';
  }

  @override
  String get enabled => 'Напоминать';

  @override
  String get atTime => 'Во время намаза';

  @override
  String get delivery => 'Как оповещает';

  @override
  String get deliverySilent => 'Без звука';

  @override
  String get deliveryStandard => 'Со звуком';

  @override
  String get deliveryAdhan => 'Полный азан';

  @override
  String get adhanPlaceholderHint =>
      'Выберите свою запись в разделе «Звук». До этого звучит короткий сигнал.';

  @override
  String get quietHours => 'Тихие часы';

  @override
  String get quietHoursHint =>
      'В эти часы напоминания приходят без звука и вибрации, в том числе о фаджре, если он попадает в них. Будильники звонят.';

  @override
  String get from => 'С';

  @override
  String get to => 'До';

  @override
  String get silenceAdhan => 'Без звука азана';

  @override
  String get silenceAdhanHint =>
      'Ваша запись не звучит. Напоминание приходит без звука.';

  @override
  String get alarmDefaultsHint => 'Новые будильники начинают с этих настроек.';

  @override
  String get volumeRamp => 'Начинать тихо';

  @override
  String get font => 'Шрифт';

  @override
  String get addFont => 'Добавить шрифт';

  @override
  String get addFontHint => 'Файл TTF или OTF с этого телефона.';

  @override
  String get fontFailed =>
      'Не удалось добавить этот шрифт. Выберите файл TTF или OTF.';

  @override
  String get deleteFontHint =>
      'Он будет удалён из Ascend. Исходный файл останется.';

  @override
  String get hijriCalendar => 'Календарь хиджры';

  @override
  String get maghribRule =>
      'День по хиджре начинается на магриб, тогда и меняется дата.';

  @override
  String get calendarSystem => 'Календарь';

  @override
  String get ummAlQura => 'Умм аль-Кура (Саудовская Аравия)';

  @override
  String get tabular => 'Постоянная схема';

  @override
  String get dayAdjustment => 'Поправка в днях';

  @override
  String get dayAdjustmentHint =>
      'Если у вас месяц начался в другой день. Рамадан, Белые дни и будильники по хиджре тоже сдвигаются.';

  @override
  String get reliability => 'Чтобы будильники звонили';

  @override
  String get reliabilityAndroid =>
      'Некоторые телефоны задерживают напоминания и будильники ради экономии заряда. Разрешите здесь всё, чтобы они приходили вовремя.';

  @override
  String get reliabilityIos =>
      'iPhone хранит до 64 будущих уведомлений. Ascend пополняет их при открытии и когда iOS разрешает обновление в фоне, поэтому открывайте приложение раз в несколько дней.';

  @override
  String get permissions => 'Разрешения';

  @override
  String get permissionNotifications => 'Уведомления';

  @override
  String get permissionNotificationsWhy =>
      'Без этого не появятся ни напоминания, ни отсчёт, ни экран будильника.';

  @override
  String get permissionExact => 'Точные будильники';

  @override
  String get permissionExactWhy =>
      'Без этого напоминания и будильники могут опаздывать.';

  @override
  String get permissionFullScreen => 'Будильники на весь экран';

  @override
  String get permissionFullScreenWhy =>
      'Показывает будильник поверх экрана блокировки.';

  @override
  String get permissionSystemAlarms => 'Системные будильники';

  @override
  String get permissionSystemAlarmsWhy =>
      'На iOS 26 и новее будильники звонят даже в беззвучном режиме. Более старые версии присылают повторные оповещения.';

  @override
  String get battery => 'Батарея без ограничений';

  @override
  String get batteryWhy =>
      'Не даёт телефону задерживать напоминания ради экономии заряда.';

  @override
  String get backgroundRefresh => 'Фоновое обновление';

  @override
  String get backgroundRefreshWhy =>
      'Позволяет iOS пополнять будущие напоминания.';

  @override
  String makerSettings(String maker) {
    return 'Фоновые настройки $maker';
  }

  @override
  String get makerSettingsWhy =>
      'Телефон может останавливать приложения в фоне. Разрешите Ascend запускаться самостоятельно.';

  @override
  String get allow => 'Разрешить';

  @override
  String get allowed => 'Разрешено';

  @override
  String get open => 'Открыть';

  @override
  String get rescheduleNow => 'Поставить всё заново';

  @override
  String rescheduled(int reminders, int alarms) {
    return 'Поставлено напоминаний: $reminders, будильников: $alarms';
  }

  @override
  String get diagnostics => 'Ближайшие';

  @override
  String scheduledCount(int count) {
    return 'Поставлено на этом телефоне: $count';
  }

  @override
  String get fasting => 'Пост';

  @override
  String get northShort => 'С';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get notificationTextHint =>
      'Текст уведомлений следует размеру шрифта в настройках экрана телефона.';

  @override
  String get notificationIcon => 'Значок уведомления';

  @override
  String get iconMoon => 'Луна этой ночью';

  @override
  String get iconPrayer => 'Следующий намаз';

  @override
  String get iconSymbol => 'Символ Ascend';

  @override
  String get appIcon => 'Значок приложения';

  @override
  String get iconGraphite => 'Графит';

  @override
  String get iconCobalt => 'Кобальт';

  @override
  String get iconNavy => 'Тёмно-синий';

  @override
  String get iconWhite => 'Белый';

  @override
  String get iconBlack => 'Чёрный';

  @override
  String get iconEmerald => 'Изумрудный';

  @override
  String get iconDome => 'Купол';

  @override
  String get iconCrescent => 'Полумесяц';

  @override
  String get iconGateway => 'Арка';

  @override
  String get iconStar => 'Звезда';

  @override
  String get appIconHint =>
      'Новый значок появится вскоре после выхода из приложения.';

  @override
  String get notificationColor => 'Цвет уведомления';

  @override
  String get showMoon => 'Луна рядом с датой';

  @override
  String get reminderLook => 'Что показывать в напоминаниях';

  @override
  String get reminderCountdownHint =>
      'В заблаговременных напоминаниях — время до намаза.';

  @override
  String get popUp => 'Показывать поверх экрана';

  @override
  String get popUpHint =>
      'Если выключено, напоминания сразу уходят в шторку. Полный азан и будильники появляются всегда, чтобы их можно было остановить.';

  @override
  String get removeAfter => 'Убирать через';

  @override
  String get keepUntilDismissed => 'Пока не закрыто';

  @override
  String get colorAmber => 'Янтарный';

  @override
  String get colorNeutral => 'Нейтральный';

  @override
  String get tryNotification => 'Проверить уведомление';

  @override
  String get notificationsBlocked =>
      'Уведомления для Ascend выключены. Включите их в настройках телефона.';

  @override
  String get phoneNotificationSettings => 'Настройки уведомлений телефона';

  @override
  String get phoneNotificationSettingsHint =>
      'Телефон тоже может отключить звук или скрыть отдельные виды уведомлений.';

  @override
  String get shownDetails => 'Что показывают виджеты';

  @override
  String get showHijriDate => 'Дата по хиджре';

  @override
  String get showCity => 'Город';

  @override
  String get showSunrise => 'Восход в списке';

  @override
  String get showCountdown => 'Оставшееся время';

  @override
  String get showPrayerList => 'Время всех намазов';

  @override
  String get showPrayerListHint => 'Нужен широкий виджет, около 4 столбцов.';

  @override
  String get homeWidget => 'Виджет главного экрана';

  @override
  String get addWidget => 'Добавить на главный экран';

  @override
  String get addWidgetFailed =>
      'Ваш главный экран не позволяет добавить виджет отсюда. Нажмите на него и удерживайте, затем выберите «Виджеты».';

  @override
  String get background => 'Фон';

  @override
  String get opacity => 'Непрозрачность фона';

  @override
  String get fastWhiteDays => 'Белые дни';

  @override
  String dayEndsIn(String time) {
    return 'До конца дня $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'До конца ночи $time';
  }

  @override
  String get dayAndNight => 'День и ночь';

  @override
  String get remindersOff =>
      'Напоминания выключены в настройках уведомлений, поэтому эти не придут.';

  @override
  String get nextHolidays => 'Ближайшие праздники';

  @override
  String get holidaysHint =>
      'Даты рассчитаны. Местное наблюдение луны может сдвинуть их на день-два.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Через $days дня',
      many: 'Через $days дней',
      few: 'Через $days дня',
      one: 'Через $days день',
      zero: 'Сегодня',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'Отсчёт переходит к следующему намазу';

  @override
  String get nothingScheduled => 'Ничего не поставлено.';

  @override
  String get data => 'Ваши данные';

  @override
  String get exportSettings => 'Создать копию';

  @override
  String get exportHint =>
      'Сохраняет всё ваше в один файл: настройки, место, будильники, добавленные звуки и шрифты и значок приложения.';

  @override
  String get exported => 'Копия сохранена';

  @override
  String get importSettings => 'Восстановить из копии';

  @override
  String get imported => 'Данные восстановлены';

  @override
  String get importFailed =>
      'Этот файл нельзя восстановить. Выберите файл, созданный через «Создать копию». Если он из более новой версии Ascend, сначала обновите приложение.';

  @override
  String get resetSettings => 'Сбросить настройки';

  @override
  String get resetHint =>
      'Стирает поправки времени, напоминания и все остальные настройки. Место, язык и будильники остаются.';

  @override
  String get about => 'О приложении';

  @override
  String get support => 'Поддержать разработку';

  @override
  String get supportHint => 'Добровольный взнос · откроется patreon.com';

  @override
  String get supportMission =>
      'Ascend бесплатен для всех, без рекламы и без учётной записи. Если он вам помогает, вы можете поддержать его разработку.';

  @override
  String get supportFree =>
      'Все функции бесплатны. Взнос доброволен и ничего не открывает в приложении.';

  @override
  String get openPatreon => 'Открыть Patreon';

  @override
  String get supportThanks => 'Рады, что сегодня это помогло';

  @override
  String get supportAsk =>
      'Ascend бесплатен для всех. Если хотите, вы можете помочь ему таким и остаться.';

  @override
  String get maybeLater => 'Может быть, позже';

  @override
  String get supportLater =>
      'Мы больше не спросим. Это всегда можно найти в настройках.';

  @override
  String get version => 'Версия';

  @override
  String get licenses => 'Лицензии';

  @override
  String get credits => 'Благодарности';

  @override
  String get offlinePromise =>
      'Ascend работает только на вашем телефоне и никогда не подключается к интернету.';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get privacyPolicyHint => 'На английском · откроется в браузере';

  @override
  String get welcome => 'Добро пожаловать в Ascend';

  @override
  String get whereAreYou => 'Где вы?';

  @override
  String get locationReason =>
      'Время намаза зависит от места. Данные о нём остаются на этом телефоне.';

  @override
  String get howCalculated => 'Как рассчитывать время?';

  @override
  String get methodReason =>
      'Это обычный метод в вашем регионе. Сверьтесь со своей мечетью и измените при необходимости.';

  @override
  String get stayOnTime => 'Всё вовремя';

  @override
  String get permissionsReason =>
      'Разрешите это, чтобы напоминания и будильники не опаздывали. Позже можно изменить в настройках.';

  @override
  String get back => 'Назад';

  @override
  String get start => 'Начать';

  @override
  String get channelReminders => 'Напоминания';

  @override
  String get channelSilent => 'Напоминания без звука';

  @override
  String get channelAdhan => 'Полный азан';

  @override
  String get repeatWeekly => 'Еженедельно';

  @override
  String get repeatInterval => 'Раз в несколько дней';

  @override
  String get repeatMonthly => 'Ежемесячно';

  @override
  String get repeatDates => 'Выбранные даты';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Раз в $count недели',
      many: 'Раз в $count недель',
      few: 'Раз в $count недели',
      one: 'Раз в $count неделю',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Раз в $count дня',
      many: 'Раз в $count дней',
      few: 'Раз в $count дня',
      one: 'Раз в $count день',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'Как часто';

  @override
  String get startingOn => 'Начиная с';

  @override
  String monthlyOn(String days) {
    return 'Каждый месяц: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'Каждый месяц хиджры: $days';
  }

  @override
  String get hijriMonths => 'Месяцы хиджры';

  @override
  String get monthDayHint => 'Месяцы без выбранного дня пропускаются.';

  @override
  String get addDate => 'Добавить дату';

  @override
  String get removeDate => 'Удалить эту дату';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count даты',
      many: '$count дат',
      few: '$count даты',
      one: '$count дата',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'Своё время для каждого дня';

  @override
  String get noUpcoming => 'Нет ближайших дней. Выберите хотя бы один.';

  @override
  String get clockTime => 'Точное время';

  @override
  String get ringAt => 'Звонит в';

  @override
  String get duha => 'Духа';

  @override
  String get fajrEnded => 'Время фаджра закончилось';

  @override
  String get otherTimes => 'Другое время';

  @override
  String get duhaHint =>
      'Духа начинается примерно через 15 минут после восхода и заканчивается примерно за 10 минут до того, как солнце пройдёт высшую точку.';

  @override
  String get monochrome => 'Монохромный';

  @override
  String get goal => 'Моя цель';

  @override
  String get moon => 'Луна';

  @override
  String get moonNew => 'Новолуние';

  @override
  String get moonWaxingCrescent => 'Растущий серп';

  @override
  String get moonFirstQuarter => 'Первая четверть';

  @override
  String get moonWaxingGibbous => 'Растущая луна';

  @override
  String get moonFull => 'Полнолуние';

  @override
  String get moonWaningGibbous => 'Убывающая луна';

  @override
  String get moonLastQuarter => 'Последняя четверть';

  @override
  String get moonWaningCrescent => 'Убывающий серп';

  @override
  String moonLit(String percent) {
    return 'Освещено $percent';
  }

  @override
  String get nextPhases => 'Следующие фазы';

  @override
  String get moonHint =>
      'Рассчитано для вашего часового пояса. Месяц хиджры начинается с нового серпа, через день или позже после новолуния, поэтому даты немного отличаются.';

  @override
  String resetToDefault(String label) {
    return 'Сбросить: $label';
  }

  @override
  String get animationSpeed => 'Скорость анимации';

  @override
  String get alarmVolume => 'Громкость будильника';

  @override
  String get adhanVolume => 'Громкость ваших звуков';

  @override
  String get volumeHint => '100 % — громкость будильника в телефоне.';

  @override
  String get listen => 'Прослушать';

  @override
  String get custom => 'Своё значение';

  @override
  String numberRange(String min, String max) {
    return 'От $min до $max';
  }

  @override
  String get defaultLabel => 'По умолчанию';

  @override
  String get minutesUnit => 'мин';

  @override
  String get deliveryVibrate => 'Только вибрация';

  @override
  String get vibration => 'Вибрация';

  @override
  String get vibrationBrief => 'Короткая';

  @override
  String get vibrationNormal => 'Обычная';

  @override
  String get vibrationLong => 'Длинная';

  @override
  String get vibrationPulsing => 'Прерывистая';

  @override
  String get dnd => 'Тишина во время намаза';

  @override
  String get dndSwitch => 'Отключать звук телефона на время намаза';

  @override
  String get dndHint =>
      'Включает «Не беспокоить» на каждый намаз и затем выключает. Если вы включили режим сами, он останется.';

  @override
  String get dndPrayers => 'Намазы';

  @override
  String get dndStart => 'Начинается после азана';

  @override
  String get dndLength => 'Длится';

  @override
  String dndFromAdhan(String length) {
    return 'С азана, $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return 'Через $minutes после азана, $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'С икамата, $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'С хутбы, $length';
  }

  @override
  String get dndTarawih => 'Иша с таравихом длится';

  @override
  String get dndTarawihHint => 'Только в Рамадан. Выключено: как в другие дни.';

  @override
  String get dndTimesHint =>
      'Если задано время икамата, начинается с него. Нажмите на намаз, чтобы задать ему своё время.';

  @override
  String get dndAllows => 'Что будет слышно';

  @override
  String get dndPriority => 'Что разрешает телефон';

  @override
  String get dndAlarmsOnly => 'Только будильники';

  @override
  String get dndAllowsHint =>
      'Выберите людей и приложения в настройках «Не беспокоить». Напоминания Ascend в это время без звука.';

  @override
  String get permissionDnd => 'Доступ к «Не беспокоить»';

  @override
  String get permissionDndWhy =>
      'Позволяет Ascend включать и выключать этот режим.';

  @override
  String get dndTurnsOn => '«Не беспокоить» включается';

  @override
  String get dndTurnsOff => '«Не беспокоить» выключается';

  @override
  String get page => 'Страница';

  @override
  String get highLatitudeHint =>
      'Может помочь другой вариант для коротких ночей.';

  @override
  String get openCalculation => 'Открыть метод расчёта';

  @override
  String hoursShort(int count) {
    return '$count ч';
  }

  @override
  String minutesShort(int count) {
    return '$count мин';
  }

  @override
  String secondsShort(int count) {
    return '$count с';
  }

  @override
  String get readings => 'Чтения';

  @override
  String get continueLabel => 'Далее';

  @override
  String get accuracyHigh => 'Высокая точность';

  @override
  String get accuracyMedium => 'Средняя точность';

  @override
  String get accuracyLow => 'Низкая точность';

  @override
  String get accuracyUnknown => 'Телефон не сообщает точность';

  @override
  String accuracyWithin(String degrees) {
    return 'Точность около $degrees°';
  }

  @override
  String get calibrateHint =>
      'Несколько раз проведите телефоном «восьмёрку», пока точность не улучшится.';

  @override
  String get magnetNearby =>
      'Возможно, рядом что-то магнитное. Отойдите от металла и динамиков, снимите магнитный чехол. Затем проведите телефоном «восьмёрку».';

  @override
  String get compassUnreliable => 'Пока не полагайтесь на компас.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'До сигнала: $duration';
  }

  @override
  String get vibrateOnlyHint =>
      'Напоминания вибрируют вместо звука или азана. Будильники по-прежнему звонят.';

  @override
  String get toYourRight => 'направо';

  @override
  String get toYourLeft => 'налево';

  @override
  String get backToTop => 'Наверх';

  @override
  String get gregorian => 'Григорианский';

  @override
  String get hijri => 'Хиджра';

  @override
  String get monthTitle => 'Время на месяц';

  @override
  String get downloadTimes => 'Скачать время намаза';

  @override
  String get ownPeriod => 'Другой период';

  @override
  String get filePdf => 'PDF для печати';

  @override
  String get fileCalendar => 'Календарь';

  @override
  String get fileCalendarHint =>
      'Добавляет каждый намаз в ваш календарь. Записи не изменятся, если сменить здесь место или метод.';

  @override
  String get importHint => 'Заменит настройки и будильники на этом телефоне.';

  @override
  String get prayerTimes => 'Время намаза';

  @override
  String get saved => 'Сохранённые';

  @override
  String get share => 'Поделиться';

  @override
  String get textColor => 'Цвет текста';

  @override
  String get fileFailed =>
      'Не получилось. Возможно, память телефона заполнена.';

  @override
  String get gradeSahih => 'Сахих (достоверный)';

  @override
  String get gradeHasan => 'Хасан (хороший)';

  @override
  String get openSource => 'Открыть источник в браузере';

  @override
  String get noBrowser =>
      'На этом телефоне нет приложения, которое откроет ссылку.';

  @override
  String get suggestions => 'Предложения';

  @override
  String untilNext(String prayer) {
    return 'до: $prayer';
  }

  @override
  String inTime(String time) {
    return 'через $time';
  }

  @override
  String beginsAt(String time) {
    return 'Начало в $time';
  }

  @override
  String get widgetNextHint => 'Следующий намаз, его время и сколько осталось.';

  @override
  String get widgetDay => 'Намазы сегодня';

  @override
  String get widgetDayHint => 'Время пяти намазов, следующий выделен.';

  @override
  String get timesNeedUpdate => 'Время нужно обновить';

  @override
  String get tapToOpen => 'Нажмите, чтобы открыть Ascend';

  @override
  String get chooseCity => 'Выберите свой город';

  @override
  String get deleteAlarm => 'Удалить будильник';

  @override
  String get sortAlarms => 'Сортировка будильников';

  @override
  String get sortNextRing => 'Ближайший звонок';

  @override
  String get sortTimeOfDay => 'Время суток';

  @override
  String get sortName => 'Название';

  @override
  String get sortAdded => 'Дата добавления';

  @override
  String get soonestFirst => 'Сначала ближайшие';

  @override
  String get latestFirst => 'Сначала поздние';

  @override
  String get earliestFirst => 'Сначала ранние';

  @override
  String get nameUp => 'От А до Я';

  @override
  String get nameDown => 'От Я до А';

  @override
  String get oldestFirst => 'Сначала старые';

  @override
  String get newestFirst => 'Сначала новые';

  @override
  String get testAlarm => 'Проверка будильника';

  @override
  String get testAlarmHint =>
      'Звонит один раз, точно как ваши будильники, со звуком и настройками выше. Ваши будильники не меняются. Заблокируйте телефон, чтобы увидеть экран блокировки.';

  @override
  String get testDelay => 'Прозвонит через';

  @override
  String get startTest => 'Начать проверку';

  @override
  String get cancelTest => 'Отменить проверку';

  @override
  String get alarmProblems => 'Что может помешать будильнику';

  @override
  String get noAlarmProblems =>
      'Ничего, что помешало бы будильнику, не найдено.';

  @override
  String get alarmVolumeLow => 'Громкость будильника на минимуме';

  @override
  String get alarmVolumeLowWhy =>
      'Вы можете не услышать будильник. Прибавьте её в настройках звука телефона.';

  @override
  String get alarmsSilenced => 'Режим «Не беспокоить» блокирует будильники';

  @override
  String get alarmsSilencedWhy =>
      'Пока он включён так, будильники молчат. Разрешите их в его настройках.';

  @override
  String get alarmScreenBlocked => 'Уведомления будильника ограничены';

  @override
  String get alarmScreenBlockedWhy =>
      'Звонящий будильник может не появиться поверх экрана блокировки.';

  @override
  String get compassName => 'Компас';

  @override
  String metersShort(String number) {
    return '$number м';
  }

  @override
  String kilometersShort(String number) {
    return '$number км';
  }

  @override
  String get qiblaTooClose =>
      'Слишком близко к Каабе, чтобы определить направление.';

  @override
  String get repeatYearly => 'Ежегодно';

  @override
  String get fastWhiteDaysHint => '13, 14 и 15 числа месяца хиджры';

  @override
  String get fastShawwal => 'Шесть дней Шавваля';

  @override
  String get fastShawwalHint =>
      'Любые шесть дней месяца после праздника. Отмечены первые.';

  @override
  String get fastAshura => 'Ашура и день до неё';

  @override
  String get noFastingDay => 'В этот день не постятся';

  @override
  String get fastArafahHint => 'Для тех, кто не совершает хадж';

  @override
  String get sunset => 'Закат';

  @override
  String get sunHighest => 'Солнце в зените';

  @override
  String get afterFajrPrayer => 'После молитвы Фаджр';

  @override
  String get afterAsrPrayer => 'После молитвы Аср';

  @override
  String get forbiddenTimes => 'Запретное время для молитвы';

  @override
  String noVoluntaryUntil(String time) {
    return 'Без добровольных молитв до $time';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return 'После $prayer: без добровольных молитв до $time';
  }

  @override
  String get forbiddenTimesHint =>
      'Это касается добровольных молитв. По мнению большинства учёных, опоздавшую обязательную молитву совершают и тогда. О молитвах с причиной, например приветствии мечети, мнения расходятся.';

  @override
  String get forbiddenMinutesHint =>
      'Минуты на восходе, в полдень и на закате приблизительны.';

  @override
  String get whichPrayersAllowed => 'Какие молитвы разрешены?';

  @override
  String get isAllowed => 'Разрешена';

  @override
  String get isNotAllowed => 'Не разрешена';

  @override
  String get notAtThreeTimes => 'Не на восходе, в зените и на закате';

  @override
  String get allFourSchools => 'Все четыре мазхаба';

  @override
  String get schoolsButHanafi =>
      'Маликитский, шафиитский и ханбалитский мазхабы';

  @override
  String get schoolHanafi => 'Ханафитский мазхаб';

  @override
  String get schoolsButShafii =>
      'Ханафитский, маликитский и ханбалитский мазхабы';

  @override
  String get shafiiAndOthers =>
      'Шафиитский мазхаб, а также Ибн Таймия, Ибн аль-Кайим, Ибн Баз и Ибн Усаймин';

  @override
  String get todaysAsr => 'Сегодняшний Аср, даже на закате';

  @override
  String get todaysAsrNote =>
      'Кто успел совершить один ракат до заката, тот успел на Аср. Не откладывайте его до этого времени.';

  @override
  String get funeralAfterFajrAsr => 'Погребальная молитва после Фаджра и Асра';

  @override
  String get funeralNote =>
      'На восходе, в зените и на закате мазхабы расходятся.';

  @override
  String get missedPrayer => 'Пропущенная обязательная молитва';

  @override
  String get missedPrayerNote =>
      'Кто забыл молитву, совершает её, когда вспомнит.';

  @override
  String get prayerWithReason => 'Добровольная молитва по причине';

  @override
  String get prayerWithReasonNote =>
      'Например, два раката при входе в мечеть или молитва при затмении.';

  @override
  String get otherVoluntary => 'Любая другая добровольная молитва';

  @override
  String get otherVoluntaryNote => 'Совершайте её до или после этого времени.';

  @override
  String get forbiddenExceptions => 'Исключения';

  @override
  String get middayMaliki =>
      'В маликитском мазхабе полдень не запретное время, в шафиитском — не по пятницам.';

  @override
  String get meccaExceptions =>
      'В Мекке шафиитский мазхаб разрешает молитву в любое время. Ханбалитский разрешает два раката после обхода Каабы.';

  @override
  String get whyForbidden => 'Почему это время?';

  @override
  String get whyForbiddenText =>
      'Когда солнце восходит и заходит, те, кто ему поклоняется, падают перед ним ниц. В полдень разжигают Ад. Так объяснил Пророк ﷺ.';

  @override
  String get forbiddenSummaryNote =>
      'Краткое изложение Кувейтской энциклопедии фикха (том 7) и энциклопедии фикха dorar.net. Учёные эту страницу не проверяли. Следуйте своему мазхабу или спросите знающего.';

  @override
  String exportedWithout(String names) {
    return 'Копия сохранена. Слишком большие и не вошли: $names';
  }

  @override
  String get month => 'Месяц';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint =>
      'Годы, когда в этом месяце нет такого дня, пропускаются.';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get settingsLostTitle => 'Некоторые настройки были повреждены';

  @override
  String get settingsLostBody =>
      'Их не удалось прочитать, и они сброшены на значения по умолчанию. Будильники не затронуты. Проверьте город и напоминания.';

  @override
  String get damagedAlarms =>
      'Некоторые сохранённые будильники повреждены и не прозвонят. Удалите их и создайте заново.';

  @override
  String get deleteDamagedAlarms => 'Удалить повреждённые будильники';

  @override
  String get alarmsNotLoaded =>
      'Не удалось загрузить будильники. Закройте Ascend и откройте снова.';

  @override
  String get planFailed => 'Не удалось обновить напоминания и будильники';

  @override
  String get planFailedHint =>
      'Уже заданные всё равно прозвонят. Нажмите, чтобы повторить.';

  @override
  String get errorLog => 'Поделиться журналом ошибок';

  @override
  String get errorLogHint =>
      'Помогает найти причину сбоя. Остаётся на этом телефоне, пока вы им не поделитесь.';

  @override
  String get startFailed => 'Не удалось запустить Ascend';

  @override
  String get startFailedHint =>
      'Ничего не удалено. Повторите попытку или перезагрузите телефон.';

  @override
  String get exportFailed => 'Не удалось сохранить резервную копию.';

  @override
  String get soundFailed =>
      'Не удалось добавить этот файл. Попробуйте другой аудиофайл.';

  @override
  String deleteSound(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'Напоминания и будильники с этим звуком будут играть «$sound».';
  }

  @override
  String get deleteLabel => 'Удалить';

  @override
  String get remindersAreOff => 'Напоминания выключены';

  @override
  String get turnOn => 'Включить';

  @override
  String get bellOneDay =>
      'Только на этот день. Потом снова действуют ваши настройки.';

  @override
  String get restore => 'Восстановить';

  @override
  String backupFrom(String date) {
    return 'Дата этой копии: $date.';
  }

  @override
  String get undoForDays => 'Это можно отменить здесь в течение 7 дней.';

  @override
  String get resetConfirm =>
      'Поправки времени, время икамы, напоминания, оформление приложения и все остальные настройки вернутся к исходным. Место, язык и будильники останутся.';

  @override
  String get undoReplace => 'Отменить восстановление или сброс';

  @override
  String backFrom(String date) {
    return 'Всё станет таким, каким было на дату: $date.';
  }

  @override
  String get undone => 'Всё снова как было';

  @override
  String get backupPrivate =>
      'Любой, у кого есть файл, может его прочитать, включая ваше место.';

  @override
  String get notSaved => 'Не сохранено';

  @override
  String get keepEditing => 'Продолжить';

  @override
  String get notLoaded => 'Не удалось загрузить.';

  @override
  String get timeZoneUnknown => 'Выберите часовой пояс из списка.';

  @override
  String get wrongAnswer => 'Неверно. Попробуйте ещё раз.';

  @override
  String get colorGreen => 'Зелёный';

  @override
  String get colorBlue => 'Синий';

  @override
  String get colorPurple => 'Фиолетовый';

  @override
  String get colorRed => 'Красный';

  @override
  String get colorOrange => 'Оранжевый';

  @override
  String get colorOlive => 'Оливковый';

  @override
  String get ownColor => 'Свой цвет';

  @override
  String get accentShades =>
      'Приложение само подбирает к нему светлые и тёмные оттенки, чтобы текст легко читался.';

  @override
  String get colorTeal => 'Бирюзовый';

  @override
  String get colorPink => 'Розовый';

  @override
  String get colorYellow => 'Жёлтый';

  @override
  String get colorBrown => 'Коричневый';

  @override
  String compassOffBy(String degrees) {
    return 'Направление приблизительное: ошибка может достигать $degrees°.';
  }

  @override
  String get qiblaAhead => 'Кибла примерно перед вами.';

  @override
  String get settingsReset => 'Настройки сброшены';

  @override
  String get resetPage => 'Сбросить эту страницу';

  @override
  String get pageReset => 'Страница сброшена';

  @override
  String get remindersOnHint => 'Для намазов и других времён.';

  @override
  String get remindersOffHint =>
      'Напоминания не приходят. Будильники звонят, и отсчёт остаётся.';

  @override
  String offsetBefore(String offset) {
    return 'за $offset';
  }

  @override
  String offsetAfter(String offset) {
    return 'спустя $offset';
  }

  @override
  String get silentHint => 'Приходит без звука и вибрации.';

  @override
  String get soundHint =>
      'Не звучит, пока телефон в беззвучном режиме или в режиме «Не беспокоить».';

  @override
  String get adhanHint =>
      'Во время намаза звучит вся ваша запись. Остановить её можно в уведомлении.';

  @override
  String get addAdhanHint =>
      'Чтобы слышать азан, добавьте свою запись в разделе «Звук».';

  @override
  String get ownSoundsHint =>
      'Для азана и других добавленных вами звуков. 100 % — громкость звонка телефона.';

  @override
  String get timeLeftHint => 'Если выключено, видно только время намаза.';

  @override
  String get expandHint => 'Чтобы увидеть их, проведите по уведомлению вниз.';

  @override
  String get removeAfterHint =>
      'Заблаговременные напоминания исчезают и тогда, когда наступает время.';

  @override
  String changeTo(String mode) {
    return 'Сменить на: $mode';
  }

  @override
  String get methodHint =>
      'Больше всего влияет на фаджр и иша. Выберите тот, что принят в вашей мечети.';

  @override
  String get madhabHint =>
      'Школы расходятся в том, когда начинается аср. По ханафитской — позже.';

  @override
  String get shortNightsHint =>
      'Важно вдали от экватора, где летом может не темнеть полностью.';

  @override
  String get adjustmentsHint =>
      'Для мечети, где время всегда на несколько минут раньше или позже. Напоминания и будильники тоже сдвигаются.';

  @override
  String get gpsHint => 'Ваше местоположение остаётся на этом телефоне.';

  @override
  String get travelOnHint =>
      'Когда вы открываете Ascend в другом месте, времена меняются сами.';

  @override
  String get travelNeedsGps =>
      'Работает после нажатия «Использовать моё местоположение».';

  @override
  String zoneOf(String city) {
    return 'время: $city';
  }

  @override
  String get coordinatesHint =>
      'Для мест, которых нет в списке. Юг и запад — со знаком минус.';

  @override
  String get alarmDefaultsShared =>
      'Громкость и тихое начало действуют для всех будильников.';

  @override
  String get volumeRampHint =>
      'Будильник становится громче за это время, а не звучит сразу на полной громкости.';

  @override
  String get challengeHint =>
      'В полусне это сделать труднее. Чтобы отложить, это не нужно.';

  @override
  String get anchorHint => 'Сдвигается вместе с этим временем изо дня в день.';

  @override
  String get labelHint => 'Показывается во время звонка.';

  @override
  String get noSnoozeHint => 'У будильника нет кнопки «Отложить».';

  @override
  String get snoozeLimitHint =>
      'Если будильник 10 минут никто не выключает, он откладывается сам, пока не исчерпает это число.';

  @override
  String get hijriMonthsHint => 'Следует вашим настройкам календаря хиджры.';

  @override
  String get widgetLook => 'Оформление обоих виджетов';

  @override
  String opacityHint(String percent) {
    return 'При $percent сквозь виджет видны обои.';
  }

  @override
  String get languageHint => 'Для приложения, уведомлений и виджетов.';

  @override
  String showsTime(String time) {
    return 'Показывает $time.';
  }

  @override
  String get firstWeekdayHint => 'Для календарей и списков дней.';

  @override
  String get animationSpeedHint =>
      'Чем больше, тем быстрее. Анимации нет, если на телефоне уменьшено движение.';

  @override
  String get calendarSystemHint => 'Они могут расходиться на день-два.';

  @override
  String get rescheduleHint =>
      'Попробуйте, если что-то не пришло. Ваши настройки не изменятся.';

  @override
  String get nothingReplaced =>
      'Ничего не изменено: не удалось сохранить возможность вернуть всё назад. Освободите место и попробуйте снова.';

  @override
  String get undoFailed => 'Не удалось отменить.';

  @override
  String get qiblaNeedsPlace => 'Выберите место, чтобы увидеть киблу.';

  @override
  String get satellites => 'Спутники';

  @override
  String get satellitesSearching => 'Поиск';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return 'С точностью до $distance · используется $used из $inView';
  }

  @override
  String satellitesWithin(String distance) {
    return 'С точностью до $distance. Этот телефон не сообщает, сколько спутников использует.';
  }

  @override
  String satellitesInView(String inView) {
    return 'Видно: $inView. Лучше всего работает на улице или у окна.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'Время с последнего определения места: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'Без них кибла здесь может отклоняться на величину до $degrees°.';
  }

  @override
  String get satellitesNotAllowed =>
      'Разрешите точное местоположение, чтобы использовать спутники. Оно остаётся на этом телефоне.';

  @override
  String get satellitesOff =>
      'Геолокация на этом телефоне выключена. Нажмите, чтобы включить.';

  @override
  String get satellitesUnavailable =>
      'Этот телефон не принимает спутники. Используется выбранное вами место.';

  @override
  String get nextStep => 'Далее';

  @override
  String get again => 'Ещё раз';

  @override
  String get skip => 'Пропустить';

  @override
  String get close => 'Закрыть';

  @override
  String get narrated => 'Из преданий';

  @override
  String get editAlarm => 'Изменить будильник';

  @override
  String get wakeForFajr => 'Разбудить вас на фаджр?';

  @override
  String get wakeForFajrReason =>
      'Будильник звонит, пока вы его не остановите. Колокольчики на главной присылают только уведомление.';

  @override
  String get wakeForFajrHint =>
      'Позже его можно изменить в разделе «Будильники».';

  @override
  String get done => 'Готово';

  @override
  String get on => 'Вкл.';

  @override
  String get onTime => 'В это время';

  @override
  String get more => 'Ещё';

  @override
  String get chooseDays => 'Выбрать дни';

  @override
  String get wholeMonth => 'Весь месяц';

  @override
  String get firstTenDays => 'Первые 10 дней';

  @override
  String get lastTenDays => 'Последние 10 дней';

  @override
  String firstTenDaysOf(String month) {
    return 'Первые 10 дней месяца $month';
  }

  @override
  String lastTenDaysOf(String month) {
    return 'Последние 10 дней месяца $month';
  }

  @override
  String get arrangeHome => 'Настроить главную';

  @override
  String get arrangeHomeHint =>
      'Удерживайте карточку на главной, чтобы переместить её.';

  @override
  String hideCard(String name) {
    return 'Скрыть: $name';
  }

  @override
  String get halfWidth => 'Половина ширины';

  @override
  String get hiddenCards => 'Скрытые карточки';
}

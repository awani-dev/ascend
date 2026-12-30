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
  String get navQuran => 'Коран';

  @override
  String get navAthkar => 'Азкары';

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
  String get eventWhiteDay => 'Белый день';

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
  String get allTimesInSky => 'Все времена на небе';

  @override
  String get allTimesInSkyHint =>
      'Восход, Духа, полночь и последняя треть на пути солнца вверху главной страницы.';

  @override
  String get remindersStay => 'Напоминания о них приходят по-прежнему';

  @override
  String get doneToday => 'На сегодня всё';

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
  String get ringsOnce => 'Дни не выбраны, поэтому прозвонит один раз.';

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
  String get morningAthkar => 'Утренние азкары';

  @override
  String get eveningAthkar => 'Вечерние азкары';

  @override
  String get afterPrayerAthkar => 'Азкары после намаза';

  @override
  String get athkarReminderBody => 'Нажмите, чтобы открыть Ascend и читать.';

  @override
  String get searchAthkar => 'Поиск азкаров';

  @override
  String get allAthkar => 'Все азкары';

  @override
  String get timeForThis => 'Сейчас их время';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get textSize => 'Размер текста';

  @override
  String get startAgain => 'Начать заново';

  @override
  String get progress => 'Прогресс';

  @override
  String get sessionDone => 'Всё прочитано. Да примет Аллах.';

  @override
  String get countRepetition => 'Засчитать повторение';

  @override
  String get searchQuran => 'Поиск сур и аятов';

  @override
  String get surahs => 'Суры';

  @override
  String get juz => 'Джуз';

  @override
  String get bookmarks => 'Закладки';

  @override
  String get meccan => 'Мекканская';

  @override
  String get medinan => 'Мединская';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count аята',
      many: '$count аятов',
      few: '$count аята',
      one: '$count аят',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'Джуз $number';
  }

  @override
  String hizbNumber(int number) {
    return 'Хизб $number';
  }

  @override
  String pageNumber(int number) {
    return 'Страница $number';
  }

  @override
  String get noBookmarks =>
      'Нажмите на аят во время чтения, чтобы добавить закладку.';

  @override
  String get addBookmark => 'Добавить закладку';

  @override
  String get removeBookmark => 'Удалить закладку';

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
  String get morningEnds => 'Утро заканчивается';

  @override
  String get eveningStarts => 'Вечер начинается';

  @override
  String get eveningEnds => 'Вечер заканчивается';

  @override
  String get counter => 'Счётчик';

  @override
  String get haptics => 'Вибрация при счёте';

  @override
  String get dailyReset => 'Каждый день заново';

  @override
  String get dailyResetHint =>
      'Счёт всех азкаров сбрасывается на фаджр, а азкаров после намаза — с каждым намазом.';

  @override
  String get font => 'Шрифт';

  @override
  String get keepAwake => 'Не гасить экран при чтении';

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
  String get fastingToday => 'Вы сегодня поститесь?';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get fasting => 'Пост';

  @override
  String get changeAnswer => 'Изменить ответ';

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
  String get iftarCountdown => 'Отсчёт до ифтара';

  @override
  String get iftarCountdownHint => 'В дни поста, от фаджра до магриба.';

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
  String get askOnHome => 'Спрашивать, держу ли я пост';

  @override
  String get askOnHomeHint =>
      'В дни вне вашего плана главная страница спрашивает. После «Да» идёт отсчёт до ифтара.';

  @override
  String get fastingRemindersHint =>
      'Они приходят в дни вашего плана. Об ифтаре — и тогда, когда вы отметили на главной, что держите пост.';

  @override
  String get suhoorReminder => 'До конца сухура';

  @override
  String get iftarReminder => 'До ифтара';

  @override
  String get iftarNowReminder => 'Во время ифтара';

  @override
  String get fastingDays => 'План поста';

  @override
  String get fastingDaysHint =>
      'В эти дни Ascend считает, что вы поститесь, пока вы не ответите «Нет» на главном экране. Праздники и дни ташрика никогда не включаются.';

  @override
  String get fastMondayThursday => 'Понедельник и четверг';

  @override
  String get fastWhiteDays => 'Белые дни';

  @override
  String get suhoor => 'Сухур';

  @override
  String get iftar => 'Ифтар';

  @override
  String suhoorEndsIn(String time) {
    return 'Сухур закончится через $time';
  }

  @override
  String iftarIn(String time) {
    return 'Ифтар через $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'До конца дня $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'До конца ночи $time';
  }

  @override
  String get breakFast => 'Время разговения';

  @override
  String get remindersOff =>
      'Напоминания выключены в настройках уведомлений, поэтому эти не придут.';

  @override
  String get fastCompleted => 'Пост завершён';

  @override
  String get notFasting => 'Без поста';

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
      'Сохраняет всё ваше в один файл: настройки, место, будильники, план поста, закладки, прогресс чтения, счётчики, добавленные звуки и значок приложения.';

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
      'Стирает план поста, поправки времени, напоминания и все остальные настройки. Место, язык, будильники и закладки остаются.';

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
  String get tasbeeh => 'Счётчик зикра';

  @override
  String get tasbeehHint => 'Счёт зикра с источником';

  @override
  String get beforeSleep => 'Перед сном';

  @override
  String get goal => 'Моя цель';

  @override
  String get noGoal => 'Без цели';

  @override
  String get noNarratedCount =>
      'Для этого не передано определённого числа, поэтому цель вы выбираете сами.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завершено $count круга',
      many: 'Завершено $count кругов',
      few: 'Завершено $count круга',
      one: 'Завершён $count круг',
      zero: 'Пока ни одного круга',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'Сегодня: $count';
  }

  @override
  String get undoCount => 'Отменить один';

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
  String get chooseDhikr => 'Выбрать другой зикр';

  @override
  String get hapticStrength => 'Сила вибрации';

  @override
  String get hapticMilestones => 'Только в конце счёта';

  @override
  String get hapticMilestonesHint =>
      'Вибрирует в конце фразы или круга, а не при каждом счёте.';

  @override
  String get hapticHint => 'В беззвучном режиме вибрации нет.';

  @override
  String get hapticUnsupported => 'Это устройство не умеет вибрировать.';

  @override
  String resetToDefault(String label) {
    return 'Сбросить: $label';
  }

  @override
  String get motionAndProgress => 'Анимация и прогресс';

  @override
  String get animationSpeed => 'Скорость анимации';

  @override
  String get progressThickness => 'Толщина полосы прогресса';

  @override
  String get tapToTry => 'Нажмите на число, чтобы проверить';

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
  String get arabicFont => 'Арабский шрифт';

  @override
  String get interfaceFont => 'Шрифт приложения';

  @override
  String get phoneFont => 'Шрифт телефона';

  @override
  String get defaultLabel => 'По умолчанию';

  @override
  String get fontSample => 'Лучшие слова — поминание Аллаха.';

  @override
  String get interfaceFontHint =>
      'Для меню, заголовков и переводов. Если букв нет в шрифте, используется шрифт телефона.';

  @override
  String get quranFontHint =>
      'Показаны только шрифты со всеми знаками османского письма.';

  @override
  String get minutesUnit => 'мин';

  @override
  String get hapticFollow => 'Как вибрация касаний телефона';

  @override
  String get hapticFollowHint =>
      'Если она выключена в настройках телефона, счёт тоже не вибрирует.';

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
  String get readingLayout => 'Вид';

  @override
  String get layoutFlowing => 'Сплошной текст';

  @override
  String get pageColor => 'Цвет страницы';

  @override
  String get pageApp => 'Как в приложении';

  @override
  String get pageSepia => 'Сепия';

  @override
  String get pageNight => 'Тёплый тёмный';

  @override
  String get goTo => 'Перейти';

  @override
  String get page => 'Страница';

  @override
  String get textAndPage => 'Текст и страница';

  @override
  String get copyVerse => 'Копировать аят';

  @override
  String get copied => 'Скопировано';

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
  String get firstReading => 'Моё чтение';

  @override
  String get readings => 'Чтения';

  @override
  String get readingsHint =>
      'Если открыть Коран с главного экрана, ваше место сохраняется и чтение засчитывается в цель. Открытие суры, закладки или результата поиска ничего не меняет.';

  @override
  String get newReading => 'Новое чтение';

  @override
  String get editReading => 'Изменить чтение';

  @override
  String get readingName => 'Название';

  @override
  String get readingNameHint => 'Например, заучивание';

  @override
  String get startsAt => 'Начинается с';

  @override
  String get lastVerseRead => 'Последний прочитанный аят';

  @override
  String get surah => 'Сура';

  @override
  String get verse => 'Аят';

  @override
  String get deleteReading => 'Удалить чтение';

  @override
  String get deleteReadingHint =>
      'Его место и прогресс будут удалены. Цель и серия дней останутся.';

  @override
  String yourPlace(String place) {
    return 'Ваше место: $place';
  }

  @override
  String get continueLabel => 'Далее';

  @override
  String get startReading => 'Начать чтение';

  @override
  String quartersOf(String juz) {
    return 'Четверти: $juz';
  }

  @override
  String get bookmarkRemoved => 'Закладка удалена';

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
  String get layoutVerses => 'Список аятов';

  @override
  String get layoutAyah => 'Аят за аятом';

  @override
  String get dailyGoal => 'Цель на день';

  @override
  String get dailyGoalHint =>
      'Засчитываются аяты, прочитанные после открытия Корана с главного экрана, каждый раз в день. Это видите только вы.';

  @override
  String versesToday(String count, String goal) {
    return 'Сегодня аятов: $count из $goal';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня подряд',
      many: '$count дней подряд',
      few: '$count дня подряд',
      one: '$count день подряд',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Цель на сегодня выполнена';

  @override
  String surahFinished(String surah) {
    return '$surah: сура прочитана';
  }

  @override
  String get quranFinished => 'Вы прочитали весь Коран';

  @override
  String get quranFinishedDetail => 'Следующее чтение начинается сейчас.';

  @override
  String get toYourRight => 'направо';

  @override
  String get toYourLeft => 'налево';

  @override
  String get backToTop => 'Наверх';

  @override
  String get returnToVerse => 'Вернуться';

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
  String get importHint =>
      'Заменит настройки, будильники, закладки и прогресс на этом телефоне.';

  @override
  String get prayerTimes => 'Время намаза';

  @override
  String get saveAthkar => 'Сохранить эти азкары';

  @override
  String get saved => 'Сохранённые';

  @override
  String get share => 'Поделиться';

  @override
  String get asImage => 'Отправить или сохранить картинкой';

  @override
  String get imageSquare => 'Квадрат';

  @override
  String get imagePortrait => 'Портрет';

  @override
  String get imageStory => 'История';

  @override
  String get translation => 'Перевод';

  @override
  String get translationHint =>
      'На английском, под арабским текстом Корана, азкаров и счётчика.';

  @override
  String get translationByTap =>
      'В сплошном тексте нажмите на аят, чтобы прочитать.';

  @override
  String get transliteration => 'Транслитерация';

  @override
  String get reward => 'Награда';

  @override
  String get transliterationHint =>
      'Звучание арабского латинскими буквами: для счётчика, утренних и вечерних азкаров и азкаров после намаза.';

  @override
  String get belowArabic => 'Под арабским текстом';

  @override
  String get sizeBelowArabic => 'Размер под арабским текстом';

  @override
  String get rewardHint => 'Что обещано в хадисе, или примечание к нему.';

  @override
  String get meaningAndTafsir => 'Смысл и тафсир';

  @override
  String get textColor => 'Цвет текста';

  @override
  String get alignLeft => 'По левому краю';

  @override
  String get alignCenter => 'По центру';

  @override
  String get alignRight => 'По правому краю';

  @override
  String get fileFailed =>
      'Не получилось. Возможно, память телефона заполнена.';

  @override
  String get gradeSahih => 'Сахих (достоверный)';

  @override
  String get gradeHasan => 'Хасан (хороший)';

  @override
  String get companionWords => 'Слова сподвижника';

  @override
  String get openSource => 'Открыть источник в браузере';

  @override
  String get noBrowser =>
      'На этом телефоне нет приложения, которое откроет ссылку.';

  @override
  String get narratedIn => 'Где это передано';

  @override
  String get suggestions => 'Предложения';

  @override
  String get topicDaily => 'Повседневное';

  @override
  String get topicFood => 'Еда и пост';

  @override
  String get topicHajj => 'Хадж и жертва';

  @override
  String get topicHardship => 'Тревога и защита';

  @override
  String get topicIllness => 'Болезнь и смерть';

  @override
  String get topicPeople => 'Люди и встречи';

  @override
  String get topicPraise => 'Прощение и хвала';

  @override
  String get topicPrayer => 'Намаз и мечеть';

  @override
  String get topicSleep => 'Сон и пробуждение';

  @override
  String get topicTravel => 'Путешествие';

  @override
  String get topicWeather => 'Погода и новолуние';

  @override
  String get unsaveAthkar => 'Убрать из сохранённых';

  @override
  String untilNext(String prayer) {
    return 'до: $prayer';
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
  String get sharedWithMorning => 'Засчитывается и в утренних азкарах.';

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
  String fastNext(String date) {
    return 'Следующий пост: $date';
  }

  @override
  String get fastNone => 'Дни не запланированы';

  @override
  String get repeatYearly => 'Ежегодно';

  @override
  String get fastDawud => 'Пост Давуда';

  @override
  String get fastDawudHint => 'День поста, день без поста';

  @override
  String get fastWhiteDaysHint => '13, 14 и 15 числа месяца хиджры';

  @override
  String get fastShawwal => 'Шесть дней Шавваля';

  @override
  String get fastShawwalHint =>
      'Запланированы со 2 по 7 число. Их можно изменить ниже.';

  @override
  String get fastAshura => 'Ашура и день до неё';

  @override
  String get fastDayByDay => 'По дням';

  @override
  String get fastDayByDayHint =>
      'Ваш план отмечен. Нажмите на день, чтобы добавить или убрать его.';

  @override
  String get fastUndoDays => 'Отменить изменения отдельных дней';

  @override
  String get fastFridayHint =>
      'В пятницу постятся вместе с днём до или после неё.';

  @override
  String get noFastingDay => 'В этот день не постятся';

  @override
  String get fastBeforeRamadanHint =>
      'За день или два до Рамадана не постятся, кроме тех, кто обычно постится в этот день.';

  @override
  String get fastEveryDayHint =>
      'Поститься каждый день не рекомендуется. Лучший пост — через день.';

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
      'Их не удалось прочитать, и они сброшены на значения по умолчанию. Будильники, закладки и прогресс чтения не затронуты. Проверьте город и напоминания.';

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
      'План поста, поправки времени, время икамы, напоминания, оформление приложения и все остальные настройки вернутся к исходным. Место, язык, будильники, закладки, прогресс чтения и счёт останутся.';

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
  String get startAgainHint => 'Весь счёт этих азкаров будет сброшен.';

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
  String get ownPicture => 'Своё изображение';

  @override
  String get pictureFailed =>
      'Не удалось открыть это изображение. Попробуйте другое.';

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
  String searchLimited(String count) {
    return 'Показаны только первые аяты ($count). Добавьте слово, чтобы уточнить поиск.';
  }

  @override
  String get fastDaysUndone => 'Изменения отдельных дней удалены';

  @override
  String get settingsReset => 'Настройки сброшены';

  @override
  String get resetPage => 'Сбросить эту страницу';

  @override
  String get pageReset => 'Страница сброшена';

  @override
  String get remindersOnHint => 'Для намазов, азкаров, поста и других времён.';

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
  String get morningEndsHint =>
      'Главная страница предлагает утренние азкары с фаджра до этого времени.';

  @override
  String get eveningHint =>
      'Главная страница предлагает вечерние азкары между этими временами.';

  @override
  String arrivesAfter(String prayer) {
    return 'Приходит после: $prayer.';
  }

  @override
  String get tapOpensAthkar => 'Нажатие открывает азкары.';

  @override
  String get athkarSoundHint =>
      'Звук и вибрация — как у «Все намазы» в настройках уведомлений.';

  @override
  String get dailyResetOffHint =>
      'Счёт сохраняется, пока вы не выберете «Начать заново». Счётчик зикра всё равно сбрасывается на фаджр.';

  @override
  String get counterSettings => 'Настройки счётчика';

  @override
  String get keepAwakeHint => 'Расходует больше заряда.';

  @override
  String get goToPageOrJuz => 'Перейти к странице или джузу';

  @override
  String get languageHint => 'Для приложения, уведомлений и виджетов.';

  @override
  String showsTime(String time) {
    return 'Показывает $time.';
  }

  @override
  String get firstWeekdayHint => 'Для календарей и списков дней.';

  @override
  String get thicknessHint => 'Для полос и колец в азкарах и Коране.';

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
  String get memorize => 'Заучивание';

  @override
  String get memorizeIntro =>
      'Выучите несколько аятов, и Ascend вернёт их, прежде чем вы их забудете.';

  @override
  String get memorizeTeacher =>
      'Ascend вас не слышит. Учите произношение с учителем.';

  @override
  String get memorizeChoose => 'Выбрать, что учить';

  @override
  String get memorizeNone => 'Начните с короткой суры';

  @override
  String ofVerses(String count, String total) {
    return 'Аятов: $count из $total';
  }

  @override
  String get addVerses => 'Добавить аяты';

  @override
  String get someVerses => 'Аяты';

  @override
  String get fromVerse => 'С аята';

  @override
  String get toVerse => 'По аят';

  @override
  String get knowAlready => 'Я уже знаю их';

  @override
  String knowAlreadyHint(int count) {
    return 'Они придут на повторение в течение следующих $count дней.';
  }

  @override
  String get memorizeFromHere => 'Заучивать отсюда';

  @override
  String get alreadyOnList => 'Эти аяты уже в вашем списке.';

  @override
  String versesAdded(String place) {
    return '$place: добавлено в ваш список';
  }

  @override
  String get stopReviewing => 'Прекратить повторение';

  @override
  String stopReviewingAsk(String place) {
    return 'Прекратить повторение: $place? Прогресс будет удалён.';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place: повторение прекращено';
  }

  @override
  String get learnRead => 'Прочитайте аят несколько раз, по возможности вслух.';

  @override
  String get learnEveryOther =>
      'Каждое второе слово закрыто. Произнесите весь аят.';

  @override
  String get learnFirstWord => 'Видно только первое слово.';

  @override
  String get learnMemory => 'Теперь по памяти.';

  @override
  String get learnJoined => 'Теперь вместе с предыдущим аятом.';

  @override
  String get nextStep => 'Далее';

  @override
  String get again => 'Ещё раз';

  @override
  String get skip => 'Пропустить';

  @override
  String get sayThenUncover => 'Произнесите аят, затем откройте его.';

  @override
  String get showNextWord => 'Показать следующее слово';

  @override
  String get showVerse => 'Показать аят';

  @override
  String get howDidItGo => 'Как получилось?';

  @override
  String get neededHelp => 'Нужна была помощь';

  @override
  String get hesitated => 'С запинкой';

  @override
  String get knewIt => 'Знаю';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вернётся через $count дня',
      many: 'Вернётся через $count дней',
      few: 'Вернётся через $count дня',
      one: 'Вернётся через $count день',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'Вернётся завтра';

  @override
  String verseOf(String count, String total) {
    return 'Аят $count из $total';
  }

  @override
  String get answersSaved => 'Ваши ответы сохранены.';

  @override
  String get coveredWord => 'Закрытое слово';

  @override
  String coveredVerse(String verse) {
    return 'Аят $verse, закрыт';
  }

  @override
  String get doneForToday => 'На сегодня всё';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Повторено $count аята',
      many: 'Повторено $count аятов',
      few: 'Повторено $count аята',
      one: 'Повторён $count аят',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выучено $count аята',
      many: 'Выучено $count аятов',
      few: 'Выучено $count аята',
      one: 'Выучен $count аят',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Далее: $place, через $count дня',
      many: 'Далее: $place, через $count дней',
      few: 'Далее: $place, через $count дня',
      one: 'Далее: $place, через $count день',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'Далее: $place, завтра';
  }

  @override
  String surahFirm(String surah) {
    return '$surah: закреплена';
  }

  @override
  String get close => 'Закрыть';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Повторить $count аята',
      many: 'Повторить $count аятов',
      few: 'Повторить $count аята',
      one: 'Повторить $count аят',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выучить $count новых аята',
      many: 'Выучить $count новых аятов',
      few: 'Выучить $count новых аята',
      one: 'Выучить $count новый аят',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue => 'На сегодня ничего нет. Можно выучить что-то новое.';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завтра — $count аята.',
      many: 'Завтра — $count аятов.',
      few: 'Завтра — $count аята.',
      one: 'Завтра — $count аят.',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Около $count минуты',
      many: 'Около $count минут',
      few: 'Около $count минут',
      one: 'Около $count минуты',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'Не начата';

  @override
  String get hifzLearning => 'Заучивается';

  @override
  String get hifzNeedsReview => 'Нужно повторить';

  @override
  String get hifzFirm => 'Закреплена';

  @override
  String get hifzFirmMeaning =>
      'Закреплена: каждый аят оставался с вами две недели.';

  @override
  String get timePerDay => 'Время в день';

  @override
  String get timePerDayHint =>
      'Когда повторение занимает всё это время, новые аяты ждут.';

  @override
  String reviewEvery(int count) {
    return 'Повторять всё не реже чем раз в $count дней';
  }

  @override
  String get helpedBefore => 'В подчёркнутых словах раньше нужна была помощь.';

  @override
  String get hadithAscend =>
      'Спутнику Корана скажут: «Читай и поднимайся, и читай размеренно, как ты читал в земной жизни».';

  @override
  String get hadithAscendSource => 'ат-Тирмизи 2914';

  @override
  String get hadithConstant =>
      'Самые любимые Аллахом дела — самые постоянные, даже если их немного.';

  @override
  String get hadithConstantSource => 'аль-Бухари 6464';

  @override
  String get hadithKeepGoing =>
      'Постоянно повторяйте Коран. Клянусь Тем, в Чьей руке моя душа, он ускользает быстрее, чем верблюды из своих пут.';

  @override
  String get hadithKeepGoingSource => 'аль-Бухари 5033';

  @override
  String get zad => 'Zad';

  @override
  String get zadLine => 'Что вы читаете, учите и произносите';

  @override
  String get zadMeaning =>
      'Zad — это припасы в дорогу. В Коране сказано, что лучший припас — таква (аль-Бакара, 197).';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Прочитать $count аята',
      many: 'Прочитать $count аятов',
      few: 'Прочитать $count аята',
      one: 'Прочитать $count аят',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'Один круг зикра или ваши азкары';

  @override
  String get carryOn => 'Продолжайте с того места, где остановились.';

  @override
  String progressOf(String count, String total) {
    return '$count из $total';
  }

  @override
  String get yourSurahs => 'Ваши 114 сур';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'аята прочитано',
      many: 'аятов прочитано',
      few: 'аята прочитано',
      one: 'аят прочитан',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'аята выучено',
      many: 'аятов выучено',
      few: 'аята выучено',
      one: 'аят выучен',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'Последние 5 недель';

  @override
  String get restDayHint =>
      'Один пропущенный день в неделю не прерывает ваши дни подряд.';

  @override
  String get showZad => 'Показывать Zad';

  @override
  String get zadHidden => 'Скрыто везде. Ваш прогресс сохраняется.';

  @override
  String get dhikrThird => 'Зикр как третий шаг';

  @override
  String stepsDoneToday(String done, String total) {
    return 'Сегодня выполнено шагов: $done из $total';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'Показывать на главной';

  @override
  String get showOnHomeHint => 'Строка исчезает, когда на сегодня всё сделано.';

  @override
  String get pause => 'Пауза';

  @override
  String get pauseHint =>
      'Повторения ждут, напоминания не приходят. Ваши дни сохраняются.';

  @override
  String get pauseOpen => 'Пока не продолжу сам(а)';

  @override
  String get pauseUntilDate => 'До даты';

  @override
  String get paused => 'На паузе. Ваши дни остаются как есть.';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'С возвращением. Сегодня начинаем с $count аята.',
      many: 'С возвращением. Сегодня начинаем с $count аятов.',
      few: 'С возвращением. Сегодня начинаем с $count аятов.',
      one: 'С возвращением. Сегодня начинаем с $count аята.',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'Когда раб болеет или находится в пути, ему записывается то, что он делал дома и будучи здоровым.';

  @override
  String get hadithAwaySource => 'аль-Бухари 2996';

  @override
  String get remindMe => 'Напоминать мне';

  @override
  String get remindAfterPrayer => 'После намаза';

  @override
  String get remindAtTime => 'В заданное время';

  @override
  String get remindOnce => 'Не чаще раза в день и не тогда, когда всё сделано.';

  @override
  String get remindQuiet =>
      'Это время попадает в тихие часы, поэтому напоминание не придёт.';

  @override
  String dueForReview(String place) {
    return 'Пора повторить: $place';
  }

  @override
  String readyToLearn(String place) {
    return 'Можно учить: $place';
  }

  @override
  String get narrated => 'Из преданий';

  @override
  String get yourOwnGoal => 'Ваша собственная цель';

  @override
  String get challengeKahf => 'Десять аятов «аль-Кахф»';

  @override
  String get challengeKahfTask => 'Выучите первые десять.';

  @override
  String get challengeBaqara => 'Конец «аль-Бакары»';

  @override
  String get challengeBaqaraTask => 'Выучите два последних аята.';

  @override
  String get challengeMulk => '«Аль-Мульк»';

  @override
  String get challengeMulkTask => 'Выучите её 30 аятов, по одному в день.';

  @override
  String get challengeJuzAmma => 'Джуз «Амма»';

  @override
  String get challengeJuzAmmaTask => 'Выучите его 37 сур, не торопясь.';

  @override
  String get challengeMonth => 'Коран за месяц';

  @override
  String get challengeMonthTask => 'Около 20 страниц в день.';

  @override
  String get challengeRamadan => 'Коран в Рамадан';

  @override
  String get challengeRamadanTask => 'Прочитайте его целиком в этом месяце.';

  @override
  String get challengeSteady => 'Понемногу, но постоянно';

  @override
  String get challengeSteadyTask => 'Один шаг в 30 дней.';

  @override
  String get challengeFirm => 'Снова твёрдо';

  @override
  String get challengeFirmTask => 'Повторите всё, что этого требует.';

  @override
  String get challengeMornings => 'Неделя по утрам';

  @override
  String get challengeMorningsTask => 'Ваши утренние азкары в течение 7 дней.';

  @override
  String get challengeLengthHint =>
      'Число дней — предложение. Его можно изменить.';

  @override
  String get stopChallenge => 'Прекратить испытание';

  @override
  String challengeProgress(int done, int total) {
    return '$done из $total';
  }

  @override
  String get challengeOver => 'Дни прошли, а сделанное остаётся. Продолжить?';

  @override
  String get carryOnButton => 'Продолжить';

  @override
  String get finishHere => 'Закончить здесь';

  @override
  String challengeComplete(String name) {
    return 'Испытание пройдено: $name';
  }

  @override
  String get inviteToChallenge => 'Пригласить кого-то в это испытание';

  @override
  String inviteMessage(String name, String link) {
    return '$name, в Ascend: $link';
  }

  @override
  String get inviteHint => 'В ссылке есть только название испытания.';

  @override
  String get unknownChallenge =>
      'Этого испытания нет в вашем Ascend. Возможно, поможет обновление.';

  @override
  String get milestones => 'Вехи';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count суры наизусть',
      many: '$count сур наизусть',
      few: '$count суры наизусть',
      one: 'Первая сура наизусть',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'Джуз «Амма» наизусть';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count джуза наизусть',
      many: '$count джузов наизусть',
      few: '$count джуза наизусть',
      one: '$count джуз наизусть',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'Весь Коран наизусть';

  @override
  String get milestoneTeacher =>
      'Прочитайте его учителю, который может это подтвердить.';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вы прочитали весь Коран $count раза',
      many: 'Вы прочитали весь Коран $count раз',
      few: 'Вы прочитали весь Коран $count раза',
      one: 'Вы прочитали весь Коран $count раз',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'Первая появится с вашей первой сурой.';

  @override
  String get hadithLastTwo =>
      'Кто прочитает ночью два последних аята суры «аль-Бакара», тому этого достаточно.';

  @override
  String get hadithLastTwoSource => 'аль-Бухари 5009, Муслим 807';

  @override
  String get hadithKahf =>
      'Кто выучит десять аятов из начала суры «аль-Кахф», будет защищён от Даджаля.';

  @override
  String get hadithKahfSource => 'Муслим 809';

  @override
  String get hadithMulk =>
      'Одна сура Корана из тридцати аятов заступалась за человека, пока он не был прощён. Это «аль-Мульк».';

  @override
  String get hadithMulkSource => 'ат-Тирмизи 2891';

  @override
  String get hadithMonth =>
      'Пророк ﷺ велел Абдуллаху ибн Амру читать весь Коран за месяц. Когда тот сказал, что может больше, он велел: за семь дней, и не меньше.';

  @override
  String get hadithMonthSource => 'аль-Бухари 5054';

  @override
  String get hadithRamadan =>
      'Джибриль встречался с Пророком ﷺ каждую ночь Рамадана и изучал с ним Коран.';

  @override
  String get hadithRamadanSource => 'аль-Бухари 1902, Муслим 2308';

  @override
  String get challengeLength => 'Срок';

  @override
  String get challengeRamadanLater => 'Его можно начать в Рамадан.';

  @override
  String get challengeNothingToReview => 'Сейчас повторять нечего.';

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
  String get countAnywhere => 'Нажмите в любом месте, чтобы считать.';

  @override
  String get done => 'Готово';

  @override
  String get showNames => 'Показать названия';

  @override
  String get showStars => 'Показать звёзды';

  @override
  String get on => 'Вкл.';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зикра',
      many: '$count зикров',
      few: '$count зикра',
      one: '$count зикр',
    );
    return '$_temp0';
  }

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
  String get fullWidth => 'Вся ширина';

  @override
  String get hiddenCards => 'Скрытые карточки';
}

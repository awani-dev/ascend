// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => '礼拜';

  @override
  String get navQuran => '古兰经';

  @override
  String get navAthkar => '记主词';

  @override
  String get navAlarms => '闹钟';

  @override
  String get navSettings => '设置';

  @override
  String get am => '上午';

  @override
  String get pm => '下午';

  @override
  String get fajr => '晨礼';

  @override
  String get sunrise => '日出';

  @override
  String get dhuhr => '晌礼';

  @override
  String get asr => '晡礼';

  @override
  String get maghrib => '昏礼';

  @override
  String get isha => '宵礼';

  @override
  String get jumuah => '主麻';

  @override
  String get midnight => '午夜';

  @override
  String get lastThird => '夜晚最后三分之一';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => '接下来：';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer还有$duration，时间 $time';
  }

  @override
  String atTimeOf(String name) {
    return '$name时';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$name前$offset';
  }

  @override
  String afterTime(String offset, String name) {
    return '$name后$offset';
  }

  @override
  String prayerNow(String prayer) {
    return '$prayer时间到了';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$year年$month$day日';
  }

  @override
  String get hijriMonth1 => '穆哈兰姆月';

  @override
  String get hijriMonth2 => '色法尔月';

  @override
  String get hijriMonth3 => '赖比尔·敖外鲁月';

  @override
  String get hijriMonth4 => '赖比尔·阿色尼月';

  @override
  String get hijriMonth5 => '主马达·敖外鲁月';

  @override
  String get hijriMonth6 => '主马达·阿色尼月';

  @override
  String get hijriMonth7 => '赖哲卜月';

  @override
  String get hijriMonth8 => '舍尔邦月';

  @override
  String get hijriMonth9 => '莱麦丹月';

  @override
  String get hijriMonth10 => '闪瓦鲁月';

  @override
  String get hijriMonth11 => '都尔喀尔德月';

  @override
  String get hijriMonth12 => '都尔黑哲月';

  @override
  String get eventNewYear => '伊斯兰新年';

  @override
  String get eventAshura => '阿舒拉日';

  @override
  String get eventRamadan => '斋月开始';

  @override
  String get eventArafah => '阿拉法特日';

  @override
  String get eventEidFitr => '开斋节';

  @override
  String get eventEidAdha => '宰牲节';

  @override
  String get eventWhiteDay => '白日斋';

  @override
  String get today => '今天';

  @override
  String get day => '日';

  @override
  String get previousDay => '前一天';

  @override
  String get nextDay => '后一天';

  @override
  String get previousMonth => '上个月';

  @override
  String get nextMonth => '下个月';

  @override
  String get monthTable => '查看整月';

  @override
  String get wholeDay => '查看全天';

  @override
  String get onlyPrayers => '仅显示礼拜';

  @override
  String get otherTimesHint => '全天页面上的日出、上午拜、午夜和夜晚最后三分之一。';

  @override
  String get remindersStay => '其提醒仍会照常发送';

  @override
  String get doneToday => '今日已完成';

  @override
  String get calendar => '日历';

  @override
  String get chooseLocation => '选择位置';

  @override
  String get locationNeeded => '选择您的位置以查看礼拜时间。';

  @override
  String get timesUnavailable => '无法计算此地当天的礼拜时间。';

  @override
  String untilTime(String time) {
    return '至 $time';
  }

  @override
  String iqamaAt(String time) {
    return '成拜 $time';
  }

  @override
  String movedTo(String place) {
    return '您似乎在$place。';
  }

  @override
  String get update => '使用此地点';

  @override
  String get qibla => '朝向';

  @override
  String degreesFromNorth(int degrees) {
    return '从北方起 $degrees°';
  }

  @override
  String get noCompass => '这部手机没有指南针。请使用从北方起的角度。';

  @override
  String get facingQibla => '您已面向克尔白。';

  @override
  String get compassHint => '请将手机放平，远离金属和磁铁。';

  @override
  String get newAlarm => '新闹钟';

  @override
  String get noAlarms => '围绕礼拜设置闹钟，例如晨礼前 30 分钟。它每天随礼拜时间变动。';

  @override
  String get alarmDeleted => '闹钟已删除';

  @override
  String get undo => '撤销';

  @override
  String get once => '一次';

  @override
  String get everyDay => '每天';

  @override
  String get ringsOnce => '未选择日期，因此只响一次。';

  @override
  String nextRings(String date, String time) {
    return '接下来响铃：$date，$time';
  }

  @override
  String get noNextRing => '选择位置后可查看响铃时间。';

  @override
  String get anchor => '何时响铃';

  @override
  String get before => '之前';

  @override
  String get after => '之后';

  @override
  String get offset => '多久';

  @override
  String get repeat => '重复';

  @override
  String get label => '名称';

  @override
  String get vibrate => '振动';

  @override
  String get snooze => '稍后提醒';

  @override
  String get dismiss => '关闭';

  @override
  String get stop => '停止';

  @override
  String get snoozeLength => '稍后提醒时长';

  @override
  String get snoozeLimit => '可稍后提醒次数';

  @override
  String get challenge => '挑战';

  @override
  String get challengeNone => '点按按钮';

  @override
  String get challengeShake => '摇动手机';

  @override
  String get challengeMath => '解一道算术题';

  @override
  String get challengeAndroidOnly => 'iPhone 闹钟总会显示系统的停止按钮，因此此项仅适用于 Android。';

  @override
  String get shakeToDismiss => '摇动手机以关闭';

  @override
  String get solveToDismiss => '解出此题以关闭';

  @override
  String get missedAlarm => '错过的闹钟';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get choose => '使用此声音';

  @override
  String get sound => '声音';

  @override
  String get soundChime => '钟声';

  @override
  String get soundSoft => '柔和';

  @override
  String get soundDawn => '黎明';

  @override
  String get pickAudio => '添加本机音频';

  @override
  String get iosSoundLimit => 'iPhone 播放的通知声音不超过 30 秒。';

  @override
  String increase(String label) {
    return '增加$label';
  }

  @override
  String decrease(String label) {
    return '减少$label';
  }

  @override
  String get morningAthkar => '早晨记主词';

  @override
  String get eveningAthkar => '傍晚记主词';

  @override
  String get afterPrayerAthkar => '礼拜后记主词';

  @override
  String get athkarReminderBody => '点按打开 Ascend 诵读。';

  @override
  String get searchAthkar => '搜索记主词';

  @override
  String get allAthkar => '全部记主词';

  @override
  String get timeForThis => '现在正是时候';

  @override
  String get noResults => '没有结果';

  @override
  String get textSize => '文字大小';

  @override
  String get startAgain => '重新开始';

  @override
  String get progress => '进度';

  @override
  String get sessionDone => '已全部完成。愿真主接受。';

  @override
  String get countRepetition => '计一次';

  @override
  String get searchQuran => '搜索章节和经文';

  @override
  String get surahs => '章';

  @override
  String get juz => '卷';

  @override
  String get bookmarks => '书签';

  @override
  String get meccan => '麦加章';

  @override
  String get medinan => '麦地那章';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 节',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return '第 $number 卷';
  }

  @override
  String hizbNumber(int number) {
    return '第 $number 希兹布';
  }

  @override
  String pageNumber(int number) {
    return '第 $number 页';
  }

  @override
  String get noBookmarks => '阅读时点按经文即可添加书签。';

  @override
  String get addBookmark => '添加书签';

  @override
  String get removeBookmark => '移除书签';

  @override
  String get searchSettings => '搜索设置';

  @override
  String get location => '位置';

  @override
  String get useGps => '使用我的位置';

  @override
  String get locating => '正在查找您的位置…';

  @override
  String get searchCity => '搜索城市';

  @override
  String get coordinates => '坐标';

  @override
  String get enterCoordinates => '输入坐标';

  @override
  String get useCoordinates => '使用这些坐标';

  @override
  String get latitude => '纬度';

  @override
  String get longitude => '经度';

  @override
  String get timeZone => '时区';

  @override
  String get invalidCoordinates => '纬度须在 −90 至 90 之间，经度须在 −180 至 180 之间。';

  @override
  String get locationDenied => 'Ascend 没有位置权限。请搜索您的城市，或在设置中允许访问。';

  @override
  String get locationOff => '这部手机的定位已关闭。请打开定位或搜索您的城市。';

  @override
  String get locationFailed => '找不到您的位置。请到室外再试，或搜索您的城市。';

  @override
  String get openSettings => '打开设置';

  @override
  String get autoUpdateLocation => '旅行时更新';

  @override
  String get autoUpdateLocationHint => '您在其他地方打开 Ascend 时，会先询问您。';

  @override
  String get checkMethod => '您已到另一个国家。请在设置中检查计算方法。';

  @override
  String get calculation => '礼拜时间算法';

  @override
  String get method => '方法';

  @override
  String get ownAngles => '自定义角度';

  @override
  String get ownAnglesHint => '太阳在地平线以下的角度。可向您的清真寺询问其角度。';

  @override
  String get fajrAngle => '晨礼角度';

  @override
  String get ishaAngle => '宵礼角度';

  @override
  String get madhab => '晡礼时间';

  @override
  String get madhabShafi => '标准（沙斐仪、马立克、罕百里）';

  @override
  String get madhabHanafi => '哈乃斐（较晚）';

  @override
  String get highLatitude => '短夜时的晨礼和宵礼';

  @override
  String get automatic => '自动（推荐）';

  @override
  String get middleOfNight => '以夜晚的中点为限';

  @override
  String get seventhOfNight => '在夜晚的前七分之一和后七分之一之内';

  @override
  String get twilightAngle => '按所选方法的角度';

  @override
  String get useSuggested => '使用我所在国家的常用方法';

  @override
  String get adjustments => '调整时间（分钟）';

  @override
  String get iqama => '成拜';

  @override
  String get iqamaHint => '在首页每次礼拜下方显示您清真寺的成拜时间，从宣礼算起。不会发出提醒。';

  @override
  String sermonAt(String time) {
    return '呼图白 $time';
  }

  @override
  String get hasJumuah => '周五为主麻';

  @override
  String get hasJumuahHint => '周五以主麻代替晌礼，并有自己的提醒。如果您在家礼晌礼，请关闭。';

  @override
  String get sermonFixed => '呼图白时间固定';

  @override
  String get dhuhrFixed => '晌礼成拜时间固定';

  @override
  String get fixedTime => '固定时间';

  @override
  String get fixedTimeHint => '之前和之后的提醒以此计算。礼拜时间的提醒仍在晌礼开始时发出。';

  @override
  String get dhuhrFixedHint => '晌礼晚于此时间开始的日子不使用。';

  @override
  String get off => '关闭';

  @override
  String get display => '语言与显示';

  @override
  String get language => '语言';

  @override
  String get clockFormat => '时间格式';

  @override
  String get use12Hour => '12 小时制 (上午/下午)';

  @override
  String get use24Hour => '24 小时制';

  @override
  String get arabicDigits => '阿拉伯-印度数字';

  @override
  String get firstWeekday => '每周第一天';

  @override
  String get appearance => '外观';

  @override
  String get theme => '主题';

  @override
  String get themeSystem => '跟随手机';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get pureBlack => '纯黑';

  @override
  String get pureBlackHint => '用于深色模式。在 OLED 屏幕上可以省电。';

  @override
  String get dynamicColor => '壁纸颜色';

  @override
  String get dynamicColorHint => '使用壁纸的颜色，而不是下方的强调色。';

  @override
  String get accentColor => '强调色';

  @override
  String get notifications => '通知';

  @override
  String get allowReminders => '提醒';

  @override
  String get persistentNotification => '倒计时通知';

  @override
  String get persistentAndroidHint => '一条安静的通知，始终显示下一次礼拜。此项开启时，划掉后会再次出现。';

  @override
  String get persistentIosHint =>
      'iPhone 不允许常驻通知，Ascend 改用实时活动。iOS 约 8 小时后会结束它，打开 Ascend 后会恢复。小组件始终保持最新。';

  @override
  String get showPersistent => '显示下一次礼拜';

  @override
  String get showLiveActivity => '显示实时活动';

  @override
  String get showAllPrayers => '展开时显示全部礼拜';

  @override
  String get showOnLockScreen => '在锁定屏幕上显示';

  @override
  String get reminders => '提醒';

  @override
  String get defaultForAll => '所有礼拜';

  @override
  String usesRuleOf(String name) {
    return '与“$name”相同';
  }

  @override
  String useRuleOf(String name) {
    return '使用“$name”的设置';
  }

  @override
  String get enabled => '提醒我';

  @override
  String get atTime => '礼拜时间到时';

  @override
  String get delivery => '提醒方式';

  @override
  String get deliverySilent => '静音';

  @override
  String get deliveryStandard => '声音';

  @override
  String get deliveryAdhan => '完整宣礼';

  @override
  String get adhanPlaceholderHint => '请在“声音”中选择您的录音。在此之前会播放一段短音。';

  @override
  String get quietHours => '安静时段';

  @override
  String get quietHoursHint => '在此时段内，提醒送达时没有声音和振动，晨礼若在其中也一样。闹钟仍会响铃。';

  @override
  String get from => '从';

  @override
  String get to => '到';

  @override
  String get silenceAdhan => '宣礼静音';

  @override
  String get silenceAdhanHint => '不播放您的录音。提醒静音送达。';

  @override
  String get alarmDefaultsHint => '新闹钟会采用这些设置。';

  @override
  String get volumeRamp => '轻声开始';

  @override
  String get morningEnds => '早晨结束于';

  @override
  String get eveningStarts => '傍晚开始于';

  @override
  String get eveningEnds => '傍晚结束于';

  @override
  String get counter => '计数器';

  @override
  String get haptics => '计数时振动';

  @override
  String get dailyReset => '每天重新开始';

  @override
  String get dailyResetHint => '所有记主词的计数在晨礼时清零，礼拜后的记主词在每次礼拜时清零。';

  @override
  String get font => '字体';

  @override
  String get keepAwake => '阅读时保持屏幕常亮';

  @override
  String get hijriCalendar => '伊斯兰历';

  @override
  String get maghribRule => '伊斯兰历的一天从昏礼开始，日期在那时更换。';

  @override
  String get calendarSystem => '日历';

  @override
  String get ummAlQura => '乌姆古拉历（沙特阿拉伯）';

  @override
  String get tabular => '固定规律';

  @override
  String get dayAdjustment => '调整天数';

  @override
  String get dayAdjustmentHint => '如果您所在地的月份从另一天开始，请使用此项。斋月、白日斋和伊斯兰历闹钟也会随之调整。';

  @override
  String get reliability => '确保闹钟响起';

  @override
  String get reliabilityAndroid => '有些手机会为了省电而延迟提醒和闹钟。请允许此处的所有项目，让它们准时送达。';

  @override
  String get reliabilityIos =>
      'iPhone 最多保留 64 条待发通知。打开 Ascend 或 iOS 允许后台刷新时会补充，因此请每隔几天打开一次。';

  @override
  String get permissions => '权限';

  @override
  String get permissionNotifications => '通知';

  @override
  String get permissionNotificationsWhy => '没有此权限，就无法显示提醒、倒计时或闹钟界面。';

  @override
  String get permissionExact => '精确闹钟';

  @override
  String get permissionExactWhy => '没有此权限，提醒和闹钟可能会延迟。';

  @override
  String get permissionFullScreen => '全屏闹钟';

  @override
  String get permissionFullScreenWhy => '在锁定屏幕上方显示正在响铃的闹钟。';

  @override
  String get permissionSystemAlarms => '系统闹钟';

  @override
  String get permissionSystemAlarmsWhy =>
      '在 iOS 26 及更高版本上，静音模式下闹钟也会响。较早版本会发送重复提醒。';

  @override
  String get battery => '不受限制的电池使用';

  @override
  String get batteryWhy => '防止手机为省电而延迟提醒。';

  @override
  String get backgroundRefresh => '后台刷新';

  @override
  String get backgroundRefreshWhy => '让 iOS 补充后续提醒。';

  @override
  String makerSettings(String maker) {
    return '$maker 后台设置';
  }

  @override
  String get makerSettingsWhy => '这部手机可能会停止后台应用。请允许 Ascend 自行启动。';

  @override
  String get allow => '允许';

  @override
  String get allowed => '已允许';

  @override
  String get open => '打开';

  @override
  String get rescheduleNow => '重新设置全部';

  @override
  String rescheduled(int reminders, int alarms) {
    return '已设置 $reminders 个提醒和 $alarms 个闹钟';
  }

  @override
  String get diagnostics => '接下来';

  @override
  String scheduledCount(int count) {
    return '这部手机上已设置 $count 个';
  }

  @override
  String get fastingToday => '今天封斋吗？';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get fasting => '封斋中';

  @override
  String get changeAnswer => '更改回答';

  @override
  String get northShort => '北';

  @override
  String get preview => '预览';

  @override
  String get notificationTextHint => '通知文字大小跟随手机的显示字号。';

  @override
  String get notificationIcon => '通知图标';

  @override
  String get iconMoon => '今晚的月亮';

  @override
  String get iconPrayer => '下一次礼拜';

  @override
  String get iconSymbol => 'Ascend 标志';

  @override
  String get appIcon => '应用图标';

  @override
  String get iconGraphite => '石墨';

  @override
  String get iconCobalt => '钴蓝';

  @override
  String get iconNavy => '藏青';

  @override
  String get iconWhite => '白色';

  @override
  String get iconBlack => '黑色';

  @override
  String get iconEmerald => '祖母绿';

  @override
  String get iconDome => '圆顶';

  @override
  String get iconCrescent => '新月';

  @override
  String get iconGateway => '拱门';

  @override
  String get iconStar => '星形';

  @override
  String get appIconHint => '离开应用后不久，新图标就会出现。';

  @override
  String get notificationColor => '通知颜色';

  @override
  String get iftarCountdown => '开斋倒计时';

  @override
  String get iftarCountdownHint => '在您封斋的日子，从晨礼到昏礼。';

  @override
  String get showMoon => '日期旁的月亮';

  @override
  String get reminderLook => '提醒显示的内容';

  @override
  String get reminderCountdownHint => '提前提醒中，距礼拜的剩余时间。';

  @override
  String get popUp => '在屏幕上弹出';

  @override
  String get popUpHint => '关闭时，提醒直接进入通知栏。完整宣礼和闹钟始终会弹出，以便您停止。';

  @override
  String get removeAfter => '多久后移除';

  @override
  String get keepUntilDismissed => '直到划掉';

  @override
  String get colorAmber => '琥珀色';

  @override
  String get colorNeutral => '中性色';

  @override
  String get tryNotification => '试发一条通知';

  @override
  String get notificationsBlocked => 'Ascend 的通知已关闭。请在手机设置中开启。';

  @override
  String get phoneNotificationSettings => '手机通知设置';

  @override
  String get phoneNotificationSettingsHint => '手机也可以分别静音或隐藏每类通知。';

  @override
  String get shownDetails => '小组件显示的内容';

  @override
  String get showHijriDate => '伊斯兰历日期';

  @override
  String get showCity => '城市';

  @override
  String get showSunrise => '列表中包含日出';

  @override
  String get showCountdown => '剩余时间';

  @override
  String get showPrayerList => '所有礼拜时间';

  @override
  String get showPrayerListHint => '需要较宽的小组件，约 4 列。';

  @override
  String get homeWidget => '主屏幕小组件';

  @override
  String get addWidget => '添加到主屏幕';

  @override
  String get addWidgetFailed => '您的主屏幕无法从这里添加。请长按主屏幕并选择“小组件”。';

  @override
  String get background => '背景';

  @override
  String get opacity => '背景不透明度';

  @override
  String get askOnHome => '询问我是否封斋';

  @override
  String get askOnHomeHint => '在计划以外的日子，首页会询问您。回答“是”后，会显示到开斋的倒计时。';

  @override
  String get fastingRemindersHint => '它们会在计划中的日子送达。您在首页表示正在封斋时，也会收到开斋提醒。';

  @override
  String get suhoorReminder => '封斋饭结束前';

  @override
  String get iftarReminder => '开斋前';

  @override
  String get iftarNowReminder => '开斋时';

  @override
  String get fastingDays => '封斋计划';

  @override
  String get fastingDaysHint =>
      '在这些日子，Ascend 默认您封斋，除非您在主屏幕回答“否”。节日和晒肉日永远不包含在内。';

  @override
  String get fastMondayThursday => '周一和周四';

  @override
  String get fastWhiteDays => '白日斋';

  @override
  String get suhoor => '封斋饭';

  @override
  String get iftar => '开斋';

  @override
  String suhoorEndsIn(String time) {
    return '封斋饭还有 $time 结束';
  }

  @override
  String iftarIn(String time) {
    return '距开斋 $time';
  }

  @override
  String dayEndsIn(String time) {
    return '距白天结束 $time';
  }

  @override
  String nightEndsIn(String time) {
    return '距夜晚结束 $time';
  }

  @override
  String get breakFast => '可以开斋了';

  @override
  String get remindersOff => '通知设置中的提醒已关闭，因此这些提醒不会送达。';

  @override
  String get fastCompleted => '斋戒完成';

  @override
  String get notFasting => '未封斋';

  @override
  String get nextHolidays => '接下来的节日';

  @override
  String get holidaysHint => '日期由计算得出。当地见月可能使其相差一两天。';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天后',
      one: '明天',
      zero: '今天',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => '倒计时转到下一次礼拜的时间';

  @override
  String get nothingScheduled => '没有任何设置。';

  @override
  String get data => '您的数据';

  @override
  String get exportSettings => '备份';

  @override
  String get exportHint =>
      '将您的全部内容保存为一个文件：设置、位置、闹钟、封斋计划、书签、阅读进度、计数、您添加的声音和应用图标。';

  @override
  String get exported => '备份已保存';

  @override
  String get importSettings => '恢复备份';

  @override
  String get imported => '备份已恢复';

  @override
  String get importFailed => '无法恢复此文件。请选择用“备份”创建的文件。如果它来自更新版本的 Ascend，请先更新应用。';

  @override
  String get resetSettings => '重置设置';

  @override
  String get resetHint => '清除您的封斋计划、时间校正、提醒和所有其他设置。位置、语言、闹钟和书签会保留。';

  @override
  String get about => '关于';

  @override
  String get support => '支持开发';

  @override
  String get supportHint => '自愿支持 · 打开 patreon.com';

  @override
  String get supportMission => 'Ascend 对所有人免费，没有广告，也无需账户。如果它对您有帮助，您可以资助它的开发。';

  @override
  String get supportFree => '所有功能均免费。支持完全自愿，不会在应用中解锁任何内容。';

  @override
  String get openPatreon => '打开 Patreon';

  @override
  String get supportThanks => '很高兴今天帮到了您';

  @override
  String get supportAsk => 'Ascend 对所有人免费。如果您愿意，可以帮助它一直免费下去。';

  @override
  String get maybeLater => '以后再说';

  @override
  String get supportLater => '我们不会再询问。您随时可以在设置中找到它。';

  @override
  String get version => '版本';

  @override
  String get licenses => '许可';

  @override
  String get credits => '致谢';

  @override
  String get offlinePromise => 'Ascend 完全在您的手机上运行，从不连接互联网。';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyPolicyHint => '英文 · 在浏览器中打开';

  @override
  String get welcome => '欢迎使用 Ascend';

  @override
  String get whereAreYou => '您在哪里？';

  @override
  String get locationReason => '礼拜时间取决于您的位置。位置信息只保留在这部手机上。';

  @override
  String get howCalculated => '如何计算时间？';

  @override
  String get methodReason => '这是您所在地区的常用方法。请与您的清真寺核对，必要时更改。';

  @override
  String get stayOnTime => '准时提醒';

  @override
  String get permissionsReason => '请允许以下各项，以免提醒和闹钟延迟。以后可在设置中更改。';

  @override
  String get back => '返回';

  @override
  String get start => '开始';

  @override
  String get channelReminders => '提醒';

  @override
  String get channelSilent => '静音提醒';

  @override
  String get channelAdhan => '完整宣礼';

  @override
  String get repeatWeekly => '每周';

  @override
  String get repeatInterval => '每隔几天';

  @override
  String get repeatMonthly => '每月';

  @override
  String get repeatDates => '选定日期';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 周',
      one: '每周',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 天',
      one: '每天',
    );
    return '$_temp0';
  }

  @override
  String get howOften => '频率';

  @override
  String get startingOn => '开始于';

  @override
  String monthlyOn(String days) {
    return '每月：$days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return '每个伊斯兰历月：$days';
  }

  @override
  String get hijriMonths => '使用伊斯兰历月份';

  @override
  String get monthDayHint => '没有所选日期的月份会跳过。';

  @override
  String get addDate => '添加日期';

  @override
  String get removeDate => '移除此日期';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个日期',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => '每天使用不同时间';

  @override
  String get noUpcoming => '没有即将到来的日期。请至少选择一天。';

  @override
  String get clockTime => '时钟时间';

  @override
  String get ringAt => '响铃时间';

  @override
  String get duha => '上午拜';

  @override
  String get fajrEnded => '晨礼时间已结束';

  @override
  String get otherTimes => '其他时间';

  @override
  String get duhaHint => '上午拜约在日出后 15 分钟开始，约在太阳过中天前 10 分钟结束。';

  @override
  String get monochrome => '单色';

  @override
  String get tasbeeh => '记主词计数器';

  @override
  String get tasbeehHint => '计数记主词，并附出处';

  @override
  String get beforeSleep => '睡前';

  @override
  String get goal => '我的目标';

  @override
  String get noGoal => '无目标';

  @override
  String get noNarratedCount => '没有传述规定次数，因此目标由您自己选择。';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已完成 $count 轮',
      zero: '尚未完成一轮',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return '今天：$count';
  }

  @override
  String get undoCount => '撤销一次';

  @override
  String get moon => '月亮';

  @override
  String get moonNew => '新月';

  @override
  String get moonWaxingCrescent => '蛾眉月';

  @override
  String get moonFirstQuarter => '上弦月';

  @override
  String get moonWaxingGibbous => '盈凸月';

  @override
  String get moonFull => '满月';

  @override
  String get moonWaningGibbous => '亏凸月';

  @override
  String get moonLastQuarter => '下弦月';

  @override
  String get moonWaningCrescent => '残月';

  @override
  String moonLit(String percent) {
    return '照亮 $percent';
  }

  @override
  String get nextPhases => '接下来的月相';

  @override
  String get moonHint => '按您的时区计算。伊斯兰历月份从见到新月牙开始，比天文新月晚一天或更久，因此日期略有不同。';

  @override
  String get chooseDhikr => '选择其他记主词';

  @override
  String get hapticStrength => '振动强度';

  @override
  String get hapticMilestones => '仅在计数完成时';

  @override
  String get hapticMilestonesHint => '在一句或一轮结束时振动，而不是每次计数都振动。';

  @override
  String get hapticHint => '静音模式下不会振动。';

  @override
  String get hapticUnsupported => '此设备无法振动。';

  @override
  String resetToDefault(String label) {
    return '重置$label';
  }

  @override
  String get motionAndProgress => '动画与进度';

  @override
  String get animationSpeed => '动画速度';

  @override
  String get progressThickness => '进度条粗细';

  @override
  String get tapToTry => '点按数字试试';

  @override
  String get alarmVolume => '闹钟音量';

  @override
  String get adhanVolume => '您添加的声音的音量';

  @override
  String get volumeHint => '100% 与手机的闹钟音量一样响。';

  @override
  String get listen => '试听';

  @override
  String get custom => '自定义';

  @override
  String numberRange(String min, String max) {
    return '$min 至 $max';
  }

  @override
  String get arabicFont => '阿拉伯文字体';

  @override
  String get interfaceFont => '应用字体';

  @override
  String get phoneFont => '手机字体';

  @override
  String get defaultLabel => '默认';

  @override
  String get fontSample => '最美的言语是记念真主。';

  @override
  String get interfaceFontHint => '用于菜单、标题和译文。不含阿拉伯字母的字体会用手机字体显示阿拉伯文。';

  @override
  String get quranFontHint => '仅列出包含奥斯曼体全部符号的字体。';

  @override
  String get minutesUnit => '分钟';

  @override
  String get hapticFollow => '跟随手机的触感振动';

  @override
  String get hapticFollowHint => '如果手机设置中关闭了触感振动，计数时也不会振动。';

  @override
  String get deliveryVibrate => '仅振动';

  @override
  String get vibration => '振动';

  @override
  String get vibrationBrief => '短';

  @override
  String get vibrationNormal => '标准';

  @override
  String get vibrationLong => '长';

  @override
  String get vibrationPulsing => '脉冲';

  @override
  String get dnd => '礼拜时静音';

  @override
  String get dndSwitch => '礼拜时让手机静音';

  @override
  String get dndHint => '每次礼拜时开启勿扰，之后关闭。如果是您自己开启的，则保持开启。';

  @override
  String get dndPrayers => '礼拜';

  @override
  String get dndStart => '宣礼后多久开始';

  @override
  String get dndLength => '持续';

  @override
  String dndFromAdhan(String length) {
    return '从宣礼起，$length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return '宣礼后 $minutes，$length';
  }

  @override
  String dndFromIqama(String length) {
    return '从成拜起，$length';
  }

  @override
  String dndFromSermon(String length) {
    return '从呼图白起，$length';
  }

  @override
  String get dndTarawih => '霄礼连同间歇拜持续';

  @override
  String get dndTarawihHint => '仅在斋月。关闭时与平日相同。';

  @override
  String get dndTimesHint => '设置了成拜时间时从那时开始。点按某个礼拜可单独设置时间。';

  @override
  String get dndAllows => '仍可打扰的内容';

  @override
  String get dndPriority => '手机允许的内容';

  @override
  String get dndAlarmsOnly => '仅闹钟';

  @override
  String get dndAllowsHint => '请在手机的勿扰设置中选择联系人和应用。此期间 Ascend 的提醒保持静音。';

  @override
  String get permissionDnd => '勿扰权限';

  @override
  String get permissionDndWhy => '让 Ascend 开启和关闭勿扰。';

  @override
  String get dndTurnsOn => '勿扰开启';

  @override
  String get dndTurnsOff => '勿扰关闭';

  @override
  String get readingLayout => '版式';

  @override
  String get layoutFlowing => '连续文本';

  @override
  String get pageColor => '页面颜色';

  @override
  String get pageApp => '跟随应用';

  @override
  String get pageSepia => '复古棕';

  @override
  String get pageNight => '暖色深色';

  @override
  String get goTo => '前往';

  @override
  String get page => '页';

  @override
  String get textAndPage => '文字与页面';

  @override
  String get copyVerse => '复制经文';

  @override
  String get copied => '已复制';

  @override
  String get highLatitudeHint => '换一种短夜选项也许可以解决。';

  @override
  String get openCalculation => '打开礼拜时间算法';

  @override
  String hoursShort(int count) {
    return '$count 小时';
  }

  @override
  String minutesShort(int count) {
    return '$count 分';
  }

  @override
  String secondsShort(int count) {
    return '$count 秒';
  }

  @override
  String get firstReading => '我的阅读';

  @override
  String get readings => '阅读计划';

  @override
  String get readingsHint => '从首页打开古兰经会记住您的位置并计入目标。打开章节、书签或搜索结果不会改变任何内容。';

  @override
  String get newReading => '新建阅读';

  @override
  String get editReading => '编辑阅读';

  @override
  String get readingName => '名称';

  @override
  String get readingNameHint => '例如：背诵';

  @override
  String get startsAt => '开始于';

  @override
  String get lastVerseRead => '最后读到的经文';

  @override
  String get surah => '章';

  @override
  String get verse => '节';

  @override
  String get deleteReading => '删除阅读';

  @override
  String get deleteReadingHint => '其位置和进度将被删除。您的目标和连续天数会保留。';

  @override
  String yourPlace(String place) {
    return '您的位置：$place';
  }

  @override
  String get continueLabel => '继续';

  @override
  String get startReading => '开始阅读';

  @override
  String quartersOf(String juz) {
    return '$juz的四分段';
  }

  @override
  String get bookmarkRemoved => '书签已移除';

  @override
  String get accuracyHigh => '精度高';

  @override
  String get accuracyMedium => '精度中等';

  @override
  String get accuracyLow => '精度低';

  @override
  String get accuracyUnknown => '这部手机不报告精度';

  @override
  String accuracyWithin(String degrees) {
    return '误差约 $degrees° 以内';
  }

  @override
  String get calibrateHint => '请拿着手机画几次“8”字，直到精度提高。';

  @override
  String get magnetNearby => '附近可能有磁性物体。请远离金属和扬声器，并取下磁吸保护壳。然后拿着手机画“8”字。';

  @override
  String get compassUnreliable => '暂时不要依赖指南针。';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return '$duration后响铃';
  }

  @override
  String get vibrateOnlyHint => '提醒以振动代替声音或宣礼。闹钟仍会响铃。';

  @override
  String get layoutVerses => '经文列表';

  @override
  String get layoutAyah => '逐节阅读';

  @override
  String get dailyGoal => '每日目标';

  @override
  String get dailyGoalHint => '从首页打开古兰经后读过的经文会计入，每节每天一次。只有您能看到。';

  @override
  String versesToday(String count, String goal) {
    return '今天 $count/$goal 节';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => '今天的目标已完成';

  @override
  String surahFinished(String surah) {
    return '$surah已读完';
  }

  @override
  String get quranFinished => '您已读完整部古兰经';

  @override
  String get quranFinishedDetail => '下一遍阅读现在开始。';

  @override
  String get toYourRight => '向右转';

  @override
  String get toYourLeft => '向左转';

  @override
  String get backToTop => '返回顶部';

  @override
  String get returnToVerse => '返回';

  @override
  String get gregorian => '公历';

  @override
  String get hijri => '伊斯兰历';

  @override
  String get monthTitle => '本月时间';

  @override
  String get downloadTimes => '下载礼拜时间';

  @override
  String get ownPeriod => '其他时段';

  @override
  String get filePdf => '可打印的 PDF';

  @override
  String get fileCalendar => '日历应用';

  @override
  String get fileCalendarHint => '将每次礼拜加入您的日历。在此更改地点或计算方法后，已加入的条目不会变化。';

  @override
  String get importHint => '将替换这部手机上的设置、闹钟、书签和进度。';

  @override
  String get prayerTimes => '礼拜时间';

  @override
  String get saveAthkar => '收藏这些记主词';

  @override
  String get saved => '已收藏';

  @override
  String get share => '分享';

  @override
  String get asImage => '以图片分享或保存';

  @override
  String get imageSquare => '方形';

  @override
  String get imagePortrait => '竖版';

  @override
  String get imageStory => '快拍';

  @override
  String get translation => '译文';

  @override
  String get translationHint => '英语译文，显示在古兰经、记主词和计数器的阿拉伯文下方。';

  @override
  String get translationByTap => '在连续文本中，点按经文即可阅读译文。';

  @override
  String get transliteration => '拉丁字母注音';

  @override
  String get reward => '回赐';

  @override
  String get transliterationHint => '用拉丁字母标出阿拉伯文读音，适用于计数器以及早晨、傍晚和礼拜后的记主词。';

  @override
  String get belowArabic => '阿拉伯文下方';

  @override
  String get sizeBelowArabic => '阿拉伯文下方文字大小';

  @override
  String get rewardHint => '圣训所许诺的回赐，或相关说明。';

  @override
  String get meaningAndTafsir => '含义与经注';

  @override
  String get textColor => '文字颜色';

  @override
  String get alignLeft => '左对齐';

  @override
  String get alignCenter => '居中';

  @override
  String get alignRight => '右对齐';

  @override
  String get fileFailed => '操作失败。手机存储空间可能已满。';

  @override
  String get gradeSahih => '确凿(Sahih)';

  @override
  String get gradeHasan => '良好(Hasan)';

  @override
  String get companionWords => '圣门弟子之言';

  @override
  String get openSource => '在浏览器中打开来源';

  @override
  String get noBrowser => '此手机上没有可打开该链接的应用。';

  @override
  String get narratedIn => '圣训出处';

  @override
  String get suggestions => '建议';

  @override
  String get topicDaily => '日常生活';

  @override
  String get topicFood => '饮食与斋戒';

  @override
  String get topicHajj => '朝觐与宰牲';

  @override
  String get topicHardship => '忧虑与护佑';

  @override
  String get topicIllness => '疾病与死亡';

  @override
  String get topicPeople => '待人与聚会';

  @override
  String get topicPraise => '求恕与赞美';

  @override
  String get topicPrayer => '礼拜与清真寺';

  @override
  String get topicSleep => '睡眠与醒来';

  @override
  String get topicTravel => '旅行';

  @override
  String get topicWeather => '天气与新月';

  @override
  String get unsaveAthkar => '取消收藏';

  @override
  String untilNext(String prayer) {
    return '距$prayer';
  }

  @override
  String inTime(String time) {
    return '还有$time';
  }

  @override
  String beginsAt(String time) {
    return '$time 开始';
  }

  @override
  String get widgetNextHint => '下一次礼拜、时间和剩余时间。';

  @override
  String get widgetDay => '今日礼拜';

  @override
  String get widgetDayHint => '五次礼拜的时间，并标出下一次。';

  @override
  String get timesNeedUpdate => '时间需要更新';

  @override
  String get tapToOpen => '点按以打开 Ascend';

  @override
  String get chooseCity => '选择您的城市';

  @override
  String get deleteAlarm => '删除闹钟';

  @override
  String get sortAlarms => '闹钟排序';

  @override
  String get sortNextRing => '下一个响铃';

  @override
  String get sortTimeOfDay => '一天中的时间';

  @override
  String get sortName => '名称';

  @override
  String get sortAdded => '添加日期';

  @override
  String get soonestFirst => '最近的在前';

  @override
  String get latestFirst => '最晚的在前';

  @override
  String get earliestFirst => '最早的在前';

  @override
  String get nameUp => 'A 到 Z';

  @override
  String get nameDown => 'Z 到 A';

  @override
  String get oldestFirst => '最旧的在前';

  @override
  String get newestFirst => '最新的在前';

  @override
  String get testAlarm => '测试闹钟';

  @override
  String get testAlarmHint => '使用上面的声音和选项响铃一次，与您的闹钟完全相同。您的闹钟不会改变。锁定手机即可查看锁屏效果。';

  @override
  String get testDelay => '多久后响铃';

  @override
  String get startTest => '开始测试';

  @override
  String get cancelTest => '取消测试';

  @override
  String get alarmProblems => '可能妨碍闹钟的因素';

  @override
  String get noAlarmProblems => '未发现会妨碍闹钟的因素。';

  @override
  String get alarmVolumeLow => '闹钟音量已调到最低';

  @override
  String get alarmVolumeLowWhy => '您可能听不到闹钟。请在手机的声音设置中调高。';

  @override
  String get alarmsSilenced => '勿扰模式阻止了闹钟';

  @override
  String get alarmsSilencedWhy => '此模式这样开启时，闹钟不会发声。请在其设置中允许闹钟。';

  @override
  String get alarmScreenBlocked => '闹钟通知受限';

  @override
  String get alarmScreenBlockedWhy => '响铃的闹钟可能不会显示在锁屏上。';

  @override
  String get sharedWithMorning => '同时计入早晨记主词。';

  @override
  String get compassName => '指南针';

  @override
  String metersShort(String number) {
    return '$number 米';
  }

  @override
  String kilometersShort(String number) {
    return '$number 公里';
  }

  @override
  String get qiblaTooClose => '离克尔白太近，无法据此确定方向。';

  @override
  String fastNext(String date) {
    return '下次封斋：$date';
  }

  @override
  String get fastNone => '没有计划的日子';

  @override
  String get repeatYearly => '每年';

  @override
  String get fastDawud => '达乌德斋';

  @override
  String get fastDawudHint => '封斋一天，停一天';

  @override
  String get fastWhiteDaysHint => '伊历每月 13、14、15 日';

  @override
  String get fastShawwal => '闪瓦鲁月六日斋';

  @override
  String get fastShawwalHint => '计划在 2 日至 7 日，可在下方调整。';

  @override
  String get fastAshura => '阿舒拉日及其前一天';

  @override
  String get fastDayByDay => '逐日选择';

  @override
  String get fastDayByDayHint => '计划中的日子已标出。点按某天即可添加或移除。';

  @override
  String get fastUndoDays => '撤销对单日的更改';

  @override
  String get fastFridayHint => '周五封斋时，连同前一天或后一天一起封。';

  @override
  String get noFastingDay => '这一天不封斋';

  @override
  String get fastBeforeRamadanHint => '斋月前一两天不封斋，平时习惯在那天封斋的人除外。';

  @override
  String get fastEveryDayHint => '不宜天天封斋。最好的斋戒是隔日封斋。';

  @override
  String get fastArafahHint => '适用于未在朝觐的人';

  @override
  String get sunset => '日落';

  @override
  String get sunHighest => '正午太阳最高时';

  @override
  String get afterFajrPrayer => '晨礼之后';

  @override
  String get afterAsrPrayer => '晡礼之后';

  @override
  String get forbiddenTimes => '禁止礼拜的时间';

  @override
  String noVoluntaryUntil(String time) {
    return '$time 之前不礼副功拜';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return '$prayer之后，$time 前不礼副功拜';
  }

  @override
  String get forbiddenTimesHint =>
      '这是指副功拜。多数学者认为，延误的主命拜此时仍应礼。对于有缘由的礼拜（如庆贺清真寺拜），学者意见不一。';

  @override
  String get forbiddenMinutesHint => '日出、正午和日落的分钟数为估算值。';

  @override
  String get whichPrayersAllowed => '哪些礼拜可以做？';

  @override
  String get isAllowed => '允许';

  @override
  String get isNotAllowed => '不允许';

  @override
  String get notAtThreeTimes => '日出、正午和日落时不可';

  @override
  String get allFourSchools => '四大学派';

  @override
  String get schoolsButHanafi => '马立克、沙斐仪、罕百里学派';

  @override
  String get schoolHanafi => '哈乃斐学派';

  @override
  String get schoolsButShafii => '哈乃斐、马立克、罕百里学派';

  @override
  String get shafiiAndOthers => '沙斐仪学派，以及伊本·泰米叶、伊本·盖伊姆、伊本·巴兹和伊本·欧赛敏';

  @override
  String get todaysAsr => '当天的晡礼，日落时也可以';

  @override
  String get todaysAsrNote => '日落前礼到一拜的人就赶上了晡礼。但不要拖到那时。';

  @override
  String get funeralAfterFajrAsr => '晨礼和晡礼后的殡礼';

  @override
  String get funeralNote => '日出、正午和日落时，各学派看法不同。';

  @override
  String get missedPrayer => '错过的主命拜';

  @override
  String get missedPrayerNote => '忘记礼拜的人，想起时就补礼。';

  @override
  String get prayerWithReason => '有缘由的副功拜';

  @override
  String get prayerWithReasonNote => '例如进清真寺时的两拜，或日月食拜。';

  @override
  String get otherVoluntary => '其他副功拜';

  @override
  String get otherVoluntaryNote => '在这些时间之前或之后礼。';

  @override
  String get forbiddenExceptions => '例外';

  @override
  String get middayMaliki => '马立克学派不把正午算作禁时，沙斐仪学派在主麻日不算。';

  @override
  String get meccaExceptions => '在麦加，沙斐仪学派允许随时礼拜。罕百里学派允许环绕天房后的两拜。';

  @override
  String get whyForbidden => '为什么是这些时间？';

  @override
  String get whyForbiddenText => '日出和日落时，拜太阳的人向它叩头；正午时火狱被点燃。先知 ﷺ 是这样解释的。';

  @override
  String get forbiddenSummaryNote =>
      '科威特《教法百科》（第7卷）和 dorar.net 教法百科的简要总结。本页未经学者审阅。请遵循自己的学派，或请教有知识的人。';

  @override
  String exportedWithout(String names) {
    return '备份已保存。因文件过大而未包含：$names';
  }

  @override
  String get month => '月份';

  @override
  String hijriDays(String days, String month) {
    return '$month$days日';
  }

  @override
  String get yearDayHint => '该月没有这一天的年份会跳过。';

  @override
  String get tryAgain => '重试';

  @override
  String get settingsLostTitle => '部分设置已损坏';

  @override
  String get settingsLostBody =>
      '这些设置无法读取，已恢复为默认值。您的闹钟、书签和阅读进度没有改变。请检查您的城市和提醒。';

  @override
  String get damagedAlarms => '部分已保存的闹钟已损坏，不会响铃。请删除后重新设置。';

  @override
  String get deleteDamagedAlarms => '删除损坏的闹钟';

  @override
  String get alarmsNotLoaded => '无法加载闹钟。请关闭 Ascend 后重新打开。';

  @override
  String get planFailed => '无法更新提醒和闹钟';

  @override
  String get planFailedHint => '已设置的仍会响铃。点按重试。';

  @override
  String get errorLog => '分享错误日志';

  @override
  String get errorLogHint => '有助于查找问题。在您分享之前，它只保留在此手机上。';

  @override
  String get startFailed => 'Ascend 无法启动';

  @override
  String get startFailedHint => '没有删除任何内容。请重试或重启手机。';

  @override
  String get exportFailed => '无法保存备份。';

  @override
  String get soundFailed => '无法添加此文件。请尝试其他音频文件。';

  @override
  String deleteSound(String name) {
    return '删除“$name”？';
  }

  @override
  String deleteSoundHint(String sound) {
    return '使用它的提醒和闹钟将改为播放“$sound”。';
  }

  @override
  String get deleteLabel => '删除';

  @override
  String get remindersAreOff => '提醒已关闭';

  @override
  String get turnOn => '打开';

  @override
  String get bellOneDay => '仅限这一天。之后恢复您的设置。';

  @override
  String get restore => '恢复';

  @override
  String backupFrom(String date) {
    return '此备份的日期是$date。';
  }

  @override
  String get undoForDays => '7 天内可以在这里撤销。';

  @override
  String get resetConfirm =>
      '斋戒计划、时间修正、成拜时间、提醒、应用外观和所有其他设置都会恢复默认。您的位置、语言、闹钟、书签、阅读进度和计数会保留。';

  @override
  String get undoReplace => '撤销恢复或重置';

  @override
  String backFrom(String date) {
    return '一切会回到$date时的状态。';
  }

  @override
  String get undone => '一切已恢复原样';

  @override
  String get backupPrivate => '任何拿到此文件的人都能读取其中内容，包括您的位置。';

  @override
  String get notSaved => '更改未保存';

  @override
  String get keepEditing => '继续编辑';

  @override
  String get notLoaded => '无法加载此内容。';

  @override
  String get timeZoneUnknown => '请从列表中选择时区。';

  @override
  String get startAgainHint => '这组记主词的所有计数都会清零。';

  @override
  String get wrongAnswer => '不正确，请再试一次。';

  @override
  String get colorGreen => '绿色';

  @override
  String get colorBlue => '蓝色';

  @override
  String get colorPurple => '紫色';

  @override
  String get colorRed => '红色';

  @override
  String get colorOrange => '橙色';

  @override
  String get colorOlive => '橄榄色';

  @override
  String get ownColor => '自选颜色';

  @override
  String get ownPicture => '自选图片';

  @override
  String get pictureFailed => '无法打开此图片。请换一张。';

  @override
  String get accentShades => '应用会据此生成浅色和深色，让文字始终清晰易读。';

  @override
  String get colorTeal => '青色';

  @override
  String get colorPink => '粉色';

  @override
  String get colorYellow => '黄色';

  @override
  String get colorBrown => '棕色';

  @override
  String compassOffBy(String degrees) {
    return '方向仅供参考，可能偏差 $degrees°。';
  }

  @override
  String get qiblaAhead => '克尔白大致在您前方。';

  @override
  String searchLimited(String count) {
    return '仅显示前 $count 节经文。再加一个词可缩小范围。';
  }

  @override
  String get fastDaysUndone => '单日更改已移除';

  @override
  String get settingsReset => '设置已恢复默认';

  @override
  String get resetPage => '重置此页';

  @override
  String get pageReset => '此页已恢复默认';

  @override
  String get remindersOnHint => '用于礼拜、记主词、封斋和其他时间。';

  @override
  String get remindersOffHint => '不会收到任何提醒。闹钟仍会响铃，倒计时也会保留。';

  @override
  String offsetBefore(String offset) {
    return '提前 $offset';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset后';
  }

  @override
  String get silentHint => '送达时没有声音和振动。';

  @override
  String get soundHint => '手机处于静音或勿扰模式时不会发出声音。';

  @override
  String get adhanHint => '礼拜时间到时播放您的完整录音。可在通知中停止。';

  @override
  String get addAdhanHint => '想听宣礼，请在“声音”中添加您自己的录音。';

  @override
  String get ownSoundsHint => '用于宣礼和您添加的其他声音。100% 与手机铃声一样响。';

  @override
  String get timeLeftHint => '关闭时，只显示礼拜时间。';

  @override
  String get expandHint => '在通知上向下滑动即可查看。';

  @override
  String get removeAfterHint => '提前送达的提醒也会在时间到时消失。';

  @override
  String changeTo(String mode) {
    return '更改为$mode';
  }

  @override
  String get methodHint => '主要影响晨礼和宵礼。请选择您的清真寺使用的方法。';

  @override
  String get madhabHint => '各教法学派对晡礼开始时间看法不同。哈乃斐派较晚。';

  @override
  String get shortNightsHint => '适用于远离赤道的地区，那里夏天可能不会完全天黑。';

  @override
  String get adjustmentsHint => '适用于总是早几分钟或晚几分钟的清真寺。提醒和闹钟也会随之调整。';

  @override
  String get gpsHint => '您的位置只保存在这部手机上。';

  @override
  String get travelOnHint => '您在其他地方打开 Ascend 时，时间会自动更新。';

  @override
  String get travelNeedsGps => '点按“使用我的位置”后才会生效。';

  @override
  String zoneOf(String city) {
    return '$city 时间';
  }

  @override
  String get coordinatesHint => '用于列表中没有的地方。南纬和西经为负数。';

  @override
  String get alarmDefaultsShared => '音量和轻声开始适用于所有闹钟。';

  @override
  String get volumeRampHint => '闹钟会在这段时间内逐渐变响，而不是一开始就用最大音量。';

  @override
  String get challengeHint => '半睡半醒时更难完成。稍后提醒不需要这样做。';

  @override
  String get anchorHint => '每天随此时间变化。';

  @override
  String get labelHint => '响铃时显示。';

  @override
  String get noSnoozeHint => '闹钟没有稍后提醒按钮。';

  @override
  String get snoozeLimitHint => '闹钟若 10 分钟无人停止，会自动稍后再响，直到用完这些次数。';

  @override
  String get hijriMonthsHint => '依照您的伊斯兰历设置。';

  @override
  String get widgetLook => '两个小组件的外观';

  @override
  String opacityHint(String percent) {
    return '$percent 时会透出您的壁纸。';
  }

  @override
  String get morningEndsHint => '首页会从晨礼到此时间显示早晨记主词。';

  @override
  String get eveningHint => '首页会在这两个时间之间显示傍晚记主词。';

  @override
  String arrivesAfter(String prayer) {
    return '在$prayer后送达。';
  }

  @override
  String get tapOpensAthkar => '点按即可打开记主词。';

  @override
  String get athkarSoundHint => '声音和振动与通知设置中的“所有礼拜”相同。';

  @override
  String get dailyResetOffHint => '计数会保留，直到您选择“重新开始”。记主词计数器仍会在晨礼时清零。';

  @override
  String get counterSettings => '计数器设置';

  @override
  String get keepAwakeHint => '会更耗电。';

  @override
  String get goToPageOrJuz => '前往某页或某卷';

  @override
  String get languageHint => '用于应用、通知和小组件。';

  @override
  String showsTime(String time) {
    return '显示为 $time。';
  }

  @override
  String get firstWeekdayHint => '用于日历和星期列表。';

  @override
  String get thicknessHint => '用于记主词和古兰经的进度条和圆环。';

  @override
  String get animationSpeedHint => '数值越高越快。手机开启减弱动态效果时没有动画。';

  @override
  String get calendarSystemHint => '两者可能相差一两天。';

  @override
  String get rescheduleHint => '如果有提醒没有送达，请试试这个。您的设置保持不变。';

  @override
  String get nothingReplaced => '未作任何更改，因为无法保存用于撤销的副本。请释放一些存储空间后重试。';

  @override
  String get undoFailed => '无法撤销。';

  @override
  String get qiblaNeedsPlace => '选择您的位置以查看朝向。';

  @override
  String get satellites => '卫星';

  @override
  String get satellitesSearching => '正在搜索';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return '误差约 $distance · 使用 $used/$inView 颗';
  }

  @override
  String satellitesWithin(String distance) {
    return '误差约 $distance。本手机不提供所用卫星的数量。';
  }

  @override
  String satellitesInView(String inView) {
    return '可见:$inView。在室外或窗边效果最好。';
  }

  @override
  String satellitesLastPosition(String time) {
    return '距上次定位:$time';
  }

  @override
  String satellitesWithout(String degrees) {
    return '没有卫星时,此处的朝向误差最多可达 $degrees°。';
  }

  @override
  String get satellitesNotAllowed => '允许使用精确位置才能使用卫星。位置只保留在本手机上。';

  @override
  String get satellitesOff => '本手机的定位已关闭。点按即可开启。';

  @override
  String get satellitesUnavailable => '本手机无法接收卫星信号。将使用您选择的地点。';

  @override
  String get memorize => '背诵';

  @override
  String get memorizeIntro => '背几节经文，Ascend 会在您忘记之前让它们再次出现。';

  @override
  String get memorizeTeacher => 'Ascend 听不到您的声音。请跟老师学习发音。';

  @override
  String get memorizeChoose => '选择要背诵的内容';

  @override
  String get memorizeNone => '从一个短章开始';

  @override
  String ofVerses(String count, String total) {
    return '$count/$total 节';
  }

  @override
  String get addVerses => '添加经文';

  @override
  String get someVerses => '经文';

  @override
  String get fromVerse => '起始节';

  @override
  String get toVerse => '结束节';

  @override
  String get knowAlready => '这些我已经会背';

  @override
  String knowAlreadyHint(int count) {
    return '它们会在接下来的 $count 天里陆续出现供您复习。';
  }

  @override
  String get memorizeFromHere => '从这里开始背诵';

  @override
  String get alreadyOnList => '这些经文已在您的列表中。';

  @override
  String versesAdded(String place) {
    return '$place已加入您的列表';
  }

  @override
  String get stopReviewing => '停止复习';

  @override
  String stopReviewingAsk(String place) {
    return '停止复习$place？其进度将被删除。';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place不再复习';
  }

  @override
  String get learnRead => '把这节读几遍，可以的话读出声来。';

  @override
  String get learnEveryOther => '每隔一个词被遮住。请说出整节。';

  @override
  String get learnFirstWord => '只显示第一个词。';

  @override
  String get learnMemory => '现在凭记忆背诵。';

  @override
  String get learnJoined => '现在连同前一节一起背。';

  @override
  String get nextStep => '下一步';

  @override
  String get again => '再来一次';

  @override
  String get skip => '跳过';

  @override
  String get sayThenUncover => '先说出这节，再揭开它。';

  @override
  String get showNextWord => '显示下一个词';

  @override
  String get showVerse => '显示整节';

  @override
  String get howDidItGo => '背得怎么样？';

  @override
  String get neededHelp => '需要帮助';

  @override
  String get hesitated => '有些犹豫';

  @override
  String get knewIt => '记得';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后再出现',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => '明天再出现';

  @override
  String verseOf(String count, String total) {
    return '第 $count 节，共 $total 节';
  }

  @override
  String get answersSaved => '您目前的回答已保存。';

  @override
  String get coveredWord => '被遮住的词';

  @override
  String coveredVerse(String verse) {
    return '第 $verse 节，已遮住';
  }

  @override
  String get doneForToday => '今天的已完成';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '复习了 $count 节',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '背会 $count 节',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '接下来：$place，$count 天后',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return '接下来：$place，明天';
  }

  @override
  String surahFirm(String surah) {
    return '$surah已牢固';
  }

  @override
  String get close => '关闭';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '复习 $count 节',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '学习 $count 节新经文',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue => '今天没有要复习的。您可以背些新的。';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '明天有 $count 节要复习。',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '约 $count 分钟',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => '未开始';

  @override
  String get hifzLearning => '背诵中';

  @override
  String get hifzNeedsReview => '需要复习';

  @override
  String get hifzFirm => '牢固';

  @override
  String get hifzFirmMeaning => '牢固：每一节都在您的记忆中保持了两周。';

  @override
  String get timePerDay => '每天的时间';

  @override
  String get timePerDayHint => '当复习占满这段时间时，新经文会等待。';

  @override
  String reviewEvery(int count) {
    return '至少每 $count 天复习一遍全部';
  }

  @override
  String get helpedBefore => '带下划线的词以前需要过帮助。';

  @override
  String get hadithAscend => '将对《古兰经》的同伴说：“诵读并上升吧，像你在今世那样从容地诵读。”';

  @override
  String get hadithAscendSource => '提尔米济圣训集 2914';

  @override
  String get hadithConstant => '安拉最喜爱的善功是最持久的，即使它微少。';

  @override
  String get hadithConstantSource => '布哈里圣训集 6464';

  @override
  String get hadithKeepGoing => '你们要经常温习《古兰经》。以掌握我生命的主发誓，它比骆驼挣脱绳索溜走得更快。';

  @override
  String get hadithKeepGoingSource => '布哈里圣训集 5033';

  @override
  String get zad => 'Zad';

  @override
  String get zadLine => '您所读、所背、所念的';

  @override
  String get zadMeaning => 'Zad 意为旅途的干粮。《古兰经》说，最好的干粮是敬畏（黄牛章 197）。';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '读 $count 节',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => '一轮记主，或您的记主词';

  @override
  String get carryOn => '从您停下的地方继续。';

  @override
  String progressOf(String count, String total) {
    return '$count/$total';
  }

  @override
  String get yourSurahs => '您的 114 章';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '节已读',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '节已背会',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => '最近 5 周';

  @override
  String get restDayHint => '每周漏掉一天不会中断您的连续天数。';

  @override
  String get showZad => '显示 Zad';

  @override
  String get zadHidden => '已在各处隐藏。您的进度会保留。';

  @override
  String get dhikrThird => '将记主作为第三步';

  @override
  String stepsDoneToday(String done, String total) {
    return '今天已完成 $done/$total 步';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah，$state，$verses';
  }

  @override
  String get showOnHome => '在首页显示';

  @override
  String get showOnHomeHint => '今天完成后，这一行会消失。';

  @override
  String get pause => '暂停';

  @override
  String get pauseHint => '复习会等待，也不会有提醒。您的天数会保留。';

  @override
  String get pauseOpen => '直到我继续';

  @override
  String get pauseUntilDate => '直到某个日期';

  @override
  String get paused => '已暂停。您的天数保持不变。';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '欢迎回来。今天从 $count 节开始。',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway => '当仆人生病或旅行时，会为他记录他居家健康时所做的善功。';

  @override
  String get hadithAwaySource => '布哈里圣训集 2996';

  @override
  String get remindMe => '提醒我';

  @override
  String get remindAfterPrayer => '礼拜之后';

  @override
  String get remindAtTime => '在指定时间';

  @override
  String get remindOnce => '每天最多一次，完成后就不再提醒。';

  @override
  String get remindQuiet => '这个时间在您的安静时段内，因此不会有提醒。';

  @override
  String dueForReview(String place) {
    return '$place 该复习了';
  }

  @override
  String readyToLearn(String place) {
    return '$place 可以开始背诵';
  }

  @override
  String get narrated => '圣训记载';

  @override
  String get yourOwnGoal => '您自己的目标';

  @override
  String get challengeKahf => '山洞章的十节经文';

  @override
  String get challengeKahfTask => '背诵开头十节。';

  @override
  String get challengeBaqara => '黄牛章结尾';

  @override
  String get challengeBaqaraTask => '背诵最后两节。';

  @override
  String get challengeMulk => '国权章';

  @override
  String get challengeMulkTask => '背诵它的30节，每天一节。';

  @override
  String get challengeJuzAmma => '阿玛卷';

  @override
  String get challengeJuzAmmaTask => '背诵其中的37章，不必着急。';

  @override
  String get challengeMonth => '一个月读完《古兰经》';

  @override
  String get challengeMonthTask => '每天约20页。';

  @override
  String get challengeRamadan => '斋月读《古兰经》';

  @override
  String get challengeRamadanTask => '在本月读完全经。';

  @override
  String get challengeSteady => '少而恒';

  @override
  String get challengeSteadyTask => '30天，每天完成一步。';

  @override
  String get challengeFirm => '重新巩固';

  @override
  String get challengeFirmTask => '复习所有需要复习的内容。';

  @override
  String get challengeMornings => '一周晨间记主词';

  @override
  String get challengeMorningsTask => '7天的晨间记主词。';

  @override
  String get challengeLengthHint => '天数只是建议，您可以修改。';

  @override
  String get stopChallenge => '结束挑战';

  @override
  String challengeProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get challengeOver => '天数已到，您完成的部分仍然保留。继续吗？';

  @override
  String get carryOnButton => '继续';

  @override
  String get finishHere => '到此结束';

  @override
  String challengeComplete(String name) {
    return '挑战完成：$name';
  }

  @override
  String get inviteToChallenge => '邀请他人参加此挑战';

  @override
  String inviteMessage(String name, String link) {
    return '$name，在 Ascend 中：$link';
  }

  @override
  String get inviteHint => '链接只包含挑战的名称。';

  @override
  String get unknownChallenge => '您的 Ascend 中没有此挑战。更新应用可能有帮助。';

  @override
  String get milestones => '里程碑';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '背熟$count章',
      one: '背熟第一章',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => '背熟阿玛卷';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '背熟$count卷',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => '背熟全部《古兰经》';

  @override
  String get milestoneTeacher => '请向能够确认的老师背诵。';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '您读完了全部《古兰经》$count遍',
      one: '您读完了全部《古兰经》',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => '第一个里程碑随您的第一章而来。';

  @override
  String get hadithLastTwo => '谁在一夜中诵读黄牛章最后两节，这两节就足够他了。';

  @override
  String get hadithLastTwoSource => '布哈里圣训集 5009，穆斯林圣训集 807';

  @override
  String get hadithKahf => '谁背诵山洞章开头十节，就会受到保护免遭旦扎里之害。';

  @override
  String get hadithKahfSource => '穆斯林圣训集 809';

  @override
  String get hadithMulk => '《古兰经》中有一章三十节，为一个人求情，直到他获得饶恕，那就是国权章。';

  @override
  String get hadithMulkSource => '提尔密济圣训集 2891';

  @override
  String get hadithMonth =>
      '先知 ﷺ 让阿卜杜拉·本·阿慕尔一个月诵完《古兰经》。当他说自己能做得更多时，先知让他七天诵完，不要更短。';

  @override
  String get hadithMonthSource => '布哈里圣训集 5054';

  @override
  String get hadithRamadan => '吉卜利勒在斋月的每个夜晚与先知 ﷺ 相会，和他一起研习《古兰经》。';

  @override
  String get hadithRamadanSource => '布哈里圣训集 1902，穆斯林圣训集 2308';

  @override
  String get challengeLength => '期限';

  @override
  String get challengeRamadanLater => '可在斋月开始。';

  @override
  String get challengeNothingToReview => '目前没有需要复习的内容。';

  @override
  String get editAlarm => '编辑闹钟';

  @override
  String get wakeForFajr => '需要叫您起来做晨礼吗？';

  @override
  String get wakeForFajrReason => '闹钟会一直响，直到您停止它。首页的铃铛只发送通知。';

  @override
  String get wakeForFajrHint => '以后可在“闹钟”中更改。';

  @override
  String get countAnywhere => '点按任意位置即可计数。';

  @override
  String get done => '完成';

  @override
  String get showNames => '显示名称';

  @override
  String get showStars => '显示星形';

  @override
  String get on => '开启';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记主词',
    );
    return '$_temp0';
  }

  @override
  String get onTime => '准时';

  @override
  String get more => '更多';

  @override
  String get chooseDays => '选择日期';

  @override
  String get wholeMonth => '整月';

  @override
  String get firstTenDays => '前10天';

  @override
  String get lastTenDays => '最后10天';

  @override
  String firstTenDaysOf(String month) {
    return '$month前10天';
  }

  @override
  String lastTenDaysOf(String month) {
    return '$month最后10天';
  }

  @override
  String get arrangeHome => '调整首页';

  @override
  String get arrangeHomeHint => '按住首页上的卡片即可移动。';

  @override
  String hideCard(String name) {
    return '隐藏$name';
  }

  @override
  String get halfWidth => '半宽';

  @override
  String get fullWidth => '全宽';

  @override
  String get hiddenCards => '已隐藏的卡片';
}

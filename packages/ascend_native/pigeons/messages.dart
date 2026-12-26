// Regenerate with: dart run pigeon --input pigeons/messages.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/app/ascend/bridge/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'app.ascend.bridge'),
    swiftOut: 'ios/ascend_native/Sources/ascend_native/Messages.g.swift',
    dartPackageName: 'ascend_native',
  ),
)
enum NativeDelivery { silent, standard, adhan, vibrate }

enum NativeVibration { off, brief, normal, long, pulsing }

enum NativeChallenge { none, shake, math }

enum NativeSettingsTarget {
  app,
  notifications,
  exactAlarms,
  fullScreenIntent,
  battery,
  manufacturer,
  doNotDisturb,
  alarmVolume,
  alarmSilence,
  alarmChannel,
}

/// What a short vibration while counting stands for.
enum NativePulse { count, change, milestone, complete }

enum NativeTriggerKind { reminder, alarm, snooze, refresh, silence }

class NativeReminder {
  new({
    required this.id,
    required this.atMs,
    required this.title,
    required this.body,
    required this.delivery,
    required this.vibration,
    required this.soundId,
    required this.volume,
    this.customSoundPath,
    this.targetMs,
    this.page,
  });
  String id;
  int atMs;
  String title;
  String body;
  NativeDelivery delivery;

  /// The page a tap opens, such as "/athkar/morning". Null opens the app as
  /// its icon does. Android only.
  String? page;

  /// The time a reminder in advance is about. Android counts down to it.
  int? targetMs;

  /// Android only.
  NativeVibration vibration;
  String soundId;

  /// Percent of the stream volume, for audio the app plays itself.
  int volume;
  String? customSoundPath;
}

class NativeAlarm {
  new({
    required this.id,
    required this.atMs,
    required this.title,
    required this.body,
    required this.soundId,
    required this.vibrate,
    required this.rampSeconds,
    required this.volume,
    required this.snoozeMinutes,
    required this.maxSnoozes,
    required this.challenge,
    required this.label,
    this.customSoundPath,
    this.moment,
  });
  String id;
  int atMs;

  /// What the alarm is, for a list of alarms.
  String title;
  String body;

  /// What the user calls it. Empty without a name.
  String label;

  /// What the alarm is measured from. While it rings, this stands in place of
  /// "30 minutes before Fajr", which is no longer true once it was snoozed.
  /// Null for a time on the clock.
  NativeMoment? moment;
  String soundId;
  String? customSoundPath;
  bool vibrate;
  int rampSeconds;

  /// Percent of the alarm volume. Android only.
  int volume;
  int snoozeMinutes;
  int maxSnoozes;
  NativeChallenge challenge;
}

class NativeMoment {
  new({required this.atMs, required this.text, required this.untilText});
  int atMs;

  /// Such as "Fajr · 5:40".
  String text;

  /// Such as "until Fajr · 5:40", under the time left.
  String untilText;
}

class NativeTimelineEntry {
  new({
    required this.prayerId,
    required this.name,
    required this.timeText,
    required this.atMs,
    required this.day,
    required this.moonCycle,
  });
  String prayerId;
  String name;
  String timeText;
  int atMs;
  String day;

  /// The moon at that time, from 0 (new) through 0.5 (full) to 1.
  double moonCycle;
}

class NativeHijriLabel {
  new({required this.fromMs, required this.text});
  int fromMs;
  String text;
}

/// Text shown by native UI, already localized by Dart.
class NativeStrings {
  new({
    required this.next,
    required this.snooze,
    required this.dismiss,
    required this.stop,
    required this.shake,
    required this.solve,
    required this.wrongAnswer,
    required this.missedAlarm,
    required this.chooseCity,
    required this.needsUpdate,
    required this.tapToOpen,
    required this.iftar,
    required this.channelReminders,
    required this.channelSilent,
    required this.channelAdhan,
    required this.channelAlarms,
    required this.channelPersistent,
  });
  String next;
  String snooze;
  String dismiss;
  String stop;
  String shake;
  String solve;
  String wrongAnswer;
  String missedAlarm;
  String chooseCity;
  String needsUpdate;
  String tapToOpen;
  String iftar;
  String channelReminders;
  String channelSilent;
  String channelAdhan;
  String channelAlarms;
  String channelPersistent;
}

enum NativeNotificationIcon { moon, prayer, app }

enum NativeWidgetKind { next, day }

enum NativeWidgetTheme { system, dark, light, accent }

/// The colours of a widget, as ARGB.
class NativePalette {
  new({
    required this.background,
    required this.text,
    required this.accent,
    required this.muted,
  });
  int background;
  int text;
  int accent;
  int muted;
}

/// The colours of a [NativeStyle] up to one time of the day.
class NativeDayColors {
  new({
    required this.untilPrayerId,
    required this.accentLight,
    required this.accentDark,
    required this.widgetInLight,
    required this.widgetInDark,
    this.color,
  });

  /// They hold until this prayer, or sunrise.
  String untilPrayerId;
  int? color;
  int accentLight;
  int accentDark;
  NativePalette widgetInLight;
  NativePalette widgetInDark;
}

/// How the notifications and the home screen widgets look. Sizes are in
/// sp, colours are ARGB. Android only.
class NativeStyle {
  new({
    required this.colorFromWallpaper,
    required this.usesWallpaper,
    required this.showCountdown,
    required this.showFasting,
    required this.showMoon,
    required this.icon,
    required this.accentLight,
    required this.accentDark,
    required this.isSouthern,
    required this.showHijri,
    required this.showPlace,
    required this.showSunrise,
    required this.widgetTheme,
    required this.widgetInLight,
    required this.widgetInDark,
    required this.widgetOpacity,
    required this.widgetTextSize,
    required this.widgetShowCountdown,
    required this.widgetShowHijri,
    required this.widgetShowPlace,
    required this.widgetShowPrayers,
    required this.reminderCountdown,
    required this.reminderPopUp,
    required this.reminderOnLockScreen,
    required this.reminderMinutes,
    required this.dayColors,
    this.color,
  });

  /// Behind the small icon. Null leaves it to the system.
  int? color;
  bool colorFromWallpaper;

  /// Countdowns and highlights in notifications, on light and on dark ones.
  int accentLight;
  int accentDark;
  NativeNotificationIcon icon;

  /// South of the equator the moon is lit from the other side.
  bool isSouthern;

  /// The widget takes its accent from the wallpaper where Android offers it.
  bool usesWallpaper;
  bool showCountdown;

  /// Counts down to iftar during a fast.
  bool showFasting;

  /// Tonight's moon beside the date.
  bool showMoon;
  bool showHijri;
  bool showPlace;
  bool showSunrise;
  NativeWidgetTheme widgetTheme;

  /// While the phone is in light and in dark mode. The same twice, unless the
  /// widget follows the phone.
  NativePalette widgetInLight;
  NativePalette widgetInDark;

  /// Background opacity, 0 to 100.
  int widgetOpacity;
  int widgetTextSize;
  bool widgetShowCountdown;
  bool widgetShowHijri;
  bool widgetShowPlace;
  bool widgetShowPrayers;
  bool reminderCountdown;

  /// Whether reminders appear over other apps.
  bool reminderPopUp;
  bool reminderOnLockScreen;

  /// How long a reminder stays. 0 keeps it until it is dismissed.
  int reminderMinutes;

  /// Take the place of the colours above while the day sets them. Otherwise
  /// empty.
  List<NativeDayColors> dayColors;
}

/// A day of fasting, from Fajr to Maghrib.
class NativeFast {
  new({required this.startMs, required this.endMs});
  int startMs;
  int endMs;
}

/// A stretch of time in which the phone does not disturb. Android only.
class NativeSilence {
  new({required this.startMs, required this.endMs});
  int startMs;
  int endMs;
}

class NativePlan {
  new({
    required this.reminders,
    required this.alarms,
    required this.timeline,
    required this.fasts,
    required this.silences,
    required this.silenceAlarmsOnly,
    required this.hijri,
    required this.strings,
    required this.placeName,
    required this.persistentEnabled,
    required this.persistentExpanded,
    required this.persistentOnLockScreen,
    required this.rightToLeft,
    required this.style,
  });
  List<NativeReminder> reminders;
  List<NativeAlarm> alarms;
  List<NativeTimelineEntry> timeline;
  List<NativeFast> fasts;
  List<NativeSilence> silences;

  /// Lets only alarms through, instead of what the phone itself allows.
  bool silenceAlarmsOnly;
  List<NativeHijriLabel> hijri;
  NativeStrings strings;
  String placeName;
  bool persistentEnabled;
  bool persistentExpanded;
  bool persistentOnLockScreen;
  bool rightToLeft;
  NativeStyle style;
}

class NativeStatus {
  new({
    required this.notificationsAllowed,
    required this.exactAlarmsAllowed,
    required this.fullScreenAllowed,
    required this.batteryUnrestricted,
    required this.systemAlarmsSupported,
    required this.doNotDisturbAllowed,
    required this.alarmVolumeLow,
    required this.alarmsSilenced,
    required this.alarmScreenBlocked,
    required this.manufacturer,
  });
  bool notificationsAllowed;
  bool exactAlarmsAllowed;
  bool fullScreenAllowed;

  /// Android: exempt from battery optimization. iOS: background refresh on.
  bool batteryUnrestricted;

  /// Android: always. iOS: AlarmKit is available and authorized.
  bool systemAlarmsSupported;

  /// Android: may turn Do Not Disturb on and off. iOS: never.
  bool doNotDisturbAllowed;

  /// Android: the phone's alarm volume is at its lowest. iOS: never known.
  bool alarmVolumeLow;

  /// Android: Do Not Disturb holds alarms back now. iOS: never known.
  bool alarmsSilenced;

  /// Android: the channel of alarms is turned off or down. iOS: never.
  bool alarmScreenBlocked;
  String manufacturer;
}

class NativePending {
  new({required this.id, required this.atMs, required this.kind});
  String id;
  int atMs;
  NativeTriggerKind kind;
}

enum NativeCalibration { unknown, poor, fair, good }

class NativeHeading {
  new({
    required this.isTrueNorth,
    required this.calibration,
    this.degrees,
    this.errorDegrees,
    this.motion,
  });

  /// Clockwise from true or magnetic north. Null where Dart works it out from
  /// [motion].
  double? degrees;
  bool isTrueNorth;
  NativeCalibration calibration;
  double? errorDegrees;

  /// Android only: iOS does this work itself.
  NativeMotion? motion;
}

/// How the phone lies and the magnetic field around it, as measured.
class NativeMotion {
  new({
    required this.seconds,
    required this.rotation,
    required this.knowsNorth,
    required this.screenDegrees,
    this.field,
    this.bias,
  });

  /// When, on a clock of its own.
  double seconds;

  /// The quaternion x, y, z, w that turns the axes of the phone into those of
  /// a room whose z axis points up.
  List<double> rotation;

  /// Whether the y axis of the room is magnetic north. Otherwise it is where
  /// the gyroscope happened to start, and drifts slowly.
  bool knowsNorth;

  /// How far the picture is turned on the screen: 0, 90, 180 or 270.
  int screenDegrees;

  /// The field along the axes of the phone in microtesla, with the magnetism
  /// of the phone itself in it. Null if there is no news since the last time.
  List<double>? field;

  /// What the system takes for the magnetism of the phone itself.
  List<double>? bias;
}

enum NativeSatelliteState { on, notAllowed, turnedOff, unavailable }

class NativeSatellites {
  new({
    required this.state,
    this.used,
    this.inView,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.ageSeconds,
  });
  NativeSatelliteState state;

  /// How many the last position comes from, and how many are heard. Null
  /// where the system does not tell.
  int? used;
  int? inView;

  /// The last position since listening began, null until there is one.
  double? latitude;
  double? longitude;
  double? accuracyMeters;
  int? ageSeconds;
}

class NativeMagneticField {
  new({
    required this.declination,
    required this.inclination,
    required this.strengthMicrotesla,
  });

  /// Degrees from true north to magnetic north, positive to the east.
  double declination;

  /// Degrees below the horizon, negative above it.
  double inclination;
  double strengthMicrotesla;
}

@HostApi()
abstract class AscendHostApi {
  /// Stores the Dart entry point used by background re-planning.
  void registerBackgroundCallback(int callbackHandle);

  /// Called by the background isolate when its re-plan has finished.
  void backgroundWorkFinished(bool success);

  /// Off the thread that draws, because setting every alarm takes a while.
  @asyncCallback
  void applyPlan(NativePlan plan);
  List<NativePending> pendingTriggers();

  /// Rings [alarm] at its time, beside the plan and in the same way. There is
  /// one test at a time, and a new plan leaves it alone.
  void startAlarmTest(NativeAlarm alarm);
  void cancelAlarmTest();

  @asyncCallback
  NativeStatus status();

  @asyncCallback
  bool requestNotificationPermission();

  /// iOS 26+: asks for AlarmKit access. Android: always true.
  @asyncCallback
  bool requestAlarmPermission();

  /// Whether the phone writes times of day with 24 hours.
  bool uses24Hours();

  void openSettings(NativeSettingsTarget target);
  void previewSound(String soundId, String? customSoundPath, int volume);
  void stopPreview();

  /// Gives a short vibration. [strength] is 1 to 100. With [followSystem],
  /// only while touch vibration is on in the system settings.
  void vibrate(NativePulse pulse, int strength, bool followSystem);

  /// Lets the user feel a reminder vibration. Android only.
  void previewVibration(NativeVibration vibration);
  bool canVibrate();

  /// Shows [reminder] now, as the stored plan would. Android only.
  void showReminder(NativeReminder reminder);

  /// The app icon the user chose. Null where there is no choice. Android
  /// changes it once the app is out of sight.
  String? appIcon();

  @asyncCallback
  void setAppIcon(String name);

  void setKeepScreenOn(bool enabled);

  /// Android only: Flutter's own calls are ignored since Android 16.
  void showStatusBar(bool visible);

  /// Android: asks the launcher to add the widget. False when it cannot.
  bool requestPinWidget(NativeWidgetKind kind);

  /// Compass headings while something listens.
  @asyncCallback
  Stream<NativeHeading> headings();

  /// Satellites and the position from them while something listens. Asks for
  /// no permission.
  @asyncCallback
  Stream<NativeSatellites> satellites();

  /// The Earth's magnetic field now. Null where the system has no model of it.
  NativeMagneticField? magneticField(double latitude, double longitude);
}

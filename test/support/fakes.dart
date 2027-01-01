import 'dart:async';
import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/tz_zone_service.dart';
import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/core/error_log.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/result.dart';
import 'package:ascend/core/services.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/data/sqlite_alarm_repository.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/replanner.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/domain/satellites.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:ascend/platform/user_files.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final zones = TzZoneService();

const algiers = Place(
  point: GeoPoint(36.7538, 3.0588),
  zoneId: 'Africa/Algiers',
  name: 'Algiers',
  arabicName: 'الجزائر',
  countryCode: 'DZ',
  source: LocationSource.city,
);

const newYork = Place(
  point: GeoPoint(40.7143, -74.006),
  zoneId: 'America/New_York',
  name: 'New York City',
  countryCode: 'US',
  source: LocationSource.city,
);

/// The instant when clocks in [zone] show the given wall time.
DateTime local(String zone, int y, int mo, int d, int h, [int mi = 0]) =>
    zones.instantAt(CivilDate(y, mo, d), MinuteOfDay(h * 60 + mi), zone);

PrayerSchedule scheduleIn(
  Place place, {
  CalculationSettings settings = const CalculationSettings(),
  PrayerTimesCalculator calculator = const AdhanDartCalculator(),
}) => PrayerSchedule(
  calculator: calculator,
  place: place,
  settings: settings,
  zones: zones,
);

final class FixedClock implements Clock {
  new(this.now);
  DateTime now;

  @override
  DateTime nowUtc() => now;
}

/// Returns the same wall-clock times every day, so expectations are exact.
final class FixedTimesCalculator implements PrayerTimesCalculator {
  const new(this.zoneId);
  final String zoneId;

  /// Minutes after local midnight.
  static const Map<Prayer, int> times = {
    Prayer.fajr: 5 * 60,
    Prayer.sunrise: 6 * 60 + 30,
    Prayer.dhuhr: 12 * 60 + 30,
    Prayer.asr: 15 * 60 + 45,
    Prayer.maghrib: 18 * 60 + 10,
    Prayer.isha: 19 * 60 + 40,
  };

  @override
  Result<PrayerDay> compute({
    required CivilDate date,
    required DateTime noon,
    required GeoPoint point,
    required CalculationSettings settings,
  }) => Ok(
    PrayerDay(
      date: date,
      times: {
        for (final e in times.entries)
          e.key: zones.instantAt(date, MinuteOfDay(e.value), zoneId),
      },
      midnight: zones.instantAt(date, const MinuteOfDay(23 * 60 + 35), zoneId),
      lastThird: zones.instantAt(
        date.addDays(1),
        const MinuteOfDay(60 + 23),
        zoneId,
      ),
    ),
  );
}

final class MemorySettings implements SettingsRepository {
  new(this.value);
  AppSettings value;

  @override
  Future<AppSettings> load() async => value;

  Set<String> lost = {};

  @override
  Future<Set<String>> lostParts() async => lost;

  @override
  Future<void> acknowledgeLoss() async =>
      lost = lost.intersection({AppSettings.placePart});

  /// How many of the next changes the phone cannot save.
  int failures = 0;

  @override
  Future<void> save(AppSettings settings) async {
    if (failures > 0) {
      failures--;
      throw PlatformException(code: 'full');
    }
    value = settings;
  }
}

final class RecordingScheduler implements PlanScheduler {
  final List<SchedulePlan> plans = [];

  @override
  Future<void> apply(SchedulePlan plan, AppSettings settings) async {
    if (failures > 0) {
      failures--;
      throw StateError('The phone refused the plan.');
    }
    plans.add(plan);
  }

  /// How many of the next plans the phone refuses.
  int failures = 0;

  final List<PlannedReminder> shown = [];

  @override
  Future<void> showNow(
    PlannedReminder reminder,
    HijriDate? today,
    AppSettings settings,
  ) async => shown.add(reminder);

  /// When the test alarm rings, if there is one.
  DateTime? testAt;

  @override
  Future<void> startAlarmTest(DateTime at, AppSettings settings) async =>
      testAt = at;

  @override
  Future<void> cancelAlarmTest() async => testAt = null;
}

final class FakeCities implements CityRepository {
  @override
  Future<Place?> nearest(GeoPoint point) async => algiers;

  @override
  Future<List<Place>> search(String query, {int limit = 40}) async => [
    for (final place in [algiers, newYork])
      if (place.name.toLowerCase().contains(query.toLowerCase())) place,
  ];
}

final class FakeLocator implements DeviceLocator {
  new(this.result);
  Result<LocationFix> result;

  @override
  Future<Result<LocationFix>> locate({
    required bool exact,
    required bool mayAsk,
  }) async {
    asked.add(mayAsk);
    return result;
  }

  /// What the user answers when asked for the exact location.
  bool allowsExact = true;
  int askedForExact = 0;
  int openedSwitch = 0;

  @override
  Future<bool> askForExact() async {
    askedForExact++;
    return allowsExact;
  }

  @override
  Future<void> openLocationSwitch() async => openedSwitch++;

  /// Whether each call was allowed to ask for the permission.
  final List<bool> asked = [];

  @override
  Future<String> deviceZoneId() async => 'Africa/Algiers';
}

final class FakeDevice implements DevicePlatform {
  new({this.isAndroid = true});

  @override
  final bool isAndroid;

  /// Whether the phone keeps notifications from showing.
  bool blocked = false;
  bool fullScreen = false;
  bool alarmVolumeLow = false;
  bool alarmsSilenced = false;

  /// What the phone has scheduled.
  List<PendingTrigger> Function() scheduled = () => const [];
  final List<SystemSettingsTarget> opened = [];

  /// How often a short vibration was asked for.
  int pulses = 0;

  @override
  Future<DeviceStatus> status() async => (
    notifications: !blocked,
    exactAlarms: true,
    fullScreen: fullScreen,
    background: true,
    systemAlarms: false,
    doNotDisturb: false,
    alarmVolumeLow: alarmVolumeLow,
    alarmsSilenced: alarmsSilenced,
    alarmScreenBlocked: false,
    manufacturer: 'google',
  );

  @override
  Future<List<PendingTrigger>> pending() async => scheduled();

  /// What happens while the user is asked about notifications.
  Future<void> Function()? whileAsked;
  @override
  Future<bool> requestNotifications() async {
    await whileAsked?.call();
    return !blocked;
  }

  @override
  Future<bool> requestAlarms() async => true;

  /// How the phone writes times of day.
  bool has24Hours = true;
  @override
  Future<bool> uses24Hours() async => has24Hours;
  @override
  Future<void> openSettings(SystemSettingsTarget target) async =>
      opened.add(target);

  /// Pages opened in the browser, and whether the phone has one.
  final List<String> links = [];
  bool hasBrowser = true;
  @override
  Future<void> openLink(String link) async => hasBrowser
      ? links.add(link)
      : throw PlatformException(code: 'ActivityNotFoundException');

  /// Files offered to other apps, by name.
  final Map<String, Uint8List> sharedFiles = {};
  @override
  Future<void> shareFile(String name, String type, Uint8List bytes) async =>
      sharedFiles[name] = bytes;
  @override
  Future<void> previewSound(
    String soundId, {
    String? customPath,
    int volume = 100,
  }) async {}
  @override
  Future<void> vibrate() async => pulses++;
  @override
  Future<void> previewVibration(ReminderVibration vibration) async {}
  @override
  Future<bool> canVibrate() async => true;
  @override
  Future<void> stopPreview() async {}
  AppIcon? icon = AppIcon.values.first;

  /// How long the phone takes to find the icon.
  Duration iconDelay = Duration.zero;
  @override
  Future<AppIcon?> appIcon() async {
    if (iconDelay > Duration.zero) await Future<void>.delayed(iconDelay);
    return icon;
  }

  @override
  Future<void> setAppIcon(AppIcon icon) async => this.icon = icon;

  bool statusBarVisible = true;
  @override
  Future<void> showStatusBar({required bool visible}) async =>
      statusBarVisible = visible;
  @override
  Stream<CompassSample> headings({required MagneticField? Function() earth}) {
    compassStarts++;
    return switch (compass) {
      final sample? => Stream.value(sample),
      null => const Stream.empty(),
    };
  }

  /// What the phone hears. Null while it says nothing.
  SatelliteReading? heard;
  int satelliteStarts = 0;
  int satelliteStops = 0;
  @override
  Stream<SatelliteReading> satellites() {
    satelliteStarts++;
    late final StreamController<SatelliteReading> readings;
    return (readings = StreamController(
      onListen: () {
        if (heard case final reading?) readings.add(reading);
      },
      onCancel: () => satelliteStops++,
    )).stream;
  }

  int compassStarts = 0;
  CompassSample? compass;
  @override
  Future<MagneticField?> magneticField(GeoPoint at) async =>
      (declination: 2.0, inclination: 51.0, strength: 44.0);
  @override
  Future<bool> addWidget(HomeWidget widget) async => false;
  @override
  Future<void> registerBackground(int callbackHandle) async {}
  @override
  Future<void> backgroundFinished({required bool success}) async {}
}

/// Keeps the exported file instead of asking where to save it.
final class FakeFiles extends UserFiles {
  new() : this._(Directory.systemTemp.createTempSync('ascend'));
  new _(this.directory) : super(directory);

  final Directory directory;

  String? file;

  /// Set when the phone cannot write or read a file.
  bool isFull = false;

  @override
  Future<PickedFile?> pickSound() async =>
      isFull ? throw const FileSystemException() : null;

  /// The font that the user will choose.
  PickedFile? font;
  @override
  Future<PickedFile?> pickFont() async =>
      isFull ? throw const FormatException() : font;

  @override
  Future<bool> export(String json) async {
    if (isFull) throw const FileSystemException();
    file = json;
    return true;
  }

  /// What was saved elsewhere, by name.
  final Map<String, Uint8List> saved = {};
  @override
  Future<bool> save(String name, String type, Uint8List bytes) async {
    if (isFull) throw const FileSystemException();
    saved[name] = bytes;
    return true;
  }

  @override
  Future<String?> import() async => file;
}

/// Everything a widget test needs, with only the platform edges faked.
final class TestApp {
  new({
    required DateTime now,
    AppSettings settings = const AppSettings(onboarded: true, place: algiers),
    PrayerTimesCalculator calculator = const FixedTimesCalculator(
      'Africa/Algiers',
    ),
    CityRepository? cities,
    bool isAndroid = true,
  }) : clock = FixedClock(now),
       device = FakeDevice(isAndroid: isAndroid),
       store = MemorySettings(settings),
       initial = settings {
    SkyAirRenderer.detail = 0.15;
    device.scheduled = () => [
      if (scheduler.testAt case final at?)
        (id: 'test|1', at: at, kind: PendingKind.alarm),
    ];
    final db = database;
    services = AppServices(
      log: ErrorLog(File('${files.directory.path}/errors.txt')),
      clock: clock,
      zones: zones,
      calculator: calculator,
      settings: store,
      alarms: SqliteAlarmRepository(db),
      cities: cities ?? FakeCities(),
      locator: locator,
      device: device,
      files: files,
      backup: UserBackup(db),
      scheduler: scheduler,
    );
  }

  final files = FakeFiles();
  final database = openInMemoryUserDatabase();
  final FixedClock clock;
  final MemorySettings store;
  final AppSettings initial;
  final FakeDevice device;
  final RecordingScheduler scheduler = RecordingScheduler();
  final FakeLocator locator = FakeLocator(const Err(LocationUnavailable()));
  late final AppServices services;

  Widget wrap(Widget child) => ProviderScope(
    overrides: [
      servicesProvider.overrideWithValue(services),
      initialSettingsProvider.overrideWithValue(initial),
      initialPhoneClockProvider.overrideWithValue(device.has24Hours),
    ],
    child: child,
  );
}

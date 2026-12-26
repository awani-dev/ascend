import 'dart:io';
import 'dart:ui';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/tz_zone_service.dart';
import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/core/error_log.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/data/sqlite_alarm_repository.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/athkar/data/sqlite_tasbeeh_repository.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/fasting/data/sqlite_fasting_repository.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/data/umm_al_qura_calendar.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/data/location_data.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/reminder_planner.dart';
import 'package:ascend/features/notifications/domain/replanner.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/notifications/domain/schedule_plan_builder.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran_repository.dart';
import 'package:ascend/features/settings/data/preferences_settings_repository.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/zad/data/sqlite_zad_repository.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';
import 'package:ascend/features/zad/domain/zad_repository.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:ascend/platform/native_plan_scheduler.dart';
import 'package:ascend/platform/user_files.dart';
import 'package:ascend_native/ascend_native.dart' show AscendHostApi;
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: the only place that knows concrete implementations.
/// The UI isolate and the background isolate both build one.
final class AppServices {
  new({
    required this.log,
    required this.clock,
    required this.zones,
    required this.calculator,
    required this.settings,
    required this.alarms,
    required this.athkar,
    required this.tasbeeh,
    required this.quran,
    required this.zad,
    required this.fasting,
    required this.cities,
    required this.locator,
    required this.device,
    required this.files,
    required this.backup,
    required this.scheduler,
  }) {
    replanner = Replanner(
      settings: settings,
      alarms: alarms,
      fasting: fasting,
      zones: zones,
      forecast: HifzForecast(zad, quran),
      onForecastError: log.add,
      scheduleFor: scheduleFor,
      builderFor: planBuilderFor,
      scheduler: scheduler,
      clock: clock,
      limits: device.isAndroid
          ? PlatformPlanLimits.android
          : PlatformPlanLimits.ios,
    );
  }

  static Future<AppServices> create(ErrorLog log) async {
    final directory = await getApplicationSupportDirectory();
    await initializeDateFormatting();
    final assets = AssetDatabases(Directory(p.join(directory.path, 'assets')));
    final user = openUserDatabase(p.join(directory.path, 'ascend.db'));
    final zones = TzZoneService();
    final host = AscendHostApi();
    final files = UserFiles(directory);
    return AppServices(
      log: log,
      clock: const SystemClock(),
      zones: zones,
      calculator: const AdhanDartCalculator(),
      settings: PreferencesSettingsRepository(SharedPreferencesAsync()),
      alarms: SqliteAlarmRepository(user),
      athkar: SqliteAthkarRepository(assets, user),
      tasbeeh: SqliteTasbeehRepository(user),
      quran: SqliteQuranRepository(assets, user),
      zad: SqliteZadRepository(user),
      fasting: SqliteFastingRepository(user),
      cities: SqliteCityRepository(assets),
      locator: GeolocatorDeviceLocator(zones),
      device: NativeDevicePlatform(host),
      files: files,
      backup: UserBackup(user),
      scheduler: NativePlanScheduler(
        host: host,
        zones: zones,
        customSoundPath: files.soundPath,
      ),
    );
  }

  final ErrorLog log;
  final Clock clock;
  final ZoneService zones;
  final PrayerTimesCalculator calculator;
  final SettingsRepository settings;
  final AlarmRepository alarms;
  final AthkarRepository athkar;
  final TasbeehRepository tasbeeh;
  final QuranRepository quran;
  final ZadRepository zad;
  final FastingRepository fasting;
  final CityRepository cities;
  final DeviceLocator locator;
  final DevicePlatform device;
  final UserFiles files;
  final UserBackup backup;
  final PlanScheduler scheduler;
  late final Replanner replanner;

  PrayerSchedule scheduleFor(Place place, AppSettings settings) =>
      PrayerSchedule(
        calculator: calculator,
        place: place,
        settings: settings.calculation,
        zones: zones,
      );

  HijriDateResolver hijriFor(AppSettings settings) =>
      HijriDateResolver(hijriCalendarFor(settings.hijri.system));

  SchedulePlanBuilder planBuilderFor(AppSettings settings) =>
      SchedulePlanBuilder(
        reminders: ReminderPlanner(zones),
        hijri: hijriFor(settings),
      );
}

/// Written by the app and by the background isolate.
Future<ErrorLog> openErrorLog() async {
  final directory = await getApplicationSupportDirectory();
  return ErrorLog(File(p.join(directory.path, 'errors.txt')));
}

/// Entry point run by WorkManager and BGTaskScheduler. It only re-plans; the
/// system alarms it registers are what fire.
@pragma('vm:entry-point')
Future<void> backgroundReplan() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final device = NativeDevicePlatform(AscendHostApi());
  final log = await openErrorLog();
  var success = false;
  try {
    final services = await AppServices.create(log);
    await services.replanner.run();
    success = true;
  } on Object catch (error, stack) {
    // The plan that is in place stays, and the system tries again later.
    log.add(error, stack);
  } finally {
    await device.backgroundFinished(success: success);
  }
}

/// Handle that lets native code start [backgroundReplan] without the UI.
int? backgroundReplanHandle() =>
    PluginUtilities.getCallbackHandle(backgroundReplan)?.toRawHandle();

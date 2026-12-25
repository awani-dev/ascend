import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/notifications/domain/schedule_plan_builder.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';

/// Delivers plans to the operating system. Implemented over the native bridge.
abstract interface class PlanScheduler {
  Future<void> apply(SchedulePlan plan, AppSettings settings);

  /// Shows [reminder] at once, so the user can see their choices. [today]
  /// is the Hijri date it may mention.
  Future<void> showNow(
    PlannedReminder reminder,
    HijriDate? today,
    AppSettings settings,
  );

  /// Rings once at [at], like the user's own alarms and with the defaults of
  /// new ones. The plan and the saved alarms know nothing about it. It takes
  /// the place of an earlier test.
  Future<void> startAlarmTest(DateTime at, AppSettings settings);
  Future<void> cancelAlarmTest();
}

/// Outcome of a re-plan, kept for the diagnostics screen.
typedef ReplanReport = ({DateTime at, int reminders, int alarms});

/// The saved place could not be read, so nothing new can be planned. What the
/// phone has scheduled stays as it is until the user chooses a place.
final class PlaceLost implements Exception {
  const new();
}

/// Re-plans everything. Every trigger path ends here: app open, settings or
/// location change, boot, clock change and the periodic background task.
final class Replanner {
  const new({
    required this._settings,
    required this._alarms,
    required this._fasting,
    required this._zones,
    required this._forecast,
    required this._onForecastError,
    required this._scheduleFor,
    required this._builderFor,
    required this._scheduler,
    required this._clock,
    required this._limits,
  });

  final SettingsRepository _settings;
  final AlarmRepository _alarms;
  final FastingRepository _fasting;
  final ZoneService _zones;
  final HifzForecast _forecast;
  final void Function(Object error, StackTrace stack) _onForecastError;
  final PrayerSchedule Function(Place, AppSettings) _scheduleFor;
  final SchedulePlanBuilder Function(AppSettings) _builderFor;
  final PlanScheduler _scheduler;
  final Clock _clock;
  final PlanLimits _limits;

  Future<ReplanReport> run() async {
    final now = _clock.nowUtc();
    final settings = await _settings.load();
    final place = settings.place;
    if (place == null) {
      // An empty plan would cancel the alarms that were set for it.
      if ((await _settings.lostParts()).contains(AppSettings.placePart)) {
        throw const PlaceLost();
      }
      final plan = _builderFor(settings).buildWithoutPlace(
        settings: settings,
        now: now,
        hifzDue: await _hifzDue(settings, _zones.dateAt(now, 'UTC')),
      );
      await _scheduler.apply(plan, settings);
      return (at: now, reminders: plan.reminders.length, alarms: 0);
    }
    final schedule = _scheduleFor(place, settings);
    final plan = _builderFor(settings).build(
      schedule: schedule,
      settings: settings,
      alarms: await _refreshOneTime(await _alarms.all(), now),
      now: now,
      limits: _limits,
      fastingAnswer: await _fasting.latest(),
      hifzDue: await _hifzDue(settings, schedule.dateAt(now).addDays(-1)),
    );
    await _rearmOneTime(plan);
    await _scheduler.apply(plan, settings);
    return (
      at: now,
      reminders: plan.reminders.length,
      alarms: plan.alarms.length,
    );
  }

  /// How many days ahead there is a reminder of what is due. Whoever does not
  /// open the app is not reminded forever, unless the background task runs.
  static const _hifzDays = 8;

  /// Read only for a reminder. When that fails, everything else is planned all
  /// the same.
  Future<Map<CivilDate, HifzDue>> _hifzDue(
    AppSettings settings,
    CivilDate first,
  ) async {
    final zad = settings.zad;
    if (zad.reminder == null || !zad.isShown) return const {};
    try {
      return await _forecast.days(first, _hifzDays, zad);
    } on Object catch (error, stack) {
      _onForecastError(error, stack);
      return const {};
    }
  }

  /// Records the newly planned moment of one-time alarms, which moves when the
  /// place or calculation changes.
  Future<void> _rearmOneTime(SchedulePlan plan) async {
    for (final (:alarm, :at) in plan.alarms) {
      if (alarm.isOneTime && alarm.armedFor != at) {
        await _alarms.save(alarm.copyWith(armedFor: () => at));
      }
    }
  }

  /// Switches off one-time alarms whose moment has passed.
  Future<List<Alarm>> _refreshOneTime(List<Alarm> alarms, DateTime now) async {
    final result = <Alarm>[];
    for (final alarm in alarms) {
      final armed = alarm.armedFor;
      final spent =
          alarm.enabled &&
          alarm.isOneTime &&
          armed != null &&
          !armed.isAfter(now);
      if (!spent) {
        result.add(alarm);
        continue;
      }
      final off = alarm.copyWith(enabled: false, armedFor: () => null);
      await _alarms.save(off);
      result.add(off);
    }
    return result;
  }
}

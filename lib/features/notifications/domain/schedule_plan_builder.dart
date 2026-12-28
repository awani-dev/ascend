import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/notifications/domain/reminder_planner.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';

/// Combines reminders, alarms, the prayer timeline and Hijri day changes.
final class SchedulePlanBuilder {
  const new({required this._reminders, required this._hijri});

  final ReminderPlanner _reminders;
  final HijriDateResolver _hijri;

  SchedulePlan build({
    required PrayerSchedule schedule,
    required AppSettings settings,
    required List<Alarm> alarms,
    required DateTime now,
    required PlanLimits limits,
    FastingAnswer? fastingAnswer,
    Map<CivilDate, HifzDue> hifzDue = const {},
  }) {
    final hijriOf = _hijri.lookup(settings.hijri.dayAdjustment);
    final today = schedule.dateAt(now);
    final days = schedule.days(today.addDays(-1), limits.days + 2).toList();
    final fastingDays = FastingDays(
      plan: settings.fasting.plan,
      hijriOf: hijriOf,
      answer: fastingAnswer,
    );
    return SchedulePlan(
      reminders: _reminders.plan(
        schedule: schedule,
        settings: settings,
        now: now,
        limits: limits,
        fastingDays: fastingDays,
        hifzDue: hifzDue,
      ),
      alarms: [
        for (final alarm in alarms)
          if (alarm.enabled)
            // Topped up on every re-plan.
            for (final at in AlarmTriggerCalculator(
              hijriOf,
            ).upcoming(alarm: alarm, schedule: schedule, now: now))
              (alarm: alarm, at: at),
      ]..sort((a, b) => a.at.compareTo(b.at)),
      timeline: [for (final day in days) ...day.instants]
        ..sort((a, b) => a.at.compareTo(b.at)),
      hijriChanges: [
        for (final day in days)
          if (hijriOf(day.date.addDays(1)) case final date?)
            (from: day[Prayer.maghrib], date: date),
      ],
      fasts: [
        for (final day in days)
          if (fastingDays.isFasted(day.date))
            (start: day[Prayer.fajr], end: day[Prayer.maghrib]),
      ],
      silences: [
        for (final day in days)
          for (final window in settings.doNotDisturb.windows(
            day,
            (prayer) =>
                settings.notifications.congregation(prayer, day, schedule),
            hasJumuah: settings.notifications.hasJumuah,
            // Its nights begin at sunset, a day before.
            isRamadan: hijriOf(day.date.addDays(1))?.month == 9,
          ))
            if (window.end.isAfter(now)) window,
      ],
    );
  }

  /// All that can be planned before there is a city.
  SchedulePlan buildWithoutPlace({
    required AppSettings settings,
    required DateTime now,
    required Map<CivilDate, HifzDue> hifzDue,
  }) => SchedulePlan(
    reminders: _reminders.planWithoutPlace(
      settings: settings,
      now: now,
      hifzDue: hifzDue,
    ),
    alarms: const [],
    timeline: const [],
    hijriChanges: const [],
    silences: const [],
  );
}

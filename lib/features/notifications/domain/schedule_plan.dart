import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';

typedef PlannedAlarm = ({Alarm alarm, DateTime at});
typedef HijriChange = ({DateTime from, HijriDate date});

/// A day of fasting, from Fajr to Maghrib.
typedef FastWindow = ({DateTime start, DateTime end});

/// Everything the native side needs for the coming days.
final class SchedulePlan {
  const new({
    required this.reminders,
    required this.alarms,
    required this.timeline,
    required this.hijriChanges,
    required this.silences,
    this.fasts = const [],
  });

  static const empty = SchedulePlan(
    reminders: [],
    alarms: [],
    timeline: [],
    hijriChanges: [],
    silences: [],
  );

  final List<PlannedReminder> reminders;
  final List<PlannedAlarm> alarms;
  final List<PrayerInstant> timeline;
  final List<HijriChange> hijriChanges;
  final List<DoNotDisturbWindow> silences;
  final List<FastWindow> fasts;
}

/// How far ahead to plan, and how many notifications the OS will hold.
typedef PlanLimits = ({int days, int maxPending});

abstract final class PlatformPlanLimits {
  static const PlanLimits android = (days: 14, maxPending: 400);

  /// iOS keeps at most 64 pending local notifications. A few slots are left
  /// free for snoozes and the alarm fallback chain.
  static const PlanLimits ios = (days: 14, maxPending: iosPendingCap);
  static const iosHardCap = 64;
  static const iosReserved = 4;
  static const int iosPendingCap = iosHardCap - iosReserved;
}

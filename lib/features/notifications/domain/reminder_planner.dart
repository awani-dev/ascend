import 'package:ascend/core/time.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';

/// Builds the ordered, de-duplicated reminder window.
final class ReminderPlanner {
  const new(this._zones);

  final ZoneService _zones;

  List<PlannedReminder> plan({
    required PrayerSchedule schedule,
    required AppSettings settings,
    required DateTime now,
    required PlanLimits limits,
  }) {
    final notifications = settings.notifications;
    if (!notifications.enabled) return const [];
    final byId = <String, PlannedReminder>{};
    void add(PlannedReminder reminder) {
      if (reminder.at.isAfter(now)) byId[reminder.id] = reminder;
    }

    // One day back: "after Isha" can land on the next civil day.
    final first = schedule.dateAt(now).addDays(-1);
    for (final day in schedule.days(first, limits.days + 1)) {
      for (final prayer in Prayer.obligatory) {
        final rule = notifications.ruleOn(day.date, prayer);
        final bell = notifications.changedBell(day.date, prayer);
        final isJumuah = notifications.isJumuah(prayer, day.date);
        final atMosque = notifications.congregation(prayer, day, schedule);
        for (final trigger in rule.triggers) {
          final counted = switch (trigger) {
            // The adhan is called when the time begins.
            AtPrayer() => null,
            BeforeIqama() => isJumuah ? null : atMosque,
            // On Friday the way to the mosque is counted to the sermon.
            BeforePrayer() || AfterPrayer() => isJumuah ? atMosque : null,
          };
          if (counted == null && trigger is BeforeIqama) continue;
          final prayerAt = counted ?? day[prayer];
          final at = trigger.resolve(prayerAt);
          add(
            PlannedReminder(
              id: '${day.date}|${prayer.name}|${trigger.key}',
              at: at,
              subject: PrayerSubject(
                prayer,
                trigger,
                prayerAt,
                isJumuah: isJumuah,
                isAtMosque: counted != null,
              ),
              delivery: _delivery(
                trigger is AtPrayer
                    ? rule.delivery
                    : _withoutAdhan(rule.delivery),
                at,
                schedule.place.zoneId,
                notifications,
                isChosen: bell != null,
              ),
              vibration: bell == BellMode.vibrate
                  ? rule.vibration.orNormal
                  : rule.vibration,
              soundId: trigger is AtPrayer
                  ? rule.soundId
                  : _withoutRecording(rule, settings),
            ),
          );
        }
      }
      _extras(day, notifications, schedule.place.zoneId).forEach(add);
    }
    final ordered = byId.values.toList()
      ..sort((a, b) {
        final byTime = a.at.compareTo(b.at);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
    return ordered.take(limits.maxPending).toList();
  }

  Iterable<PlannedReminder> _extras(
    PrayerDay day,
    NotificationSettings settings,
    String zoneId,
  ) sync* {
    for (final time in ExtraTime.values) {
      final timeAt = day.extra(time);
      if (timeAt == null) continue;
      final rule = settings.extraRule(time);
      for (final trigger in rule.triggers) {
        final at = trigger.resolve(timeAt);
        yield PlannedReminder(
          id: '${day.date}|${time.name}|${trigger.key}',
          at: at,
          subject: ExtraTimeSubject(time, trigger, timeAt),
          // There is no adhan for these.
          delivery: _delivery(
            _withoutAdhan(rule.delivery),
            at,
            zoneId,
            settings,
          ),
          vibration: rule.vibration,
          soundId: rule.soundId,
        );
      }
    }
  }

  bool _isQuiet(DateTime at, String zoneId, NotificationSettings settings) =>
      settings.quietHours?.contains(
        MinuteOfDay.of(_zones.wallClock(at, zoneId)).value,
      ) ??
      false;

  /// The full adhan belongs to the prayer time itself, not to its reminders.
  static ReminderDelivery _withoutAdhan(ReminderDelivery delivery) =>
      delivery == ReminderDelivery.adhan ? ReminderDelivery.standard : delivery;

  /// Nor does the user's recording of it. Minutes before the prayer it would
  /// sound as if the time had come.
  String _withoutRecording(ReminderRule rule, AppSettings settings) =>
      rule.delivery == ReminderDelivery.adhan &&
          settings.customSounds.containsKey(rule.soundId)
      ? const ReminderRule().soundId
      : rule.soundId;

  ReminderDelivery _delivery(
    ReminderDelivery wanted,
    DateTime at,
    String zoneId,
    NotificationSettings settings, {
    bool isChosen = false,
  }) => _isQuiet(at, zoneId, settings)
      ? ReminderDelivery.silent
      : settings.applied(wanted, isChosen: isChosen);
}

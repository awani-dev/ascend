import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';

/// Builds the ordered, de-duplicated reminder window.
final class ReminderPlanner {
  const new(this._zones);

  final ZoneService _zones;
  static const _windows = AthkarWindows();

  List<PlannedReminder> plan({
    required PrayerSchedule schedule,
    required AppSettings settings,
    required DateTime now,
    required PlanLimits limits,
    required FastingDays fastingDays,
    Map<CivilDate, HifzDue> hifzDue = const {},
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
      final fasted = fastingDays.isFasted(day.date);
      var iftarAnnounced = false;
      for (final prayer in Prayer.obligatory) {
        final rule = notifications.ruleOn(day.date, prayer);
        final bell = notifications.changedBell(day.date, prayer);
        for (final trigger in rule.triggers) {
          final beforeIftar = fasted && prayer == Prayer.maghrib;
          // The iftar reminder says the same at the same moment.
          if (beforeIftar &&
              trigger is BeforePrayer &&
              trigger.offset == settings.fasting.iftarReminder) {
            continue;
          }
          final breaksFast =
              beforeIftar &&
              trigger is AtPrayer &&
              settings.fasting.remindAtIftar;
          iftarAnnounced |= breaksFast;
          final at = trigger.resolve(day[prayer]);
          add(
            PlannedReminder(
              id: '${day.date}|${prayer.name}|${trigger.key}',
              at: at,
              subject: PrayerSubject(
                prayer,
                trigger,
                day[prayer],
                breaksFast: breaksFast,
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
      _athkar(day, settings, schedule.place.zoneId).forEach(add);
      _fasting(
        day,
        settings,
        schedule.place.zoneId,
        fasted: fasted,
        atIftar: fasted && !iftarAnnounced,
      ).forEach(add);
      if (_hifzMoment(day, settings.zad, schedule) case final at?) {
        // After midnight the day before still goes on.
        final zadDay = _windows.dayAt(schedule, at);
        if (hifzDue[zadDay] case final due?) {
          final reminder = _hifz(
            zadDay,
            at,
            due,
            settings,
            schedule.place.zoneId,
          );
          if (reminder != null) add(reminder);
        }
      }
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

  Iterable<PlannedReminder> _athkar(
    PrayerDay day,
    AppSettings settings,
    String zoneId,
  ) sync* {
    final athkar = settings.athkar;
    final alert = settings.notifications.defaults;
    for (final (window, offset) in [
      (_windows.morning(day, athkar), athkar.morningReminder),
      (_windows.evening(day, athkar), athkar.eveningReminder),
    ]) {
      if (offset == null) continue;
      final anchor = switch (window.period) {
        AthkarPeriod.morning => day[Prayer.fajr],
        AthkarPeriod.evening => day[Prayer.asr],
      };
      final at = anchor.add(offset.duration);
      yield PlannedReminder(
        id: '${day.date}|athkar|${window.period.name}',
        at: at,
        subject: AthkarSubject(window.period),
        delivery: _delivery(
          _withoutAdhan(alert.delivery),
          at,
          zoneId,
          settings.notifications,
        ),
        vibration: alert.vibration,
        soundId: _withoutRecording(alert, settings),
      );
    }
  }

  Iterable<PlannedReminder> _fasting(
    PrayerDay day,
    AppSettings settings,
    String zoneId, {
    required bool fasted,
    required bool atIftar,
  }) sync* {
    final fasting = settings.fasting;
    for (final (wanted, key, prayer, offset) in [
      (
        fasted && fasting.suhoorReminder != null,
        'suhoor',
        Prayer.fajr,
        fasting.suhoorReminder,
      ),
      (
        fasted && fasting.iftarReminder != null,
        'iftar',
        Prayer.maghrib,
        fasting.iftarReminder,
      ),
      (atIftar && fasting.remindAtIftar, 'iftar', Prayer.maghrib, null),
    ]) {
      if (!wanted) continue;
      final at = day[prayer].subtract(offset?.duration ?? Duration.zero);
      yield PlannedReminder(
        id: '${day.date}|fasting|$key${offset?.value ?? ''}',
        at: at,
        subject: FastingSubject(
          prayer: prayer,
          prayerAt: day[prayer],
          offset: offset,
        ),
        delivery: _delivery(
          _withoutAdhan(fasting.delivery),
          at,
          zoneId,
          settings.notifications,
        ),
        vibration: fasting.vibration,
        soundId: fasting.soundId,
      );
    }
  }

  /// Without a city there are no prayers and no zone. Only a time on the clock
  /// of the phone can still be kept.
  List<PlannedReminder> planWithoutPlace({
    required AppSettings settings,
    required DateTime now,
    required Map<CivilDate, HifzDue> hifzDue,
  }) {
    final anchor = settings.zad.reminder;
    if (!settings.notifications.enabled || anchor is! ClockAnchor) {
      return const [];
    }
    final reminders = <PlannedReminder>[];
    for (final MapEntry(key: day, value: due) in hifzDue.entries) {
      final at = DateTime(
        day.year,
        day.month,
        day.day,
        anchor.minute.hour,
        anchor.minute.minute,
      ).toUtc();
      if (_isQuiet(anchor.minute.value, settings.notifications) ||
          !at.isAfter(now)) {
        continue;
      }
      reminders.add(_hifzReminder(day, at, due, settings.notifications));
    }
    return reminders..sort((a, b) => a.at.compareTo(b.at));
  }

  /// When the reminder for the verses of [day] arrives, if there is one.
  static DateTime? _hifzMoment(
    PrayerDay day,
    ZadSettings settings,
    PrayerSchedule schedule,
  ) => switch (settings.reminder) {
    ClockAnchor(:final minute) => schedule.instantAt(day.date, minute),
    final anchor? =>
      anchor.instantOn(day)?.add(ZadSettings.afterPrayer.duration),
    null => null,
  };

  /// Null in quiet hours: in silence it would only be found the next morning.
  PlannedReminder? _hifz(
    CivilDate day,
    DateTime at,
    HifzDue due,
    AppSettings settings,
    String zoneId,
  ) {
    final wall = _zones.wallClock(at, zoneId);
    return _isQuiet(wall.hour * 60 + wall.minute, settings.notifications)
        ? null
        : _hifzReminder(day, at, due, settings.notifications);
  }

  static PlannedReminder _hifzReminder(
    CivilDate day,
    DateTime at,
    HifzDue due,
    NotificationSettings settings,
  ) {
    final alert = settings.defaults;
    return PlannedReminder(
      // One name for the whole day, so there can never be two.
      id: '$day|hifz',
      at: at,
      subject: HifzSubject(due),
      delivery:
          settings.vibrateOnly && alert.delivery != ReminderDelivery.silent
          ? ReminderDelivery.vibrate
          : _withoutAdhan(alert.delivery),
      vibration: alert.vibration,
      // A recording belongs to the prayer.
      soundId: alert.delivery == ReminderDelivery.adhan
          ? const ReminderRule().soundId
          : alert.soundId,
    );
  }

  static bool _isQuiet(int minuteOfDay, NotificationSettings settings) =>
      settings.quietHours?.contains(minuteOfDay) ?? false;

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
  }) {
    if (settings.silenceAdhan && wanted == ReminderDelivery.adhan) {
      return ReminderDelivery.silent;
    }
    // A bell set for this very day goes before the switch for all.
    final alert =
        settings.vibrateOnly && !isChosen && wanted != ReminderDelivery.silent
        ? ReminderDelivery.vibrate
        : wanted;
    final quiet = settings.quietHours;
    if (quiet == null) return alert;
    final wall = _zones.wallClock(at, zoneId);
    return quiet.contains(wall.hour * 60 + wall.minute)
        ? ReminderDelivery.silent
        : alert;
  }
}

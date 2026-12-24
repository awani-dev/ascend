import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';

/// Why a planned reminder exists. Presentation turns this into words.
sealed class ReminderSubject {
  const new();
}

final class PrayerSubject extends ReminderSubject {
  const new(
    this.prayer,
    this.trigger,
    this.prayerAt, {
    this.breaksFast = false,
  });
  final Prayer prayer;
  final ReminderTrigger trigger;
  final DateTime prayerAt;

  /// Maghrib on a day of fasting: the same reminder announces iftar.
  final bool breaksFast;
}

/// Sunrise, Duha, midnight or the last third of the night.
final class ExtraSubject extends ReminderSubject {
  const new(this.time, this.trigger, this.timeAt);
  final ExtraTime time;
  final ReminderTrigger trigger;
  final DateTime timeAt;
}

final class AthkarSubject extends ReminderSubject {
  const new(this.period);
  final AthkarPeriod period;
}

/// Before Fajr, before Maghrib, or at Maghrib when [offset] is null.
final class FastingSubject extends ReminderSubject {
  const new({
    required this.prayer,
    required this.prayerAt,
    required this.offset,
  });
  final Prayer prayer;
  final DateTime prayerAt;
  final Minutes? offset;
}

final class PlannedReminder {
  const new({
    required this.id,
    required this.at,
    required this.subject,
    required this.delivery,
    required this.vibration,
    required this.soundId,
  });

  /// A reminder for a prayer still to come, as if it were due [now].
  factory sample({
    required Prayer prayer,
    required DateTime prayerAt,
    required DateTime now,
    required NotificationSettings settings,
  }) {
    final rule = settings.ruleFor(prayer);
    final left = Minutes((prayerAt.difference(now).inSeconds / 60).ceil());
    return PlannedReminder(
      id: 'sample',
      at: now,
      subject: PrayerSubject(prayer, BeforePrayer(left), prayerAt),
      delivery: switch (rule.delivery) {
        ReminderDelivery.adhan when settings.silenceAdhan =>
          ReminderDelivery.silent,
        ReminderDelivery.silent => ReminderDelivery.silent,
        _ when settings.vibrateOnly => ReminderDelivery.vibrate,
        final delivery => delivery,
      },
      vibration: rule.vibration,
      soundId: rule.soundId,
    );
  }

  final String id;
  final DateTime at;
  final ReminderSubject subject;
  final ReminderDelivery delivery;
  final ReminderVibration vibration;
  final String soundId;
}

typedef PlannedAlarm = ({PrayerAlarm alarm, DateTime at});
typedef HijriChange = ({DateTime from, HijriDate date});

/// A day of fasting, from Fajr to Maghrib.
typedef Fast = ({DateTime start, DateTime end});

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
  final List<SilentWindow> silences;
  final List<Fast> fasts;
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

/// Builds the ordered, de-duplicated reminder window.
final class ReminderPlanner {
  const new(this._zones);

  final ZoneService _zones;
  static const _windows = AthkarWindows();

  List<PlannedReminder> call({
    required PrayerSchedule schedule,
    required AppSettings settings,
    required DateTime now,
    required PlanLimits limits,
    required FastingDays fastingDays,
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
              soundId: rule.soundId,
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
          subject: ExtraSubject(time, trigger, timeAt),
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
        soundId: alert.soundId,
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

  /// The full adhan belongs to the prayer time itself, not to its reminders.
  ReminderDelivery _withoutAdhan(ReminderDelivery delivery) =>
      delivery == ReminderDelivery.adhan ? ReminderDelivery.standard : delivery;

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

/// Combines reminders, alarms, the prayer timeline and Hijri day changes.
final class BuildSchedulePlan {
  const new({required this._reminders, required this._hijri});

  final ReminderPlanner _reminders;
  final EffectiveHijriDate _hijri;

  SchedulePlan call({
    required PrayerSchedule schedule,
    required AppSettings settings,
    required List<PrayerAlarm> alarms,
    required DateTime now,
    required PlanLimits limits,
    FastingAnswer? fastingAnswer,
  }) {
    HijriDate? hijriOf(CivilDate date) => _hijri
        .forDaytimeOf(date, adjustment: settings.hijri.dayAdjustment)
        .valueOrNull;
    final today = schedule.dateAt(now);
    final days = schedule.days(today.addDays(-1), limits.days + 2).toList();
    final fastingDays = FastingDays(
      plan: settings.fasting.plan,
      hijriOf: hijriOf,
      answer: fastingAnswer,
    );
    return SchedulePlan(
      reminders: _reminders(
        schedule: schedule,
        settings: settings,
        now: now,
        limits: limits,
        fastingDays: fastingDays,
      ),
      alarms: [
        for (final alarm in alarms)
          if (alarm.enabled)
            // Topped up on every re-plan.
            for (final at in ComputeAlarmTrigger(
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
            settings.notifications.iqamaOffsets,
          ))
            if (window.end.isAfter(now)) window,
      ],
    );
  }
}

/// Delivers plans to the operating system. Implemented over the native bridge.
abstract interface class ReminderScheduler {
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

/// Re-plans everything. Every trigger path ends here: app open, settings or
/// location change, boot, clock change and the periodic background task.
/// The saved place could not be read, so nothing new can be planned. What the
/// phone has scheduled stays as it is until the user chooses a place.
final class PlaceLost implements Exception {
  const new();
}

final class RescheduleEverything {
  const new({
    required this._settings,
    required this._alarms,
    required this._fasting,
    required this._scheduleFor,
    required this._planner,
    required this._scheduler,
    required this._clock,
    required this._limits,
  });

  final SettingsRepository _settings;
  final AlarmRepository _alarms;
  final FastingRepository _fasting;
  final PrayerSchedule Function(Place, AppSettings) _scheduleFor;
  final BuildSchedulePlan Function(AppSettings) _planner;
  final ReminderScheduler _scheduler;
  final Clock _clock;
  final PlanLimits _limits;

  Future<ReplanReport> call() async {
    final now = _clock.nowUtc();
    final settings = await _settings.load();
    final place = settings.place;
    if (place == null) {
      // An empty plan would cancel the alarms that were set for it.
      if ((await _settings.lostParts()).contains(AppSettings.placePart)) {
        throw const PlaceLost();
      }
      await _scheduler.apply(SchedulePlan.empty, settings);
      return (at: now, reminders: 0, alarms: 0);
    }
    final plan = _planner(settings)(
      schedule: _scheduleFor(place, settings),
      settings: settings,
      alarms: await _refreshOneTime(await _alarms.all(), now),
      now: now,
      limits: _limits,
      fastingAnswer: await _fasting.latest(),
    );
    await _rearmOneTime(plan);
    await _scheduler.apply(plan, settings);
    return (
      at: now,
      reminders: plan.reminders.length,
      alarms: plan.alarms.length,
    );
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
  Future<List<PrayerAlarm>> _refreshOneTime(
    List<PrayerAlarm> alarms,
    DateTime now,
  ) async {
    final result = <PrayerAlarm>[];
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

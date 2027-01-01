import 'dart:async';
import 'dart:convert';

import 'package:ascend/core/result.dart';
import 'package:ascend/core/services.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminder_planner.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

const _zone = 'Africa/Algiers';

/// Lets something happen once, while a plan is being built.
final class _Interrupted implements PrayerTimesCalculator {
  void Function()? meanwhile;

  @override
  Result<PrayerDay> compute({
    required CivilDate date,
    required DateTime noon,
    required GeoPoint point,
    required CalculationSettings settings,
  }) {
    final happens = meanwhile;
    meanwhile = null;
    happens?.call();
    return const FixedTimesCalculator(_zone)
        .compute(date: date, noon: noon, point: point, settings: settings);
  }
}

void main() {
  final fixed = scheduleIn(
    algiers,
    calculator: const FixedTimesCalculator(_zone),
  );

  group('next prayer', () {
    PrayerPosition at(DateTime now) =>
        const PrayerPositionFinder().find(fixed, now).valueOrNull!;

    test('during the day', () {
      final position = at(local(_zone, 2026, 3, 10, 13));
      expect(position.current!.prayer, Prayer.dhuhr);
      expect(position.next.prayer, Prayer.asr);
    });

    test('a prayer that starts now is current, not next', () {
      final position = at(local(_zone, 2026, 3, 10, 15, 45));
      expect(position.current!.prayer, Prayer.asr);
      expect(position.next.prayer, Prayer.maghrib);
    });

    test('after Isha it is tomorrow Fajr, before and after midnight', () {
      final fajr = local(_zone, 2026, 3, 11, 5);
      for (final now in [
        local(_zone, 2026, 3, 10, 23, 59),
        local(_zone, 2026, 3, 11, 0),
        local(_zone, 2026, 3, 11, 0, 1),
      ]) {
        final position = at(now);
        expect(position.current!.prayer, Prayer.isha);
        expect(position.current!.day, CivilDate(2026, 3, 10));
        expect(position.next.prayer, Prayer.fajr);
        expect(position.next.at, fajr);
      }
    });
  });

  group('alarm trigger', () {
    final compute = AlarmTriggerCalculator((_) => null);
    Alarm alarm({
      AlarmAnchor anchor = const PrayerAnchor(Prayer.fajr),
      AlarmDirection direction = AlarmDirection.before,
      int offset = 30,
      AlarmRepeat repeat = const WeeklyRepeat(WeeklyRepeat.allDays),
      Map<int, int> dayTimes = const {},
    }) => Alarm(
      id: const AlarmId('a'),
      anchor: anchor,
      direction: direction,
      offset: Minutes(offset),
      repeat: repeat,
      dayTimes: dayTimes,
    );

    test('before and after offsets', () {
      final now = local(_zone, 2026, 3, 10, 1);
      expect(
        compute.next(alarm: alarm(), schedule: fixed, now: now),
        local(_zone, 2026, 3, 10, 4, 30),
      );
      expect(
        compute.next(
          alarm: alarm(direction: AlarmDirection.after, offset: 15),
          schedule: fixed,
          now: now,
        ),
        local(_zone, 2026, 3, 10, 5, 15),
      );
    });

    test('moves to the next day once passed, including the exact moment', () {
      expect(
        compute.next(
          alarm: alarm(),
          schedule: fixed,
          now: local(_zone, 2026, 3, 10, 4, 30),
        ),
        local(_zone, 2026, 3, 11, 4, 30),
      );
    });

    test('crosses midnight backwards and forwards', () {
      // 6 hours before a 05:00 Fajr is 23:00 the evening before.
      expect(
        compute.next(
          alarm: alarm(offset: 360),
          schedule: fixed,
          now: local(_zone, 2026, 3, 10, 22),
        ),
        local(_zone, 2026, 3, 10, 23),
      );
      // 5 hours after a 19:40 Isha is 00:40 the next day.
      expect(
        compute.next(
          alarm: alarm(
            anchor: const PrayerAnchor(Prayer.isha),
            direction: AlarmDirection.after,
            offset: 300,
          ),
          schedule: fixed,
          now: local(_zone, 2026, 3, 11, 0, 10),
        ),
        local(_zone, 2026, 3, 11, 0, 40),
      );
    });

    test('repeat days use the date it rings on', () {
      // 10 March 2026 is a Tuesday. Ring on Fridays only.
      expect(
        compute.next(
          alarm: alarm(repeat: const WeeklyRepeat({DateTime.friday})),
          schedule: fixed,
          now: local(_zone, 2026, 3, 10, 12),
        ),
        local(_zone, 2026, 3, 13, 4, 30),
      );
      // 23:00 on Thursday belongs to Friday's Fajr but rings on Thursday.
      expect(
        compute.next(
          alarm: alarm(
            offset: 360,
            repeat: const WeeklyRepeat({DateTime.thursday}),
          ),
          schedule: fixed,
          now: local(_zone, 2026, 3, 10, 12),
        ),
        local(_zone, 2026, 3, 12, 23),
      );
    });

    test('a one-time alarm has a single trigger', () {
      final now = local(_zone, 2026, 3, 10, 12);
      expect(
        compute.upcoming(
          alarm: alarm(repeat: const OnceRepeat()),
          schedule: fixed,
          now: now,
        ),
        [local(_zone, 2026, 3, 11, 4, 30)],
      );
    });

    test('last third belongs to the coming night', () {
      expect(
        compute.next(
          alarm: alarm(anchor: const LastThirdAnchor(), offset: 0),
          schedule: fixed,
          now: local(_zone, 2026, 3, 10, 20),
        ),
        local(_zone, 2026, 3, 11, 1, 23),
      );
    });

    group('daylight saving in New York', () {
      const zone = 'America/New_York';
      final schedule = scheduleIn(
        newYork,
        calculator: const FixedTimesCalculator(zone),
      );

      test('spring: a wall time that does not exist still rings on time', () {
        // 2:30 before 05:00 EDT on 8 March 2026. 02:30 is skipped that night.
        final fajr = local(zone, 2026, 3, 8, 5);
        final trigger = compute.next(
          alarm: alarm(offset: 150),
          schedule: schedule,
          now: local(zone, 2026, 3, 7, 12),
        )!;
        expect(fajr.difference(trigger), const Duration(minutes: 150));
        final wall = zones.wallClock(trigger, zone);
        expect((wall.hour, wall.minute), (1, 30));
      });

      test('autumn: a repeated wall time rings once', () {
        // Clocks go back on 1 November 2026, so 01:30 happens twice.
        final triggers = compute.upcoming(
          alarm: alarm(offset: 210),
          schedule: schedule,
          now: local(zone, 2026, 10, 31, 12),
          horizonDays: 1,
        );
        expect(triggers, hasLength(1));
        expect(
          local(zone, 2026, 11, 1, 5).difference(triggers.single),
          const Duration(minutes: 210),
        );
      });
    });

    test('follows the real Fajr as it moves from day to day', () {
      final real = scheduleIn(algiers);
      final triggers = compute.upcoming(
        alarm: alarm(),
        schedule: real,
        now: local(_zone, 2026, 3, 10, 12),
      );
      expect(triggers, hasLength(9));
      for (final at in triggers) {
        final day = real.day(real.dateAt(at)).valueOrNull!;
        expect(day[Prayer.fajr].difference(at), const Duration(minutes: 30));
      }
    });
  });

  group('reminder window', () {
    final planner = ReminderPlanner(zones);
    final now = local(_zone, 2026, 3, 10, 12);
    List<PlannedReminder> plan(
      NotificationSettings notifications, {
      PlanLimits limits = PlatformPlanLimits.ios,
      Map<String, String> customSounds = const {},
    }) => planner.plan(
      schedule: fixed,
      settings: AppSettings(
        notifications: notifications,
        customSounds: customSounds,
      ),
      now: now,
      limits: limits,
    );

    test('stays inside the iOS limit and keeps the soonest', () {
      const busy = NotificationSettings(
        defaults: ReminderRule(before: {5, 10, 15, 30}, after: {10, 20}),
      );
      final capped = plan(busy);
      expect(capped, hasLength(PlatformPlanLimits.iosPendingCap));
      expect(capped.length, lessThan(PlatformPlanLimits.iosHardCap));
      final all = plan(busy, limits: (days: 14, maxPending: 100000));
      expect(capped.map((r) => r.id), all.take(capped.length).map((r) => r.id));
    });

    test('is ordered, unique and in the future', () {
      final result = plan(
        const NotificationSettings(
          defaults: ReminderRule(before: {5, 15}, after: {10}),
        ),
        limits: PlatformPlanLimits.android,
      );
      expect(result.map((r) => r.id).toSet(), hasLength(result.length));
      for (var i = 0; i < result.length; i++) {
        expect(result[i].at.isAfter(now), isTrue);
        if (i > 0) expect(result[i].at.isBefore(result[i - 1].at), isFalse);
      }
    });

    test('per-prayer rules override the default', () {
      final result = plan(
        const NotificationSettings(
          overrides: {Prayer.asr: ReminderRule(enabled: false)},
        ),
      );
      bool isAsr(PlannedReminder r) => switch (r.subject) {
        PrayerSubject(prayer: Prayer.asr) => true,
        _ => false,
      };
      expect(result.any(isAsr), isFalse);
      expect(result, isNotEmpty);
    });

    test('Friday has reminders of its own, counted to the sermon', () {
      String at(PlannedReminder reminder) {
        final clock = zones.wallClock(reminder.at, algiers.zoneId);
        return '${clock.hour}:${clock.minute}';
      }

      List<String> dhuhr(NotificationSettings settings, int day) => [
        for (final reminder in plan(settings))
          if (reminder.id.startsWith('2026-03-$day|dhuhr|'))
            '${reminder.id.split('|').last} ${at(reminder)}',
      ];
      const settings = NotificationSettings(
        jumuahRule: ReminderRule(before: {45}),
        jumuahAt: MinuteOfDay(13 * 60),
      );
      // The adhan comes when the time begins, at 12:30.
      expect(dhuhr(settings, 13), ['b45 12:15', 'at 12:30']);
      expect(dhuhr(settings, 12), ['b15 12:15', 'at 12:30']);
      // At home it is Dhuhr as on any day.
      expect(dhuhr(settings.copyWith(hasJumuah: false), 13), [
        'b15 12:15',
        'at 12:30',
      ]);
    });

    test('a reminder before the iqama needs one, and not on Friday', () {
      List<String> dhuhr(NotificationSettings settings, int day) => [
        for (final reminder in plan(settings))
          if (reminder.id.startsWith('2026-03-$day|dhuhr|i'))
            '${zones.wallClock(reminder.at, algiers.zoneId)}'.substring(11, 16),
      ];
      const settings = NotificationSettings(
        overrides: {
          Prayer.dhuhr: ReminderRule(beforeIqama: {10}),
        },
        jumuahAt: MinuteOfDay(13 * 60),
      );
      expect(dhuhr(settings, 12), isEmpty);
      final offset = settings.withIqama(Prayer.dhuhr, offset: 30);
      expect(dhuhr(offset, 12), ['12:50']);
      expect(dhuhr(offset, 13), isEmpty);
      final byClock = offset.withIqama(
        Prayer.dhuhr,
        time: const MinuteOfDay(13 * 60 + 15),
      );
      expect(byClock.iqamaOffsets, isEmpty);
      expect(dhuhr(byClock, 12), ['13:05']);
    });

    test('an iqama by the clock counts only while the prayer lasts', () {
      final day = fixed.day(CivilDate(2026, 3, 12)).valueOrNull!;
      DateTime? iqama(Prayer prayer, int minute) => const NotificationSettings()
          .withIqama(prayer, time: MinuteOfDay(minute))
          .congregation(prayer, day, fixed);
      // Dhuhr begins at 12:30 and ends at 15:45.
      expect(iqama(Prayer.dhuhr, 12 * 60), isNull);
      expect(iqama(Prayer.dhuhr, 13 * 60), local(_zone, 2026, 3, 12, 13));
      expect(iqama(Prayer.dhuhr, 16 * 60), isNull);
      // Isha can begin late, and its iqama after midnight.
      expect(iqama(Prayer.isha, 10), local(_zone, 2026, 3, 13, 0, 10));
      expect(iqama(Prayer.isha, 19 * 60), isNull);
    });

    test('a bell covers one prayer on one day', () {
      final today = CivilDate(2026, 3, 10);
      final tomorrow = today.addDays(1);
      const usual = NotificationSettings(
        defaults: ReminderRule(vibration: ReminderVibration.off),
      );
      List<PlannedReminder> asr(NotificationSettings settings, CivilDate day) =>
          plan(settings).where((r) => r.id.startsWith('$day|asr|')).toList();

      expect(usual.bell(today, Prayer.asr), BellMode.sound);
      for (final (mode, delivery, vibration) in [
        (BellMode.vibrate, ReminderDelivery.vibrate, ReminderVibration.normal),
        (BellMode.silent, ReminderDelivery.silent, ReminderVibration.off),
      ]) {
        final settings = usual.withBell(today, Prayer.asr, mode, today: today);
        expect(settings.bell(today, Prayer.asr), mode);
        // The one before it as well.
        expect(asr(settings, today), hasLength(2));
        for (final reminder in asr(settings, today)) {
          expect(reminder.delivery, delivery);
          expect(reminder.vibration, vibration);
        }
        for (final reminder in asr(settings, tomorrow)) {
          expect(reminder.delivery, ReminderDelivery.standard);
        }
        final back = settings.withBell(
          today,
          Prayer.asr,
          BellMode.sound,
          today: today,
        );
        expect(back.bells, isEmpty);
      }

      // Changing tomorrow keeps today's bell, until today is over.
      final both = usual
          .withBell(today, Prayer.asr, BellMode.silent, today: today)
          .withBell(tomorrow, Prayer.fajr, BellMode.vibrate, today: today);
      expect(both.bell(today, Prayer.asr), BellMode.silent);
      final later = both.withBell(
        tomorrow,
        Prayer.isha,
        BellMode.silent,
        today: tomorrow,
      );
      expect(later.bell(today, Prayer.asr), BellMode.sound);
      expect(later.bell(tomorrow, Prayer.fajr), BellMode.vibrate);
    });

    test('a bell shows what the settings do, and goes before them', () {
      final today = CivilDate(2026, 3, 10);
      NotificationSettings sound(NotificationSettings settings) =>
          settings.withBell(today, Prayer.asr, BellMode.sound, today: today);
      ReminderDelivery atAsr(NotificationSettings settings) =>
          plan(settings).firstWhere((r) => r.id == '$today|asr|at').delivery;

      for (final (settings, mode) in const [
        (NotificationSettings(vibrateOnly: true), BellMode.vibrate),
        (
          NotificationSettings(
            defaults: ReminderRule(delivery: ReminderDelivery.vibrate),
          ),
          BellMode.vibrate,
        ),
        (
          NotificationSettings(
            defaults: ReminderRule(delivery: ReminderDelivery.silent),
          ),
          BellMode.silent,
        ),
        (
          NotificationSettings(
            defaults: ReminderRule(delivery: ReminderDelivery.adhan),
            silenceAdhan: true,
          ),
          BellMode.silent,
        ),
        // Nothing would come at all.
        (
          NotificationSettings(
            defaults: ReminderRule(before: {}, atTime: false),
          ),
          BellMode.silent,
        ),
        (
          NotificationSettings(defaults: ReminderRule(enabled: false)),
          BellMode.silent,
        ),
      ]) {
        expect(settings.bell(today, Prayer.asr), mode);
        expect(atAsr(sound(settings)), ReminderDelivery.standard);
      }
      const adhan = NotificationSettings(
        defaults: ReminderRule(delivery: ReminderDelivery.adhan),
      );
      final muted = adhan.withBell(
        today,
        Prayer.asr,
        BellMode.vibrate,
        today: today,
      );
      expect(atAsr(sound(muted)), ReminderDelivery.adhan);
    });

    test('quiet hours that cross midnight silence, but do not remove', () {
      final result = plan(
        const NotificationSettings(
          defaults: ReminderRule(before: {}),
          quietHours: (
            start: MinuteOfDay(22 * 60),
            end: MinuteOfDay(5 * 60 + 30),
          ),
        ),
      );
      for (final reminder in result) {
        expect(
          reminder.delivery,
          reminder.id.contains('|fajr|')
              ? ReminderDelivery.silent
              : ReminderDelivery.standard,
        );
      }
    });

    test('the adhan plays at prayer time only, and can be silenced', () {
      const rule = ReminderRule(delivery: ReminderDelivery.adhan);
      final result = plan(const NotificationSettings(defaults: rule));
      for (final reminder in result) {
        expect(
          reminder.delivery,
          reminder.id.endsWith('|at')
              ? ReminderDelivery.adhan
              : ReminderDelivery.standard,
        );
      }
      final silenced = plan(
        const NotificationSettings(defaults: rule, silenceAdhan: true),
      );
      expect(
        silenced.where((r) => r.id.endsWith('|at')).map((r) => r.delivery),
        everyElement(ReminderDelivery.silent),
      );
    });

    test('a recording of the adhan plays at prayer time only', () {
      List<PlannedReminder> withSound(ReminderDelivery delivery, String id) =>
          plan(
            NotificationSettings(
              defaults: ReminderRule(
                after: const {5},
                delivery: delivery,
                soundId: id,
              ),
            ),
            customSounds: const {'mine.mp3': 'Adhan'},
          );
      final adhan = withSound(ReminderDelivery.adhan, 'mine.mp3');
      expect(adhan.any((r) => r.id.endsWith('|a5')), isTrue);
      for (final reminder in adhan) {
        expect(
          reminder.soundId,
          reminder.id.endsWith('|at') ? 'mine.mp3' : 'chime',
          reason: reminder.id,
        );
      }
      // As a plain sound it is what the user picked for all of them.
      expect(
        withSound(ReminderDelivery.standard, 'mine.mp3').map((r) => r.soundId),
        everyElement('mine.mp3'),
      );
      expect(
        withSound(ReminderDelivery.adhan, 'dawn').map((r) => r.soundId),
        everyElement('dawn'),
      );
    });

    test('vibrate only replaces every sound, and silent stays silent', () {
      const adhan = ReminderRule(delivery: ReminderDelivery.adhan);
      Set<ReminderDelivery> kinds(NotificationSettings settings) =>
          plan(settings).map((r) => r.delivery).toSet();
      expect(
        kinds(const NotificationSettings(defaults: adhan, vibrateOnly: true)),
        {ReminderDelivery.vibrate},
      );
      expect(
        kinds(
          const NotificationSettings(
            defaults: ReminderRule(delivery: ReminderDelivery.silent),
            vibrateOnly: true,
          ),
        ),
        {ReminderDelivery.silent},
      );
    });

    test('the master switch stops everything', () {
      expect(plan(const NotificationSettings(enabled: false)), isEmpty);
    });
  });

  group('re-planning', () {
    test('without a place it clears what was scheduled', () async {
      final app = TestApp(
        now: local(_zone, 2026, 3, 10, 12),
        settings: const AppSettings(),
      );
      await app.services.replanner.run();
      expect(app.scheduler.plans.single.reminders, isEmpty);
      expect(app.scheduler.plans.single.timeline, isEmpty);
    });

    test('switches a one-time alarm off after it has rung', () async {
      final app = TestApp(now: local(_zone, 2026, 3, 10, 12));
      final alarms = app.services.alarms;
      await alarms.save(const Alarm(id: AlarmId('once'), repeat: OnceRepeat()));
      await app.services.replanner.run();
      final ring = local(_zone, 2026, 3, 11, 4, 30);
      expect((await alarms.all()).single.armedFor, ring);
      expect(app.scheduler.plans.last.alarms.single.at, ring);

      app.clock.now = ring.add(const Duration(minutes: 1));
      await app.services.replanner.run();
      expect((await alarms.all()).single.enabled, isFalse);
      expect(app.scheduler.plans.last.alarms, isEmpty);
    });

    test('an alarm of an earlier version is switched off too', () async {
      final app = TestApp(now: local(_zone, 2026, 3, 10, 12));
      final AppServices(:alarms, :replanner) = app.services;
      final json = Alarm(
        id: const AlarmId('once'),
        armedFor: local(_zone, 2026, 3, 10, 11),
      ).toJson()..remove('repeat');
      app.database.execute('INSERT INTO alarm VALUES (?, ?)', [
        'once',
        jsonEncode({...json, 'weekdays': <int>[]}),
      ]);
      await replanner.run();
      expect((await alarms.all()).single.enabled, isFalse);
    });

    test('an alarm that cannot be switched off does not hang it', () async {
      final app = TestApp(now: local(_zone, 2026, 3, 10, 12));
      final spent = Alarm(
        id: const AlarmId('once'),
        repeat: const OnceRepeat(),
        armedFor: local(_zone, 2026, 3, 10, 11),
      );
      app.database.execute('INSERT INTO alarm VALUES (?, ?)', [
        'other',
        jsonEncode(spent.toJson()),
      ]);
      await app.services.replanner.run();
      expect(app.scheduler.plans, hasLength(3));
      expect(app.scheduler.plans.last.alarms, isEmpty);
    });

    test('what is changed meanwhile stays, and is planned again', () async {
      final calculator = _Interrupted();
      final app = TestApp(
        now: local(_zone, 2026, 3, 10, 12),
        calculator: calculator,
      );
      final TestApp(:scheduler, :store, services: AppServices(:alarms)) = app;
      const once = Alarm(id: AlarmId('once'), repeat: OnceRepeat());
      await alarms.save(once);
      calculator.meanwhile = () => unawaited(alarms.delete(once.id));
      await app.services.replanner.run();
      expect(await alarms.all(), isEmpty);
      expect(scheduler.plans.last.alarms, isEmpty);

      await alarms.save(once);
      calculator.meanwhile = () =>
          unawaited(alarms.save(once.copyWith(label: 'Work')));
      await app.services.replanner.run();
      final saved = (await alarms.all()).single;
      expect(saved.label, 'Work');
      expect(saved.armedFor, scheduler.plans.last.alarms.single.at);

      expect(scheduler.plans.last.reminders, isNotEmpty);
      calculator.meanwhile = () => store.value = store.value.copyWith(
        notifications: const NotificationSettings(enabled: false),
      );
      await app.services.replanner.run();
      expect(scheduler.plans.last.reminders, isEmpty);

      // Without a change, one plan is enough.
      final plans = scheduler.plans.length;
      await app.services.replanner.run();
      expect(scheduler.plans, hasLength(plans + 1));
    });

    test('plans the Hijri change at each Maghrib', () async {
      final app = TestApp(now: local(_zone, 2026, 2, 17, 12));
      await app.services.replanner.run();
      final change = app.scheduler.plans.single.hijriChanges.firstWhere(
        (c) => c.from == local(_zone, 2026, 2, 17, 18, 10),
      );
      expect((change.date.month, change.date.day), (9, 1));
    });
  });
}

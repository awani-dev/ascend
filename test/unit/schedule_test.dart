import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminder_planner.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

const _zone = 'Africa/Algiers';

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
      AthkarSettings athkar = const AthkarSettings(),
      Map<String, String> customSounds = const {},
    }) => planner.plan(
      schedule: fixed,
      settings: AppSettings(
        notifications: notifications,
        athkar: athkar,
        customSounds: customSounds,
      ),
      now: now,
      limits: limits,
      fastingDays: FastingDays(
        plan: const FastingPlan(days: {}),
        hijriOf: (_) => null,
        answer: null,
      ),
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
        dhuhrAt: MinuteOfDay(12 * 60),
        jumuahAt: MinuteOfDay(13 * 60),
      );
      // The adhan comes when the time begins, at 12:30.
      expect(dhuhr(settings, 13), ['b45 12:15', 'at 12:30']);
      // Dhuhr has not begun at noon, so its fixed iqama does not count.
      expect(dhuhr(settings, 12), ['b15 12:15', 'at 12:30']);
      expect(
        dhuhr(
          settings.copyWith(dhuhrAt: () => const MinuteOfDay(13 * 60 + 30)),
          12,
        ),
        ['at 12:30', 'b15 13:15'],
      );
      // At home it is Dhuhr as on any day.
      expect(dhuhr(settings.copyWith(hasJumuah: false), 13), [
        'b15 12:15',
        'at 12:30',
      ]);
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
            athkar: const AthkarSettings(morningReminder: Minutes(20)),
            customSounds: const {'mine.mp3': 'Adhan'},
          );
      final adhan = withSound(ReminderDelivery.adhan, 'mine.mp3');
      expect(adhan.any((r) => r.id.endsWith('|morning')), isTrue);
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

    test('athkar reminders follow Fajr and Asr', () {
      final result = plan(
        const NotificationSettings(defaults: ReminderRule(enabled: false)),
        athkar: const AthkarSettings(
          morningReminder: Minutes(20),
          eveningReminder: Minutes(10),
        ),
      );
      expect(result.first.at, local(_zone, 2026, 3, 10, 15, 55));
      expect(result[1].at, local(_zone, 2026, 3, 11, 5, 20));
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

    test('plans the Hijri change at each Maghrib', () async {
      final app = TestApp(now: local(_zone, 2026, 2, 17, 12));
      await app.services.replanner.run();
      final change = app.scheduler.plans.single.hijriChanges.firstWhere(
        (c) => c.from == local(_zone, 2026, 2, 17, 18, 10),
      );
      expect((change.date.month, change.date.day), (9, 1));
    });
  });

  group('fasting reminders', () {
    // 10 March 2026 is a Tuesday in Ramadan; Ramadan ends on the 19th.
    // 7 April is a Tuesday outside it.
    Future<List<PlannedReminder>> plan(
      DateTime now, {
      FastingSettings fasting = const FastingSettings(),
      NotificationSettings notifications = const NotificationSettings(),
      bool? answer,
    }) async {
      final app = TestApp(
        now: now,
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          fasting: fasting,
          notifications: notifications,
        ),
      );
      if (answer != null) {
        final day = scheduleIn(algiers).dateAt(now);
        await app.services.fasting.save((day: day, fasting: answer));
      }
      await app.services.replanner.run();
      return app.scheduler.plans.single.reminders;
    }

    List<String> on(String day, List<PlannedReminder> all) => [
      for (final r in all)
        if (r.id.startsWith(day) &&
            (r.id.contains('fasting') || r.id.contains('maghrib')))
          r.id.substring(day.length + 1),
    ];
    final ramadan = local(_zone, 2026, 3, 10, 1);
    final ordinary = local(_zone, 2026, 4, 7, 9);

    test('come in Ramadan without an answer, once at each moment', () async {
      final all = await plan(ramadan);
      expect(on('2026-03-10', all), [
        'fasting|suhoor45',
        'fasting|iftar15',
        'maghrib|at',
      ]);
      expect(all.first.at, local(_zone, 2026, 3, 10, 4, 15));
      final maghrib = all.firstWhere((r) => r.id == '2026-03-10|maghrib|at');
      expect((maghrib.subject as PrayerSubject).breaksFast, isTrue);
    });

    test('stop when the answer is no', () async {
      final all = await plan(ramadan, answer: false);
      expect(on('2026-03-10', all), ['maghrib|b15', 'maghrib|at']);
      expect(on('2026-03-11', all), contains('fasting|iftar15'));
    });

    test('outside Ramadan they need a yes, for that day only', () async {
      expect(on('2026-04-07', await plan(ordinary)), [
        'maghrib|b15',
        'maghrib|at',
      ]);
      final all = await plan(ordinary, answer: true);
      expect(on('2026-04-07', all), ['fasting|iftar15', 'maghrib|at']);
      expect(on('2026-04-08', all), ['maghrib|b15', 'maghrib|at']);
    });

    test('suhoor follows the chosen days', () async {
      final all = await plan(
        ordinary,
        fasting: const FastingSettings(
          plan: FastingPlan(weekdays: FastingPlan.mondayThursday),
        ),
      );
      expect(
        [
          for (final r in all)
            if (r.id.contains('suhoor')) r.id.split('|')[0],
        ],
        ['2026-04-09', '2026-04-13', '2026-04-16', '2026-04-20'],
      );
    });

    test('iftar is announced even when Maghrib reminders are off', () async {
      final all = await plan(
        ordinary,
        answer: true,
        notifications: const NotificationSettings(
          overrides: {Prayer.maghrib: ReminderRule(enabled: false)},
        ),
      );
      expect(on('2026-04-07', all), ['fasting|iftar15', 'fasting|iftar']);
    });

    test('never expects a fast on Eid or the days of Tashriq', () {
      FastingDays days(int month, int day) => FastingDays(
        plan: FastingPlan(
          days: FastDay.values.toSet(),
          weekdays: const {1, 2, 3, 4, 5, 6, 7},
        ),
        hijriOf: (_) => HijriDate(1447, month, day),
        answer: null,
      );
      final monday = CivilDate(2026, 4, 13);
      for (final (month, day) in [(10, 1), (12, 10), (12, 11), (12, 13)]) {
        expect(days(month, day).isFasted(monday), isFalse);
      }
      expect(days(12, 14).isFasted(monday), isTrue);
      expect(days(9, 5).isFasted(monday), isTrue);
    });
  });

  group('athkar windows', () {
    const windows = AthkarWindows();
    const settings = AthkarSettings();

    test('active set follows the prayer times', () {
      AthkarPeriod? at(int hour, [int minute = 0]) => windows
          .active(fixed, settings, local(_zone, 2026, 3, 10, hour, minute))
          ?.period;
      expect(at(4, 59), isNull);
      expect(at(5), AthkarPeriod.morning);
      expect(at(12, 30), isNull);
      expect(at(15, 45), AthkarPeriod.evening);
      expect(at(19, 40), isNull);
    });
  });
}

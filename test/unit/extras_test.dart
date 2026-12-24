import 'dart:convert';
import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/user_repositories.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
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
import 'package:sqlite3/sqlite3.dart';

import '../support/fakes.dart';

void main() {
  group('Duha', () {
    test('is inside the morning, away from sunrise and the zenith', () {
      for (final place in [algiers, newYork]) {
        final schedule = scheduleIn(place);
        for (var month = 1; month <= 12; month++) {
          final day = schedule.day(CivilDate(2026, month, 15)).valueOrNull!;
          final (:start, :end) = day.duha!;
          expect(
            start.difference(day[Prayer.sunrise]).inMinutes,
            inInclusiveRange(12, 18),
          );
          expect(
            day[Prayer.dhuhr].difference(end).inMinutes,
            inInclusiveRange(9, 20),
          );
        }
      }
    });

    test('a correction to Dhuhr does not extend it', () {
      final date = CivilDate(2026, 12, 22);
      final plain = scheduleIn(algiers).day(date).valueOrNull!;
      final adjusted = scheduleIn(
        algiers,
        settings: const CalculationSettings(adjustments: {Prayer.dhuhr: 7}),
      ).day(date).valueOrNull!;
      expect(
        adjusted[Prayer.dhuhr].difference(plain[Prayer.dhuhr]).inMinutes,
        7,
      );
      expect(adjusted.duha, plain.duha);
    });
  });

  group('forbidden prayer times', () {
    test('surround sunrise, noon and sunset, and leave Duha free', () {
      for (final place in [algiers, newYork]) {
        final schedule = scheduleIn(place);
        for (var month = 1; month <= 12; month++) {
          final day = schedule.day(CivilDate(2026, month, 15)).valueOrNull!;
          final [sunrise, noon, sunset] = day.forbidden;
          expect(sunrise.time, ForbiddenTime.sunrise);
          expect(sunrise.start, day[Prayer.sunrise]);
          expect(sunrise.end, day.duha!.start);
          expect(noon.time, ForbiddenTime.noon);
          expect(noon.start, day.duha!.end);
          expect(noon.end, day[Prayer.dhuhr]);
          expect(sunset.time, ForbiddenTime.sunset);
          expect(sunset.start.isAfter(day[Prayer.asr]), isTrue);
          expect(sunset.end, day[Prayer.maghrib]);
          expect(
            sunset.end.difference(sunset.start).inMinutes,
            inInclusiveRange(15, 18),
          );
        }
      }
    });

    test('begin with the sun, whatever corrections the user made', () {
      final date = CivilDate(2026, 12, 22);
      final plain = scheduleIn(algiers).day(date).valueOrNull!;
      final adjusted = scheduleIn(
        algiers,
        settings: const CalculationSettings(
          adjustments: {Prayer.sunrise: 5, Prayer.dhuhr: 7, Prayer.maghrib: 3},
        ),
      ).day(date).valueOrNull!;
      expect(
        [for (final time in adjusted.forbidden) time.start],
        [for (final time in plain.forbidden) time.start],
      );
      // They last until the prayer the user sees.
      expect(adjusted.forbidden[1].end, adjusted[Prayer.dhuhr]);
      expect(adjusted.forbidden[2].end, adjusted[Prayer.maghrib]);
    });
  });

  group('reminders for other times', () {
    final schedule = scheduleIn(algiers);
    final now = local('Africa/Algiers', 2026, 3, 10, 1);
    List<PlannedReminder> plan(NotificationSettings notifications) =>
        ReminderPlanner(zones)
            .plan(
              schedule: schedule,
              settings: AppSettings(notifications: notifications),
              now: now,
              limits: PlatformPlanLimits.android,
              fastingDays: FastingDays(
                plan: const FastingPlan(days: {}),
                hijriOf: (_) => null,
                answer: null,
              ),
            )
            .where((r) => r.subject is ExtraTimeSubject)
            .toList();

    test('are off until turned on', () {
      expect(plan(const NotificationSettings()), isEmpty);
    });

    test('ring at the time itself, without the adhan', () {
      final on = const NotificationSettings()
          .withExtraBell(ExtraTime.sunrise, BellMode.sound)
          .withExtraBell(ExtraTime.duha, BellMode.sound);
      final reminders = plan(on);
      final day = schedule.day(CivilDate(2026, 3, 10)).valueOrNull!;
      expect(reminders.first.at, day[Prayer.sunrise]);
      expect(reminders.first.id, '2026-03-10|sunrise|at');
      expect(reminders[1].at, day.duha!.start);
      expect(
        reminders.map((r) => r.delivery),
        everyElement(ReminderDelivery.standard),
      );
      expect(
        plan(on.withExtraBell(ExtraTime.sunrise, BellMode.silent)).first.id,
        contains('duha'),
      );
      final quiet = on.withExtraBell(ExtraTime.duha, BellMode.vibrate);
      expect(quiet.extraBell(ExtraTime.duha), BellMode.vibrate);
      expect(plan(quiet)[1].delivery, ReminderDelivery.vibrate);
      expect(
        quiet
            .withExtraBell(ExtraTime.duha, BellMode.sound)
            .extraRule(ExtraTime.duha)
            .delivery,
        ReminderDelivery.standard,
      );
    });

    test('turning one on always gives a reminder', () {
      const none = NotificationSettings(
        extras: {
          ExtraTime.duha: ReminderRule(
            enabled: false,
            before: {},
            atTime: false,
          ),
        },
      );
      expect(
        none
            .withExtraBell(ExtraTime.duha, BellMode.sound)
            .hasReminder(ExtraTime.duha),
        isTrue,
      );
    });
  });

  test('new settings are stored, and may be missing from older files', () {
    final settings = AppSettings(
      notifications: const NotificationSettings().withExtraBell(
        ExtraTime.duha,
        BellMode.sound,
      ),
    );
    final json =
        jsonDecode(jsonEncode(settings.toJson())) as Map<String, Object?>;
    final loaded = AppSettings.tryParse(json).valueOrNull!;
    expect(loaded.notifications.hasReminder(ExtraTime.duha), isTrue);

    (json['notifications']! as Map<String, Object?>).remove('extras');
    final older = AppSettings.tryParse(json).valueOrNull!;
    expect(older.notifications.extras, isEmpty);
  });

  group('tasbeeh', () {
    test('the ring has a part for each phrase', () {
      final prayer = tasbeehList.first;
      List<double> after(int count) =>
          TasbeehCounts(day: CivilDate(2026, 3, 10))
              .withCount(prayer, count)
              .phraseFractions(prayer);
      expect(after(0), [0, 0, 0, 0]);
      expect(after(33), [1, 0, 0, 0]);
      expect(after(66 + 11), [1, 1, closeTo(1 / 3, 0.001), 0]);
      expect(after(100), [1, 1, 1, 1]);
      expect(after(101), [closeTo(1 / 33, 0.001), 0, 0, 0]);
      final free = tasbeehList.firstWhere((t) => t.narratedTotal == null);
      final counts = TasbeehCounts(day: CivilDate(2026, 3, 10));
      expect(counts.withCount(free, 7).phraseFractions(free), isEmpty);
      expect(
        counts.withCount(free, 5).withGoal(free, 10).phraseFractions(free),
        [0.5],
      );
    });

    Tasbeeh item(String id) => tasbeehList.firstWhere((t) => t.id == id);

    test('every text names al-Bukhari or Muslim', () {
      expect(
        tasbeehList.map((t) => t.id).toSet(),
        hasLength(tasbeehList.length),
      );
      for (final t in tasbeehList) {
        expect(t.source.en, matches('Bukhari|Muslim'), reason: t.id);
        // The same narration numbers in each language.
        List<String> numbers(String s) =>
            RegExp(r'\d+').allMatches(s).map((m) => m[0]!).toList();
        expect(numbers(t.source.ar), numbers(t.source.en), reason: t.id);
        expect(numbers(t.source.fr), numbers(t.source.en), reason: t.id);
      }
    });

    test('after prayer it moves through 33, 33, 33 and one', () {
      final after = item('afterPrayer');
      expect(after.narratedTotal, 100);
      expect(after.at(32).step, after.steps[0]);
      expect(after.at(33), (step: after.steps[1], done: 0));
      expect(after.at(99), (step: after.steps[3], done: 0));
      expect(after.at(100), (step: after.steps[3], done: 1));
      expect(item('beforeSleep').narratedTotal, 100);
    });

    test('counts are kept for the day, goals for longer', () async {
      final repository = SqliteTasbeehRepository(openInMemoryUserDatabase());
      expect(await repository.load(), isNull);
      final day = CivilDate(2026, 3, 10);
      final free = item('hawqala');
      await repository.save(
        TasbeehCounts(day: day).withCount(free, 12).withGoal(free, 50),
      );
      final stored = (await repository.load())!;
      expect(stored.on(day).of(free), 12);
      expect(stored.on(day.addDays(1)).of(free), 0);
      expect(stored.on(day.addDays(1)).roundOf(free), 50);
      expect(stored.withGoal(free, null).roundOf(free), isNull);
      expect(stored.withCount(free, -1).of(free), 0);
    });
  });

  test('texts left out by the audit are not in the app', () {
    List<Object?> list(String name) =>
        jsonDecode(File('tool/sources/athkar/$name').readAsStringSync())
            as List<Object?>;
    final audit = jsonDecode(
      File('tool/sources/athkar/authenticity.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final removed = (audit['remove']! as Map<String, Object?>).keys.toSet();
    final texts = {
      for (final item in list('seen-ar.json').cast<Map<String, Object?>>())
        'seen/${item['order']}': (item['content']! as String).trim(),
      for (final chapter in list('hisn.json').cast<Map<String, Object?>>())
        for (final item
            in (chapter['items']! as List<Object?>)
                .cast<Map<String, Object?>>())
          '${chapter['id']}/${item['id']}': (item['ar']! as String).trim(),
    };
    expect(texts.keys, containsAll(removed));
    final db = sqlite3.open('assets/data/athkar.db', mode: OpenMode.readOnly);
    addTearDown(db.close);
    final shipped = {
      for (final row in db.select('SELECT ar FROM dhikr')) row['ar'] as String,
    };
    for (final key in removed) {
      expect(shipped, isNot(contains(texts[key])), reason: key);
    }
  });
}

import 'dart:convert';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminder_planner.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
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
}

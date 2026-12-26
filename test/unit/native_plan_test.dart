import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_defaults.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/day_accent.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/platform/native_plan_scheduler.dart';
import 'package:ascend_native/ascend_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);

  final scheduler = NativePlanScheduler(
    host: AscendHostApi(),
    zones: zones,
    customSoundPath: (id) => id,
  );
  final prayerAt = local('Africa/Algiers', 2026, 3, 10, 18, 50);
  const early = Minutes(15);
  final at = prayerAt.subtract(const Duration(minutes: 15));

  NativePlan native(ReminderSubject subject) => scheduler.toNative(
    SchedulePlan(
      reminders: [
        PlannedReminder(
          id: 'r',
          at: at,
          subject: subject,
          delivery: ReminderDelivery.standard,
          vibration: ReminderVibration.normal,
          soundId: 'chime',
        ),
      ],
      alarms: const [],
      timeline: const [],
      hijriChanges: const [],
      silences: const [],
    ),
    const AppSettings(),
    phoneUses24Hours: true,
  );

  test('times follow the clock of the phone until one is chosen', () {
    String written(ClockFormat clock, {required bool phoneUses24Hours}) =>
        scheduler
            .testAlarm(
              at,
              AppSettings(
                place: algiers,
                display: DisplaySettings(clock: clock),
              ),
              phoneUses24Hours: phoneUses24Hours,
            )
            .body;
    for (final (clock, has24Hours, text) in [
      (ClockFormat.system, true, '18:35'),
      (ClockFormat.system, false, '6:35 PM'),
      (ClockFormat.twelveHours, true, '6:35 PM'),
      (ClockFormat.twentyFourHours, false, '18:35'),
    ]) {
      expect(written(clock, phoneUses24Hours: has24Hours), text);
    }
  });

  test('an alarm carries the moment it counts down to', () {
    NativeAlarm alarm(Alarm alarm, DateTime at) => scheduler
        .toNative(
          SchedulePlan(
            reminders: const [],
            alarms: [(alarm: alarm, at: at)],
            timeline: const [],
            hijriChanges: const [],
            silences: const [],
          ),
          const AppSettings(place: algiers),
          phoneUses24Hours: true,
        )
        .alarms
        .single;
    // Tuesday.
    final fajr = local('Africa/Algiers', 2026, 3, 10, 5, 40);
    const before = Alarm(id: AlarmId('a'), offset: Minutes(40), label: 'Up');
    for (final (rule, minutes) in [
      (before, -40),
      (before.copyWith(direction: AlarmDirection.after), 40),
      (before.copyWith(dayTimes: {DateTime.tuesday: -10}), -10),
    ]) {
      final native = alarm(rule, fajr.add(Duration(minutes: minutes)));
      expect(native.label, 'Up');
      expect(native.moment!.atMs, fajr.millisecondsSinceEpoch);
      expect(native.moment!.text, 'Fajr · 05:40');
      expect(native.moment!.untilText, 'until Fajr · 05:40');
    }
    // A time on the clock leads up to nothing.
    const clock = Alarm(
      id: AlarmId('a'),
      anchor: ClockAnchor(MinuteOfDay(340)),
    );
    expect(alarm(clock, fajr).moment, isNull);
  });

  test('a test alarm is an ordinary alarm with the defaults of new ones', () {
    const settings = AppSettings(
      place: algiers,
      alarmDefaults: AlarmDefaults(
        soundId: 'soft',
        snooze: Minutes(4),
        challenge: DismissChallenge.math,
        volume: 60,
        rampSeconds: 5,
      ),
    );
    final test = scheduler.testAlarm(at, settings, phoneUses24Hours: true);
    expect(test.id, 'test|${at.millisecondsSinceEpoch}');
    expect(test.atMs, at.millisecondsSinceEpoch);
    expect(test.title, 'Test alarm');
    expect(test.body, '18:35');
    expect(test.soundId, 'soft');
    expect(test.vibrate, isTrue);
    expect(test.snoozeMinutes, 4);
    expect(test.challenge, NativeChallenge.math);
    expect(test.volume, 60);
    expect(test.rampSeconds, 5);
  });

  test('only reminders in advance count down, to the time itself', () {
    int? target(ReminderSubject subject) =>
        native(subject).reminders.single.targetMs;
    PrayerSubject prayer(ReminderTrigger trigger) =>
        PrayerSubject(Prayer.maghrib, trigger, prayerAt);
    expect(
      target(prayer(const BeforePrayer(early))),
      prayerAt.millisecondsSinceEpoch,
    );
    expect(target(prayer(const AtPrayer())), isNull);
    expect(target(prayer(const AfterPrayer(early))), isNull);
    expect(target(const AthkarSubject(AthkarPeriod.morning)), isNull);
  });

  test('a tap on an athkar reminder opens them, others open the app', () {
    String? page(ReminderSubject subject) =>
        native(subject).reminders.single.page;
    expect(page(const AthkarSubject(AthkarPeriod.morning)), '/athkar/morning');
    expect(page(const AthkarSubject(AthkarPeriod.evening)), '/athkar/evening');
    expect(page(PrayerSubject(Prayer.asr, const AtPrayer(), prayerAt)), isNull);
  });

  test('reminders carry the chosen details and look', () {
    NativePlan plan(NotificationSettings notifications) => scheduler.toNative(
      SchedulePlan(
        reminders: [
          PlannedReminder(
            id: 'r',
            at: at,
            subject: PrayerSubject(
              Prayer.maghrib,
              const BeforePrayer(Minutes(90)),
              prayerAt,
            ),
            delivery: ReminderDelivery.standard,
            vibration: ReminderVibration.normal,
            soundId: 'chime',
          ),
        ],
        alarms: const [],
        timeline: const [],
        hijriChanges: [
          (
            from: at.subtract(const Duration(days: 1)),
            date: const HijriDate(1447, 9, 20),
          ),
          (
            from: at.add(const Duration(hours: 1)),
            date: const HijriDate(1447, 9, 21),
          ),
        ],
        silences: const [],
      ),
      AppSettings(place: algiers, notifications: notifications),
      phoneUses24Hours: true,
    );

    expect(plan(const NotificationSettings()).style.dayColors, isEmpty);
    final plain = plan(const NotificationSettings());
    expect(plain.reminders.single.title, '1 hour 30 minutes before Maghrib');
    expect(plain.reminders.single.body, isNot(contains('·')));
    expect(plain.style.color, 0xFFB86A00);

    final full = plan(
      const NotificationSettings(
        color: NotificationColor.neutral,
        look: ReminderLook(
          countdown: false,
          showHijri: true,
          showPlace: true,
          popUp: false,
          onLockScreen: false,
          minutes: 25,
        ),
      ),
    );
    // The date is the one on the day of the reminder.
    expect(full.reminders.single.body, contains('20'));
    expect(full.reminders.single.body, endsWith('· Algiers'));
    expect(full.style.color, isNull);
    expect(full.style.reminderCountdown, isFalse);
    expect(full.style.reminderPopUp, isFalse);
    expect(full.style.reminderOnLockScreen, isFalse);
    expect(full.style.reminderMinutes, 25);
  });

  test('a sample reminder tells the truth and follows the choices', () {
    PlannedReminder sample(NotificationSettings settings) =>
        PlannedReminder.sample(
          prayer: Prayer.maghrib,
          prayerAt: prayerAt,
          now: prayerAt.subtract(const Duration(minutes: 40)),
          settings: settings,
        );
    final plain = sample(const NotificationSettings());
    expect(
      (plain.subject as PrayerSubject).trigger,
      const BeforePrayer(Minutes(40)),
    );
    expect(plain.delivery, ReminderDelivery.standard);
    expect(
      sample(const NotificationSettings(vibrateOnly: true)).delivery,
      ReminderDelivery.vibrate,
    );
    expect(
      sample(
        const NotificationSettings(
          silenceAdhan: true,
          defaults: ReminderRule(delivery: ReminderDelivery.adhan),
        ),
      ).delivery,
      ReminderDelivery.silent,
    );
  });

  test('the colours of the day reach the phone, each until the next', () {
    NativeStyle style({required bool followsDay}) => scheduler
        .toNative(
          SchedulePlan.empty,
          AppSettings(
            place: algiers,
            appearance: AppearanceSettings(
              followsDay: followsDay,
              dynamicColor: false,
            ),
            notifications: const NotificationSettings(
              color: NotificationColor.accent,
            ),
          ),
          phoneUses24Hours: true,
        )
        .style;
    expect(style(followsDay: false).dayColors, isEmpty);
    final colors = style(followsDay: true).dayColors;
    expect(
      [for (final c in colors) (c.untilPrayerId, c.color)],
      [
        ('sunrise', dayAccents[Prayer.fajr]),
        ('dhuhr', dayAccents[Prayer.sunrise]),
        ('asr', dayAccents[Prayer.dhuhr]),
        ('maghrib', dayAccents[Prayer.asr]),
        ('isha', dayAccents[Prayer.maghrib]),
        ('fajr', dayAccents[Prayer.isha]),
      ],
    );
    expect({for (final c in colors) c.widgetInDark.accent}, hasLength(6));
  });

  test('fasts, the moon and the look reach the phone', () {
    final fajr = local('Africa/Algiers', 2026, 3, 10, 5, 40);
    // A full moon, during the total eclipse of 3 March 2026.
    final eclipse = DateTime.utc(2026, 3, 3, 11, 38);
    final plan = scheduler.toNative(
      SchedulePlan(
        reminders: const [],
        alarms: const [],
        timeline: [
          (day: CivilDate(2026, 3, 3), prayer: Prayer.dhuhr, at: eclipse),
        ],
        hijriChanges: const [],
        silences: const [],
        fasts: [(start: fajr, end: prayerAt)],
      ),
      const AppSettings(place: algiers),
      phoneUses24Hours: true,
    );
    expect(plan.fasts.single.startMs, fajr.millisecondsSinceEpoch);
    expect(plan.fasts.single.endMs, prayerAt.millisecondsSinceEpoch);
    expect(plan.timeline.single.moonCycle, closeTo(0.5, 0.01));
    expect(plan.style.icon, NativeNotificationIcon.moon);
    expect(plan.style.isSouthern, isFalse);
    expect(plan.style.accentLight, 0xFF8F4E00);
    expect(plan.style.accentDark, 0xFFFFC56B);
  });
}

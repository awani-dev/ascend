import 'package:ascend/core/time.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

const _zone = 'Africa/Algiers';

void main() {
  final schedule = scheduleIn(
    algiers,
    calculator: const FixedTimesCalculator(_zone),
  );
  // A Thursday and the Friday after it.
  final thursday = schedule.days(CivilDate(2026, 3, 12), 1).single;
  final friday = schedule.days(CivilDate(2026, 3, 13), 1).single;

  List<DoNotDisturbWindow> windows(
    DoNotDisturbSettings settings,
    PrayerDay day, {
    NotificationSettings mosque = const NotificationSettings(),
    bool isRamadan = false,
  }) => settings
      .windows(
        day,
        (prayer) => mosque.congregation(prayer, day, schedule),
        hasJumuah: mosque.hasJumuah,
        isRamadan: isRamadan,
      )
      .toList();

  group('Do Not Disturb', () {
    test('is off until the user turns it on', () {
      expect(windows(const DoNotDisturbSettings(), thursday), isEmpty);
    });

    test('covers each chosen prayer', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.asr, Prayer.maghrib},
        startAfter: 5,
        length: 15,
      );
      expect(windows(settings, thursday), [
        (
          start: local(_zone, 2026, 3, 12, 15, 50),
          end: local(_zone, 2026, 3, 12, 16, 5),
        ),
        (
          start: local(_zone, 2026, 3, 12, 18, 15),
          end: local(_zone, 2026, 3, 12, 18, 30),
        ),
      ]);
    });

    test('starts at the iqama when there is one', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.asr},
      );
      expect(
        windows(
          settings,
          thursday,
          mosque: const NotificationSettings(iqamaOffsets: {Prayer.asr: 25}),
        ).single.start,
        local(_zone, 2026, 3, 12, 16, 10),
      );
    });

    test('covers the sermon on Friday', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.dhuhr},
        fridayLength: 50,
      );
      // The iqama of Dhuhr says nothing about Friday.
      const iqama = NotificationSettings(iqamaOffsets: {Prayer.dhuhr: 20});
      expect(windows(settings, friday, mosque: iqama).single, (
        start: local(_zone, 2026, 3, 13, 12, 30),
        end: local(_zone, 2026, 3, 13, 13, 20),
      ));
      // Nor does Friday differ for whoever prays at home.
      expect(
        windows(
          settings,
          friday,
          mosque: iqama.copyWith(hasJumuah: false),
        ).single,
        (
          start: local(_zone, 2026, 3, 13, 12, 50),
          end: local(_zone, 2026, 3, 13, 13, 10),
        ),
      );
      // Only on Friday, from the fixed time of the sermon.
      final onlyFriday = settings.copyWith(prayers: const {});
      expect(windows(onlyFriday, thursday), isEmpty);
      expect(
        windows(
          onlyFriday,
          friday,
          mosque: const NotificationSettings(jumuahAt: MinuteOfDay(13 * 60)),
        ).single.start,
        local(_zone, 2026, 3, 13, 13),
      );
    });

    test('a prayer can have times of its own, and Ramadan longer nights', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.asr, Prayer.isha},
        own: {Prayer.asr: (start: 0, length: 5)},
        tarawihLength: 90,
      );
      final [asr, isha] = windows(
        settings,
        thursday,
        mosque: const NotificationSettings(iqamaOffsets: {Prayer.asr: 25}),
      );
      expect(asr, (
        start: local(_zone, 2026, 3, 12, 15, 45),
        end: local(_zone, 2026, 3, 12, 15, 50),
      ));
      expect(isha.end.difference(isha.start).inMinutes, 20);
      final night = windows(settings, thursday, isRamadan: true).last;
      expect(night.end.difference(night.start).inMinutes, 90);
    });

    test('own times can start with the iqama, wherever that is', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.asr},
        own: {Prayer.asr: (start: null, length: 5)},
      );
      expect(
        windows(
          settings,
          thursday,
          mosque: const NotificationSettings(iqamaOffsets: {Prayer.asr: 25}),
        ).single.start,
        local(_zone, 2026, 3, 12, 16, 10),
      );
      // Without an iqama it starts as all others do.
      expect(
        windows(settings, thursday).single.start,
        local(_zone, 2026, 3, 12, 15, 55),
      );
    });

    test('one prayer turns it on for itself, and the last one off', () {
      const off = DoNotDisturbSettings();
      final asr = off.withSilence(Prayer.asr, isOn: true);
      expect(asr.enabled, isTrue);
      expect(asr.prayers, {Prayer.asr});
      expect(asr.silencesJumuah, isFalse);
      final friday = asr.withSilence(Prayer.dhuhr, isOn: true, isJumuah: true);
      expect(friday.silences(Prayer.dhuhr, isJumuah: true), isTrue);
      expect(friday.silences(Prayer.dhuhr), isFalse);
      final none = friday
          .withSilence(Prayer.asr, isOn: false)
          .withSilence(Prayer.dhuhr, isOn: false, isJumuah: true);
      expect(none.enabled, isFalse);
      // Turned on for all, it must silence something.
      final all = none.withEnabled(isOn: true);
      expect(all.prayers, {...Prayer.obligatory});
      expect(all.silencesJumuah, isTrue);
    });

    test("settings from before Jumu'ah was apart go on as they were", () {
      for (final prayers in [
        {Prayer.dhuhr},
        {Prayer.asr},
      ]) {
        final json = DoNotDisturbSettings(prayers: prayers).toJson()
          ..remove('jumuah')
          ..remove('own')
          ..remove('fridayStart')
          ..remove('tarawih');
        final read = DoNotDisturbSettings.fromJson(json);
        expect(read.silencesJumuah, prayers.contains(Prayer.dhuhr));
        expect((read.fridayStart, read.tarawihLength), (0, 0));
      }
    });

    test('is saved and read back', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.isha},
        startAfter: 3,
        length: 35,
        own: {
          Prayer.fajr: (start: 15, length: 10),
          Prayer.isha: (start: null, length: 40),
        },
        silencesJumuah: false,
        fridayStart: 5,
        fridayLength: 70,
        tarawihLength: 100,
        exceptions: DoNotDisturbExceptions.alarmsOnly,
      );
      expect(
        DoNotDisturbSettings.fromJson(settings.toJson()).toJson(),
        settings.toJson(),
      );
    });
  });

  test('settings saved before these options existed keep working', () {
    final json = const AppSettings(
      notifications: NotificationSettings(
        defaults: ReminderRule(soundId: 'soft'),
      ),
    ).toJson()..remove('doNotDisturb');
    final notifications = json['notifications']! as Map<String, Object?>;
    (notifications['defaults']! as Map<String, Object?>).remove('vibration');

    final read = AppSettings.tryParse(json).valueOrNull!;
    expect(read.notifications.defaults.soundId, 'soft');
    expect(read.notifications.defaults.vibration, ReminderVibration.normal);
    expect(read.doNotDisturb.enabled, isFalse);
  });
}

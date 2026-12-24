import 'package:ascend/core/time.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/quran/domain/quran.dart';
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

  group('Do Not Disturb', () {
    test('is off until the user turns it on', () {
      expect(const DoNotDisturbSettings().windows(thursday, const {}), isEmpty);
    });

    test('covers each chosen prayer', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.asr, Prayer.maghrib},
        startAfter: 5,
        length: 15,
      );
      expect(settings.windows(thursday, const {}), [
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
        settings.windows(thursday, const {Prayer.asr: 25}).single.start,
        local(_zone, 2026, 3, 12, 16, 10),
      );
    });

    test('covers the sermon on Friday', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.dhuhr},
        fridayLength: 50,
      );
      expect(settings.windows(friday, const {Prayer.dhuhr: 20}).single, (
        start: local(_zone, 2026, 3, 13, 12, 30),
        end: local(_zone, 2026, 3, 13, 13, 20),
      ));
    });

    test('is saved and read back', () {
      const settings = DoNotDisturbSettings(
        enabled: true,
        prayers: {Prayer.isha},
        startAfter: 3,
        length: 35,
        fridayLength: 70,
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
    for (final (section, keys) in [
      ('quran', ['layout', 'page']),
      ('fasting', ['delivery', 'vibration']),
    ]) {
      keys.forEach((json[section]! as Map<String, Object?>).remove);
    }
    final notifications = json['notifications']! as Map<String, Object?>;
    (notifications['defaults']! as Map<String, Object?>).remove('vibration');
    ((json['athkar']! as Map<String, Object?>)['haptics']!
            as Map<String, Object?>)
        .remove('followSystem');

    final read = AppSettings.tryParse(json).valueOrNull!;
    expect(read.notifications.defaults.soundId, 'soft');
    expect(read.notifications.defaults.vibration, ReminderVibration.normal);
    expect(read.fasting.delivery, ReminderDelivery.standard);
    expect(read.doNotDisturb.enabled, isFalse);
    expect(read.quran.layout, QuranLayout.ayah);
    expect(read.quran.page, QuranPage.app);
    // Counting vibrates even where touch vibration is off.
    expect(read.athkar.haptics.followSystem, isFalse);
  });

  test('a juz begins at its first verse', () {
    QuranDivision quarter(int number, int surah, int ayah) =>
        (quarter: number, start: (surah: surah, ayah: ayah), page: 1);
    final quarters = [
      for (var i = 1; i <= 8; i++) quarter(i, 1, i),
      for (var i = 1; i <= 8; i++) quarter(8 + i, 2, 141 + i),
    ];
    expect(quarters.juzOf((surah: 1, ayah: 1)), 1);
    expect(quarters.juzOf((surah: 2, ayah: 141)), 1);
    expect(quarters.juzOf((surah: 2, ayah: 142)), 2);
    expect(quarters.juzOf((surah: 114, ayah: 6)), 2);
  });
}

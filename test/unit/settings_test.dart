import 'dart:convert';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/data/sqlite_alarm_repository.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_defaults.dart';
import 'package:ascend/features/alarms/domain/alarm_order.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/persistent_settings.dart';
import 'package:ascend/features/notifications/domain/reminder_look.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/support/domain/support_ask.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

/// Every field differs from its default, so a forgotten field shows up.
final _custom = AppSettings(
  onboarded: true,
  place: algiers,
  autoUpdateLocation: true,
  alarmOrder: const AlarmOrder(by: AlarmSort.name, descending: true),
  calculation: const CalculationSettings(
    method: PrayerMethod.algerian,
    madhab: AsrMadhab.hanafi,
    highLatitude: HighLatitudeMode.twilightAngle,
    adjustments: {Prayer.fajr: -3, Prayer.isha: 4},
    fajrAngle: 19.5,
    ishaAngle: 16.5,
  ),
  display: const DisplaySettings(
    language: AppLanguage.arabic,
    clock: ClockFormat.twelveHours,
    arabicDigits: true,
    firstWeekday: DateTime.monday,
    showsOtherTimes: false,
  ),
  appearance: const AppearanceSettings(
    themeMode: AppThemeMode.dark,
    pureBlack: false,
    dynamicColor: false,
    seedColor: 0xFF123456,
    font: 'custom_2.ttf',
    animationSpeed: 150,
  ),
  notifications: const NotificationSettings(
    enabled: false,
    persistent: PersistentSettings(
      enabled: false,
      expanded: false,
      showOnLockScreen: false,
      showHijri: false,
      showPlace: false,
      showSunrise: false,
      showCountdown: false,
      showMoon: false,
    ),
    defaults: ReminderRule(
      enabled: false,
      before: {5, 15},
      atTime: false,
      after: {10},
      beforeIqama: {5},
      delivery: ReminderDelivery.adhan,
      vibration: ReminderVibration.pulsing,
      soundId: 'soft',
    ),
    overrides: {Prayer.fajr: ReminderRule(enabled: false)},
    extras: {
      ExtraTime.duha: ReminderRule(before: {10}, atTime: false),
    },
    quietHours: (start: MinuteOfDay(1380), end: MinuteOfDay(240)),
    silenceAdhan: true,
    vibrateOnly: true,
    bells: {'2026-03-10|asr': BellMode.vibrate},
    iqamaOffsets: {Prayer.dhuhr: 15},
    hasJumuah: false,
    jumuahRule: ReminderRule(before: {30}, atTime: false, beforeIqama: {5}),
    iqamaTimes: {Prayer.isha: MinuteOfDay(1230)},
    jumuahAt: MinuteOfDay(780),
    icon: NotificationIcon.prayer,
    color: NotificationColor.neutral,
    look: ReminderLook(
      countdown: false,
      showHijri: true,
      showPlace: true,
      popUp: false,
      onLockScreen: false,
      minutes: 25,
    ),
    adhanVolume: 45,
  ),
  alarmDefaults: const AlarmDefaults(
    soundId: 'chime',
    snooze: Minutes(5),
    challenge: DismissChallenge.math,
    rampSeconds: 60,
    volume: 55,
  ),
  hijri: const HijriSettings(system: HijriSystem.tabular, dayAdjustment: -1),
  widget: const HomeWidgetSettings(
    nextStyle: HomeWidgetStyle.shape,
    dayStyle: HomeWidgetStyle.shape,
    theme: HomeWidgetTheme.accent,
    opacity: 40,
    textSize: 21,
    showCountdown: false,
    showHijri: false,
    showPlace: false,
    showPrayers: true,
  ),
  doNotDisturb: const DoNotDisturbSettings(
    enabled: true,
    prayers: {Prayer.isha},
    startAfter: 5,
    length: 30,
    own: {Prayer.isha: (start: 0, length: 40)},
    silencesJumuah: false,
    fridayStart: 15,
    fridayLength: 45,
    tarawihLength: 90,
    exceptions: DoNotDisturbExceptions.alarmsOnly,
  ),
  support: SupportAsk(days: 3, last: CivilDate(2026, 3, 10), isAnswered: true),
  customSounds: {'custom_1.mp3': 'My adhan'},
  customFonts: {'custom_2.ttf': 'My font'},
);

void main() {
  test('a change that cannot be saved is taken back', () async {
    final app = TestApp(now: DateTime.utc(2026, 3, 10, 12));
    final container = ProviderContainer(
      overrides: [
        servicesProvider.overrideWithValue(app.services),
        initialSettingsProvider.overrideWithValue(app.initial),
      ],
    );
    addTearDown(container.dispose);
    final settings = container.read(settingsProvider.notifier);
    Future<void> use(AppLanguage language) => settings.change(
      (s) => s.copyWith(display: s.display.copyWith(language: language)),
    );
    AppLanguage shown() => container.read(settingsProvider).display.language;

    await use(AppLanguage.french);
    app.store.failures = 2;
    await expectLater(
      Future.wait([use(AppLanguage.german), use(AppLanguage.arabic)]),
      throwsA(isA<PlatformException>()),
    );
    expect(shown(), AppLanguage.french);

    // A later change that is saved holds the one before it, and stays.
    app.store.failures = 1;
    final failed = expectLater(
      use(AppLanguage.german),
      throwsA(isA<PlatformException>()),
    );
    await use(AppLanguage.arabic);
    await failed;
    expect(shown(), AppLanguage.arabic);
    expect(app.store.value.display.language, AppLanguage.arabic);
  });

  group('settings file', () {
    test('survives a round trip through text', () {
      final text = jsonEncode(_custom.toJson());
      final restored = AppSettings.tryParse(jsonDecode(text)).valueOrNull!;
      expect(jsonEncode(restored.toJson()), text);
      expect(restored.place, algiers);
      expect(
        restored.notifications.quietHours,
        _custom.notifications.quietHours,
      );
    });

    test(
      'no custom value equals its default, so the test above is complete',
      () {
        final defaults = const AppSettings().toJson();
        final custom = _custom.toJson();
        void compare(String path, Object? a, Object? b) {
          if (a is Map && b is Map && a.isNotEmpty) {
            for (final key in a.keys) {
              compare('$path/$key', a[key], b[key]);
            }
          } else {
            expect(jsonEncode(b), isNot(jsonEncode(a)), reason: path);
          }
        }

        compare('', defaults..remove('schema'), custom);
      },
    );

    test('defaults survive too', () {
      final json = jsonDecode(jsonEncode(const AppSettings().toJson()));
      expect(AppSettings.tryParse(json), isA<Ok<AppSettings>>());
    });

    test('rejects foreign, damaged and future files', () {
      final damaged = _custom.toJson()..remove('hijri');
      for (final json in <Object?>[
        null,
        'text',
        <Object?>[],
        <String, Object?>{},
        <String, Object?>{'schema': 1},
        <String, Object?>{..._custom.toJson(), 'schema': 99},
        jsonDecode(jsonEncode(damaged)),
      ]) {
        expect(
          AppSettings.tryParse(json).failureOrNull,
          isA<InvalidSettingsFile>(),
        );
      }
    });
  });

  test('coordinates are validated', () {
    expect(GeoPoint.tryCreate(90, 180), isA<Ok<GeoPoint>>());
    for (final (lat, lon) in [(90.1, 0.0), (0.0, -181.0), (double.nan, 0.0)]) {
      expect(
        GeoPoint.tryCreate(lat, lon).failureOrNull,
        isA<InvalidCoordinates>(),
      );
    }
  });

  test('the other times show in settings from before they could be hidden', () {
    final display = const DisplaySettings().toJson()..remove('showsOtherTimes');
    expect(DisplaySettings.fromJson(display).showsOtherTimes, isTrue);
  });

  group('local storage', () {
    test('alarms survive a round trip', () async {
      final repository = SqliteAlarmRepository(openInMemoryUserDatabase());
      final alarm = Alarm(
        id: const AlarmId('x'),
        anchor: const LastThirdAnchor(),
        direction: AlarmDirection.after,
        offset: const Minutes(7),
        repeat: WeeklyRepeat(
          const {5, 1},
          every: 2,
          start: CivilDate(2026, 3, 9),
        ),
        dayTimes: const {5: -45},
        label: "Tahajjud 'late'",
        enabled: false,
        soundId: 'soft',
        vibrate: false,
        snooze: const Minutes(3),
        maxSnoozes: 1,
        challenge: DismissChallenge.shake,
        armedFor: DateTime.utc(2026, 3, 10, 4),
      );
      await repository.save(alarm);
      final stored = (await repository.all()).single;
      expect(stored.toJson(), alarm.toJson());
      await repository.delete(alarm.id);
      expect(await repository.all(), isEmpty);
    });
  });

  test('a place keeps how exact it was, and older ones still open', () {
    const place = Place(
      point: GeoPoint(36.75, 3.06),
      zoneId: 'Africa/Algiers',
      name: 'Algiers',
      source: LocationSource.gps,
      accuracyMeters: 18.5,
    );
    expect(Place.fromJson(place.toJson()), place);
    final old = place.toJson()..remove('accuracy');
    expect(Place.fromJson(old).accuracyMeters, isNull);
  });

  test('the Qibla depends on the place only close to Makkah', () {
    double error(double latitude, double longitude, double meters) =>
        qiblaError(GeoPoint(latitude, longitude), meters);
    expect(error(36.75, 3.06, 20), lessThan(0.001));
    expect(error(36.75, 3.06, 15000), closeTo(0.24, 0.05));
    expect(error(21.54, 39.17, 15000), closeTo(12.5, 1));
    expect(error(21.4225, 39.83, 1000), 180);
    // Across the line where the days change.
    expect(error(-16.8, -179.99, 15000), lessThan(1));
  });
}

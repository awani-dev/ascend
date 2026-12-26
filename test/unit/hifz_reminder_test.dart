import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/zad/data/sqlite_zad_repository.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';
import 'package:ascend/platform/native_plan_scheduler.dart';
import 'package:ascend_native/ascend_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fakes.dart';

const _zone = 'Africa/Algiers';
const _isha = PrayerAnchor(Prayer.isha);
final _today = CivilDate(2026, 3, 10);

/// 114 surahs of 30 verses.
final class _Quran extends EmptyQuran {
  bool isBroken = false;

  @override
  Future<List<Surah>> surahs() async => isBroken
      ? throw StateError('The Quran cannot be read.')
      : [
          for (var i = 1; i <= 114; i++)
            Surah(
              number: i,
              nameArabic: 'س$i',
              nameLatin: 'S$i',
              meaning: '',
              ayahCount: 30,
              isMeccan: true,
            ),
        ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);

  late _Quran quran;
  setUp(() => quran = _Quran());

  HifzAyah known(int surah, int ayah, {int due = 0}) => HifzAyah(
    ref: (surah: surah, ayah: ayah),
    place: surah * 300 + ayah,
    memory: Memory(step: 3, due: _today.addDays(due), last: _today.addDays(-4)),
  );

  TestApp newApp({
    AlarmAnchor? reminder = _isha,
    bool isShown = true,
    NotificationSettings notifications = const NotificationSettings(),
    bool hasPlace = true,
    DateTime? now,
  }) => TestApp(
    now: now ?? local(_zone, 2026, 3, 10, 13),
    quran: quran,
    settings: AppSettings(
      onboarded: true,
      place: hasPlace ? algiers : null,
      notifications: notifications,
      zad: ZadSettings(reminder: reminder, isShown: isShown),
    ),
  );

  Future<List<PlannedReminder>> plan(TestApp app) async {
    await app.services.replanner.run();
    return app.scheduler.plans.last.reminders;
  }

  List<PlannedReminder> ofHifz(List<PlannedReminder> all) => [
    for (final reminder in all)
      if (reminder.subject is HifzSubject) reminder,
  ];

  /// All that reaches the phone about a reminder.
  Object parts(PlannedReminder r) =>
      (r.id, r.at, r.delivery, r.vibration, r.soundId);

  test('it is off until chosen, and changes nothing else', () async {
    const alarm = Alarm(id: AlarmId('a'));
    final without = newApp(reminder: null);
    final with_ = newApp();
    for (final app in [without, with_]) {
      await app.services.zad.save([for (var i = 1; i <= 5; i++) known(67, i)]);
      await app.services.alarms.save(alarm);
    }
    final before = await plan(without);
    final after = await plan(with_);
    expect(ofHifz(before), isEmpty);
    expect(ofHifz(after), isNotEmpty);
    expect(
      [
        for (final r in after)
          if (r.subject is! HifzSubject) parts(r),
      ],
      [for (final r in before) parts(r)],
    );
    final (a, b) = (without.scheduler.plans.last, with_.scheduler.plans.last);
    expect(b.alarms.map((x) => x.at), a.alarms.map((x) => x.at));
    expect(b.alarms, isNotEmpty);
    expect(b.timeline, a.timeline);
  });

  test('one a day, after the prayer, for the days ahead', () async {
    final app = newApp();
    await app.services.zad.save([known(67, 1), known(67, 2)]);
    final reminders = ofHifz(await plan(app));
    final isha = scheduleIn(
      algiers,
      calculator: const FixedTimesCalculator(_zone),
    ).day(_today).valueOrNull![Prayer.isha];
    expect(reminders.first.at, isha.add(const Duration(minutes: 30)));
    expect(reminders.length, inInclusiveRange(5, 8));
    expect({for (final r in reminders) r.id}, hasLength(reminders.length));
  });

  test('none on a day that is done, and again on the next one', () async {
    final app = newApp();
    await app.services.zad.save([known(67, 1)]);
    await app.services.zad.finish(ZadStep.review, _today);
    expect(ofHifz(await plan(app)).first.id, startsWith('2026-03-11'));
    // Other steps say nothing about what is due.
    final reading = newApp();
    await reading.services.zad.save([known(67, 1)]);
    await reading.services.zad.finish(ZadStep.read, _today);
    expect(ofHifz(await plan(reading)).first.id, startsWith('2026-03-10'));
  });

  test('nothing due, nothing said', () async {
    final app = newApp();
    expect(ofHifz(await plan(app)), isEmpty);
    await app.services.zad.save([known(67, 1, due: 3)]);
    expect(ofHifz(await plan(app)).first.id, startsWith('2026-03-13'));
  });

  test('none during a pause, and again after its last day', () async {
    final app = newApp();
    await app.services.zad.save([known(67, 1)]);
    await app.services.zad.pause(
      ZadPause(first: _today, last: _today.addDays(2)),
    );
    expect(ofHifz(await plan(app)).first.id, startsWith('2026-03-13'));
    await app.services.zad.pause(ZadPause(first: _today));
    expect(ofHifz(await plan(app)), isEmpty);
    await app.services.zad.resume(_today);
    expect(ofHifz(await plan(app)).first.id, startsWith('2026-03-10'));
  });

  test('none in quiet hours, when hidden, or without reminders', () async {
    for (final app in [
      newApp(
        reminder: const ClockAnchor(MinuteOfDay(23 * 60)),
        notifications: const NotificationSettings(
          quietHours: (start: MinuteOfDay(22 * 60), end: MinuteOfDay(4 * 60)),
        ),
      ),
      newApp(isShown: false),
      newApp(notifications: const NotificationSettings(enabled: false)),
    ]) {
      await app.services.zad.save([known(67, 1)]);
      expect(ofHifz(await plan(app)), isEmpty);
    }
  });

  test('a time after midnight belongs to the evening before it', () async {
    final app = newApp(
      reminder: const ClockAnchor(MinuteOfDay(30)),
      now: local(_zone, 2026, 3, 10, 22),
    );
    await app.services.zad.save([known(67, 1)]);
    final first = ofHifz(await plan(app)).first;
    expect(first.at, local(_zone, 2026, 3, 11, 0, 30));
    expect(first.id, startsWith('2026-03-10'));
    await app.services.zad.finish(ZadStep.review, _today);
    expect(ofHifz(await plan(app)).first.at, local(_zone, 2026, 3, 12, 0, 30));
  });

  test('without a city a time on the clock still works', () async {
    final app = newApp(
      hasPlace: false,
      reminder: const ClockAnchor(MinuteOfDay(20 * 60)),
      now: DateTime.utc(2026, 3, 10, 1),
    );
    await app.services.zad.save([known(67, 1)]);
    final all = await plan(app);
    expect(ofHifz(all), hasLength(all.length));
    expect(all.first.at.toLocal(), DateTime(2026, 3, 10, 20));
    final prayer = newApp(hasPlace: false);
    await prayer.services.zad.save([known(67, 1)]);
    expect(await plan(prayer), isEmpty);
  });

  test('a Quran that cannot be read costs only this reminder', () async {
    quran.isBroken = true;
    final app = newApp();
    await app.services.zad.save([known(67, 1)]);
    final all = await plan(app);
    expect(ofHifz(all), isEmpty);
    expect(all, isNotEmpty);
  });

  test('it never sounds like the adhan', () async {
    final app = newApp(
      notifications: const NotificationSettings(
        defaults: ReminderRule(
          delivery: ReminderDelivery.adhan,
          soundId: 'adhan',
        ),
      ),
    );
    await app.services.zad.save([known(67, 1)]);
    final reminder = ofHifz(await plan(app)).first;
    expect(reminder.delivery, ReminderDelivery.standard);
    expect(reminder.soundId, 'chime');
  });

  test('it names what is due, and opens it', () async {
    final scheduler = NativePlanScheduler(
      host: AscendHostApi(),
      zones: zones,
      customSoundPath: (id) => id,
    );
    Future<NativeReminder> native(
      List<HifzAyah> ayahs, [
      AppLanguage language = AppLanguage.english,
    ]) async {
      final app = newApp();
      await app.services.zad.save(ayahs);
      await app.services.replanner.run();
      final settings = app.initial.copyWith(
        display: DisplaySettings(language: language),
      );
      return scheduler
          .toNative(app.scheduler.plans.last, settings, phoneUses24Hours: true)
          .reminders
          .firstWhere((r) => r.id.endsWith('|hifz'));
    }

    final five = [for (var i = 1; i <= 5; i++) known(67, i)];
    final due = await native(five);
    expect(due.title, 'S67 1–5 is due for review');
    expect(due.body, 'About 2 minutes');
    expect(due.page, '/zad/hifz');
    expect(due.targetMs, isNull);
    expect(
      (await native(five, AppLanguage.arabic)).title,
      startsWith('حان موعد مراجعة س67'),
    );
    expect(
      (await native([known(1, 1), known(2, 1)])).title,
      'S1 1, S2 1 is due for review',
    );
    expect(
      (await native([known(1, 1), known(2, 1), known(3, 1)])).title,
      'Review 3 verses',
    );
    expect(
      (await native([const HifzAyah(ref: (surah: 112, ayah: 1), place: 1)]))
          .title,
      'S112 1 is ready to learn',
    );
  });

  test('looking ahead changes nothing that is stored', () async {
    final zad = SqliteZadRepository(openInMemoryUserDatabase());
    await zad.save([known(67, 1)]);
    final due = await HifzForecast(
      zad,
      quran,
    ).days(_today, 3, const ZadSettings());
    expect(due.keys, [for (var i = 0; i < 3; i++) _today.addDays(i)]);
    expect((await zad.hifz()).byRef.values.single.memory!.due, _today);
    expect(await zad.answers(), isEmpty);
  });
}

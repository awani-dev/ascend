import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/data/sqlite_fasting_repository.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/data/umm_al_qura_calendar.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/fakes.dart';

void main() {
  group('fasting status', () {
    const zone = 'Africa/Algiers';
    final today = CivilDate(2026, 3, 10);
    final fajr = local(zone, 2026, 3, 10, 5);
    final maghrib = local(zone, 2026, 3, 10, 18, 10);
    FastingStatus at(DateTime now, {bool? fasting, CivilDate? day}) =>
        FastingStatus.resolve(
          answer: fasting == null
              ? null
              : (day: day ?? today, fasting: fasting),
          today: today,
          now: now,
          fajr: fajr,
          maghrib: maghrib,
        );
    final noon = local(zone, 2026, 3, 10, 12);

    test('follows the answer until Maghrib', () {
      expect(at(noon), FastingStatus.unanswered);
      expect(at(noon, fasting: true), FastingStatus.fasting);
      expect(at(noon, fasting: false), FastingStatus.notFasting);
      expect(
        at(maghrib.subtract(const Duration(seconds: 1)), fasting: true),
        FastingStatus.fasting,
      );
    });

    test('the fast begins at Fajr exactly, not at midnight', () {
      final midnight = local(zone, 2026, 3, 10, 0);
      final last = fajr.subtract(const Duration(seconds: 1));
      for (final night in [midnight, last]) {
        expect(at(night), FastingStatus.unanswered);
        expect(at(night, fasting: true), FastingStatus.beforeFajr);
        expect(at(night, fasting: false), FastingStatus.notFasting);
      }
      expect(at(fajr, fasting: true), FastingStatus.fasting);
    });

    test('completes at Maghrib exactly, and otherwise stops asking', () {
      expect(at(maghrib, fasting: true), FastingStatus.completed);
      expect(at(maghrib, fasting: false), FastingStatus.dayOver);
      expect(at(maghrib), FastingStatus.dayOver);
    });

    test("yesterday's answer does not count today", () {
      expect(
        at(noon, fasting: true, day: today.addDays(-1)),
        FastingStatus.unanswered,
      );
    });
  });

  test('the latest answer is stored and replaced', () async {
    final repository = SqliteFastingRepository(openInMemoryUserDatabase());
    expect(await repository.latest(), isNull);
    final day = CivilDate(2026, 3, 10);
    await repository.save((day: day, fasting: true));
    expect(await repository.latest(), (day: day, fasting: true));
    await repository.save((day: day, fasting: false));
    expect(await repository.latest(), (day: day, fasting: false));
  });

  test('new databases have no prayer tracking table', () {
    final db = openInMemoryUserDatabase();
    expect(
      db.select("SELECT 1 FROM sqlite_master WHERE name = 'prayed'"),
      isEmpty,
    );
    expect(db.userVersion, 5);
  });

  test('upgrading drops prayer tracking and keeps alarms', () async {
    final folder = Directory.systemTemp.createTempSync('ascend_db');
    addTearDown(() => folder.deleteSync(recursive: true));
    final path = '${folder.path}/user.db';
    // The tables as version 1 had them.
    sqlite3.open(path)
      ..execute('''
        CREATE TABLE alarm(id TEXT PRIMARY KEY, json TEXT);
        CREATE TABLE value(key TEXT PRIMARY KEY, text TEXT);
        CREATE TABLE prayed(day TEXT, prayer TEXT, PRIMARY KEY (day, prayer));
        INSERT INTO alarm VALUES ('a', '{}');
        INSERT INTO prayed VALUES ('2026-12-22', 'fajr');
      ''')
      ..userVersion = 1
      ..close();

    final db = openUserDatabase(path);
    addTearDown(db.close);
    expect(db.userVersion, 5);
    expect(db.select('SELECT id FROM alarm').single['id'], 'a');
    expect(
      db.select("SELECT 1 FROM sqlite_master WHERE name = 'prayed'"),
      isEmpty,
    );
    final repository = SqliteFastingRepository(db);
    await repository.save((day: CivilDate(2026, 12, 22), fasting: true));
    expect((await repository.latest())?.fasting, isTrue);
  });

  group('upcoming holidays', () {
    HijriDate? hijri(CivilDate date) =>
        hijriCalendarFor(HijriSystem.ummAlQura).fromCivil(date).valueOrNull;

    test('lists each yearly event once, soonest first', () {
      final events = IslamicEvent.upcoming(CivilDate(2026, 3, 10), hijri);
      expect(events.map((e) => e.event), [
        IslamicEvent.eidAlFitr,
        IslamicEvent.arafah,
        IslamicEvent.eidAlAdha,
        IslamicEvent.newYear,
        IslamicEvent.ashura,
        IslamicEvent.ramadanStart,
      ]);
      // 1 Ramadan 1447 was 18 February, and the month had 30 days.
      expect(events.first.date, CivilDate(2026, 3, 20));
      expect(events.first.daysAway, 10);
    });

    test('skipping days finds the same dates as checking every day', () {
      for (var start = 0; start < 400; start += 7) {
        final from = CivilDate(2026, 1, 1).addDays(start);
        final expected = <IslamicEvent, CivilDate>{};
        for (var i = 0; i <= 355; i++) {
          final date = from.addDays(i);
          final event = IslamicEvent.on(hijri(date)!);
          if (event == null || event == IslamicEvent.whiteDay) continue;
          expected.putIfAbsent(event, () => date);
        }
        final events = IslamicEvent.upcoming(from, hijri);
        expect({for (final e in events) e.event: e.date}, expected);
      }
    });

    test('an event today counts, and is not repeated', () {
      final events = IslamicEvent.upcoming(CivilDate(2026, 3, 20), hijri);
      expect(events.first.event, IslamicEvent.eidAlFitr);
      expect(events.first.daysAway, 0);
      expect(events, hasLength(6));
    });
  });
}

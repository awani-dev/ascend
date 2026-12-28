import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/tz_zone_service.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/location/data/location_data.dart';
import 'package:ascend/features/location/domain/arabic_zone_names.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases(['quran.db', 'cities.db', 'athkar.db']);

  group('Quran', () {
    late SqliteQuranRepository quran;
    setUp(
      () => quran = SqliteQuranRepository(assets, openInMemoryUserDatabase()),
    );

    test('every shipped verse equals the Tanzil source exactly', () async {
      final source = {
        for (final line in File(
          'tool/sources/quran-uthmani.txt',
        ).readAsLinesSync())
          if (line.split('|') case [final s, final a, final text])
            '$s:$a': text,
      };
      expect(source, hasLength(6236));
      final shipped = <String, String>{};
      for (final segment in await quran.segments()) {
        for (final ayah in await quran.ayahs(segment)) {
          shipped['${ayah.ref.surah}:${ayah.ref.ayah}'] = ayah.text;
          // The layout split must lose nothing.
          final (:basmala, :body) = ayah.layoutParts;
          expect(basmala == null ? body : '$basmala $body', ayah.text);
        }
      }
      expect(shipped, source);
    });

    test('every meaning equals what QuranEnc.com published', () async {
      final verses = [
        for (final segment in await quran.segments())
          ...await quran.ayahs(segment),
      ];
      for (final (meaning, file) in [
        (QuranMeaning.english, 'english_saheeh'),
        (QuranMeaning.muyassar, 'arabic_moyassar'),
        (QuranMeaning.mukhtasar, 'arabic_mokhtasar'),
      ]) {
        final source = sqlite3.open(
          'tool/sources/quranenc/$file.sqlite',
          mode: OpenMode.readOnly,
        );
        final published = source.select(
          'SELECT * FROM translations ORDER BY sura, aya',
        );
        source.close();
        expect(published, hasLength(6236));
        for (final (i, row) in published.indexed) {
          final Ayah(:ref, :meanings, :footnotes) = verses[i];
          expect((ref.surah, ref.ayah), (row['sura'], row['aya']));
          final isEnglish = meaning == QuranMeaning.english;
          // Its own pages leave out the number before the English, too.
          final number = isEnglish ? '(${ref.ayah}) ' : '';
          expect('$number${meanings[meaning]}', row['translation']);
          if (isEnglish) expect(footnotes, row['footnotes']);
        }
      }
    });

    test('index: 114 surahs, 240 quarters, basmala split', () async {
      final surahs = await quran.surahs();
      expect(surahs, hasLength(114));
      expect(surahs.first.ayahCount, 7);
      expect(surahs[1].isMeccan, isFalse);
      expect(await quran.quarters(), hasLength(240));
      final segments = await quran.segments();
      Future<Ayah> firstOf(int surah) async =>
          (await quran.ayahs(segments.firstWhere((s) => s.surah == surah)))
              .first;
      expect((await firstOf(2)).layoutParts.basmala, isNotNull);
      expect((await firstOf(1)).layoutParts.basmala, isNull);
      expect((await firstOf(9)).layoutParts.basmala, isNull);
    });

    test('every verse has its number of letters', () async {
      final letters = await quran.letterCounts();
      expect(letters, hasLength(6236));
      expect(letters.values.every((n) => n > 0), isTrue);
      expect(letters[(surah: 112, ayah: 2)], 9);
    });

    test('search ignores diacritics and spelling variants', () async {
      final plain = await quran.search('الحمد لله رب العالمين');
      expect(plain.map((a) => a.ref), contains((surah: 1, ayah: 2)));
      final marked = await quran.search(
        'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      );
      expect(marked.map((a) => a.ref), plain.map((a) => a.ref));
      expect(await quran.search('100%'), isEmpty);
    });

    test('bookmarks persist', () async {
      const ref = (surah: 18, ayah: 10);
      await quran.addBookmark(
        QuranBookmark(ref: ref, createdAt: DateTime.utc(2026)),
      );
      expect((await quran.bookmarks()).single.ref, ref);
      await quran.removeBookmark(ref);
      expect(await quran.bookmarks(), isEmpty);
    });
  });

  group('cities', () {
    test('search in Latin and Arabic script', () async {
      final cities = SqliteCityRepository(assets);
      expect((await cities.search('algiers')).first.countryCode, 'DZ');
      final arabic = await cities.search('مكة');
      expect(arabic.map((c) => c.countryCode), contains('SA'));
      expect(await cities.search('zzzzzz'), isEmpty);
    });

    test('known cities have their Arabic names', () async {
      final cities = SqliteCityRepository(assets);
      for (final (name, country, arabic) in [
        ('Dar Chabanne', 'TN', 'دار شعبان'),
        ('Tunis', 'TN', 'تونس'),
        ('Algiers', 'DZ', 'الجزائر'),
        ('Casablanca', 'MA', 'الدار البيضاء'),
        ('Damascus', 'SY', 'دمشق'),
        ('London', 'GB', 'لندن'),
      ]) {
        final city = (await cities.search(name))
            .firstWhere((c) => c.name == name && c.countryCode == country);
        expect(city.nameFor('ar'), arabic);
        expect(city.nameFor('en'), name);
      }
    });

    test('time zones and methods have Arabic names', () {
      final known = TzZoneService().zoneIds;
      final latin = RegExp('[A-Za-z]');
      for (final MapEntry(key: zone, value: name) in arabicZoneNames.entries) {
        expect(known, contains(zone));
        expect(name, isNot(contains(latin)));
      }
      for (final method in PrayerMethod.values) {
        expect(method.nameFor('ar'), isNot(contains(latin)));
      }
    });

    test('nearest city labels a GPS point, across the date line too', () async {
      final cities = SqliteCityRepository(assets);
      final sydney = await cities.nearest(const GeoPoint(-33.87, 151.21));
      expect(sydney!.zoneId, 'Australia/Sydney');
      final fiji = await cities.nearest(const GeoPoint(-16.8, -179.99));
      expect(fiji?.countryCode, 'FJ');
    });
  });

  group('athkar', () {
    test('some athkar after prayer belong to certain prayers', () async {
      final athkar = SqliteAthkarRepository(assets, openInMemoryUserDatabase());
      final items = await athkar.items(AthkarCategory.afterPrayerId);
      int after(Prayer prayer) => items
          .where((d) => d.prayers.isEmpty || d.prayers.contains(prayer))
          .length;
      expect(after(Prayer.fajr), items.length);
      expect(after(Prayer.maghrib), items.length - 1);
      expect(after(Prayer.dhuhr), items.length - 2);
    });

    test(
      'the quickest come first, what is said a hundred times last',
      () async {
        final athkar = SqliteAthkarRepository(
          assets,
          openInMemoryUserDatabase(),
        );
        final morning = await athkar.items(AthkarCategory.morningId);
        final sorted = shortestFirst(morning);
        expect(
          sorted.map((d) => d.id).toSet(),
          morning.map((d) => d.id).toSet(),
        );
        // "Raditu billahi rabba", then the hundreds, the longest at the end.
        expect(sorted.first.id, 313);
        expect(sorted.skip(17).map((d) => d.id), [26, 25, 24]);
        for (final id in AthkarCategory.withoutOrder) {
          expect(await athkar.items(id), isNotEmpty, reason: id);
        }
      },
    );

    test('every entry has a text, a source and a sane count', () async {
      final athkar = SqliteAthkarRepository(assets, openInMemoryUserDatabase());
      final categories = await athkar.categories();
      // 133 chapters, less three with no text left after the audit.
      expect(categories, hasLength(133));
      expect(
        categories.map((c) => c.id),
        containsAll([
          AthkarCategory.morningId,
          AthkarCategory.eveningId,
          ...AthkarCategory.featuredIds,
        ]),
      );
      for (final category in categories) {
        final items = await athkar.items(category.id);
        expect(items, hasLength(category.count), reason: category.id);
        for (final item in items) {
          expect(item.arabic.trim(), isNotEmpty);
          expect(item.source.trim(), isNotEmpty, reason: '${item.id}');
          expect(item.repeat, inInclusiveRange(1, 100));
          // From a hadith with a page to read it on, or from the Quran.
          expect(
            item.reference?.link,
            item.verse == null
                ? matches(r'^(sunnah\.com/[a-z]+:\d+[a-z]?|dorar\.net/h/\w+)$')
                : isNull,
            reason: '${item.id}',
          );
        }
      }
    });

    test('a reward is told apart from other notes', () async {
      final athkar = SqliteAthkarRepository(assets, openInMemoryUserDatabase());
      final all = {
        for (final category in await athkar.categories())
          for (final item in await athkar.items(category.id)) item.id: item,
      };
      final notes = all.values.where((d) => d.virtueIsNote);
      expect(notes.map((d) => d.id).toSet(), {298, 314, 320});
      expect(notes.map((d) => d.virtue), everyElement(isNotNull));
      expect(
        all.values.where((d) => d.virtueEnglish?.isNotEmpty ?? false),
        hasLength(77),
      );
      // Its translation and its source no longer say the reward as well.
      final wakingUp = all[52]!;
      expect(wakingUp.virtueEnglish, contains('is answered'));
      expect(wakingUp.translation, endsWith('My Lord, forgive me.'));
      expect(wakingUp.source, startsWith('البخاري'));
    });

    test('counters persist per session', () async {
      final athkar = SqliteAthkarRepository(assets, openInMemoryUserDatabase());
      await athkar.saveProgress('morning|2026-03-10', 1, 2);
      expect(await athkar.progress('morning|2026-03-10'), {1: 2});
      expect(await athkar.progress('morning|2026-03-11'), isEmpty);
      await athkar.clearProgress('morning|2026-03-10');
      expect(await athkar.progress('morning|2026-03-10'), isEmpty);
    });

    test('search finds text without diacritics', () async {
      final athkar = SqliteAthkarRepository(assets, openInMemoryUserDatabase());
      expect(await athkar.search('سبحان الله'), isNotEmpty);
    });
  });
}

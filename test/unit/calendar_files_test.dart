import 'dart:convert';
import 'dart:typed_data';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/calendar_files.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a calendar has five entries a day, in UTC and in short lines', () {
    final noon = DateTime.utc(2026, 3, 10, 12);
    final file = utf8.decode(
      prayerCalendar(
        [
          PrayerDay(
            date: CivilDate(2026, 3, 10),
            times: {
              for (final (i, prayer) in Prayer.values.indexed)
                prayer: noon.add(Duration(hours: i, minutes: 5)),
            },
            midnight: noon,
            lastThird: noon,
          ),
        ],
        name: (prayer, _) => 'صلاة ' * 12 + prayer.name,
        title: 'Times; Algiers',
        place: 'Algiers, Algeria',
        madeAt: noon,
      ),
    );
    expect('BEGIN:VEVENT'.allMatches(file), hasLength(5));
    expect(file, isNot(contains('sunrise')));
    expect(file, contains('UID:2026-03-10-fajr@app.ascend\r\n'));
    expect(file, contains('DTSTART:20260310T120500Z\r\n'));
    expect(file, contains(r'LOCATION:Algiers\, Algeria'));
    expect(file, contains(r'X-WR-CALNAME:Times\; Algiers'));
    final lines = file.split('\r\n');
    expect(lines.last, isEmpty);
    for (final line in lines) {
      expect(utf8.encode(line).length, lessThanOrEqualTo(75));
    }
    // Put together again, a long name is whole.
    expect(
      file.replaceAll('\r\n ', ''),
      contains('SUMMARY:${'صلاة ' * 12}maghrib\r\n'),
    );
  });

  test('a PDF lists where each of its objects begins', () {
    final page = packedPage(ByteData(4 * 6)..setUint8(0, 200));
    final file = latin1.decode(pdfOf([page, page], width: 2, height: 3));
    expect(file, startsWith('%PDF-1.4\n'));
    expect(file, contains('/Count 2 /Kids [4 0 R 6 0 R]'));
    expect(file, contains('/P 7 0 R'));
    final table = int.parse(
      RegExp(r'startxref\n(\d+)\n%%EOF\n$').firstMatch(file)![1]!,
    );
    expect(file.substring(table), startsWith('xref\n0 8\n'));
    final starts = RegExp(r'(\d{10}) 00000 n ').allMatches(file).toList();
    expect(starts, hasLength(7));
    for (final (i, start) in starts.indexed) {
      expect(
        file.substring(int.parse(start[1]!)),
        startsWith('${i + 1} 0 obj\n'),
      );
    }
  });
}

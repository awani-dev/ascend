import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';

/// The prayers of [days] as entries for any calendar app (RFC 5545).
Uint8List prayerCalendar(
  Iterable<PrayerDay> days, {
  required String Function(Prayer prayer, CivilDate day) name,
  required String title,
  required String place,
  required DateTime madeAt,
}) {
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Ascend//Prayer times//EN',
    'X-WR-CALNAME:${_escaped(title)}',
    for (final day in days)
      for (final MapEntry(key: prayer, value: at) in day.times.entries)
        if (prayer.isObligatory) ...[
          'BEGIN:VEVENT',
          // The same for each file, so that a newer one replaces the entry.
          'UID:${day.date}-${prayer.name}@app.ascend',
          'DTSTAMP:${_utc(madeAt)}',
          'DTSTART:${_utc(at)}',
          'SUMMARY:${_escaped(name(prayer, day.date))}',
          'LOCATION:${_escaped(place)}',
          // Does not mark the user as busy.
          'TRANSP:TRANSPARENT',
          'END:VEVENT',
        ],
    'END:VCALENDAR',
  ];
  return utf8.encode(lines.map((line) => '${_folded(line)}\r\n').join());
}

String _utc(DateTime at) {
  final iso = at.toUtc().toIso8601String();
  return '${iso.substring(0, 19).replaceAll(RegExp('[-:]'), '')}Z';
}

String _escaped(String text) => text
    .replaceAllMapped(RegExp(r'[\\;,]'), (m) => '\\${m[0]}')
    .replaceAll('\n', r'\n');

/// A line may have 75 bytes. The rest goes on below, after a space.
String _folded(String line) {
  final out = StringBuffer();
  var bytes = 0;
  for (final rune in line.runes) {
    final char = String.fromCharCode(rune);
    final size = utf8.encode(char).length;
    if (bytes + size > 75) {
      out.write('\r\n ');
      bytes = 1;
    }
    out.write(char);
    bytes += size;
  }
  return out.toString();
}

/// The grey of a picture, packed the way a PDF holds it. Only one of the
/// colours is kept, because the pages have none.
List<int> packedPage(ByteData rgba) {
  final grey = Uint8List(rgba.lengthInBytes ~/ 4);
  for (var i = 0; i < grey.length; i++) {
    grey[i] = rgba.getUint8(i * 4);
  }
  return zlib.encode(grey);
}

/// A PDF of A4 pages, each filled by one of [pages] from [packedPage].
Uint8List pdfOf(
  List<List<int>> pages, {
  required int width,
  required int height,
}) {
  final out = BytesBuilder(copy: false);
  final starts = <int>[];
  void text(String text) => out.add(latin1.encode(text));
  void object(String head, [List<int>? stream]) {
    starts.add(out.length);
    text('${starts.length} 0 obj\n');
    if (stream == null) {
      text('<< $head >>\n');
    } else {
      text('<< $head /Length ${stream.length} >>\nstream\n');
      out.add(stream);
      text('\nendstream\n');
    }
    text('endobj\n');
  }

  // Objects 1 and 2 are the file and its list of pages. Object 3 draws a
  // picture over the whole page. Then each page has two: itself, its picture.
  text('%PDF-1.4\n');
  object('/Type /Catalog /Pages 2 0 R');
  final kids = [for (var i = 0; i < pages.length; i++) '${4 + 2 * i} 0 R'];
  object('/Type /Pages /Count ${kids.length} /Kids [${kids.join(' ')}]');
  object('', latin1.encode('q 595 0 0 842 0 0 cm /P Do Q'));
  for (final page in pages) {
    object(
      '/Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 3 0 R '
      '/Resources << /XObject << /P ${starts.length + 2} 0 R >> >>',
    );
    object(
      '/Type /XObject /Subtype /Image /Width $width /Height $height '
      '/ColorSpace /DeviceGray /BitsPerComponent 8 /Filter /FlateDecode',
      page,
    );
  }
  final table = out.length;
  text('xref\n0 ${starts.length + 1}\n0000000000 65535 f \n');
  for (final at in starts) {
    text('${'$at'.padLeft(10, '0')} 00000 n \n');
  }
  text(
    'trailer\n<< /Size ${starts.length + 1} /Root 1 0 R >>\n'
    'startxref\n$table\n%%EOF\n',
  );
  return out.takeBytes();
}

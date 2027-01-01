// Rebuilds the bundled SQLite database from the audited source files.
//
//   dart run tool/build_assets.dart
//
// Sources live in tool/sources; see tool/sources/README.md for origins.
import 'dart:io';

import 'package:ascend/core/arabic.dart';
import 'package:sqlite3/sqlite3.dart';

const _sources = 'tool/sources';
const _output = 'assets/data';

void main() {
  Directory(_output).createSync(recursive: true);
  _buildCities();
  for (final file in Directory(_output).listSync().whereType<File>()) {
    stdout.writeln('${file.path}: ${file.lengthSync() ~/ 1024} KB');
  }
}

Database _create(String name, String schema) {
  final file = File('$_output/$name');
  if (file.existsSync()) file.deleteSync();
  return sqlite3.open(file.path)
    ..execute('PRAGMA journal_mode = DELETE')
    ..execute(schema);
}

void _finish(Database db) => db
  ..execute('ANALYZE')
  ..execute('VACUUM')
  ..close();

Never _fail(String message) {
  stderr.writeln('ERROR: $message');
  exit(1);
}

// --------------------------------------------------------------- Cities

final _arabicName = RegExp(
  r'^[\u0621-\u063A\u0641-\u064A\u064B-\u0652\u0670 \-]+$',
);

/// What GeoNames puts before the name of the area around a city.
final _areaWord = RegExp('^(ولاية|محافظة|شعبية|بلدية|دائرة|استان) ');

/// Signs of a name in Uyghur or Kurdish, or of a slip.
final _oddSpelling = RegExp(r'ى(?! |$)|(^| )ئ|ة(?! |-|$)|(.)\2\2|(^| ).( |$)');

/// GeoNames does not say which of the [names] is the usual one, nor the
/// language of each. The name that most of them agree on wins, in its most
/// careful spelling.
String? _bestArabicName(List<String> names) {
  final cleaned = [
    for (final name in names)
      name
          .replaceAll(RegExp('[\u064B-\u0652\u0670]'), '')
          .trim()
          .replaceFirst(_areaWord, ''),
  ];
  final plain = cleaned.where((n) => !_oddSpelling.hasMatch(n)).toList();
  final choice = plain.isEmpty ? cleaned : plain;
  String core(String name) => foldArabic(name).replaceFirst(RegExp('^ال'), '');
  int score(String name) {
    final votes = choice.where((n) => core(n) == core(name)).length;
    final careful =
        RegExp('[أإآة]').allMatches(name).length -
        RegExp('ى').allMatches(name).length;
    return votes * 1000 + careful * 10 + (name.startsWith('ال') ? 1 : 0);
  }

  String? best;
  for (final name in choice) {
    if (best == null || score(name) > score(best)) best = name;
  }
  return best;
}

void _buildCities() {
  final db = _create('cities.db', '''
    CREATE TABLE city(id INTEGER PRIMARY KEY, name TEXT, ar TEXT,
      search TEXT, country TEXT, lat REAL, lon REAL, zone TEXT,
      population INTEGER);
    CREATE INDEX city_lat ON city(lat);
  ''')..execute('BEGIN');
  // For cities that GeoNames has no Arabic name for, or a wrong one.
  final ownNames = {
    for (final line in File('$_sources/city-names-ar.txt').readAsLinesSync())
      if (line.split('\t') case [final id, _, final name]) int.parse(id): name,
  };
  var count = 0;
  for (final line in File('$_sources/cities15000.txt').readAsLinesSync()) {
    final f = line.split('\t');
    if (f.length < 18 || f[17].isEmpty) continue;
    // PPLX is a section of a city, which would shadow the city itself.
    if (f[7] == 'PPLX' || f[7] == 'PPLH') continue;
    final arabic = f[3]
        .split(',')
        .where(_arabicName.hasMatch)
        .toList(growable: false);
    final id = int.parse(f[0]);
    final ownName = ownNames.remove(id);
    db.execute('INSERT INTO city VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', [
      id,
      f[1],
      ownName ?? _bestArabicName(arabic),
      // Every spelling is folded here so lookups need only one LIKE.
      {
        f[1].toLowerCase(),
        f[2].toLowerCase(),
        ...[...arabic, ?ownName].map(foldArabic),
      }.map((n) => '|$n').join(),
      f[8],
      double.parse(f[4]),
      double.parse(f[5]),
      f[17],
      int.parse(f[14]),
    ]);
    count++;
  }
  if (ownNames.isNotEmpty) _fail('Not a city: ${ownNames.keys}');
  db.execute('COMMIT');
  _finish(db);
  stdout.writeln('Cities: $count');
}

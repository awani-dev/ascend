// Rebuilds the bundled SQLite databases from the audited source files.
//
//   dart run tool/build_assets.dart
//
// Sources live in tool/sources; see tool/sources/README.md for origins.
import 'dart:convert';
import 'dart:io';

import 'package:ascend/core/arabic.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:sqlite3/sqlite3.dart';

const _sources = 'tool/sources';
const _output = 'assets/data';

void main() {
  Directory(_output).createSync(recursive: true);
  _buildQuran();
  _buildCities();
  _buildAthkar();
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

// ---------------------------------------------------------------- Quran

Map<(int, int), String> _readTanzil(String name) {
  final verses = <(int, int), String>{};
  for (final line in File('$_sources/$name').readAsLinesSync()) {
    final parts = line.split('|');
    if (parts.length != 3) continue;
    verses[(int.parse(parts[0]), int.parse(parts[1]))] = parts[2];
  }
  if (verses.length != 6236) _fail('$name has ${verses.length} verses');
  return verses;
}

/// A text of QuranEnc.com: the words and the footnotes of each verse. The
/// download puts the number of the verse before each English text, which their
/// own pages leave out.
Map<(int, int), (String, String)> _readQuranEnc(String key) {
  final db = sqlite3.open(
    '$_sources/quranenc/$key.sqlite',
    mode: OpenMode.readOnly,
  );
  final verses = {
    for (final row in db.select('SELECT * FROM translations'))
      (row['sura'] as int, row['aya'] as int): (
        (row['translation'] as String).replaceFirst(
          RegExp('^\\(${row['aya']}\\) '),
          '',
        ),
        row['footnotes'] as String,
      ),
  };
  db.close();
  if (verses.length != 6236 || verses.values.any((v) => v.$1.trim().isEmpty)) {
    _fail('$key is incomplete');
  }
  return verses;
}

List<Map<String, String>> _xmlElements(String xml, String tag) => [
  for (final element in RegExp('<$tag ([^>]*)/>').allMatches(xml))
    {
      for (final attribute in RegExp(
        r'(\w+)="([^"]*)"',
      ).allMatches(element[1]!))
        attribute[1]!: attribute[2]!,
    },
];

void _buildQuran() {
  final text = _readTanzil('quran-uthmani.txt');
  final simple = _readTanzil('quran-simple-clean.txt');
  final english = _readQuranEnc('english_saheeh');
  final muyassar = _readQuranEnc('arabic_moyassar');
  final mukhtasar = _readQuranEnc('arabic_mokhtasar');
  final xml = File('$_sources/quran-data.xml').readAsStringSync();
  final surahs = _xmlElements(xml, 'sura');
  final quarters = _xmlElements(xml, 'quarter');
  final pages = _xmlElements(xml, 'page');
  if (surahs.length != 114 || quarters.length != 240 || pages.length != 604) {
    _fail('Unexpected Quran metadata');
  }
  final db = _create('quran.db', '''
    CREATE TABLE surah(number INTEGER PRIMARY KEY, ar TEXT, latin TEXT,
      meaning TEXT, ayahs INTEGER, meccan INTEGER);
    CREATE TABLE ayah(id INTEGER PRIMARY KEY, surah INTEGER, ayah INTEGER,
      text TEXT NOT NULL, search TEXT NOT NULL, page INTEGER, quarter INTEGER);
    CREATE UNIQUE INDEX ayah_ref ON ayah(surah, ayah);
    CREATE INDEX ayah_page ON ayah(page);
    CREATE TABLE meaning(id INTEGER PRIMARY KEY, english TEXT NOT NULL,
      footnotes TEXT NOT NULL, muyassar TEXT NOT NULL, mukhtasar TEXT NOT NULL);
    CREATE TABLE quarter(number INTEGER PRIMARY KEY, surah INTEGER,
      ayah INTEGER, page INTEGER);
  ''')..execute('BEGIN');

  bool startsBy(Map<String, String> division, (int, int) ref) {
    final surah = int.parse(division['sura']!);
    return surah < ref.$1 ||
        (surah == ref.$1 && int.parse(division['aya']!) <= ref.$2);
  }

  var id = 0;
  var page = 0;
  var quarter = 0;
  for (final surah in surahs) {
    final number = int.parse(surah['index']!);
    final count = int.parse(surah['ayas']!);
    db.execute('INSERT INTO surah VALUES (?, ?, ?, ?, ?, ?)', [
      number,
      surah['name'],
      surah['tname']!.replaceAll('&#39;', "'"),
      surah['ename'],
      count,
      if (surah['type'] == 'Meccan') 1 else 0,
    ]);
    for (var ayah = 1; ayah <= count; ayah++) {
      final ref = (number, ayah);
      while (page < pages.length && startsBy(pages[page], ref)) {
        page++;
      }
      while (quarter < quarters.length && startsBy(quarters[quarter], ref)) {
        quarter++;
        db.execute('INSERT INTO quarter VALUES (?, ?, ?, ?)', [
          quarter,
          number,
          ayah,
          page,
        ]);
      }
      db
        ..execute('INSERT INTO ayah VALUES (?, ?, ?, ?, ?, ?, ?)', [
          ++id,
          number,
          ayah,
          text[ref] ?? _fail('Missing $ref'),
          foldArabic(simple[ref]!),
          page,
          quarter,
        ])
        ..execute('INSERT INTO meaning VALUES (?, ?, ?, ?, ?)', [
          id,
          english[ref]!.$1,
          english[ref]!.$2,
          muyassar[ref]!.$1,
          mukhtasar[ref]!.$1,
        ]);
    }
  }
  db.execute('COMMIT');

  // Read everything back and compare it with the source, byte for byte.
  final rows = db.select('SELECT surah, ayah, text FROM ayah');
  for (final row in rows) {
    if (row['text'] != text[(row['surah'] as int, row['ayah'] as int)]) {
      _fail('Stored text differs at ${row['surah']}:${row['ayah']}');
    }
  }
  if (rows.length != 6236 || page != 604 || quarter != 240) {
    _fail('Incomplete Quran database');
  }
  _finish(db);
  stdout.writeln('Quran: ${rows.length} verses verified against the source');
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

// --------------------------------------------------------------- Athkar

/// Letters only: how two independent copies of a text are compared.
String _skeleton(String text) =>
    foldArabic(text).replaceAll(RegExp(r'[^\u0621-\u064A]'), '');

/// The part of [text] before [marker], or all of it without a marker. Fails
/// when the marker is gone, so a changed source is noticed.
String _until(String text, Object? marker) {
  if (marker == null) return text;
  final at = text.indexOf(marker as String);
  if (at < 0) _fail('Trim marker not found: $marker');
  return text.substring(0, at).trim();
}

String _cut(String text, Object? part) {
  if (part == null) return text;
  // The translator's bracketed notes follow without a space.
  final target = (part as String).trim();
  if (target.isEmpty || !text.contains(target)) {
    _fail('Text to cut not found: $target');
  }
  return text.replaceFirst(target, '').trim();
}

/// Fails unless [quote] stands in the verses of [ref], such as `20:25-28`.
void _checkQuote(String quote, String ref, Map<(int, int), String> quran) {
  final [surah, first, ...last] = [
    for (final number in ref.split(RegExp('[:-]'))) int.parse(number),
  ];
  final verses = [
    for (var ayah = first; ayah <= (last.firstOrNull ?? first); ayah++)
      quran[(surah, ayah)]!,
  ].join(' ');
  final words = quote.replaceAll(RegExp('[﴿﴾]'), '').replaceAll('\n', ' ');
  if (!verses.contains(words)) {
    _fail('$ref does not say: $quote');
  }
}

void _buildAthkar() {
  final db = _create('athkar.db', '''
    CREATE TABLE category(id TEXT PRIMARY KEY, position INTEGER, ar TEXT,
      en TEXT);
    CREATE TABLE dhikr(id INTEGER PRIMARY KEY, category TEXT, position INTEGER,
      ar TEXT NOT NULL, search TEXT, repeat INTEGER, source TEXT,
      source_en TEXT, translation TEXT, transliteration TEXT, virtue TEXT, virtue_en TEXT,
      virtue_is_note INTEGER, prayers TEXT, grade TEXT, graded_by TEXT, link TEXT,
      verse TEXT, companion INTEGER);
    CREATE INDEX dhikr_category ON dhikr(category, position);
  ''')..execute('BEGIN');
  final audit = jsonDecode(
    File('$_sources/athkar/authenticity.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final removed = audit['remove']! as Map<String, Object?>;
  final trims = audit['trim']! as Map<String, Object?>;
  final applied = <String>{};
  final references = (jsonDecode(
    File('$_sources/athkar/references.json').readAsStringSync(),
  ) as Map<String, Object?>)..remove('about');
  final rewards = (jsonDecode(
    File('$_sources/athkar/rewards.json').readAsStringSync(),
  ) as Map<String, Object?>)..remove('about');
  // By the Arabic, for every chapter that has the same words. Seen-Arabic has
  // transliterations too, but in four different spellings.
  final daily = jsonDecode(
    File('$_sources/athkar/transliterations.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final sounds = {
    for (final MapEntry(key: ar, value: latin)
        in (daily['texts']! as Map<String, Object?>).entries)
      _skeleton(ar): latin! as String,
  };
  final unheard = sounds.keys.toSet();
  for (final item in tasbeehList) {
    for (final step in item.steps) {
      sounds.putIfAbsent(_skeleton(step.arabic), () => step.latin);
    }
  }
  // Counts what is left out too: progress is stored by id, so ids must not
  // move when the list changes.
  var id = 0;
  bool leftOut(String key) {
    id++;
    if (!removed.containsKey(key)) return false;
    applied.add(key);
    return true;
  }

  void category(String key, int position, String ar, String en) => db.execute(
    'INSERT INTO category VALUES (?, ?, ?, ?)',
    [key, position, ar, en],
  );
  void dhikr(
    String key,
    int position,
    String ar,
    int repeat,
    String source, {
    String? sourceEn,
    String? translation,
    String? virtue,
    String? virtueEn,
    bool virtueIsNote = false,
    String? prayers,
    String? quran,
  }) {
    unheard.remove(_skeleton(ar));
    final reference = references.remove('$id') as Map<String, Object?>?;
    if (reference == null && quran == null) _fail('No reference for $id: $ar');
    final reward = rewards.remove('$id') as Map<String, Object?>?;
    if (reward != null && virtue != null) _fail('Two rewards for $id: $ar');
    db.execute(
      'INSERT INTO dhikr VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
      [
        id,
        key,
        position,
        ar,
        foldArabic(ar),
        repeat,
        source,
        sourceEn,
        translation,
        sounds[_skeleton(ar)],
        reward?['ar'] ?? virtue,
        reward?['en'] ?? virtueEn,
        if (virtueIsNote) 1 else 0,
        prayers,
        reference?['grade'],
        reference?['by'],
        reference?['link'],
        // Where to read it in the app. Hadiths about verses keep their link.
        if (reference == null) quran!.split('-').first else null,
        if (reference?['companion'] == true) 1 else 0,
      ],
    );
  }

  // Morning and evening: Seen-Arabic (MIT). Types: 0 both, 1 morning,
  // 2 evening.
  List<Map<String, Object?>> seen(String name) => (jsonDecode(
    File('$_sources/athkar/$name').readAsStringSync(),
  ) as List<Object?>).cast();
  final arabic = seen('seen-ar.json');
  final english = {for (final e in seen('seen-en.json')) e['order']: e};
  category('morning', 0, 'أذكار الصباح', 'Morning athkar');
  category('evening', 1, 'أذكار المساء', 'Evening athkar');
  for (final (key, type) in [('morning', 1), ('evening', 2)]) {
    var position = 0;
    for (final item in arabic) {
      if (item['type'] != 0 && item['type'] != type) continue;
      if (leftOut('seen/${item['order']}')) continue;
      final en = english[item['order']];
      if (en == null || en['content'] != item['content']) {
        _fail('Seen-Arabic files disagree at ${item['order']}');
      }
      final virtue = (item['fadl']! as String).trim();
      dhikr(
        key,
        position++,
        (item['content']! as String).trim(),
        item['count']! as int,
        (item['source']! as String).trim(),
        sourceEn: (en['source']! as String).trim(),
        translation: (en['translation']! as String).trim(),
        virtue: virtue.isEmpty ? null : virtue,
        virtueEn: (en['fadl']! as String).trim(),
      );
    }
  }

  // Library: the whole of Hisn al-Muslim, from muslim_data_flutter
  // (Apache 2.0). Chapters 27 and 28 are the morning and evening sets,
  // already covered above with counts.
  final chapters = (jsonDecode(
    File('$_sources/athkar/hisn.json').readAsStringSync(),
  ) as List<Object?>).cast<Map<String, Object?>>();
  // Independent copies of the same book, used only for cross-checking. The
  // first was typed from the printed book (MIT). The second has no license, so
  // it is not in the repository and may be absent.
  final copies = [
    for (final name in ['second-copy.json', 'witness.json'])
      if (File('$_sources/athkar/$name') case final file when file.existsSync())
        _skeleton(file.readAsStringSync()),
  ];
  // The main source has no repeat counts, so they come from the typed copy,
  // and only for texts that match it exactly.
  final typed = (jsonDecode(
    File('$_sources/athkar/second-copy.json').readAsStringSync(),
  ) as Map<String, Object?>).values.cast<Map<String, Object?>>();
  final counts = {
    for (final chapter in typed)
      for (final item
          in (chapter['Adhkar']! as List<Object?>).cast<Map<String, Object?>>())
        _skeleton(item['Text']! as String): item['Count']! as int,
  };
  // Chapter 131 is narrations about the reward of tasbih, not texts to repeat.
  const narrations = 131;
  // The book puts several counts into one text here. The additions have each
  // on its own, and more.
  const afterPrayer = 25;
  var confirmed = 0;
  final unconfirmed = <String>[];
  for (final chapter in chapters) {
    final number = chapter['id']! as int;
    final entries = (chapter['items']! as List<Object?>)
        .cast<Map<String, Object?>>();
    if (entries.isEmpty) _fail('Chapter $number is empty');
    if (number == 27 || number == 28) continue;
    if (entries.every((e) => removed.containsKey('$number/${e['id']}'))) {
      for (final item in entries) {
        leftOut('$number/${item['id']}');
      }
      continue;
    }
    category(
      'ch$number',
      10 + number,
      (chapter['ar']! as String).trim(),
      (chapter['en']! as String).trim(),
    );
    if (number == afterPrayer) {
      id += entries.length;
      continue;
    }
    for (final (position, item) in entries.indexed) {
      final ref = '$number/${item['id']}';
      if (leftOut(ref)) continue;
      final trim =
          (trims[ref] ?? const <String, Object?>{}) as Map<String, Object?>;
      if (trim.isNotEmpty) applied.add(ref);
      String field(String name) => (item[name]! as String).trim();
      final skeleton = _skeleton(field('ar'));
      if (copies.any((copy) => copy.contains(skeleton))) {
        confirmed++;
      } else {
        unconfirmed.add(ref);
      }
      dhikr(
        'ch$number',
        position,
        _cut(_until(field('ar'), trim['arUntil']), trim['arCut']),
        trim['repeat'] as int? ??
            (number == narrations ? 1 : counts[skeleton] ?? 1),
        trim['source'] as String? ??
            _cut(
              _until(field('source'), trim['sourceUntil']),
              trim['sourceCut'],
            ),
        sourceEn:
            trim['sourceEn'] as String? ??
            _until(field('sourceEn'), trim['sourceEnUntil']),
        translation: _cut(_until(field('en'), trim['enUntil']), trim['enCut']),
      );
    }
  }

  final additions = jsonDecode(
    File('$_sources/athkar/additions.json').readAsStringSync(),
  ) as Map<String, Object?>;
  for (final item
      in (additions['categories']! as List<Object?>)
          .cast<Map<String, Object?>>()) {
    final key = item['id']! as String;
    category(
      key,
      10 + int.parse(key.substring(2)),
      item['ar']! as String,
      item['en']! as String,
    );
  }
  final quran = _readTanzil('quran-uthmani.txt');
  for (final (index, item)
      in (additions['items']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .indexed) {
    id++;
    final ar = item['ar']! as String;
    if (item['quran'] case final String ref) _checkQuote(ar, ref, quran);
    dhikr(
      item['category']! as String,
      // After what the other sources have.
      1000 + index,
      ar,
      item['repeat']! as int,
      item['source']! as String,
      sourceEn: item['sourceEn']! as String,
      translation: item['en']! as String,
      virtue: item['virtue'] as String?,
      virtueEn: item['virtueEn'] as String?,
      virtueIsNote: item['virtueIsNote'] == true,
      prayers: item['prayers'] as String?,
      quran: item['quran'] as String?,
    );
  }
  if (references.isNotEmpty) _fail('No text for ${references.keys}');
  if (rewards.isNotEmpty) _fail('No text for ${rewards.keys}');

  if (unheard.isNotEmpty) _fail('No text sounds like $unheard');

  final unknown = {...removed.keys, ...trims.keys}.difference(applied);
  if (unknown.isNotEmpty) _fail('Audit entries match nothing: $unknown');
  db.execute('COMMIT');
  _finish(db);
  stdout
    ..writeln(
      'Athkar: $id entries read, ${removed.length} left out, '
      '${trims.length} trimmed',
    )
    ..writeln(
      'Library cross-check: $confirmed confirmed letter for letter by one of '
      '${copies.length} other copies, ${unconfirmed.length} not: '
      '${unconfirmed.join(', ')}',
    );
}

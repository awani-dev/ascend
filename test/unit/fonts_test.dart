import 'dart:io';
import 'dart:typed_data';

import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/quran/presentation/quran_actions.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// The characters a TrueType font has glyphs for, from its `cmap` table.
Set<int> _coverage(String path) {
  final data = ByteData.sublistView(File(path).readAsBytesSync());
  int u16(int at) => data.getUint16(at);
  int u32(int at) => data.getUint32(at);
  late final int cmap;
  for (var i = 0; i < u16(4); i++) {
    final entry = 12 + i * 16;
    if (u32(entry) == 0x636D6170) cmap = u32(entry + 8);
  }
  final found = <int>{};
  for (var i = 0; i < u16(cmap + 2); i++) {
    final table = cmap + u32(cmap + 4 + i * 8 + 4);
    switch (u16(table)) {
      case 4:
        final segments = u16(table + 6) ~/ 2;
        for (var s = 0; s < segments; s++) {
          final end = u16(table + 14 + s * 2);
          final start = u16(table + 16 + segments * 2 + s * 2);
          final delta = u16(table + 16 + segments * 4 + s * 2);
          final rangeAt = table + 16 + segments * 6 + s * 2;
          final range = u16(rangeAt);
          for (var c = start; c <= end && c != 0xFFFF; c++) {
            final glyph = range == 0
                ? (c + delta) & 0xFFFF
                : u16(rangeAt + range + (c - start) * 2);
            if (glyph != 0) found.add(c);
          }
        }
      case 12:
        for (var g = 0; g < u32(table + 12); g++) {
          final group = table + 16 + g * 12;
          for (var c = u32(group); c <= u32(group + 4); c++) {
            found.add(c);
          }
        }
    }
  }
  return found;
}

/// Every file declared for a family in the pubspec.
Map<String, List<String>> _declared() {
  final families = <String, List<String>>{};
  var family = '';
  for (final line in File('pubspec.yaml').readAsLinesSync()) {
    if (line.contains('- family: ')) family = line.split(': ').last.trim();
    if (line.contains('- asset: ')) {
      (families[family] ??= []).add(line.split(': ').last.trim());
    }
  }
  return families;
}

Set<int> _characters(Iterable<String> texts) =>
    {for (final text in texts) ...text.runes}..removeAll([0x0A, 0x0D]);

void main() {
  final declared = _declared();

  /// The blessing sign is one drawing of its own, so the default font may
  /// lend it. Letters must never come from two fonts.
  final blessing = {0xFDFA}
      .intersection(_coverage('assets/fonts/Amiri-Regular.ttf'));

  void expectCovers(AppFont font, Set<int> characters) {
    for (final file in declared[font.family]!) {
      final missing = characters
          .difference(_coverage(file))
          .difference(blessing);
      expect(
        missing.map((c) => 'U+${c.toRadixString(16)}').toList(),
        isEmpty,
        reason: '${font.label}: $file',
      );
    }
  }

  test('every font has all letters and marks of the athkar', () {
    final db = sqlite3.open('assets/data/athkar.db', mode: OpenMode.readOnly);
    final characters = _characters([
      for (final row in db.select('SELECT ar FROM dhikr')) row['ar'] as String,
      for (final item in tasbeehList)
        for (final step in item.steps) step.arabic,
    ]);
    db.close();
    for (final font in ArabicFont.values) {
      // A text with a sign the font lacks is shown in the default font.
      expectCovers(font, characters.difference({...font.lacks.runes}));
      expect(
        font.forText('a${font.lacks}'),
        font.lacks.isEmpty ? font : ArabicFont.amiri,
      );
    }
  });

  test('every Quran font has all signs of the Quran', () {
    final db = sqlite3.open('assets/data/quran.db', mode: OpenMode.readOnly);
    final characters = _characters([
      for (final row in db.select('SELECT text FROM ayah'))
        row['text'] as String,
      ayahMarker(1234567890),
    ]);
    db.close();
    for (final font in QuranFont.values) {
      expectCovers(font, characters);
    }
  });

  test('every app font has the letters of the languages in Latin script', () {
    Set<int> letters(List<String> languages) => _characters([
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789',
      'àâæçéèêëîïôœùûüÿÀÂÆÇÉÈÊËÎÏÔŒÙÛÜŸ’‘“”«»…–·%+/×−',
      for (final code in languages)
        File('lib/l10n/app_$code.arb').readAsStringSync(),
    ]);
    for (final font in InterfaceFont.values) {
      if (font.family == null) continue;
      expectCovers(font, letters(['en', 'fr', 'es', 'pt', 'de', 'id']));
      if (font.hasTurkish) expectCovers(font, letters(['tr']));
      expect(
        font.forLanguage('tr'),
        font.hasTurkish ? font : InterfaceFont.system,
      );
    }
  });

  test('the meanings of the Quran never mix two fonts', () {
    final db = sqlite3.open('assets/data/quran.db', mode: OpenMode.readOnly);
    final english = <String>[];
    final arabic = <String>[];
    for (final row in db.select('SELECT * FROM meaning')) {
      english.addAll([row['english'] as String, row['footnotes'] as String]);
      arabic.addAll([row['muyassar'] as String, row['mukhtasar'] as String]);
    }
    db.close();
    for (final font in InterfaceFont.values) {
      if (font.forTranslation.family == null) continue;
      expectCovers(font, _characters(english));
    }
    for (final font in ArabicFont.values) {
      expectCovers(font, _characters(arabic).difference({...font.lacks.runes}));
    }
  });

  test('every bundled font comes with its license', () {
    for (final name in [
      'amiri',
      'amiri_quran',
      'scheherazade_new',
      'noto_naskh_arabic',
      'lateef',
      'harmattan',
      'cairo',
      'figtree',
      'atkinson_hyperlegible',
      'lora',
      'markazi_text',
      'noto_kufi_arabic',
      'ibm_plex_sans_arabic',
      'tajawal',
      'aref_ruqaa',
      'inter',
      'nunito',
      'lexend',
    ]) {
      final text = File('assets/licenses/$name.txt').readAsStringSync();
      expect(text, contains('SIL Open Font License'.toUpperCase()));
    }
  });
}

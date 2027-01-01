import 'dart:io';
import 'dart:typed_data';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_test/flutter_test.dart';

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

String _file(String family) => 'assets/fonts/$family-Variable.ttf';

void main() {
  test('each language has all its letters in its main font', () {
    for (final language in AppLanguage.values) {
      // Neither font has these scripts, so the phone draws them.
      if (const {'bn', 'hi', 'zh'}.contains(language.code)) continue;
      final fonts = appFonts(language);
      final characters = {
        ...File('lib/l10n/app_${language.code}.arb').readAsStringSync().runes,
      };
      // Names such as "Ascend" stay in Latin letters, which the second font
      // may lend. A word never takes its letters from two.
      final script = RegExp(
        language.isRightToLeft ? r'\p{Script=Arabic}' : r'\p{L}',
        unicode: true,
      );
      final own = characters.where((c) => script.hasMatch(.fromCharCode(c)));
      String names(Iterable<int> missing) =>
          missing.map((c) => 'U+${c.toRadixString(16)}').join(' ');
      expect(
        names(own.toSet().difference(_coverage(_file(fonts.first)))),
        // The blessing sign is one drawing of its own, from the phone.
        anyOf('', 'U+fdfa'),
        reason: language.name,
      );
    }
  });

  test('only the two fonts are part of the app, with their licences', () {
    final declared = [
      for (final line in File('pubspec.yaml').readAsLinesSync())
        if (line.contains('- asset: ')) line.split(': ').last.trim(),
    ];
    expect(declared, [_file('Cairo'), _file('Inter')]);
    expect([
      for (final file in Directory('assets/fonts').listSync())
        file.path.replaceAll(r'\', '/'),
    ], unorderedEquals(declared));
    for (final name in ['cairo', 'inter']) {
      expect(
        File('assets/licenses/$name.txt').readAsStringSync(),
        contains('SIL OPEN FONT LICENSE'),
      );
    }
  });

  test('a file is taken for a font only when it is one', () {
    for (final family in ['Cairo', 'Inter']) {
      expect(isFont(File(_file(family)).readAsBytesSync()), isTrue);
    }
    expect(isFont(.fromList('OTTO and more bytes'.codeUnits)), isTrue);
    for (final text in ['', 'OTTO', 'PK and more of a zip file']) {
      expect(isFont(.fromList(text.codeUnits)), isFalse, reason: text);
    }
  });
}

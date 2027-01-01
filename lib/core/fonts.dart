import 'dart:io';

import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/services.dart';

/// The fonts of the app in [language], the main one first. Each has letters
/// that the other lacks. For scripts that neither has, the phone steps in.
List<String> appFonts(AppLanguage language) => language.isRightToLeft
    ? const ['Cairo', 'Inter']
    : const ['Inter', 'Cairo'];

/// Whether [bytes] begin like a TrueType or OpenType font, the kinds that
/// Flutter draws with. It says nothing itself when it cannot use one.
bool isFont(Uint8List bytes) =>
    bytes.length > 12 &&
    const {
      '\x00\x01\x00\x00',
      'true',
      'OTTO',
    }.contains(String.fromCharCodes(bytes, 0, 4));

final _loaded = <String>{};

/// Makes the font in [file] known under its [id]. Without it, text is drawn
/// with the fonts of the app.
Future<void> loadUserFont(String id, File file) async {
  if (!_loaded.add(id)) return;
  try {
    final bytes = await file.readAsBytes();
    await (FontLoader(
      id,
    )..addFont(Future.syncValue(bytes.buffer.asByteData()))).load();
  } on FileSystemException {
    _loaded.remove(id);
  }
}

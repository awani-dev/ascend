/// Folds Arabic text for search only. The result is never displayed.
String foldArabic(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final folded = switch (rune) {
      // Harakat, Quranic annotation marks, dagger alef and tatweel.
      >= 0x0610 && <= 0x061A ||
      >= 0x064B && <= 0x065F ||
      >= 0x06D6 && <= 0x06ED ||
      0x0670 ||
      0x0640 => null,
      0x0622 || 0x0623 || 0x0625 || 0x0671 => 0x0627, // Alef forms.
      0x0649 => 0x064A, // Alef maksura.
      0x0629 => 0x0647, // Ta marbuta.
      0x0624 => 0x0648,
      0x0626 => 0x064A,
      _ => rune,
    };
    if (folded != null) buffer.writeCharCode(folded);
  }
  return buffer.toString().trim().toLowerCase();
}

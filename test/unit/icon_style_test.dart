import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Filled and outlined icons side by side look like two different apps.
void main() {
  test('every icon is outlined', () {
    final icon = RegExp(r'\bIcons\.(\w+)');
    final others = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final match in icon.allMatches(file.readAsStringSync()))
            if (!match[1]!.endsWith('_outlined')) '${file.path}: ${match[1]}',
    ];
    expect(others, isEmpty);
  });
}

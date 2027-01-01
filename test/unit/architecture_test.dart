import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The rules of CLAUDE.md about which file may use which.
void main() {
  final imports = {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        file.path.replaceAll(r'\', '/').substring('lib/'.length): [
          for (final match in RegExp(
            "^(?:import|export) '([^']+)'",
            multiLine: true,
          ).allMatches(file.readAsStringSync()))
            match[1]!.replaceFirst('package:ascend/', ''),
        ],
  };

  /// Each import that [isWrong], as "file -> import".
  List<String> wrong(bool Function(String file, String import) isWrong) => [
    for (final MapEntry(key: file, value: used) in imports.entries)
      for (final import in used)
        if (isWrong(file, import)) '$file -> $import',
  ];

  test('no file uses itself by way of others', () {
    final cycles = <String>[];
    final done = <String>{};
    void visit(String file, List<String> path) {
      if (path.contains(file)) {
        cycles.add([...path.skip(path.indexOf(file)), file].join(' -> '));
      } else if (!done.contains(file)) {
        for (final import in imports[file] ?? const <String>[]) {
          visit(import, [...path, file]);
        }
        done.add(file);
      }
    }

    for (final file in imports.keys) {
      visit(file, const []);
    }
    expect(cycles, isEmpty);
  });

  test('domain is pure Dart, also in what it uses', () {
    bool isDomain(String file) => file.contains('/domain/');
    final reached = <String>{};
    void visit(String file) {
      if (reached.add(file)) imports[file]?.forEach(visit);
    }

    imports.keys.where(isDomain).forEach(visit);
    expect(reached.where((file) => file.contains('/domain/')), isNotEmpty);
    expect(
      reached.where(
        (file) =>
            file.startsWith('package:') ||
            file == 'dart:ui' ||
            file.startsWith('platform/') ||
            file.contains('/data/') ||
            file.contains('/presentation/'),
      ),
      isEmpty,
    );
  });

  test('pages know nothing of how data is stored', () {
    expect(
      wrong(
        (file, import) =>
            file.contains('/presentation/') &&
            (import.contains(RegExp('^features/.*/data/')) ||
                import.startsWith('package:sqlite3') ||
                import.startsWith('package:shared_preferences') ||
                import.startsWith('package:ascend_native')),
      ),
      isEmpty,
    );
  });

  test('core knows no page, and storage only where services are chosen', () {
    expect(
      wrong(
        (file, import) =>
            file.startsWith('core/') &&
            (import.contains('/presentation/') ||
                import.contains(RegExp('^features/.*/data/')) &&
                    file != 'core/services.dart' &&
                    !file.startsWith('core/data/')),
      ),
      isEmpty,
    );
  });
}

import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:flutter_test/flutter_test.dart';

/// The databases the app ships, for all tests of a file. Opened at once,
/// because a widget test has no real time for it.
AssetDatabases shippedDatabases([
  List<String> names = const ['quran.db', 'athkar.db'],
]) {
  final directory = Directory.systemTemp.createTempSync('ascend_test');
  final assets = AssetDatabases(directory);
  setUpAll(() => Future.wait(names.map(assets.open)));
  tearDownAll(() async {
    for (final name in names) {
      (await assets.open(name)).close();
    }
    directory.deleteSync(recursive: true);
  });
  return assets;
}

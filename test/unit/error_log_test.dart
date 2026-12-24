import 'dart:io';

import 'package:ascend/core/error_log.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late File file;
  late ErrorLog log;

  setUp(() {
    final directory = Directory.systemTemp.createTempSync('ascend_log');
    addTearDown(() => directory.deleteSync(recursive: true));
    file = File('${directory.path}/errors.txt');
    log = ErrorLog(file);
  });

  test('is empty when nothing went wrong', () {
    expect(log.read(), isEmpty);
    expect(file.existsSync(), isFalse);
  });

  test('keeps what happened and where, once in a row', () {
    final here = StackTrace.current;
    log
      ..add(StateError('no plan'), here)
      ..add(StateError('no plan'), here);
    expect('no plan'.allMatches(log.read()), hasLength(1));
    expect(log.read(), contains('error_log_test.dart'));
  });

  test('leaves out the data that an error quotes', () {
    log.add(const FormatException('Unexpected character', '{"lat": 36.75}'));
    final db = sqlite3.openInMemory();
    try {
      db.execute('INSERT INTO alarm VALUES (?)', ['Wake up']);
    } on SqliteException catch (error) {
      log.add(error);
    }
    db.close();
    expect(log.read(), contains('Unexpected character'));
    expect(log.read(), contains('no such table'));
    expect(log.read(), isNot(contains('36.75')));
    expect(log.read(), isNot(contains('Wake up')));
  });

  test('stays small and keeps the newest', () {
    for (var i = 0; i < 600; i++) {
      log.add(StateError('number $i ${'x' * 100}'));
    }
    expect(file.lengthSync(), lessThan(40 * 1024));
    expect(log.read(), contains('number 599 '));
    expect(log.read(), isNot(contains('number 1 ')));
  });
}

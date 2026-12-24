import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart';

/// What went wrong lately, in a small text file. It never leaves the phone
/// unless the user shares it, and leaves out the data that an error quotes.
final class ErrorLog {
  new(this._file);

  final File _file;
  String? _last;

  /// When it is longer, the older half goes.
  static const _maxLength = 32 * 1024;
  static const _stackLines = 12;

  void add(Object error, [StackTrace? stack]) {
    debugPrint('$error\n${stack ?? ''}');
    final entry = [
      describe(error),
      ...'${stack ?? ''}'.trimRight().split('\n').take(_stackLines),
    ].join('\n').trimRight();
    // A page that fails on every frame would push out all the rest.
    if (entry == _last) return;
    _last = entry;
    try {
      _file.writeAsStringSync(
        '${DateTime.now().toUtc().toIso8601String()} $entry\n\n',
        mode: FileMode.append,
        flush: true,
      );
      final text = _file.readAsStringSync();
      if (text.length > _maxLength) {
        final cut = text.indexOf('\n\n', text.length - _maxLength ~/ 2);
        _file.writeAsStringSync(cut < 0 ? '' : text.substring(cut + 2));
      }
    } on FileSystemException {
      // The phone may be full. A log must not cause trouble of its own.
    }
  }

  /// Empty when nothing went wrong.
  String read() {
    try {
      return _file.existsSync() ? _file.readAsStringSync() : '';
    } on FileSystemException {
      return '';
    }
  }

  /// One line. Some errors quote the text or the values they failed on, which
  /// can be the user's own.
  @visibleForTesting
  static String describe(Object error) {
    final text = switch (error) {
      FormatException(:final message) => 'FormatException: $message',
      SqliteException(:final extendedResultCode, :final message) =>
        'SqliteException($extendedResultCode): $message',
      _ => '${error.runtimeType}: $error',
    };
    final line = text.split('\n').first;
    return line.length > 200 ? line.substring(0, 200) : line;
  }
}

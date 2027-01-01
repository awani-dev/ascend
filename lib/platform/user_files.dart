import 'dart:convert';
import 'dart:io';

import 'package:ascend/core/fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

typedef PickedFile = ({String id, String name});

/// Files the user added, such as sounds, each under an id of its own.
final class UserFolder {
  const new(this._path);
  final String _path;

  /// A backup is put together in memory, which has to have room for it.
  static const maxBackup = 24 * 1024 * 1024;

  static bool isId(String id) => RegExp(r'^custom_[^/\\:]+$').hasMatch(id);

  String path(String id) => p.join(_path, id);

  Future<PickedFile> _add(PlatformFile file) async {
    final source = file.path!;
    // The extension must survive: iOS uses it to recognize the format.
    final id =
        'custom_${DateTime.now().millisecondsSinceEpoch}'
        '${p.extension(source)}';
    final target = File(path(id));
    await target.parent.create(recursive: true);
    await File(source).copy(target.path);
    return (id: id, name: p.basenameWithoutExtension(file.name));
  }

  Future<void> delete(String id) async {
    if (!isId(id)) return;
    final file = File(path(id));
    try {
      if (file.existsSync()) await file.delete();
    } on FileSystemException {
      // It only takes up space.
    }
  }

  /// The files of [ids], for a backup. Those that do not fit in [maxBytes] are
  /// only named.
  Future<({Map<String, Uint8List> files, List<String> tooLarge})> read(
    Iterable<String> ids, {
    int maxBytes = maxBackup,
  }) async {
    final files = <String, Uint8List>{};
    final tooLarge = <String>[];
    var room = maxBytes;
    for (final id in ids) {
      final file = File(path(id));
      if (!isId(id) || !file.existsSync()) continue;
      final size = await file.length();
      if (size > room) {
        tooLarge.add(id);
        continue;
      }
      room -= size;
      files[id] = await file.readAsBytes();
    }
    return (files: files, tooLarge: tooLarge);
  }

  /// Returns the ids that could be saved. The phone may be full.
  Future<Set<String>> write(Map<String, Uint8List> files) async {
    final saved = <String>{};
    for (final MapEntry(key: id, value: bytes) in files.entries) {
      final target = File(path(id));
      try {
        await target.parent.create(recursive: true);
        await target.writeAsBytes(bytes, flush: true);
        saved.add(id);
      } on FileSystemException {
        // The app then uses its own in its place.
      }
    }
    return saved;
  }
}

/// Copies user-chosen files and backups in and out of app storage.
class UserFiles {
  const new(this._directory);
  final Directory _directory;

  UserFolder get sounds => UserFolder(p.join(_directory.path, 'sounds'));
  UserFolder get fonts => UserFolder(p.join(_directory.path, 'fonts'));

  Future<PickedFile?> pickSound() async {
    final file = await FilePicker.pickFile(type: FileType.audio);
    return file?.path == null ? null : await sounds._add(file!);
  }

  /// Throws a [FormatException] when the file is not a font. Every file can be
  /// chosen, as many phones do not know the type of fonts.
  Future<PickedFile?> pickFont() async {
    final file = await FilePicker.pickFile();
    final path = file?.path;
    if (file == null || path == null) return null;
    final start = await File(path).openRead(0, 16).expand((b) => b).toList();
    if (!isFont(Uint8List.fromList(start))) throw const FormatException();
    return await fonts._add(file);
  }

  Future<void> loadFont(String id) => loadUserFont(id, File(fonts.path(id)));

  File get _beforeReplacing =>
      File(p.join(_directory.path, 'before-replacing.json'));

  /// Keeps [json], a backup of what is about to be replaced. It stays in the
  /// app's own storage.
  Future<void> keepBefore(String json) =>
      _beforeReplacing.writeAsString(json, flush: true);

  /// What [keepBefore] kept, if it is still there.
  Future<String?> readBefore() async {
    try {
      return _beforeReplacing.existsSync()
          ? await _beforeReplacing.readAsString()
          : null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> forgetBefore() async {
    try {
      if (_beforeReplacing.existsSync()) await _beforeReplacing.delete();
    } on FileSystemException {
      // The next one takes its place.
    }
  }

  Future<bool> export(String json) =>
      save('ascend-backup.json', 'application/json', utf8.encode(json));

  /// Lets the user choose a place for a file. False if they chose none.
  Future<bool> save(String name, String type, Uint8List bytes) async {
    final path = await FilePicker.saveFile(
      fileName: name,
      mimeType: type,
      bytes: bytes,
    );
    return path != null;
  }

  Future<String?> import() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final path = picked?.path;
    if (path == null) return null;
    try {
      return await File(path).readAsString();
    } on FileSystemException {
      return '';
    }
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

typedef PickedSound = ({String id, String name});

/// Copies user-chosen audio and backup files in and out of app storage, and
/// reads a picture.
class UserFiles {
  const new(this._directory);
  final Directory _directory;

  /// A backup is put together in memory, which has to have room for it.
  static const maxBackupSounds = 24 * 1024 * 1024;

  static bool isSoundId(String id) => RegExp(r'^custom_[^/\\:]+$').hasMatch(id);

  String soundPath(String id) => p.join(_directory.path, 'sounds', id);

  Future<PickedSound?> pickSound() async {
    final file = await FilePicker.pickFile(type: FileType.audio);
    final source = file?.path;
    if (file == null || source == null) return null;
    // The extension must survive: iOS uses it to recognize the format.
    final id =
        'custom_${DateTime.now().millisecondsSinceEpoch}'
        '${p.extension(source)}';
    final target = File(soundPath(id));
    await target.parent.create(recursive: true);
    await File(source).copy(target.path);
    return (id: id, name: p.basenameWithoutExtension(file.name));
  }

  /// The picture the user chose, or null for none. The app keeps no copy.
  Future<Uint8List?> pickPicture() async {
    final file = await FilePicker.pickFile(type: FileType.image);
    final bytes = await file?.readAsBytes();
    // The picker left one in the cache.
    if (file != null) await FilePicker.clearTemporaryFiles();
    return bytes;
  }

  Future<void> deleteSound(String id) async {
    if (!isSoundId(id)) return;
    final file = File(soundPath(id));
    try {
      if (file.existsSync()) await file.delete();
    } on FileSystemException {
      // It only takes up space.
    }
  }

  /// The audio files of [ids], for a backup. Those that do not fit in
  /// [maxBytes] are only named.
  Future<({Map<String, Uint8List> sounds, List<String> tooLarge})> readSounds(
    Iterable<String> ids, {
    int maxBytes = maxBackupSounds,
  }) async {
    final sounds = <String, Uint8List>{};
    final tooLarge = <String>[];
    var room = maxBytes;
    for (final id in ids) {
      final file = File(soundPath(id));
      if (!isSoundId(id) || !file.existsSync()) continue;
      final size = await file.length();
      if (size > room) {
        tooLarge.add(id);
        continue;
      }
      room -= size;
      sounds[id] = await file.readAsBytes();
    }
    return (sounds: sounds, tooLarge: tooLarge);
  }

  /// Returns the ids that could be saved. The phone may be full.
  Future<Set<String>> writeSounds(Map<String, Uint8List> sounds) async {
    final saved = <String>{};
    for (final MapEntry(key: id, value: bytes) in sounds.entries) {
      final target = File(soundPath(id));
      try {
        await target.parent.create(recursive: true);
        await target.writeAsBytes(bytes, flush: true);
        saved.add(id);
      } on FileSystemException {
        // The app then uses its own sound in its place.
      }
    }
    return saved;
  }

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

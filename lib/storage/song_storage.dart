import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/song.dart';

/// Serializes mutations and stores each song by stable ID, never by title.
class SongStorage {
  final String? folderPath;
  Future<void> _tail = Future.value();

  SongStorage({this.folderPath});

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return result;
  }

  Future<Directory> _directory() async {
    final dir = folderPath != null
        ? Directory(folderPath!)
        : Directory(p.join((await getApplicationSupportDirectory()).path, 'songs'));
    await dir.create(recursive: true);
    return dir;
  }

  File _songFile(Directory dir, String id) {
    if (!Song.validId(id)) throw ArgumentError.value(id, 'id');
    return File(p.join(dir.path, '$id.json'));
  }

  Future<void> _write(Directory dir, String id, String json) async {
    final target = _songFile(dir, id);
    final temp = File(target.path + '.' + Song.newId() + '.tmp');
    try {
      await temp.writeAsString(json, flush: true);
      await temp.rename(target.path);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  String _legacyId(File file) =>
      'legacy_' + sha256.convert(utf8.encode(p.basename(file.path))).toString();

  Future<Song?> _read(File file) async {
    try {
      final json = jsonDecode(await file.readAsString());
      return Song.fromJson(Map<String, dynamic>.from(json as Map),
          legacyId: _legacyId(file));
    } on FormatException catch (error) {
      debugPrint('Invalid song ' + file.path + ': $error');
      return null;
    } on TypeError catch (error) {
      debugPrint('Invalid song ' + file.path + ': $error');
      return null;
    }
  }

  Future<void> _importLegacy(Directory dir) async {
    if (folderPath != null) return;
    final marker = File(p.join(dir.path, '.legacy-imported'));
    if (await marker.exists()) return;
    final legacy = Directory('songs');
    if (await legacy.exists() &&
        p.absolute(legacy.path) != p.absolute(dir.path)) {
      await for (final entity in legacy.list(followLinks: false)) {
        if (entity is! File || p.extension(entity.path) != '.json') continue;
        final song = await _read(entity);
        if (song == null) continue;
        // Keep the original data. Deterministic IDs make retry safe.
        if (!await _songFile(dir, song.id).exists()) {
          await _write(dir, song.id, jsonEncode(song.toJson()));
        }
      }
    }
    await marker.writeAsString('1', flush: true);
  }

  Future<void> saveSong(Song song) {
    final snapshot = jsonEncode(song.toJson());
    return _serialize(() async {
      await _write(await _directory(), song.id, snapshot);
    });
  }

  Future<List<Song>> loadSongs() => _serialize(() async {
    final dir = await _directory();
    await _importLegacy(dir);
    final songs = <String, Song>{};
    final entries = await dir.list(followLinks: false).toList();
    for (final file in entries.whereType<File>()) {
      if (p.extension(file.path) != '.json') continue;
      final song = await _read(file);
      if (song == null) continue;
      final canonical = _songFile(dir, song.id);
      if (p.normalize(file.path) != p.normalize(canonical.path)) {
        // Preserve the source if a conflicting canonical file already exists.
        if (!await canonical.exists()) {
          await _write(dir, song.id, jsonEncode(song.toJson()));
          await file.delete();
        }
      } else {
        songs[song.id] = song;
        continue;
      }
      final restored = await _read(canonical);
      if (restored != null) songs[restored.id] = restored;
    }
    return songs.values.toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  });

  Future<void> deleteSong(String id) => _serialize(() async {
    final file = _songFile(await _directory(), id);
    if (await file.exists()) await file.delete();
  });
}

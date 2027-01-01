import 'dart:convert';
import 'package:web/web.dart' as web;
import '../models/song.dart';

/// Browser-local persistence. Each song has its own key, so changes to
/// different songs in different tabs don't overwrite the whole library.
class SongStorage {
  final String? folderPath;
  SongStorage({this.folderPath});

  String get _prefix => 'worshipshow.v2.' + (folderPath ?? 'library') + '.';
  web.Storage get _storage => web.window.localStorage;

  String _key(String id) {
    if (!Song.validId(id)) throw ArgumentError.value(id, 'id');
    return _prefix + id;
  }

  Future<void> saveSong(Song song) async {
    _storage.setItem(_key(song.id), jsonEncode(song.toJson()));
  }

  Future<List<Song>> loadSongs() async {
    final songs = <Song>[];
    final storage = _storage;
    for (var index = 0; index < storage.length; index++) {
      final key = storage.key(index);
      if (key == null || !key.startsWith(_prefix)) continue;
      final data = storage.getItem(key);
      if (data == null) continue;
      final song = Song.fromJson(
        Map<String, dynamic>.from(jsonDecode(data) as Map),
      );
      if (_key(song.id) != key) {
        throw const FormatException('Stored song ID does not match key');
      }
      songs.add(song);
    }
    return songs..sort(
      (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    );
  }

  Future<void> deleteSong(String id) async {
    _storage.removeItem(_key(id));
  }
}

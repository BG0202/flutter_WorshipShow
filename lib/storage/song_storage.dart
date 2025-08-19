import 'dart:convert';
import 'dart:io';
import '../models/song.dart';
import 'package:flutter/foundation.dart';


class SongStorage {
  final String folderPath = 'songs';


  // Сохраняем песню в файл
  Future<void> saveSong(Song song) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final file = File('$folderPath/${song.title}.json');
    await file.writeAsString(jsonEncode(song.toJson()));
  }


  // Загружаем все песни из папки
  Future<List<Song>> loadSongs() async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final files = dir.listSync().whereType<File>().toList();
    List<Song> songs = [];


    for (var file in files) {
      try {
        final content = await file.readAsString();
        songs.add(Song.fromJson(jsonDecode(content)));
      } catch (e) {
        debugPrint("Ошибка чтения файла ${file.path}: $e");
      }
    }


    return songs;
  }


  // Удаляем песню по названию файла
  Future<void> deleteSong(String title) async {
    final file = File('$folderPath/$title.json');
    if (await file.exists()) {
      await file.delete();
    }
  }
}
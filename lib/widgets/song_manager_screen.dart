import 'dart:io';
import 'package:flutter/material.dart';
import '../models/song.dart';
import '../storage/song_storage.dart';


class SongManagerScreen extends StatefulWidget {
  const SongManagerScreen({Key? key}) : super(key: key);


  @override
  State<SongManagerScreen> createState() => _SongManagerScreenState();
}


class _SongManagerScreenState extends State<SongManagerScreen> {
  late SongStorage storage;
  List<Song> songs = [];
  Song? _selectedSong; // текущая выбранная песня


  @override
  void initState() {
    super.initState();
    storage = SongStorage();
    _loadSongs();
  }


  Future<void> _loadSongs() async {
    final loadedSongs = await storage.loadSongs();
    setState(() {
      songs = loadedSongs;
    });
  }


  void _onSongSelected(Song song) {
    setState(() {
      _selectedSong = song;
    });
    // Тут можно сделать открытие песни
  }


  void _showRenameDialog(Song song) {
    final controller = TextEditingController(text: song.title);


    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Переименовать песню'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Введите новое название'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newTitle = controller.text.trim();
              if (newTitle.isEmpty) return;


              // Создаём новый объект с новым названием
              final renamedSong = Song(
                title: newTitle,
                slides: song.slides,
              );


              // Сохраняем под новым именем
              await storage.saveSong(renamedSong);


              // Удаляем старый файл
              final oldFile = File('songs/${song.title}.json');
              if (await oldFile.exists()) {
                await oldFile.delete();
              }


              await _loadSongs();
              _onSongSelected(renamedSong);

              Navigator.pop(context);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Менеджер песен')),
      body: ListView.builder(
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          final isSelected = song == _selectedSong;


          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) async {
              const int kSecondaryMouseButton = 2;


              if (event.buttons == kSecondaryMouseButton) {
                final selected = await showMenu<String>(
                  context: context,
                  position: RelativeRect.fromLTRB(
                    event.position.dx,
                    event.position.dy,
                    event.position.dx,
                    event.position.dy,
                  ),
                  items: [
                    const PopupMenuItem(value: 'rename', child: Text('Переименовать')),
                    const PopupMenuItem(value: 'delete', child: Text('Удалить')),
                  ],
                );


                if (selected == 'rename') {
                  _showRenameDialog(song);
                } else if (selected == 'delete') {
                  await storage.deleteSong(song.title);
                  await _loadSongs();
                  if (_selectedSong?.title == song.title) {
                    setState(() => _selectedSong = null);
                  }
                }
              }
            },
            child: ListTile(
              title: Text(song.title, style: TextStyle(color: isSelected ? Colors.blueAccent : Colors.white)),
              selected: isSelected,
              onTap: () => _onSongSelected(song),
            ),
          );
        },
      )
    );
  }
}

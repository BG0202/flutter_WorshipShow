import 'dart:io';
import 'package:flutter/material.dart';
import '../models/song.dart';
import '../storage/song_storage.dart';
import '../storage/toltip.dart';
import 'song_editor.dart';


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});


  @override
  State<MainScreen> createState() => _MainScreenState();
}


class _MainScreenState extends State<MainScreen> {
  final SongStorage _storage = SongStorage();


  List<Song> _songs = [];
  Song? _selectedSong;


  @override
  void initState() {
    super.initState();
    _loadSongs();
  }


  Future<void> _loadSongs() async {
    final songs = await _storage.loadSongs();
    setState(() {
      _songs = songs;
      if (_songs.isNotEmpty && _selectedSong == null) {
        _selectedSong = _songs[0];
      }
    });
  }


  void _onSongSelected(Song song) {
    setState(() {
      _selectedSong = song;
    });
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


              final renamedSong = Song(title: newTitle, slides: song.slides);
              await _storage.saveSong(renamedSong);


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


  Future<void> _showContextMenu(BuildContext context, Offset position, Song song) async {
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(position.dx, position.dy, position.dx, position.dy),
      items: [
        const PopupMenuItem(
          value: 'rename',
          child: Text('Переименовать песню'),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Text('Удалить песню'),
        ),
      ],
    );


    if (selected == 'rename') {
      _showRenameDialog(song);
    } else if (selected == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Подтверждение удаления'),
          content: Text('Вы уверены, что хотите удалить песню "${song.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Удалить'),
            ),
          ],
        ),
      );


      if (confirm == true) {
        await _storage.deleteSong(song.title);
        await _loadSongs();
        setState(() => _selectedSong = null);
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Шапка на всю ширину
          PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Container(
              height: 50,
              color: Colors.grey.shade900,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              child: const Text(
                'WorshipShow',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 250,
                  color: Colors.grey.shade900,
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: CursorTooltip(
                          message: 'Добавить песню',
                          child: IconButton(
                            icon: const Icon(Icons.add, color: Colors.white, size: 24),
                            onPressed: () async {
                              final newSong = Song(
                                title: 'Новая песня ${_songs.length + 1}',
                                slides: ['Куплет 1', 'Припев'],
                              );
                              await _storage.saveSong(newSong);
                              await _loadSongs();
                              _onSongSelected(newSong);
                            },
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _songs.length,
                          itemBuilder: (context, index) {
                            final song = _songs[index];
                            final isSelected = song == _selectedSong;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onSecondaryTapDown: (details) {
                                _showContextMenu(
                                    context, details.globalPosition, song);
                              },
                              child: ListTile(
                                title: Text(
                                  song.title,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.blueAccent
                                        : Colors.white,
                                  ),
                                ),
                                selected: isSelected,
                                onTap: () => _onSongSelected(song),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _selectedSong == null
                      ? const Center(child: Text('Выберите песню'))
                      : SongEditor(
                    key: ValueKey(_selectedSong!.title),
                    song: _selectedSong!,
                    onSongChanged: (updatedSong) async {
                      await _storage.saveSong(updatedSong);
                      await _loadSongs();
                      _onSongSelected(updatedSong);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

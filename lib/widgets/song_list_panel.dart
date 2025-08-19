import 'package:flutter/material.dart';
import '../storage/song_storage.dart';
import '../models/song.dart';

class SongListPanel extends StatefulWidget {
  final Function(Song) onSongSelected;
  final Function(Song, String) onSongAction; // для действий из контекстного меню (переименовать/удалить)


  const SongListPanel({super.key, required this.onSongSelected, required this.onSongAction});


  @override
  State<SongListPanel> createState() => _SongListPanelState();
}


class _SongListPanelState extends State<SongListPanel> {
  final SongStorage _storage = SongStorage();
  List<Song> _songs = [];
  bool _loading = true;


  @override
  void initState() {
    super.initState();
    _loadSongs();
  }


  Future<void> _loadSongs() async {
    final songs = await _storage.loadSongs();
    setState(() {
      _songs = songs;
      _loading = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }


    return Container(
      width: 250,
      color: Colors.grey.shade200,
      child: ListView.builder(
        itemCount: _songs.length,
        itemBuilder: (context, index) {
          final song = _songs[index];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onSecondaryTapDown: (details) async {
              final selected = await showMenu<String>(
                context: context,
                position: RelativeRect.fromLTRB(
                  details.globalPosition.dx,
                  details.globalPosition.dy,
                  details.globalPosition.dx,
                  details.globalPosition.dy,
                ),
                items: [
                  const PopupMenuItem(value: 'rename', child: Text('Переименовать песню')),
                  const PopupMenuItem(value: 'delete', child: Text('Удалить песню')),
                ],
              );


              if (selected != null) {
                widget.onSongAction(song, selected);
              }
            },
            child: ListTile(
              title: Text(song.title),
              onTap: () => widget.onSongSelected(song),
            ),
          );
        },
      ),
    );
  }
}
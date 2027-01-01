import 'package:flutter/material.dart';
import '../models/song.dart';
import '../storage/song_storage.dart';
import 'song_editor.dart';

class MainScreen extends StatefulWidget {
  final SongStorage? storage;
  const MainScreen({super.key, this.storage});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final SongStorage _storage;
  List<Song> _songs = [];
  String? _selectedId;
  bool _loading = true;
  bool _busy = false;
  String? _loadError;
  final Set<String> _unsaved = {};
  String _query = '';

  Song? _find(String? id) {
    for (final song in _songs) {
      if (song.id == id) return song;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _storage = widget.storage ?? SongStorage();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final songs = await _storage.loadSongs();
      if (!mounted) return;
      setState(() {
        _songs = songs;
        if (_find(_selectedId) == null) {
          _selectedId = songs.isEmpty ? null : songs.first.id;
        }
      });
    } catch (error) {
      if (mounted) setState(() => _loadError = '$error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _error(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ошибка записи данных: $error')),
    );
  }

  Future<void> _saveEdit(Song song) async {
    if (!mounted || _busy) return;
    final index = _songs.indexWhere((item) => item.id == song.id);
    if (index < 0) return;
    setState(() {
      _songs[index] = song;
      _unsaved.add(song.id);
    });
    try {
      await _storage.saveSong(song);
      if (mounted && identical(_find(song.id), song)) {
        setState(() => _unsaved.remove(song.id));
      }
    } catch (error) {
      _error(error);
    }
  }

  Future<void> _create() async {
    if (_busy || _loading || _loadError != null) return;
    setState(() => _busy = true);
    final song = Song(title: 'Новая песня');
    try {
      await _storage.saveSong(song);
      if (!mounted) return;
      setState(() {
        _songs.add(song);
        _selectedId = song.id;
        _query = '';
      });
    } catch (error) {
      _error(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename(Song song) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(title: song.title),
    );
    if (!mounted || title == null || title.isEmpty) return;
    final latest = _find(song.id);
    if (latest != null) await _saveEdit(latest.copyWith(title: title));
  }

  Future<void> _delete(Song song) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить песню?'),
        content: Text(song.title),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Удалить')),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      await _storage.deleteSong(song.id);
      if (!mounted) return;
      setState(() {
        _songs.removeWhere((item) => item.id == song.id);
        _unsaved.remove(song.id);
        if (_selectedId == song.id) {
          _selectedId = _songs.isEmpty ? null : _songs.first.id;
        }
      });
    } catch (error) {
      _error(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static const _songMenuItems = [
    PopupMenuItem<String>(value: 'rename', child: Text('Переименовать')),
    PopupMenuItem<String>(value: 'delete', child: Text('Удалить')),
  ];

  Future<void> _handleSongAction(Song song, String action) async {
    if (!mounted || _busy) return;
    if (action == 'rename') await _rename(song);
    if (action == 'delete') await _delete(song);
  }

  Future<void> _showSongContextMenu(
    BuildContext itemContext, Song song, Offset globalPosition,
  ) async {
    if (_busy) return;
    final overlay = Overlay.of(itemContext).context.findRenderObject() as RenderBox;
    final position = overlay.globalToLocal(globalPosition);
    final action = await showMenu<String>(
      context: itemContext,
      position: RelativeRect.fromSize(
        Rect.fromLTWH(position.dx, position.dy, 0, 0),
        overlay.size,
      ),
      items: _songMenuItems,
    );
    if (mounted && action != null) {
      await _handleSongAction(song, action);
    }
  }

  Widget _library({bool closeOnSelect = false}) {
    final visible = _songs.where((song) =>
      song.title.toLowerCase().contains(_query.toLowerCase())).toList();
    return Column(children: [
      ListTile(title: const Text('Песни'), trailing: IconButton(
        tooltip: 'Добавить песню',
        onPressed: _busy || _loading || _loadError != null ? null : _create,
        icon: const Icon(Icons.add),
      )),
      Padding(
        padding: const EdgeInsets.all(8),
        child: TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(hintText: 'Поиск песен', prefixIcon: Icon(Icons.search)),
        ),
      ),
      Expanded(child: ListView.builder(
        itemCount: visible.length,
        itemBuilder: (context, index) {
          final song = visible[index];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onSecondaryTapDown: (details) =>
                _showSongContextMenu(context, song, details.globalPosition),
            child: ListTile(
              title: Text(song.title),
              subtitle: song.musicalKey.isEmpty ? null : Text(song.musicalKey),
              selected: song.id == _selectedId,
              onTap: () {
                setState(() => _selectedId = song.id);
                if (closeOnSelect) Navigator.pop(context);
              },
              trailing: PopupMenuButton<String>(
                enabled: !_busy,
                onSelected: (action) => _handleSongAction(song, action),
                itemBuilder: (_) => _songMenuItems,
              ),
            ),
          );
        },
      )),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _find(_selectedId);
    final compact = MediaQuery.sizeOf(context).width < 700;
    return Scaffold(
      appBar: AppBar(
        title: const Text('WorshipShow'),
        actions: [
          if (selected != null && _unsaved.contains(selected.id))
            TextButton(onPressed: _busy ? null : () => _saveEdit(selected),
                child: const Text('Сохранить повторно')),
        ],
      ),
      drawer: compact ? Drawer(child: SafeArea(child: _library(closeOnSelect: true))) : null,
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _loadError != null
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Не удалось загрузить песни: $_loadError'),
              TextButton(onPressed: _load, child: const Text('Повторить')),
            ]))
          : Row(children: [
              if (!compact) SizedBox(width: 250, child: _library()),
              if (!compact) const VerticalDivider(width: 1),
              Expanded(child: selected == null
                ? Center(child: FilledButton(onPressed: _busy ? null : _create,
                    child: const Text('Создать песню')))
                : IgnorePointer(ignoring: _busy, child: SongEditor(
                    key: ValueKey(selected.id), song: selected, onSongChanged: _saveEdit,
                  ))),
            ]),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  final String title;
  const _RenameDialog({required this.title});
  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.title);
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Переименовать песню'),
    content: TextField(controller: _controller, autofocus: true),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
      FilledButton(onPressed: () => Navigator.pop(context, _controller.text.trim()), child: const Text('Сохранить')),
    ],
  );
}

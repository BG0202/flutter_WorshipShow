import 'package:flutter/material.dart';
import '../models/block.dart';
import '../models/song.dart';
import '../utils/color_picker.dart';
import 'format_dialog.dart';
import 'polaroid_block.dart';
import 'live_preview.dart';

class SongEditor extends StatefulWidget {
  final Song song;
  final Future<void> Function(Song) onSongChanged;
  const SongEditor({super.key, required this.song, required this.onSongChanged});

  @override
  State<SongEditor> createState() => _SongEditorState();
}

class _SongEditorState extends State<SongEditor> {
  late List<Block> _blocks;
  late String _musicalKey;
  int _selected = 0;
  static const _resolutions = {
    '1920×1080': Size(1920, 1080),
    '1280×720': Size(1280, 720),
    '1024×768': Size(1024, 768),
    '600×400': Size(600, 400),
  };
  String _resolution = '1920×1080';

  @override
  void initState() {
    super.initState();
    _blocks = widget.song.blocks.map((block) => block.copy()).toList();
    _musicalKey = widget.song.musicalKey;
    if (_blocks.isNotEmpty && _resolutions.containsKey(_blocks.first.selectedResolutionLabel)) {
      _resolution = _blocks.first.selectedResolutionLabel;
    }
  }

  void _change(VoidCallback mutation) {
    setState(mutation);
    widget.onSongChanged(widget.song.copyWith(musicalKey: _musicalKey, blocks: _blocks));
  }

  void _delete(int index) {
    if (index < 0 || index >= _blocks.length) return;
    _change(() {
      _blocks.removeAt(index);
      _selected = _blocks.isEmpty ? 0 : _selected.clamp(0, _blocks.length - 1).toInt();
    });
  }

  void _add() {
    final size = _resolutions[_resolution]!;
    _change(() {
      _blocks.add(Block(
        title: 'Куплет ' + (_blocks.length + 1).toString(),
        content: '',
        resolutionWidth: size.width,
        resolutionHeight: size.height,
        selectedResolutionLabel: _resolution,
      ));
      _selected = _blocks.length - 1;
    });
  }

  Future<void> _editLyrics() async {
    final block = _blocks[_selected];
    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => _FieldsDialog(
        title: 'Текст и аккорды',
        labels: const ['Название части', 'Текст песни', 'Аккорды (вручную)'],
        values: [block.title, block.content, block.chords],
        lines: const [1, 5, 3],
      ),
    );
    if (!mounted || result == null || !_blocks.contains(block)) return;
    _change(() {
      block.title = result[0].trim().isEmpty ? block.title : result[0].trim();
      block.content = result[1];
      block.chords = result[2];
    });
  }

  Future<void> _editKey() async {
    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => _FieldsDialog(
        title: 'Тональность', labels: const ['Например, C или Am'],
        values: [_musicalKey], lines: const [1],
      ),
    );
    if (!mounted || result == null) return;
    _change(() => _musicalKey = result.single.trim());
  }

  void _format() {
    final block = _blocks[_selected];
    showDialog<void>(
      context: context,
      builder: (_) => FormatDialog(
        block: block, pickColor: pickColor,
        onSave: (_) { if (mounted) _change(() {}); },
      ),
    );
  }

  void _move(int delta) {
    final next = _selected + delta;
    if (next < 0 || next >= _blocks.length) return;
    _change(() {
      final block = _blocks.removeAt(_selected);
      _blocks.insert(next, block);
      _selected = next;
    });
  }

  void _preview() {
    final song = widget.song.copyWith(blocks: _blocks, musicalKey: _musicalKey);
    final selectedId = _blocks.isEmpty ? null : _blocks[_selected].id;
    final occurrence = song.arrangement.indexWhere((id) => id == selectedId);
    Navigator.push(context, MaterialPageRoute<void>(
      builder: (_) => LivePreview(song: song, initialIndex: occurrence < 0 ? 0 : occurrence),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final hasBlocks = _blocks.isNotEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Text(widget.song.title, style: Theme.of(context).textTheme.titleLarge),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          DropdownButton<String>(
            value: _resolution,
            items: _resolutions.keys.map((label) => DropdownMenuItem(value: label, child: Text(label))).toList(),
            onChanged: (label) {
              if (label == null) return;
              final size = _resolutions[label]!;
              _change(() {
                _resolution = label;
                for (final block in _blocks) {
                  block.resize(size.width, size.height, label);
                }
              });
            },
          ),
          OutlinedButton(onPressed: _editKey,
            child: Text(_musicalKey.isEmpty ? 'Тональность' : 'Тональность: $_musicalKey')),
          FilledButton.tonalIcon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Слайд')),
          OutlinedButton(onPressed: hasBlocks ? _editLyrics : null, child: const Text('Текст / аккорды')),
          OutlinedButton(onPressed: hasBlocks ? _format : null, child: const Text('Оформление')),
          IconButton(tooltip: 'Переместить раньше', onPressed: hasBlocks && _selected > 0 ? () => _move(-1) : null, icon: const Icon(Icons.arrow_back)),
          IconButton(tooltip: 'Переместить позже', onPressed: hasBlocks && _selected < _blocks.length - 1 ? () => _move(1) : null, icon: const Icon(Icons.arrow_forward)),
          IconButton(tooltip: 'Удалить слайд', onPressed: hasBlocks ? () => _delete(_selected) : null, icon: const Icon(Icons.delete_outline)),
          FilledButton(onPressed: hasBlocks ? _preview : null, child: const Text('Локальный показ')),
        ]),
      ),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Wrap(spacing: 16, runSpacing: 16, children: [
          for (var index = 0; index < _blocks.length; index++)
            PolaroidBlock(
              index: index, block: _blocks[index], allBlocks: _blocks,
              isSelected: _selected == index,
              onTap: () => setState(() => _selected = index),
              onDelete: _delete,
              onBlockUpdated: (_) => _change(() {}),
            ),
        ]),
      )),
    ]);
  }
}

class _FieldsDialog extends StatefulWidget {
  final String title;
  final List<String> labels, values;
  final List<int> lines;
  const _FieldsDialog({required this.title, required this.labels, required this.values, required this.lines});
  @override
  State<_FieldsDialog> createState() => _FieldsDialogState();
}

class _FieldsDialogState extends State<_FieldsDialog> {
  late final List<TextEditingController> _controllers;
  @override
  void initState() {
    super.initState();
    _controllers = widget.values.map((text) => TextEditingController(text: text)).toList();
  }
  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(width: 440, child: SingleChildScrollView(child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < _controllers.length; i++)
          TextField(controller: _controllers[i], maxLines: widget.lines[i],
            decoration: InputDecoration(labelText: widget.labels[i])),
      ],
    ))),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
      FilledButton(onPressed: () => Navigator.pop(context, _controllers.map((c) => c.text).toList()),
        child: const Text('Сохранить')),
    ],
  );
}

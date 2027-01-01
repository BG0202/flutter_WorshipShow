import 'package:flutter/material.dart';
import '../models/song.dart';
import 'song_slide.dart';

/// Local preview; no network or multi-device synchronization yet.
class LivePreview extends StatefulWidget {
  final Song song;
  final int initialIndex;
  const LivePreview({super.key, required this.song, this.initialIndex = 0});

  @override
  State<LivePreview> createState() => _LivePreviewState();
}

class _LivePreviewState extends State<LivePreview> {
  late int _index;
  bool _musician = false;
  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0,
      widget.song.arrangedBlocks.isEmpty ? 0 : widget.song.arrangedBlocks.length - 1).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final blocks = widget.song.arrangedBlocks;
    if (blocks.isEmpty) {
      return Scaffold(appBar: AppBar(title: Text(widget.song.title)),
          body: const Center(child: Text('Нет слайдов')));
    }
    final block = blocks[_index];
    return Scaffold(
      appBar: AppBar(title: const Text('Локальный показ'), actions: [
        TextButton(onPressed: () => setState(() => _musician = !_musician),
          child: Text(_musician ? 'Режим зала' : 'Режим музыканта')),
      ]),
      body: Column(children: [
        Expanded(child: _musician
          ? ListView(padding: const EdgeInsets.all(24), children: [
              Text(widget.song.title, style: Theme.of(context).textTheme.titleLarge),
              if (widget.song.musicalKey.isNotEmpty)
                Text('Тональность: ' + widget.song.musicalKey),
              const SizedBox(height: 24),
              Text(block.title, style: Theme.of(context).textTheme.titleMedium),
              if (block.chords.isNotEmpty) Text(block.chords, style: const TextStyle(color: Colors.amberAccent, fontSize: 20)),
              Text(block.content, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              if (_index + 1 < blocks.length) ...[
                const SizedBox(height: 32),
                Text('Далее: ' + blocks[_index + 1].title, style: const TextStyle(color: Colors.grey)),
                Text(blocks[_index + 1].content, style: const TextStyle(color: Colors.grey, fontSize: 18)),
              ],
            ])
          : Center(child: SongSlide(block: block))),
        SafeArea(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(tooltip: 'Назад', onPressed: _index > 0 ? () => setState(() => _index--) : null, icon: const Icon(Icons.arrow_back)),
          Text((_index + 1).toString() + ' / ' + blocks.length.toString()),
          IconButton(tooltip: 'Далее', onPressed: _index + 1 < blocks.length ? () => setState(() => _index++) : null, icon: const Icon(Icons.arrow_forward)),
        ])),
      ]),
    );
  }
}

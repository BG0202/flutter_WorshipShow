import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/block.dart';
import '../models/song.dart';
import '../storage/toltip.dart';
import '../utils/on_right_click.dart';
import 'polaroid_block.dart';
import '../utils/resolution_manager.dart';


class SongEditor extends StatefulWidget {
  final Song song;
  final ValueChanged<Song> onSongChanged;


  const SongEditor({
    super.key,
    required this.song,
    required this.onSongChanged,
  });


  @override
  State<SongEditor> createState() => _SongEditorState();
}


class _SongEditorState extends State<SongEditor> {
  final List<Block> _blocks = [];
  int _selectedBlockIndex = 0;
  final ResolutionManager _resolutionManager = ResolutionManager();


  @override
  void initState() {
    super.initState();
    _initializeBlocks();
  }


  void _initializeBlocks() {
    _blocks.addAll([
      Block(
        title: 'Куплет 1',
        content: 'Текст первого блока\nЗдесь несколько строк',
      ),
      Block(
        title: 'Припев',
        content: 'Текст припева\nКороткий и чёткий',
      ),
    ]);
  }


  void _onDeleteBlock(int index) {
    setState(() {
      _blocks.removeAt(index);
      if (_selectedBlockIndex >= _blocks.length) {
        _selectedBlockIndex = _blocks.isEmpty ? 0 : _blocks.length - 1;
      }
    });
  }


  void _addNewBlock() {
    setState(() {
      final nextNum = _blocks.length + 1;
      _blocks.add(Block(
        title: 'Куплет $nextNum',
        content: 'Новый блок без текста',
      ));
      _selectedBlockIndex = _blocks.length - 1;
    });
  }


  // === Обработчики правого клика ===
  void _onRightClick(int index, Offset position) async {
    await onRightClick(
      context: context,
      index: index,
      position: position,
      blocks: _blocks,
      onBlockUpdated: (i) => setState(() {}),
      selectedBlockIndex: _selectedBlockIndex,
      pickColor: (ctx, color) async => color,
      onDelete: (i) => _onDeleteBlock(i),
    );
  }


  void _onRightClickForAddButton(Offset position) {
    // Здесь можно показать меню для кнопки "+"
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(position.dx, position.dy, 0, 0),
      items: [
        const PopupMenuItem(
          child: Text('Добавить новый блок'),
          value: 'add',
        ),
      ],
    ).then((value) {
      if (value == 'add') {
        _addNewBlock();
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Выбор разрешения
            ValueListenableBuilder<Size>(
              valueListenable: _resolutionManager.resolutionNotifier,
              builder: (context, size, child) {
                return DropdownButton<String>(
                  value: _resolutionManager.currentLabel,
                  items: _resolutionManager.availableResolutions.map((label) {
                    return DropdownMenuItem(
                      value: label,
                      child: Text(label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      _resolutionManager.setResolution(value);
                      setState(() {});
                    }
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            // Список полароидов
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  crossAxisAlignment: WrapCrossAlignment.center, // ← центрируем элементы по вертикали друг к другу
                  children: [
                    for (int index = 0; index < _blocks.length; index++)
                      GestureDetector(
                        onSecondaryTapDown: (details) =>
                            _onRightClick(index, details.globalPosition),
                        child: PolaroidBlock(
                          index: index,
                          block: _blocks[index],
                          allBlocks: _blocks,
                          isSelected: index == _selectedBlockIndex,
                          onTap: () => setState(() => _selectedBlockIndex = index),
                          onDelete: (i) => _onDeleteBlock(i),
                          onBlockUpdated: (i) => setState(() {}),
                        ),
                      ),
                    // Кнопка "+"
                    GestureDetector(
                      onSecondaryTapDown: (details) =>
                          _onRightClickForAddButton(details.globalPosition),
                      child: InkWell(
                        onTap: _addNewBlock,
                        borderRadius: BorderRadius.circular(8),
                        child: CursorTooltip(
                          message: 'добавить слайд',
                          child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.purple,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey, width: 1),
                          ),
                          child: const Icon(Icons.add, color: Colors.white, size: 24),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ),
            )
          ],
        ),
      ),
    );
  }
}

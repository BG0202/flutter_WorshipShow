import 'package:flutter/material.dart';
import '../models/block.dart';
import 'draggable_text_field.dart';

enum ToolMode { text, move }

/// Store coordinates in the slide's reference resolution, not viewport pixels.
class FormatDialog extends StatefulWidget {
  final Block block;
  final Function(Block) onSave;
  final Future<Color?> Function(BuildContext, Color) pickColor;
  const FormatDialog({super.key, required this.block, required this.onSave, required this.pickColor});

  @override
  State<FormatDialog> createState() => _FormatDialogState();
}

class _FormatDialogState extends State<FormatDialog> {
  late final List<TextEditingController> _controllers;
  late final List<Offset> _positions;
  final List<TextEditingController> _retired = [];
  late Color _textColor;
  late Color _backgroundColor;
  ToolMode _mode = ToolMode.text;

  double get _scale => 360 / widget.block.resolutionHeight;
  double get _width => widget.block.resolutionWidth * _scale;

  @override
  void initState() {
    super.initState();
    _controllers = widget.block.texts.map((text) => TextEditingController(text: text)).toList();
    _positions = widget.block.textPositions.map((point) => point * _scale).toList();
    _textColor = widget.block.textColor;
    _backgroundColor = widget.block.backgroundColor;
  }

  @override
  void dispose() {
    for (final controller in [..._controllers, ..._retired]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addText() => setState(() {
    _controllers.add(TextEditingController());
    _positions.add(const Offset(24, 24));
    _mode = ToolMode.text;
  });

  Future<void> _color(bool background) async {
    final color = await widget.pickColor(context, background ? _backgroundColor : _textColor);
    if (!mounted || color == null) return;
    setState(() {
      if (background) {
        _backgroundColor = color;
      } else {
        _textColor = color;
      }
    });
  }

  void _save() {
    widget.block
      ..texts = _controllers.map((controller) => controller.text).toList()
      ..textPositions = _positions.map((point) => point / _scale).toList()
      ..textColor = _textColor
      ..backgroundColor = _backgroundColor;
    widget.onSave(widget.block);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 850, maxHeight: 650),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Форматирование слайда'),
          Wrap(spacing: 4, children: [
            IconButton(tooltip: 'Добавить текст', onPressed: _addText, icon: const Icon(Icons.add)),
            IconButton(tooltip: 'Редактировать текст', isSelected: _mode == ToolMode.text,
              onPressed: () => setState(() => _mode = ToolMode.text), icon: const Icon(Icons.text_fields)),
            IconButton(tooltip: 'Перемещение', isSelected: _mode == ToolMode.move,
              onPressed: () => setState(() => _mode = ToolMode.move), icon: const Icon(Icons.open_with)),
            IconButton(tooltip: 'Цвет текста', onPressed: () => _color(false), icon: const Icon(Icons.color_lens)),
            IconButton(tooltip: 'Цвет фона', onPressed: () => _color(true), icon: const Icon(Icons.format_color_fill)),
            IconButton(tooltip: 'Удалить последний дополнительный текст',
              onPressed: _controllers.length > 1 ? () => setState(() {
                _retired.add(_controllers.removeLast());
                _positions.removeLast();
              }) : null, icon: const Icon(Icons.delete_outline)),
          ]),
          Flexible(child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: _width, height: 360,
              child: ColoredBox(color: _backgroundColor,
                child: Stack(clipBehavior: Clip.hardEdge, children: [
                  for (var i = 0; i < _controllers.length; i++)
                    DraggableTextField(
                      key: ObjectKey(_controllers[i]),
                      controller: _controllers[i], position: _positions[i],
                      minWidth: 80, maxWidth: (_width - 16).clamp(80, 1200).toDouble(),
                      textColor: _textColor, moveMode: _mode == ToolMode.move,
                      onUpdatePosition: (offset) => setState(() => _positions[i] = offset),
                      onTapCreateText: () {},
                    ),
                ]),
              ),
            ),
          )),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
            FilledButton(onPressed: _save, child: const Text('Сохранить')),
          ]),
        ]),
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import '../models/block.dart';
import '../storage/toltip.dart';
import 'draggable_text_field.dart';
import '../utils/resolution_manager.dart';

enum ToolMode { none, text, move, textColor, backgroundColor }


class FormatDialog extends StatefulWidget {
  final Block block;
  final Function(Block) onSave;
  final Future<Color?> Function(BuildContext, Color) pickColor;


  const FormatDialog({
    super.key,
    required this.block,
    required this.onSave,
    required this.pickColor,
  });


  @override
  State<FormatDialog> createState() => _FormatDialogState();
}


class _FormatDialogState extends State<FormatDialog> {
  late List<String> _tempTexts;
  late List<Offset> _tempPositions;
  late Color _tempTextColor;
  late Color _tempBackgroundColor;
  late List<TextEditingController> _tempControllers;
  ToolMode _currentMode = ToolMode.none;
  final _resolutionManager = ResolutionManager();


  @override
  void initState() {
    super.initState();
    _initializeTempValues();
  }


  void _initializeTempValues() {
    _tempTexts = List.from(widget.block.texts);
    _tempPositions = List.from(widget.block.textPositions);
    _tempTextColor = widget.block.textColor;
    _tempBackgroundColor = widget.block.backgroundColor;
    _tempControllers = _tempTexts.map((t) => TextEditingController(text: t)).toList();
  }


  @override
  void dispose() {
    for (final controller in _tempControllers) {
      controller.dispose();
    }
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Size>(
      valueListenable: _resolutionManager.resolutionNotifier,
      builder: (context, currentSize, _) {
        const double leftPanelWidth = 65;
        const double rightPadding = 20;
        const double previewHeight = 600.0;
        final previewWidth = previewHeight * _resolutionManager.aspectRatio;


        return Dialog(
          insetPadding: const EdgeInsets.only(
            top: 50, left: 50, right: rightPadding, bottom: 50,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: leftPanelWidth + previewWidth + rightPadding,
              maxWidth: leftPanelWidth + previewWidth + rightPadding,
              minHeight: previewHeight + 100,
            ),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Форматирование слайда',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildToolPanel(context),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildPreview(previewWidth, previewHeight), // фиксированная 600
                          const SizedBox(height: 8),
                          _buildActionButtons(), // ← кнопки только здесь
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  Widget _buildToolPanel(BuildContext context) {
    return SizedBox(
      width: 65,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          CursorTooltip(
            message: 'добавить текст',
              child: IconButton(
                icon: Icon(
                  Icons.text_fields,
                  color: _currentMode == ToolMode.text ? Colors.blue : Colors.grey[350],
                ),
                onPressed: () => setState(() {
                  _currentMode = _currentMode == ToolMode.text ? ToolMode.none : ToolMode.text;
                }
              ),
            )
          ),
          CursorTooltip(
            message: 'перемещение',
            child: IconButton(
              icon: Icon(
                Icons.open_with,
                color: _currentMode == ToolMode.move ? Colors.blue : Colors.grey[350],
              ),
              onPressed: () => setState(() {
                _currentMode = _currentMode == ToolMode.move ? ToolMode.none : ToolMode.move;
              }),
            ),
          ),
          CursorTooltip(
            message: 'цвет текста',
            child: IconButton(
              icon: Icon(
                Icons.color_lens,
                color: _currentMode == ToolMode.textColor ? Colors.blue : Colors.grey[350],
              ),
              onPressed: () async {
                setState(() => _currentMode = ToolMode.textColor);
                final color = await widget.pickColor(context, _tempTextColor);
                if (color != null) setState(() => _tempTextColor = color);
                setState(() => _currentMode = ToolMode.none);
              },
            ),
          ),
          CursorTooltip(
            message: 'цвет фона',
            child: IconButton(
              icon: Icon(
                Icons.format_color_fill,
                color: _currentMode == ToolMode.backgroundColor ? Colors.blue : Colors.grey[350],
              ),
              onPressed: () async {
                setState(() => _currentMode = ToolMode.backgroundColor);
                final color = await widget.pickColor(context, _tempBackgroundColor);
                if (color != null) setState(() => _tempBackgroundColor = color);
                setState(() => _currentMode = ToolMode.none);
              },
            ),
          ),
          const SizedBox(height: 16),
          _buildResolutionSelector(),
        ],
      ),
    );
  }


  Widget _buildResolutionSelector() {
    return CursorTooltip(
    message: 'разрешение',
      child: PopupMenuButton<String>(
        tooltip: '',
        icon: const Icon(Icons.aspect_ratio, size: 28),
        onSelected: (label) => _resolutionManager.setResolution(label),
        itemBuilder: (_) => _resolutionManager.availableResolutions.map((label) {
          return PopupMenuItem<String>(
            value: label,
            child: Row(
              children: [
                if (_resolutionManager.currentLabel == label)
                  const Icon(Icons.check, size: 20)
                else
                  const SizedBox(width: 20),
                const SizedBox(width: 8),
                Text(label, style: const TextStyle(fontSize: 14)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }


  Widget _buildPreview(double width, double height) {
    return SizedBox(
      width: width,
      height: height,
      child: GestureDetector(
        onTapDown: (details) {
          if (_currentMode == ToolMode.text) {
            final newController = TextEditingController(text: '');
            setState(() {
              _tempTexts.add('');
              _tempControllers.add(newController);
              _tempPositions.add(details.localPosition);
            });
          }
        },
        child: Container(
          color: _tempBackgroundColor,
          child: Stack(
            children: [
              for (int i = 0; i < _tempTexts.length; i++)
                DraggableTextField(
                  key: ValueKey(i),
                  controller: _tempControllers[i],
                  position: _tempPositions[i],
                  minWidth: 150,
                  minHeight: 36,
                  maxWidth: width - 20,
                  textColor: _tempTextColor,
                  moveMode: _currentMode == ToolMode.move,
                  onUpdatePosition: (newOffset) => setState(() => _tempPositions[i] = newOffset),
                  onTapCreateText: () {},
                ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min, // ← ширина по кнопкам
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _saveChanges,
          child: const Text('Сохранить'),
        ),
      ],
    );
  }


  void _saveChanges() {
    for (int i = 0; i < _tempControllers.length; i++) {
      _tempTexts[i] = _tempControllers[i].text;
    }


    widget.block
      ..texts = _tempTexts
      ..textPositions = _tempPositions
      ..textColor = _tempTextColor
      ..backgroundColor = _tempBackgroundColor;


    widget.onSave(widget.block);
    Navigator.pop(context);
  }
}
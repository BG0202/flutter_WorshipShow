import 'package:flutter/material.dart';
import '../models/block.dart';
import '../widgets/format_dialog.dart';


Future<void> onRightClick({
  required BuildContext context,
  required int index,
  required Offset position,
  required List<Block> blocks,
  required Function(int) onBlockUpdated,
  required int selectedBlockIndex,
  required Future<Color?> Function(BuildContext, Color) pickColor,
  required Function(int) onDelete,
}) async {
  final block = blocks[index];


  final overlay = Overlay.of(context)!.context.findRenderObject() as RenderBox;
  final offset = overlay.globalToLocal(position);


  final selected = await showMenu<String>(
    context: context,
    position: RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
    items: const [

      PopupMenuItem(
        value: 'format',
        child: Text('Форматировать слайд'),
      ),
      PopupMenuItem(
        value: 'rename',
        child: Text('Переименовать'),
      ),
      PopupMenuItem(
        value: 'delete',
        child: Text('Удалить'),
      ),
    ],
  );


  if (selected == 'rename') {
    await _showRenameDialog(context, block);
    onBlockUpdated(index); // перерисуем после переименования
  } else if (selected == 'format') {
    await showDialog(
      context: context,
      builder: (_) => FormatDialog(
        block: block,
        pickColor: pickColor,
        onSave: (updatedBlock) {
          onBlockUpdated(index);
        },
      ),
    );
  } else if (selected == 'delete') {
    onDelete(index);
  }
}

Future<void> _showRenameDialog(BuildContext context, Block block) async {
  final controller = TextEditingController(text: block.title);


  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Переименовать слайд'),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: 'Введите новое название',
        ),
        autofocus: true,
        onSubmitted: (value) =>
            Navigator.of(ctx).pop(value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: () =>
              Navigator.of(ctx).pop(controller.text.trim()),
          child: const Text('Сохранить'),
        ),
      ],
    ),
  );


  if (result != null && result.isNotEmpty) {
    block.title = result;
  }
}


import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';


Future<Color?> pickColor(BuildContext context, Color current) async {
  Color temp = current;
  return showDialog<Color>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Выберите цвет'),
      content: SingleChildScrollView(
        child: ColorPicker(
          pickerColor: current,
          onColorChanged: (color) => temp = color,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('Отмена')),
        ElevatedButton(onPressed: () => Navigator.pop(context, temp), child: const Text('Выбрать')),
      ],
    ),
  );
}

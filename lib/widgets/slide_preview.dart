import 'package:flutter/material.dart';
import '../models/block.dart';
import '../models/block.dart'; // Импортируем твой класс Block


class SlidePreview extends StatefulWidget {
  final Block block;
  final bool addingText;
  final ValueChanged<Block> onChanged;


  const SlidePreview({
    Key? key,
    required this.block,
    required this.addingText,
    required this.onChanged,
  }) : super(key: key);


  @override
  State<SlidePreview> createState() => _SlidePreviewState();
}


class _SlidePreviewState extends State<SlidePreview> {
  // Список доступных разрешений
  final List<Size> resolutions = [
    const Size(1280, 720), // 16:9 HD
    const Size(1920, 1080), // Full HD
    const Size(1024, 768), // 4:3
  ];


  int selectedResolutionIndex = 0;


  @override
  Widget build(BuildContext context) {
    final resolution = resolutions[selectedResolutionIndex];


    return Column(
      children: [
        // Выбор разрешения
        DropdownButton<int>(
          value: selectedResolutionIndex,
          items: List.generate(resolutions.length, (index) {
            final res = resolutions[index];
            return DropdownMenuItem(
              value: index,
              child: Text('${res.width.toInt()}×${res.height.toInt()}'),
            );
          }),
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedResolutionIndex = value);
            }
          },
        ),


        const SizedBox(height: 10),


        // Превью фиксированного размера
        Container(
          width: 400, // фиксированный размер превью
          height: 225,
          color: Colors.grey[300],
          child: FittedBox(
            fit: BoxFit.contain,
            child: Container(
              width: resolution.width,
              height: resolution.height,
              color: widget.block.backgroundColor,
              child: Stack(
                children: [
                  // Все тексты на слайде
                  for (int i = 0; i < widget.block.texts.length; i++)
                    Positioned(
                      left: widget.block.textPositions[i].dx,
                      top: widget.block.textPositions[i].dy,
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            final dx = widget.block.textPositions[i].dx + details.delta.dx;
                            final dy = widget.block.textPositions[i].dy + details.delta.dy;


                            // Примагничивание к центру
                            final double snapDistance = 10;
                            double newX = dx;
                            double newY = dy;


                            final centerX = resolution.width / 2;
                            final centerY = resolution.height / 2;


                            // Проверка по X
                            if ((dx + _textWidth(widget.block.texts[i]) / 2 - centerX).abs() < snapDistance) {
                              newX = centerX - _textWidth(widget.block.texts[i]) / 2;
                            }


                            // Проверка по Y
                            if ((dy + 10 - centerY).abs() < snapDistance) { // 10 — примерная высота строки
                              newY = centerY - 10;
                            }


                            widget.block.textPositions[i] = Offset(newX, newY);
                            widget.onChanged(widget.block);
                          });
                        },
                        child: Text(
                          widget.block.texts[i],
                          style: TextStyle(
                            color: widget.block.textColor,
                            fontSize: 32,
                          ),
                        ),
                      ),
                    ),


                  // Добавление нового текста
                  if (widget.addingText)
                    Positioned.fill(
                      child: GestureDetector(
                        onTapDown: (details) {
                          final tapPosition = details.localPosition;
                          setState(() {
                            widget.block.texts.add("Новый текст");
                            widget.block.textPositions.add(tapPosition);
                            widget.onChanged(widget.block);
                          });
                        },
                        child: Container(
                          color: Colors.transparent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }


  double _textWidth(String text) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: const TextStyle(fontSize: 32)),
      textDirection: TextDirection.ltr,
    )..layout();
    return tp.width;
  }
}

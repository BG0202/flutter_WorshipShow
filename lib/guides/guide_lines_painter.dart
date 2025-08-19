import 'package:flutter/material.dart';


class GuideLinesPainter extends CustomPainter {
  final Size size;
  final Offset movingTextPosition;
  final bool showGuides;


  GuideLinesPainter({
    required this.size,
    required this.movingTextPosition,
    this.showGuides = true,
  });


  @override
  void paint(Canvas canvas, Size s) {
    if (!showGuides) return;


    final paint = Paint()
      ..color = Colors.red.withOpacity(0.5)
      ..strokeWidth = 1;


    // Вертикальная центральная линия
    final centerX = size.width / 2;
    canvas.drawLine(
        Offset(centerX, 0), Offset(centerX, size.height), paint);


    // Горизонтальная центральная линия
    final centerY = size.height / 2;
    canvas.drawLine(
        Offset(0, centerY), Offset(size.width, centerY), paint);
  }


  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

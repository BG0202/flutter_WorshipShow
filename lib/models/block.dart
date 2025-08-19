import 'package:flutter/material.dart';


class Block {
  String title;
  String content;
  TextAlign textAlign;
  List<String> texts;
  List<Offset> textPositions;
  Color textColor;
  Color backgroundColor;
  double resolutionWidth;
  double resolutionHeight;
  String selectedResolutionLabel;


  double displayWidth;
  double displayHeight;


  Block({
    required this.title,
    required this.content,
    this.textAlign = TextAlign.left,
    List<String>? texts,
    List<Offset>? textPositions,
    this.textColor = Colors.black,
    this.backgroundColor = Colors.white,
    this.resolutionWidth = 600,
    this.resolutionHeight = 400,
    this.selectedResolutionLabel = '600×400',
  })  : texts = texts ?? [],
        textPositions = textPositions ?? [],
  // вот тут инициализируем displayWidth/Height
        displayWidth = resolutionWidth,
        displayHeight = resolutionHeight;
}

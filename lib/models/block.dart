import 'dart:math';
import 'package:flutter/material.dart';

/// The first text element contains the canonical lyrics; subsequent
/// elements are presentation decorations.
class Block {
  final String id;
  static final _random = Random.secure();
  static bool validId(String value) => RegExp(r'^[a-zA-Z0-9_-]{1,100}  String title;
  TextAlign textAlign;
  List<String> texts;
  List<Offset> textPositions;
  String chords;
  Color textColor;
  Color backgroundColor;
  double resolutionWidth;
  double resolutionHeight;
  String selectedResolutionLabel;
  double displayWidth;
  double displayHeight;

  Block({
    String? id,
    required this.title,
    required String content,
    this.textAlign = TextAlign.left,
    List<String>? texts,
    List<Offset>? textPositions,
    this.chords = '',
    this.textColor = Colors.black,
    this.backgroundColor = Colors.white,
    this.resolutionWidth = 1920,
    this.resolutionHeight = 1080,
    this.selectedResolutionLabel = '1920×1080',
  }) : id = id != null && validId(id) ? id : newId(),
       texts = texts == null || texts.isEmpty ? [content] : List.of(texts),
       textPositions = List.of(textPositions ?? const []),
       displayWidth = resolutionWidth,
       displayHeight = resolutionHeight {
    if (!resolutionWidth.isFinite || resolutionWidth <= 0 ||
        !resolutionHeight.isFinite || resolutionHeight <= 0) {
      throw const FormatException('Invalid slide resolution');
    }
    while (this.textPositions.length < this.texts.length) {
      this.textPositions.add(const Offset(64, 64));
    }
    if (this.textPositions.length > this.texts.length) {
      this.textPositions = this.textPositions.take(this.texts.length).toList();
    }
  }

  String get content => texts.isEmpty ? '' : texts.first;
  set content(String value) {
    if (texts.isEmpty) {
      texts.add(value);
      textPositions.add(const Offset(64, 64));
    } else {
      texts[0] = value;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'chords': chords,
    'textAlign': textAlign.name,
    'texts': List<String>.of(texts),
    'textPositions': textPositions.map((point) => {'x': point.dx, 'y': point.dy}).toList(),
    'textColor': textColor.toARGB32(),
    'backgroundColor': backgroundColor.toARGB32(),
    'resolutionWidth': resolutionWidth,
    'resolutionHeight': resolutionHeight,
    'selectedResolutionLabel': selectedResolutionLabel,
  };

  factory Block.fromJson(Map<String, dynamic> json, {String? legacyId}) => Block(
    id: json['id'] is String && validId(json['id'] as String) ? json['id'] as String : legacyId,
    title: json['title'] as String? ?? '',
    content: json['content'] as String? ?? '',
    chords: json['chords'] as String? ?? '',
    textAlign: TextAlign.values.firstWhere(
      (value) => value.name == json['textAlign'],
      orElse: () => TextAlign.left,
    ),
    texts: List<String>.from(json['texts'] as List? ?? const []),
    textPositions: (json['textPositions'] as List? ?? const []).map((value) {
      final map = value as Map;
      return Offset((map['x'] as num).toDouble(), (map['y'] as num).toDouble());
    }).toList(),
    textColor: Color(json['textColor'] as int? ?? 0xff000000),
    backgroundColor: Color(json['backgroundColor'] as int? ?? 0xffffffff),
    resolutionWidth: (json['resolutionWidth'] as num? ?? 1920).toDouble(),
    resolutionHeight: (json['resolutionHeight'] as num? ?? 1080).toDouble(),
    selectedResolutionLabel: json['selectedResolutionLabel'] as String? ?? '1920×1080',
  );

  Block copy() => Block.fromJson(toJson());

  void resize(double width, double height, String label) {
    textPositions = textPositions.map((point) => Offset(
      point.dx * width / resolutionWidth,
      point.dy * height / resolutionHeight,
    )).toList();
    resolutionWidth = displayWidth = width;
    resolutionHeight = displayHeight = height;
    selectedResolutionLabel = label;
  }
}
).hasMatch(value);
  static String newId() => List.generate(16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  String title;
  TextAlign textAlign;
  List<String> texts;
  List<Offset> textPositions;
  String chords;
  Color textColor;
  Color backgroundColor;
  double resolutionWidth;
  double resolutionHeight;
  String selectedResolutionLabel;
  double displayWidth;
  double displayHeight;

  Block({
    required this.title,
    required String content,
    this.textAlign = TextAlign.left,
    List<String>? texts,
    List<Offset>? textPositions,
    this.chords = '',
    this.textColor = Colors.black,
    this.backgroundColor = Colors.white,
    this.resolutionWidth = 1920,
    this.resolutionHeight = 1080,
    this.selectedResolutionLabel = '1920×1080',
  }) : texts = texts == null || texts.isEmpty ? [content] : List.of(texts),
       textPositions = List.of(textPositions ?? const []),
       displayWidth = resolutionWidth,
       displayHeight = resolutionHeight {
    if (!resolutionWidth.isFinite || resolutionWidth <= 0 ||
        !resolutionHeight.isFinite || resolutionHeight <= 0) {
      throw const FormatException('Invalid slide resolution');
    }
    while (this.textPositions.length < this.texts.length) {
      this.textPositions.add(const Offset(64, 64));
    }
    if (this.textPositions.length > this.texts.length) {
      this.textPositions = this.textPositions.take(this.texts.length).toList();
    }
  }

  String get content => texts.isEmpty ? '' : texts.first;
  set content(String value) {
    if (texts.isEmpty) {
      texts.add(value);
      textPositions.add(const Offset(64, 64));
    } else {
      texts[0] = value;
    }
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'content': content,
    'chords': chords,
    'textAlign': textAlign.name,
    'texts': List<String>.of(texts),
    'textPositions': textPositions.map((point) => {'x': point.dx, 'y': point.dy}).toList(),
    'textColor': textColor.toARGB32(),
    'backgroundColor': backgroundColor.toARGB32(),
    'resolutionWidth': resolutionWidth,
    'resolutionHeight': resolutionHeight,
    'selectedResolutionLabel': selectedResolutionLabel,
  };

  factory Block.fromJson(Map<String, dynamic> json) => Block(
    title: json['title'] as String? ?? '',
    content: json['content'] as String? ?? '',
    chords: json['chords'] as String? ?? '',
    textAlign: TextAlign.values.firstWhere(
      (value) => value.name == json['textAlign'],
      orElse: () => TextAlign.left,
    ),
    texts: List<String>.from(json['texts'] as List? ?? const []),
    textPositions: (json['textPositions'] as List? ?? const []).map((value) {
      final map = value as Map;
      return Offset((map['x'] as num).toDouble(), (map['y'] as num).toDouble());
    }).toList(),
    textColor: Color(json['textColor'] as int? ?? 0xff000000),
    backgroundColor: Color(json['backgroundColor'] as int? ?? 0xffffffff),
    resolutionWidth: (json['resolutionWidth'] as num? ?? 1920).toDouble(),
    resolutionHeight: (json['resolutionHeight'] as num? ?? 1080).toDouble(),
    selectedResolutionLabel: json['selectedResolutionLabel'] as String? ?? '1920×1080',
  );

  Block copy() => Block.fromJson(toJson());

  void resize(double width, double height, String label) {
    textPositions = textPositions.map((point) => Offset(
      point.dx * width / resolutionWidth,
      point.dy * height / resolutionHeight,
    )).toList();
    resolutionWidth = displayWidth = width;
    resolutionHeight = displayHeight = height;
    selectedResolutionLabel = label;
  }
}

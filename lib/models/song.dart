import 'dart:math';
import 'block.dart';

class Song {
  final String id;
  final String title;
  final String musicalKey;
  final List<Block> blocks;
  static final _random = Random.secure();

  static bool validId(String value) =>
      RegExp(r'^[a-zA-Z0-9_-]{1,100}$').hasMatch(value);

  static String newId() => List.generate(
        16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();

  Song({
    String? id,
    required this.title,
    this.musicalKey = '',
    List<String>? slides,
    List<Block>? blocks,
  }) : id = id != null && validId(id) ? id : newId(),
       blocks = List<Block>.unmodifiable(
         blocks?.map((block) => block.copy()) ??
         (slides ?? const <String>[]).map(
           (text) => Block(title: text, content: text),
         ),
       );

  List<String> get slides => blocks.map((block) => block.content).toList();

  Map<String, dynamic> toJson() => {
    'schemaVersion': 2,
    'id': id,
    'title': title,
    'musicalKey': musicalKey,
    'blocks': blocks.map((block) => block.toJson()).toList(),
  };

  factory Song.fromJson(Map<String, dynamic> json, {String? legacyId}) {
    final rawId = json['id'];
    final rawBlocks = json['blocks'];
    if (json['title'] is! String || (rawBlocks != null && rawBlocks is! List)) {
      throw const FormatException('Invalid song');
    }
    return Song(
      id: rawId is String && validId(rawId) ? rawId : legacyId,
      title: json['title'] as String,
      musicalKey: json['musicalKey'] as String? ?? '',
      blocks: rawBlocks is List
          ? rawBlocks.map((value) =>
              Block.fromJson(Map<String, dynamic>.from(value as Map))).toList()
          : null,
      slides: rawBlocks == null
          ? List<String>.from(json['slides'] as List? ?? const [])
          : null,
    );
  }

  Song copyWith({
    String? title, String? musicalKey, List<String>? slides, List<Block>? blocks,
  }) => Song(
    id: id,
    title: title ?? this.title,
    musicalKey: musicalKey ?? this.musicalKey,
    blocks: blocks ?? (slides == null ? this.blocks : null),
    slides: slides,
  );
}

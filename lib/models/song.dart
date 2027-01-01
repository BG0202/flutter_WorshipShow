import 'dart:math';
import 'block.dart';

/// Canonical slides and the order in which they are presented are distinct.
/// A repeated reference does not create another copy of the lyrics.
class Song {
  final String id;
  final String title;
  final String musicalKey;
  final List<Block> blocks;
  final List<String>? _customArrangement;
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
    List<String>? arrangement,
  }) : id = id != null && validId(id) ? id : newId(),
       blocks = List<Block>.unmodifiable(
         blocks?.map((block) => block.copy()) ??
         (slides ?? const <String>[]).map(
           (text) => Block(title: text, content: text),
         ),
       ),
       _customArrangement = arrangement == null
           ? null : List<String>.unmodifiable(arrangement) {
    final ids = this.blocks.map((block) => block.id).toSet();
    if (ids.length != this.blocks.length) {
      throw const FormatException('Duplicate slide ID');
    }
    if (_customArrangement != null &&
        _customArrangement.any((id) => !ids.contains(id))) {
      throw const FormatException('Arrangement references an unknown slide');
    }
  }

  List<String> get slides => blocks.map((block) => block.content).toList();
  bool get hasCustomArrangement => _customArrangement != null;
  List<String> get arrangement => _customArrangement ??
      List<String>.unmodifiable(blocks.map((block) => block.id));

  List<Block> get arrangedBlocks {
    final lookup = {for (final block in blocks) block.id: block};
    return List<Block>.unmodifiable(arrangement.map((id) => lookup[id]!));
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': 3,
    'id': id,
    'title': title,
    'musicalKey': musicalKey,
    'blocks': blocks.map((block) => block.toJson()).toList(),
    if (_customArrangement != null) 'arrangement': _customArrangement,
  };

  factory Song.fromJson(Map<String, dynamic> json, {String? legacyId}) {
    final rawId = json['id'];
    final rawBlocks = json['blocks'];
    final rawArrangement = json['arrangement'];
    if (json['title'] is! String || (rawBlocks != null && rawBlocks is! List) ||
        (rawArrangement != null && rawArrangement is! List)) {
      throw const FormatException('Invalid song');
    }
    final id = rawId is String && validId(rawId) ? rawId : legacyId;
    // Legacy IDs are deterministic within a song until the first save.
    final legacyBlocks = rawBlocks is List
        ? [
            for (var i = 0; i < rawBlocks.length; i++)
              Block.fromJson(Map<String, dynamic>.from(rawBlocks[i] as Map),
                  legacyId: 'legacy_slide_$i'),
          ]
        : [
            for (final (i, text) in
                List<String>.from(json['slides'] as List? ?? const []).indexed)
              Block(id: 'legacy_slide_$i', title: text, content: text),
          ];
    return Song(
      id: id,
      title: json['title'] as String,
      musicalKey: json['musicalKey'] as String? ?? '',
      blocks: legacyBlocks,
      arrangement: rawArrangement == null ? null : List<String>.from(rawArrangement),
    );
  }

  Song copyWith({
    String? title, String? musicalKey, List<String>? slides, List<Block>? blocks,
    List<String>? arrangement, bool resetArrangement = false,
  }) {
    final nextBlocks = blocks ?? (slides == null ? this.blocks : null);
    List<String>? nextArrangement;
    if (!resetArrangement) {
      if (arrangement != null) {
        nextArrangement = arrangement;
      } else if (_customArrangement != null && nextBlocks != null) {
        final nextIds = nextBlocks.map((block) => block.id).toSet();
        final previousIds = this.blocks.map((block) => block.id).toSet();
        nextArrangement = [
          ..._customArrangement.where(nextIds.contains),
          for (final block in nextBlocks)
            if (!previousIds.contains(block.id)) block.id,
        ];
      }
    }
    return Song(
      id: id,
      title: title ?? this.title,
      musicalKey: musicalKey ?? this.musicalKey,
      blocks: nextBlocks,
      slides: slides,
      arrangement: nextArrangement,
    );
  }
}

import 'dart:math';
import 'block.dart';
import 'song_section.dart';

/// Canonical content is stored once. The performance order references IDs.
class Song {
  final String id;
  final String title;
  final String musicalKey;
  final List<Block> blocks;
  final List<SongSection>? _sections;
  final List<String>? _customArrangement;
  final List<String>? _sectionOrder;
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
    List<SongSection>? sections,
    List<String>? sectionOrder,
  }) : id = id != null && validId(id) ? id : newId(),
       blocks = List<Block>.unmodifiable(
         blocks?.map((block) => block.copy()) ??
         (slides ?? const <String>[]).map(
           (text) => Block(title: text, content: text),
         ),
       ),
       _sections = sections == null ? null : List.unmodifiable(sections),
       _customArrangement = arrangement == null ? null : List.unmodifiable(arrangement),
       _sectionOrder = sectionOrder == null ? null : List.unmodifiable(sectionOrder) {
    final ids = this.blocks.map((block) => block.id).toSet();
    if (ids.length != this.blocks.length) {
      throw const FormatException('Duplicate slide ID');
    }
    final sectionIds = this.sections.map((s) => s.id).toSet();
    final members = this.sections.expand((s) => s.slideIds).toList();
    if (sectionIds.length != this.sections.length ||
        members.length != ids.length || members.toSet().length != ids.length ||
        members.any((id) => !ids.contains(id))) {
      throw const FormatException('Sections must partition all canonical slides');
    }
    if (_customArrangement != null && _customArrangement.any((id) => !ids.contains(id))) {
      throw const FormatException('Arrangement references an unknown slide');
    }
    if (_sectionOrder != null && (_customArrangement != null ||
        _sectionOrder.any((id) => !sectionIds.contains(id)))) {
      throw const FormatException('Invalid section arrangement');
    }
  }

  List<String> get slides => blocks.map((block) => block.content).toList();

  /// Older songs default to one named section per slide, with no guessed grouping.
  List<SongSection> get sections => _sections ?? List.unmodifiable(
    blocks.map((block) => SongSection(id: block.id, title: block.title, slideIds: [block.id])),
  );

  bool get hasCustomArrangement => _customArrangement != null || _sectionOrder != null;
  List<String>? get sectionOrder => _sectionOrder;

  List<String> get arrangement {
    if (_sectionOrder != null) {
      final lookup = {for (final section in sections) section.id: section};
      return List.unmodifiable(_sectionOrder.expand((id) => lookup[id]!.slideIds));
    }
    return _customArrangement ?? List.unmodifiable(
      _sections == null
        ? blocks.map((block) => block.id)
        : sections.expand((section) => section.slideIds),
    );
  }

  List<Block> get arrangedBlocks {
    final lookup = {for (final block in blocks) block.id: block};
    return List.unmodifiable(arrangement.map((id) => lookup[id]!));
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': 4,
    'id': id,
    'title': title,
    'musicalKey': musicalKey,
    'blocks': blocks.map((block) => block.toJson()).toList(),
    if (_sections != null) 'sections': _sections.map((s) => s.toJson()).toList(),
    if (_sectionOrder != null) 'sectionOrder': _sectionOrder,
    if (_customArrangement != null) 'arrangement': _customArrangement,
  };

  factory Song.fromJson(Map<String, dynamic> json, {String? legacyId}) {
    final rawId = json['id'];
    final rawBlocks = json['blocks'];
    if (json['title'] is! String || (rawBlocks != null && rawBlocks is! List)) {
      throw const FormatException('Invalid song');
    }
    final legacyBlocks = rawBlocks is List
        ? [
            for (var i = 0; i < rawBlocks.length; i++)
              Block.fromJson(Map<String, dynamic>.from(rawBlocks[i] as Map),
                  legacyId: 'legacy_slide_$i'),
          ]
        : [
            for (final (i, text) in List<String>.from(json['slides'] as List? ?? const []).indexed)
              Block(id: 'legacy_slide_$i', title: text, content: text),
          ];
    return Song(
      id: rawId is String && validId(rawId) ? rawId : legacyId,
      title: json['title'] as String,
      musicalKey: json['musicalKey'] as String? ?? '',
      blocks: legacyBlocks,
      sections: (json['sections'] as List?)?.map((s) =>
        SongSection.fromJson(Map<String, dynamic>.from(s as Map))).toList(),
      sectionOrder: (json['sectionOrder'] as List?)?.cast<String>(),
      arrangement: (json['arrangement'] as List?)?.cast<String>(),
    );
  }

  /// Replace grouping and explicitly specify the complete order of section
  /// occurrences. A repeated ID repeats all slides without copying lyrics.
  Song withSectionArrangement(List<SongSection> sections, List<String> order) => Song(
    id: id, title: title, musicalKey: musicalKey, blocks: blocks,
    sections: sections, sectionOrder: order,
  );

  Song copyWith({
    String? title, String? musicalKey, List<String>? slides, List<Block>? blocks,
    List<String>? arrangement, bool resetArrangement = false,
  }) {
    final nextBlocks = blocks ?? (slides == null ? this.blocks : null);
    List<SongSection>? nextSections;
    List<String>? nextOrder;
    List<String>? nextArrangement;
    if (nextBlocks != null) {
      final nextIds = nextBlocks.map((b) => b.id).toSet();
      final previousIds = this.blocks.map((b) => b.id).toSet();
      if (_sections != null) {
        nextSections = [];
        for (final section in _sections) {
          final members = nextBlocks.where((b) => section.slideIds.contains(b.id)).map((b) => b.id).toList();
          if (members.isNotEmpty) {
            nextSections.add(SongSection(id: section.id, title: section.title, slideIds: members));
          }
        }
        final grouped = nextSections.expand((s) => s.slideIds).toSet();
        final used = nextSections.map((s) => s.id).toSet();
        for (final block in nextBlocks.where((b) => !grouped.contains(b.id))) {
          var sectionId = block.id;
          while (used.contains(sectionId)) { sectionId = newId(); }
          used.add(sectionId);
          nextSections.add(SongSection(id: sectionId, title: block.title, slideIds: [block.id]));
        }
      }
      if (!resetArrangement && arrangement == null) {
        if (_sectionOrder != null) {
          final available = (nextSections ?? nextBlocks.map((b) =>
            SongSection(id: b.id, title: b.title, slideIds: [b.id])).toList()).map((s) => s.id).toSet();
          final previousSections = sections.map((s) => s.id).toSet();
          nextOrder = [
            ..._sectionOrder.where(available.contains),
            ...available.where((id) => !previousSections.contains(id)),
          ];
        } else if (_customArrangement != null) {
          nextArrangement = [
            ..._customArrangement.where(nextIds.contains),
            for (final block in nextBlocks)
              if (!previousIds.contains(block.id)) block.id,
          ];
        }
      }
    }
    if (!resetArrangement && arrangement != null) nextArrangement = arrangement;
    return Song(
      id: id, title: title ?? this.title, musicalKey: musicalKey ?? this.musicalKey,
      blocks: nextBlocks, slides: slides,
      sections: nextSections, sectionOrder: nextOrder, arrangement: nextArrangement,
    );
  }
}

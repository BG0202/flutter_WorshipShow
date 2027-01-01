/// A named song part containing one or more canonical slides.
/// A section can appear multiple times in the performance arrangement.
class SongSection {
  final String id;
  final String title;
  final List<String> slideIds;

  SongSection({required this.id, required this.title, required Iterable<String> slideIds})
      : slideIds = List.unmodifiable(slideIds) {
    if (id.isEmpty || this.slideIds.isEmpty ||
        this.slideIds.toSet().length != this.slideIds.length) {
      throw const FormatException('Invalid song section');
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'slideIds': slideIds,
  };

  factory SongSection.fromJson(Map<String, dynamic> json) => SongSection(
    id: json['id'] as String,
    title: json['title'] as String,
    slideIds: List<String>.from(json['slideIds'] as List),
  );
}

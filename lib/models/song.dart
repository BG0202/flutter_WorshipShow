class Song {
  final String title;
  final List<String> slides;


  Song({required this.title, required this.slides});


  Map<String, dynamic> toJson() => {
    'title': title,
    'slides': slides,
  };


  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      title: json['title'],
      slides: List<String>.from(json['slides']),
    );
  }


  // Клонирование с изменением названия
  Song copyWith({String? title, List<String>? slides}) {
    return Song(
      title: title ?? this.title,
      slides: slides ?? this.slides,
    );
  }
}
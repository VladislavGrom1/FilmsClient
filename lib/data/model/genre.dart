class Genre {
  final String? genre;

  const Genre({this.genre});

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(genre: json['genre'] as String?);
  }

  static List<Genre> listFromJson(Object? value) {
    if (value is! List) return const [];
    return value.whereType<Map<String, dynamic>>().map(Genre.fromJson).toList();
  }
}

import 'package:films_web_app/data/model/country.dart';
import 'package:films_web_app/data/model/genre.dart';

/// Элемент ответа `GET /search/{keyword}` (урезанный `FilmSearchResponse`).
class FilmSearchItem {
  final int filmId;
  final String? nameRu;
  final String? nameEn;
  final String? type;
  final String? year;
  final String? description;
  final String? filmLength;
  final List<Country> countries;
  final List<Genre> genres;
  final String? rating;
  final int? ratingVoteCount;
  final String? posterUrl;
  final String? posterUrlPreview;

  const FilmSearchItem({
    required this.filmId,
    this.nameRu,
    this.nameEn,
    this.type,
    this.year,
    this.description,
    this.filmLength,
    this.countries = const [],
    this.genres = const [],
    this.rating,
    this.ratingVoteCount,
    this.posterUrl,
    this.posterUrlPreview,
  });

  factory FilmSearchItem.fromJson(Map<String, dynamic> json) {
    return FilmSearchItem(
      filmId: (json['filmId'] as num).toInt(),
      nameRu: json['nameRu'] as String?,
      nameEn: json['nameEn'] as String?,
      type: json['type'] as String?,
      year: json['year'] as String?,
      description: json['description'] as String?,
      filmLength: json['filmLength'] as String?,
      countries: Country.listFromJson(json['countries']),
      genres: Genre.listFromJson(json['genres']),
      rating: json['rating'] as String?,
      ratingVoteCount: (json['ratingVoteCount'] as num?)?.toInt(),
      posterUrl: json['posterUrl'] as String?,
      posterUrlPreview: json['posterUrlPreview'] as String?,
    );
  }

  String get displayName => nameRu ?? nameEn ?? 'Без названия';

  String get poster => posterUrlPreview ?? posterUrl ?? '';

  String get genresText =>
      genres.map((item) => item.genre).whereType<String>().join(', ');

  String get typeLabel => switch (type) {
    'FILM' => 'Фильм',
    'TV_SERIES' => 'Сериал',
    'MINI_SERIES' => 'Мини-сериал',
    'TV_SHOW' => 'ТВ-шоу',
    'VIDEO' => 'Видео',
    _ => '',
  };

  /// «1999 • Фильм» — строка под названием в результатах поиска.
  String get subtitle => [
    year,
    typeLabel,
  ].whereType<String>().where((part) => part.isNotEmpty).join(' • ');
}

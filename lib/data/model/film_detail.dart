import 'package:films_web_app/data/model/country.dart';
import 'package:films_web_app/data/model/genre.dart';

/// Ответ `GET /films/{film_id}` (урезанный `Film` из kinopoisk_swagger.json).
class FilmDetail {
  final int kinopoiskId;
  final String? nameRu;
  final String? nameEn;
  final String? nameOriginal;
  final String? type;
  final int? year;
  final int? filmLength;
  final String? slogan;
  final String? description;
  final String? shortDescription;
  final double? ratingKinopoisk;
  final int? ratingKinopoiskVoteCount;
  final double? ratingImdb;
  final String? ratingAgeLimits;
  final String? posterUrl;
  final String? posterUrlPreview;
  final String? webUrl;
  final List<Country> countries;
  final List<Genre> genres;

  const FilmDetail({
    required this.kinopoiskId,
    this.nameRu,
    this.nameEn,
    this.nameOriginal,
    this.type,
    this.year,
    this.filmLength,
    this.slogan,
    this.description,
    this.shortDescription,
    this.ratingKinopoisk,
    this.ratingKinopoiskVoteCount,
    this.ratingImdb,
    this.ratingAgeLimits,
    this.posterUrl,
    this.posterUrlPreview,
    this.webUrl,
    this.countries = const [],
    this.genres = const [],
  });

  factory FilmDetail.fromJson(Map<String, dynamic> json) {
    return FilmDetail(
      kinopoiskId: (json['kinopoiskId'] as num).toInt(),
      nameRu: json['nameRu'] as String?,
      nameEn: json['nameEn'] as String?,
      nameOriginal: json['nameOriginal'] as String?,
      type: json['type'] as String?,
      year: (json['year'] as num?)?.toInt(),
      filmLength: (json['filmLength'] as num?)?.toInt(),
      slogan: json['slogan'] as String?,
      description: json['description'] as String?,
      shortDescription: json['shortDescription'] as String?,
      ratingKinopoisk: (json['ratingKinopoisk'] as num?)?.toDouble(),
      ratingKinopoiskVoteCount: (json['ratingKinopoiskVoteCount'] as num?)
          ?.toInt(),
      ratingImdb: (json['ratingImdb'] as num?)?.toDouble(),
      ratingAgeLimits: json['ratingAgeLimits'] as String?,
      posterUrl: json['posterUrl'] as String?,
      posterUrlPreview: json['posterUrlPreview'] as String?,
      webUrl: json['webUrl'] as String?,
      countries: Country.listFromJson(json['countries']),
      genres: Genre.listFromJson(json['genres']),
    );
  }

  String get displayName => nameRu ?? nameEn ?? nameOriginal ?? 'Без названия';

  String? get originalName {
    final candidate = nameOriginal ?? nameEn;
    if (candidate == null || candidate.isEmpty || candidate == displayName) {
      return null;
    }
    return candidate;
  }

  String get typeLabel => switch (type) {
    'FILM' => 'Фильм',
    'TV_SERIES' => 'Сериал',
    'MINI_SERIES' => 'Мини-сериал',
    'TV_SHOW' => 'ТВ-шоу',
    'VIDEO' => 'Видео',
    _ => '',
  };

  String? get lengthText => filmLength == null ? null : '$filmLength мин';

  String? get ageLimitsText {
    final limits = ratingAgeLimits;
    if (limits == null || limits.isEmpty) return null;
    final digits = limits.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? limits : '$digits+';
  }

  String get genresText =>
      genres.map((item) => item.genre).whereType<String>().join(', ');

  String get countriesText =>
      countries.map((item) => item.country).whereType<String>().join(', ');

  String get poster => posterUrl ?? posterUrlPreview ?? '';
}

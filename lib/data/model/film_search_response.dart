import 'package:films_web_app/data/model/film_search_item.dart';

/// Ответ `GET /search/{keyword}`.
class FilmSearchResponse {
  final String? keyword;
  final int pagesCount;
  final int? searchFilmsCountResult;
  final List<FilmSearchItem> films;

  const FilmSearchResponse({
    this.keyword,
    this.pagesCount = 0,
    this.searchFilmsCountResult,
    this.films = const [],
  });

  factory FilmSearchResponse.fromJson(Map<String, dynamic> json) {
    final rawFilms = json['films'];
    return FilmSearchResponse(
      keyword: json['keyword'] as String?,
      pagesCount: (json['pagesCount'] as num?)?.toInt() ?? 0,
      searchFilmsCountResult: (json['searchFilmsCountResult'] as num?)?.toInt(),
      films: rawFilms is List
          ? rawFilms
                .whereType<Map<String, dynamic>>()
                .map(FilmSearchItem.fromJson)
                .toList()
          : const [],
    );
  }
}

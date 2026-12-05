import 'package:films_web_app/data/model/film_search_item.dart';
import 'package:flutter/foundation.dart';

enum FilmSearchStatus { initial, loading, loaded, error }

@immutable
class FilmSearchState {
  final FilmSearchStatus status;
  final List<FilmSearchItem> films;
  final int pagesCount;
  final int? totalResults;
  final String? errorMessage;

  const FilmSearchState({
    this.status = FilmSearchStatus.initial,
    this.films = const [],
    this.pagesCount = 0,
    this.totalResults,
    this.errorMessage,
  });

  FilmSearchState copyWith({
    FilmSearchStatus? status,
    List<FilmSearchItem>? films,
    int? pagesCount,
    int? totalResults,
    String? errorMessage,
  }) {
    return FilmSearchState(
      status: status ?? this.status,
      films: films ?? this.films,
      pagesCount: pagesCount ?? this.pagesCount,
      totalResults: totalResults ?? this.totalResults,
      errorMessage: errorMessage,
    );
  }
}

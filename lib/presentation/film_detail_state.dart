import 'package:films_web_app/data/model/film_detail.dart';
import 'package:flutter/foundation.dart';

enum FilmDetailStatus { initial, loading, loaded, error }

@immutable
class FilmDetailState {
  final FilmDetailStatus status;
  final FilmDetail? film;
  final String? errorMessage;

  const FilmDetailState({
    this.status = FilmDetailStatus.initial,
    this.film,
    this.errorMessage,
  });

  FilmDetailState copyWith({
    FilmDetailStatus? status,
    FilmDetail? film,
    String? errorMessage,
  }) {
    return FilmDetailState(
      status: status ?? this.status,
      film: film ?? this.film,
      errorMessage: errorMessage,
    );
  }
}

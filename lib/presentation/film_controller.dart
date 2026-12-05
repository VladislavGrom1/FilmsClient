import 'package:films_web_app/app/util/error_text.dart';
import 'package:films_web_app/data/model/film_search_item.dart';
import 'package:films_web_app/domain/film_repository.dart';
import 'package:films_web_app/presentation/film_detail_state.dart';
import 'package:films_web_app/presentation/film_search_state.dart';
import 'package:flutter/foundation.dart';

class FilmController {
  final FilmRepository _repository;

  final ValueNotifier<FilmSearchState> searchState;
  final ValueNotifier<FilmDetailState> detailState;

  /// Защита от гонки ответов: применяется только самый свежий запрос.
  int _requestId = 0;

  FilmController(this._repository)
    : searchState = ValueNotifier(const FilmSearchState()),
      detailState = ValueNotifier(const FilmDetailState());

  Future<void> searchFilms(String query) async {
    final keyword = query.trim();
    if (keyword.isEmpty) {
      clearSearch();
      return;
    }

    final requestId = ++_requestId;
    searchState.value = searchState.value.copyWith(
      status: FilmSearchStatus.loading,
      films: const [],
      totalResults: null,
    );

    try {
      final response = await _repository.searchFilms(keyword);
      if (requestId != _requestId) return;
      searchState.value = FilmSearchState(
        status: FilmSearchStatus.loaded,
        films: response.films,
        pagesCount: response.pagesCount,
        totalResults: response.searchFilmsCountResult,
      );
    } catch (error) {
      if (requestId != _requestId) return;
      searchState.value = FilmSearchState(
        status: FilmSearchStatus.error,
        errorMessage: errorText(error),
      );
    }
  }

  Future<void> selectFilm(FilmSearchItem item) async {
    detailState.value = const FilmDetailState(status: FilmDetailStatus.loading);
    try {
      final film = await _repository.getFilm(item.filmId);
      detailState.value = FilmDetailState(
        status: FilmDetailStatus.loaded,
        film: film,
      );
    } catch (error) {
      detailState.value = FilmDetailState(
        status: FilmDetailStatus.error,
        errorMessage: errorText(error),
      );
    }
  }

  /// Возвращает короткое описание ответа `/test` для снекбара.
  Future<String> checkServer() async {
    final data = await _repository.checkServer();
    final service = data['service'] ?? 'films API';
    final status = data['status'] ?? 'ok';
    return '$service: $status';
  }

  void clearSearch() {
    _requestId++;
    searchState.value = const FilmSearchState();
  }

  void resetDetail() {
    detailState.value = const FilmDetailState();
  }

  void dispose() {
    searchState.dispose();
    detailState.dispose();
  }
}

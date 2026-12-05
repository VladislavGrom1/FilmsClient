import 'package:films_web_app/app/film_api_service.dart';
import 'package:films_web_app/data/model/film_detail.dart';
import 'package:films_web_app/data/model/film_search_response.dart';

/// Слой между UI и сетью: контроллер не знает про HTTP и JSON.
class FilmRepository {
  final FilmApiService filmApiService;

  FilmRepository({required this.filmApiService});

  Future<FilmSearchResponse> searchFilms(String keyword, {int page = 1}) {
    return filmApiService.searchFilms(keyword, page: page);
  }

  Future<FilmDetail> getFilm(int filmId) {
    return filmApiService.getFilm(filmId);
  }

  Future<Map<String, dynamic>> checkServer() {
    return filmApiService.checkServer();
  }
}

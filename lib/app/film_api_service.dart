import 'package:films_web_app/app/http_client.dart';
import 'package:films_web_app/data/model/film_detail.dart';
import 'package:films_web_app/data/model/film_search_response.dart';

class FilmApiService {
  final HttpClient _client;
  final String baseUrl;

  FilmApiService({required this.baseUrl, HttpClient? client})
    : _client = client ?? HttpClient();

  Future<FilmSearchResponse> searchFilms(String keyword, {int page = 1}) async {
    final uri = Uri.parse('$baseUrl/search/${Uri.encodeComponent(keyword)}')
        .replace(queryParameters: {'page': page.toString()});
    final data = await _client.getData(uri);
    return FilmSearchResponse.fromJson(data);
  }

  Future<FilmDetail> getFilm(int filmId) async {
    final uri = Uri.parse('$baseUrl/films/$filmId');
    final data = await _client.getData(uri);
    return FilmDetail.fromJson(data);
  }

  Future<Map<String, dynamic>> checkServer() async {
    return _client.getData(Uri.parse('$baseUrl/test'));
  }

  void dispose() => _client.close();
}

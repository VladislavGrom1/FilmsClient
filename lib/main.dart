import 'package:films_web_app/app/config/api_config.dart';
import 'package:films_web_app/app/film_api_service.dart';
import 'package:films_web_app/app/http_client.dart';
import 'package:films_web_app/app/service_provider.dart';
import 'package:films_web_app/app/util/mouse_drag_scroll_behavior.dart';
import 'package:films_web_app/domain/film_repository.dart';
import 'package:films_web_app/presentation/film_screen.dart';
import 'package:flutter/material.dart';

void main() {
  final apiService = FilmApiService(
    baseUrl: ApiConfig.baseUrl,
    client: HttpClient(apiKey: ApiConfig.apiKey),
  );
  final repository = FilmRepository(filmApiService: apiService);
  runApp(FilmsApp(filmRepository: repository));
}

class FilmsApp extends StatelessWidget {
  final FilmRepository filmRepository;

  const FilmsApp({super.key, required this.filmRepository});

  @override
  Widget build(BuildContext context) {
    return ServiceProvider(
      filmRepository: filmRepository,
      child: MaterialApp(
        title: 'Фильмы',
        debugShowCheckedModeBanner: false,
        scrollBehavior: MouseDragScrollBehavior(),
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE53935),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF07090D),
        ),
        home: const FilmScreen(),
      ),
    );
  }
}

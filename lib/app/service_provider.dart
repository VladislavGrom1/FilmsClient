import 'package:films_web_app/domain/film_repository.dart';
import 'package:flutter/material.dart';

/// Отдаёт репозиторий виджетам без сторонних DI-пакетов.
class ServiceProvider extends InheritedWidget {
  final FilmRepository filmRepository;

  const ServiceProvider({
    super.key,
    required this.filmRepository,
    required super.child,
  });

  static FilmRepository of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<ServiceProvider>();
    assert(
      provider != null,
      'ServiceProvider не найден выше по дереву виджетов',
    );
    return provider!.filmRepository;
  }

  @override
  bool updateShouldNotify(ServiceProvider oldWidget) {
    return filmRepository != oldWidget.filmRepository;
  }
}

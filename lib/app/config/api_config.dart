/// Конфигурация клиента.
///
/// Значения подставляются на этапе сборки через `--dart-define` — тот же
/// приём, что и в Breeze. Это позволяет не хранить адрес сервера в коде:
///
/// ```bash
/// flutter run -d chrome \
///   --dart-define=API_BASE_URL=http://127.0.0.1:8000
/// ```
///
/// Для GitHub Pages сборка выглядит так:
///
/// ```bash
/// flutter build web --base-href /films/ \
///   --dart-define=API_BASE_URL=https://films-api.example.com
/// ```
///
/// Важно: статический веб-бандл не умеет хранить секреты — любой ключ,
/// попавший в сборку, виден в DevTools. Поэтому токен Kinopoisk остаётся
/// на сервере (`films.py`, переменная окружения `KINOPOISK_API_KEY`),
/// а клиент общается только с прокси. `API_KEY` ниже — необязательный
/// ключ клиента на случай, если прокси закроют собственной проверкой
/// заголовка `X-API-KEY`.
class ApiConfig {
  ApiConfig._();

  /// Адрес backend-сервиса (`films.py`).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  /// Необязательный ключ клиента; пустая строка — заголовок не отправляется.
  static const String apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: '',
  );

  static bool get hasApiKey => apiKey.isNotEmpty;
}

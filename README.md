# Films — веб-клиент для поиска фильмов

Flutter Web приложение к лабораторной работе: ищет фильмы через собственный
FastAPI-сервер `films.py` (Kinopoisk Unofficial API) и показывает карточку
выбранного фильма.

Архитектура повторяет проект **Breeze**: тонкий `HttpClient`, сервис API,
репозиторий, `ValueNotifier`-состояния, контроллер и адаптивный экран.
Никаких сторонних state-management пакетов — только `http`.

---

## Возможности

- 🔍 Поиск фильмов по названию по кнопке «Найти» (или Enter) и защита от гонки
  ответов
- 🖼️ Превью постеров в списке результатов и большой постер в карточке фильма
- 🎬 Карточка фильма: постер, год, жанры, страны, рейтинги Кинопоиска и IMDb,
  возрастное ограничение, слоган и описание
- ⚡ Кнопка «Проверить /test» — быстрая проверка доступности сервера
- 📱💻 Адаптивная вёрстка: две панели на широком экране, переключение
  поиск/карточка на узком
- 🔌 Адрес backend-сервиса и необязательный ключ клиента задаются при сборке

---

## Скриншоты

| Широкий экран | Узкий экран |
| --- | --- |
| ![Широкий экран](docs/screenshots/wide.png) | ![Узкий экран](docs/screenshots/compact.png) |

На узком экране приложение сразу открывает панель поиска; после выбора фильма
показывается карточка, а кнопка в правом верхнем углу возвращает к поиску.

---

## Архитектура

```
lib/
├── main.dart                      # сборка зависимостей + MaterialApp
├── app/
│   ├── config/api_config.dart     # API_BASE_URL / API_KEY из --dart-define
│   ├── http_client.dart           # GET + JSON + тексты ошибок (UTF-8)
│   ├── film_api_service.dart      # /test, /search, /films
│   ├── service_provider.dart      # InheritedWidget с репозиторием
│   ├── theme/                     # брейкпоинты и текстовые стили
│   ├── util/                      # текст ошибок, скролл мышью
├── data/model/                    # Country, Genre, FilmSearchItem,
│                                  # FilmSearchResponse, FilmDetail
├── domain/film_repository.dart    # репозиторий поверх сервиса
└── presentation/
    ├── film_search_state.dart     # состояние поиска
    ├── film_detail_state.dart     # состояние карточки
    ├── film_controller.dart       # запросы + ValueNotifier
    ├── film_screen.dart           # адаптивный layout
    └── widgets/                   # панели, постер, бейдж, ошибки, фон
```

Поток данных: `FilmScreen` → `FilmController` → `FilmRepository` →
`FilmApiService` → `HttpClient` → `films.py` → Kinopoisk API.

---

## API

Сервер: `films.py` (FastAPI, запускается на `127.0.0.1:8000`).

| Метод | Путь | Назначение |
| --- | --- | --- |
| `GET` | `/test` | Проверка доступности сервера |
| `GET` | `/search/{keyword}?page=1` | Поиск фильмов по ключевому слову |
| `GET` | `/films/{film_id}` | Подробная информация о фильме |

Клиент использует ровно эти три запроса — этого достаточно для демонстрации
работы веб-сервиса.

---

## Конфигурация и секреты

В Breeze адрес сервера передаётся через `String.fromEnvironment`, и здесь
использован тот же приём — `lib/app/config/api_config.dart`:

| Параметр | По умолчанию | Назначение |
| --- | --- | --- |
| `API_BASE_URL` | `http://127.0.0.1:8000` | Адрес `films.py` |
| `API_KEY` | пусто | Необязательный ключ клиента |

Если `API_KEY` задан, `HttpClient` добавляет заголовок `X-API-KEY` ко всем
запросам (пригодится, если позже закрыть прокси собственной проверкой).
Пустое значение — заголовок не отправляется.

> **Важно про GitHub Pages.** Статический веб-бандл не хранит секреты:
> всё, что попало в сборку, видно в DevTools. Поэтому токен Kinopoisk
> остаётся на сервере в переменной окружения `KINOPOISK_API_KEY`
> (`films.py`), а клиент общается только с прокси. `API_KEY` — это не токен
> Kinopoisk, а необязательный ключ доступа к вашему серверу.

---

## Запуск

```bash
cd FlutterClient/films_web_app
flutter pub get

# сервер в отдельном терминале
python films.py

flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

---

## Сборка под GitHub Pages

Для проекта-страницы (`https://<user>.github.io/<repo>/`) нужен `--base-href`:

```bash
flutter build web --release \
  --base-href /<repo>/ \
  --dart-define=API_BASE_URL=https://<ваш-сервер>
```

Для пользовательской страницы (`https://<user>.github.io/`) — `--base-href /`.

Backend должен быть доступен по HTTPS: GitHub Pages отдаётся по HTTPS, и
браузер заблокирует запросы к `http://` как mixed content. CORS в `films.py`
уже открыт (`allow_origins=["*"]`).

Пример workflow `.github/workflows/deploy.yml`:

```yaml
name: Deploy to GitHub Pages

on:
  push:
    branches: [main]

permissions:
  contents: read
  pages: write
  id-token: write

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - run: flutter pub get
        working-directory: FlutterClient/films_web_app
      - run: >
          flutter build web --release
          --base-href /${{ github.event.repository.name }}/
          --dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}
        working-directory: FlutterClient/films_web_app
      - uses: actions/upload-pages-artifact@v3
        with:
          path: FlutterClient/films_web_app/build/web
      - uses: actions/deploy-pages@v4
```

Адрес сервера храните в переменной репозитория `API_BASE_URL`
(Settings → Secrets and variables → Actions → Variables).

import 'package:films_web_app/app/theme/custom_text_style.dart';
import 'package:films_web_app/data/model/film_search_item.dart';
import 'package:films_web_app/presentation/film_controller.dart';
import 'package:films_web_app/presentation/film_search_state.dart';
import 'package:films_web_app/presentation/widgets/error_message_widget.dart';
import 'package:films_web_app/presentation/widgets/poster_widget.dart';
import 'package:films_web_app/presentation/widgets/rating_badge.dart';
import 'package:flutter/material.dart';

/// Левая панель: строка поиска, кнопка проверки `/test` и результаты.
class SearchPanelWidget extends StatelessWidget {
  final FilmController controller;
  final TextEditingController searchController;
  final ScrollController scrollController;
  final ValueChanged<String> onSearch;
  final ValueChanged<FilmSearchItem> onFilmSelected;
  final VoidCallback onCheckServer;
  final EdgeInsets padding;
  final Widget? leading;

  const SearchPanelWidget({
    super.key,
    required this.controller,
    required this.searchController,
    required this.scrollController,
    required this.onSearch,
    required this.onFilmSelected,
    required this.onCheckServer,
    this.padding = const EdgeInsets.all(20),
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0B0E13).withValues(alpha: 0.55),
      shape: const Border(right: BorderSide(color: Color(0x14FFFFFF))),
      child: SafeArea(
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (leading != null) ...[
                Align(alignment: Alignment.centerLeft, child: leading),
                const SizedBox(height: 4),
              ],
              Row(
                children: [
                  const Icon(
                    Icons.movie_filter_rounded,
                    color: Color(0xFFE53935),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Фильмы',
                    style: CustomTextStyle.titleBold.copyWith(fontSize: 24),
                  ),
                  const Spacer(),
                  Text('films.py', style: CustomTextStyle.caption),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Поиск через Kinopoisk API',
                style: CustomTextStyle.body.copyWith(color: Colors.white38),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: searchController,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => onSearch(searchController.text),
                decoration: InputDecoration(
                  hintText: 'Например, «Матрица»',
                  hintStyle: const TextStyle(color: Colors.white30),
                  filled: true,
                  fillColor: const Color(0xFF161C24),
                  prefixIcon: const Icon(Icons.search, color: Colors.white38),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: searchController,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) return const SizedBox.shrink();
                      return IconButton(
                        tooltip: 'Очистить',
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white38,
                          size: 20,
                        ),
                        onPressed: () {
                          searchController.clear();
                          onSearch('');
                        },
                      );
                    },
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFFE53935),
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => onSearch(searchController.text),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Найти'),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: onCheckServer,
                    icon: const Icon(Icons.bolt_rounded, size: 16),
                    label: const Text('Проверить /test'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white54,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: CustomTextStyle.body,
                    ),
                  ),
                  const Spacer(),
                  Tooltip(
                    message: 'GET /search/{keyword}?page=1',
                    child: Text('GET /search', style: CustomTextStyle.caption),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ValueListenableBuilder<FilmSearchState>(
                  valueListenable: controller.searchState,
                  builder: (context, state, _) => _buildBody(state),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(FilmSearchState state) {
    return switch (state.status) {
      FilmSearchStatus.initial => const _SearchHint(),
      FilmSearchStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),
      FilmSearchStatus.error => ErrorMessageWidget(
        errorMessage: state.errorMessage,
      ),
      FilmSearchStatus.loaded => _buildResults(state),
    };
  }

  Widget _buildResults(FilmSearchState state) {
    if (state.films.isEmpty) {
      return const _NoResults();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'Найдено: ${state.totalResults ?? state.films.length}',
            style: CustomTextStyle.caption,
          ),
        ),
        Expanded(
          child: Scrollbar(
            controller: scrollController,
            thumbVisibility: true,
            child: ListView.separated(
              controller: scrollController,
              itemCount: state.films.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final film = state.films[index];
                return _FilmTile(film: film, onTap: () => onFilmSelected(film));
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _FilmTile extends StatelessWidget {
  final FilmSearchItem film;
  final VoidCallback onTap;

  const _FilmTile({required this.film, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosterWidget(
                url: film.poster,
                width: 72,
                height: 108,
                borderRadius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      film.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: CustomTextStyle.titleMedium,
                    ),
                    if (film.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(film.subtitle, style: CustomTextStyle.subtitle),
                    ],
                    if (film.genresText.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        film.genresText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CustomTextStyle.caption,
                      ),
                    ],
                    if (film.rating != null) ...[
                      const SizedBox(height: 6),
                      RatingBadge(rating: film.rating!),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.local_movies_outlined,
            size: 64,
            color: Colors.white24,
          ),
          const SizedBox(height: 12),
          Text(
            'Поиск фильмов',
            style: CustomTextStyle.titleMedium.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            'Введите название — например, «Матрица»',
            textAlign: TextAlign.center,
            style: CustomTextStyle.caption,
          ),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: Colors.white24),
          const SizedBox(height: 12),
          Text('Ничего не найдено', style: CustomTextStyle.titleMedium),
          const SizedBox(height: 6),
          Text('Попробуйте другое название', style: CustomTextStyle.caption),
        ],
      ),
    );
  }
}

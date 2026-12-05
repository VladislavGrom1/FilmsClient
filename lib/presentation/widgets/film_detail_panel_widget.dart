import 'package:films_web_app/app/theme/custom_text_style.dart';
import 'package:films_web_app/data/model/film_detail.dart';
import 'package:films_web_app/presentation/film_controller.dart';
import 'package:films_web_app/presentation/film_detail_state.dart';
import 'package:films_web_app/presentation/widgets/error_message_widget.dart';
import 'package:films_web_app/presentation/widgets/poster_widget.dart';
import 'package:flutter/material.dart';

/// Правая панель: карточка выбранного фильма.
class FilmDetailPanelWidget extends StatelessWidget {
  final FilmController controller;
  final ScrollController scrollController;
  final EdgeInsets padding;
  final Widget? topBar;

  const FilmDetailPanelWidget({
    super.key,
    required this.controller,
    required this.scrollController,
    this.padding = const EdgeInsets.fromLTRB(32, 24, 32, 32),
    this.topBar,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<FilmDetailState>(
      valueListenable: controller.detailState,
      builder: (context, state, _) {
        final body = switch (state.status) {
          FilmDetailStatus.initial => const _DetailHint(),
          FilmDetailStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          FilmDetailStatus.error => ErrorMessageWidget(
            errorMessage: state.errorMessage,
          ),
          FilmDetailStatus.loaded => _buildLoaded(state.film!),
        };

        return SafeArea(
          child: topBar == null ? body : Stack(children: [body, topBar!]),
        );
      },
    );
  }

  Widget _buildLoaded(FilmDetail film) {
    return SingleChildScrollView(
      controller: scrollController,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (topBar != null) const SizedBox(height: 40),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 620;
              final poster = PosterWidget(
                url: film.poster,
                width: isWide ? 250 : 190,
                height: isWide ? 375 : 285,
                borderRadius: 18,
              );
              final info = _FilmInfo(film: film);

              if (!isWide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: poster),
                    const SizedBox(height: 24),
                    info,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  poster,
                  const SizedBox(width: 28),
                  Expanded(child: info),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FilmInfo extends StatelessWidget {
  final FilmDetail film;

  const _FilmInfo({required this.film});

  @override
  Widget build(BuildContext context) {
    final description = film.description ?? film.shortDescription ?? '';
    final metaChips = <String>[
      if (film.year != null) '${film.year}',
      if (film.typeLabel.isNotEmpty) film.typeLabel,
      if (film.lengthText != null) film.lengthText!,
      if (film.ageLimitsText != null) film.ageLimitsText!,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          film.displayName,
          style: CustomTextStyle.titleBold.copyWith(fontSize: 34, height: 1.1),
        ),
        if (film.originalName != null) ...[
          const SizedBox(height: 6),
          Text(
            film.originalName!,
            style: CustomTextStyle.body.copyWith(
              fontSize: 16,
              color: Colors.white38,
            ),
          ),
        ],
        if (metaChips.isNotEmpty) ...[
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final chip in metaChips) _InfoChip(label: chip)],
          ),
        ],
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _RatingCard(
              label: 'Кинопоиск',
              value: film.ratingKinopoisk,
              votes: film.ratingKinopoiskVoteCount,
              color: const Color(0xFFE53935),
            ),
            _RatingCard(
              label: 'IMDb',
              value: film.ratingImdb,
              color: const Color(0xFFF5C518),
            ),
          ],
        ),
        if (film.genresText.isNotEmpty) ...[
          const SizedBox(height: 22),
          const _SectionLabel('Жанры'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final genre in film.genres)
                if (genre.genre != null)
                  _InfoChip(label: genre.genre!, accent: true),
            ],
          ),
        ],
        if (film.countriesText.isNotEmpty) ...[
          const SizedBox(height: 18),
          const _SectionLabel('Страны'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final country in film.countries)
                if (country.country != null) _InfoChip(label: country.country!),
            ],
          ),
        ],
        if (film.slogan != null && film.slogan!.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            '«${film.slogan}»',
            style: CustomTextStyle.body.copyWith(
              fontStyle: FontStyle.italic,
              fontSize: 15,
              color: Colors.white54,
            ),
          ),
        ],
        if (description.isNotEmpty) ...[
          const SizedBox(height: 18),
          const _SectionLabel('Описание'),
          const SizedBox(height: 8),
          Text(
            description,
            style: CustomTextStyle.body.copyWith(
              fontSize: 15,
              height: 1.6,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ],
        if (film.webUrl != null) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.open_in_new, size: 14, color: Colors.white38),
              const SizedBox(width: 6),
              Expanded(
                child: SelectableText(
                  film.webUrl!,
                  style: CustomTextStyle.caption.copyWith(
                    color: const Color(0xFF8AB4F8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _RatingCard extends StatelessWidget {
  final String label;
  final double? value;
  final int? votes;
  final Color color;

  const _RatingCard({
    required this.label,
    required this.value,
    required this.color,
    this.votes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: CustomTextStyle.caption),
              const SizedBox(height: 2),
              Text(
                value == null ? '—' : value!.toStringAsFixed(1),
                style: CustomTextStyle.titleBold.copyWith(
                  fontSize: 22,
                  color: color,
                ),
              ),
            ],
          ),
          if (votes != null && votes! > 0) ...[
            const SizedBox(width: 12),
            Text('$votes оценок', style: CustomTextStyle.caption),
          ],
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final bool accent;

  const _InfoChip({required this.label, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accent
            ? const Color(0xFFE53935).withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: accent
              ? const Color(0xFFE53935).withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Text(label, style: CustomTextStyle.body.copyWith(fontSize: 12)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: CustomTextStyle.caption.copyWith(
        letterSpacing: 1.1,
        fontWeight: FontWeight.w600,
        color: Colors.white38,
      ),
    );
  }
}

class _DetailHint extends StatelessWidget {
  const _DetailHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.theaters_outlined,
              size: 80,
              color: Colors.white24,
            ),
            const SizedBox(height: 14),
            Text(
              'Выберите фильм',
              style: CustomTextStyle.titleRegular.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 6),
            Text(
              'Найдите фильм в панели слева и нажмите на результат',
              textAlign: TextAlign.center,
              style: CustomTextStyle.caption,
            ),
          ],
        ),
      ),
    );
  }
}

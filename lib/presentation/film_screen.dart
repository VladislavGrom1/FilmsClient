import 'package:films_web_app/app/service_provider.dart';
import 'package:films_web_app/app/theme/app_breakpoints.dart';
import 'package:films_web_app/app/util/error_text.dart';
import 'package:films_web_app/data/model/film_search_item.dart';
import 'package:films_web_app/presentation/film_controller.dart';
import 'package:films_web_app/presentation/widgets/film_background_widget.dart';
import 'package:films_web_app/presentation/widgets/film_detail_panel_widget.dart';
import 'package:films_web_app/presentation/widgets/search_panel_widget.dart';
import 'package:flutter/material.dart';

class FilmScreen extends StatefulWidget {
  const FilmScreen({super.key});

  @override
  State<FilmScreen> createState() => _FilmScreenState();
}

class _FilmScreenState extends State<FilmScreen> {
  late final FilmController _controller;
  final _searchController = TextEditingController();
  final _searchScrollController = ScrollController();
  final _detailScrollController = ScrollController();

  bool _initialized = false;
  bool _isSearchOpenOnCompact = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _controller = FilmController(ServiceProvider.of(context));
    _initialized = true;
  }

  void _onSearchPressed(String value) {
    final query = value.trim();
    if (query.isEmpty) {
      _controller.clearSearch();
      return;
    }
    _controller.searchFilms(query);
  }

  Future<void> _onFilmSelected(FilmSearchItem film) async {
    if (_isSearchOpenOnCompact) {
      setState(() => _isSearchOpenOnCompact = false);
    }
    await _controller.selectFilm(film);
  }

  Future<void> _onCheckServer() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final message = await _controller.checkServer();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Сервер доступен — $message'),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF8E2322),
          content: Text('Сервер недоступен: ${errorText(error)}'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _searchScrollController.dispose();
    _detailScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const FilmBackgroundWidget(),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              if (AppBreakpoints.isCompact(width)) {
                return _buildCompactLayout();
              }
              return _buildWideLayout(
                searchWidth: AppBreakpoints.isMedium(width) ? 340 : 400,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLayout() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: _isSearchOpenOnCompact
          ? SearchPanelWidget(
              key: const ValueKey('search'),
              controller: _controller,
              searchController: _searchController,
              scrollController: _searchScrollController,
              onSearch: _onSearchPressed,
              onFilmSelected: _onFilmSelected,
              onCheckServer: _onCheckServer,
              padding: const EdgeInsets.all(16),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => setState(() => _isSearchOpenOnCompact = false),
              ),
            )
          : FilmDetailPanelWidget(
              key: const ValueKey('detail'),
              controller: _controller,
              scrollController: _detailScrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              topBar: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: IconButton.filled(
                    tooltip: 'Поиск',
                    icon: const Icon(Icons.search),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935)
                          .withValues(alpha: 0.85),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () =>
                        setState(() => _isSearchOpenOnCompact = true),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildWideLayout({required double searchWidth}) {
    final searchPanel = SearchPanelWidget(
      controller: _controller,
      searchController: _searchController,
      scrollController: _searchScrollController,
      onSearch: _onSearchPressed,
      onFilmSelected: _onFilmSelected,
      onCheckServer: _onCheckServer,
    );

    final detailPanel = FilmDetailPanelWidget(
      controller: _controller,
      scrollController: _detailScrollController,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: searchWidth, child: searchPanel),
        Expanded(child: detailPanel),
      ],
    );
  }
}

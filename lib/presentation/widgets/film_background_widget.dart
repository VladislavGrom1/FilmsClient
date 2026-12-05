import 'package:flutter/material.dart';

/// Фон приложения: тёмный градиент и два мягких цветовых пятна.
class FilmBackgroundWidget extends StatelessWidget {
  const FilmBackgroundWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07090D), Color(0xFF0D131B), Color(0xFF1B0F12)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -140,
              right: -100,
              child: _Glow(color: Color(0xFFE53935), size: 460),
            ),
            Positioned(
              bottom: -180,
              left: -140,
              child: _Glow(color: Color(0xFF2E6BFF), size: 420),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;

  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.22),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

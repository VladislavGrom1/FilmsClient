import 'package:flutter/material.dart';

/// Постер с заглушкой при загрузке и при ошибке сети.
class PosterWidget extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  final double borderRadius;

  const PosterWidget({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: url.isEmpty
            ? const _PosterPlaceholder()
            : Image.network(
                url,
                fit: BoxFit.cover,
                // На web картинка из чужого домена без CORS иначе не отрисуется:
                // движок откатывается на обычный <img>.
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => const _PosterPlaceholder(),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const ColoredBox(
                    color: Color(0xFF161C24),
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF161C24),
      child: Center(
        child: Icon(Icons.movie_outlined, color: Colors.white24, size: 32),
      ),
    );
  }
}

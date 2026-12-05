import 'package:films_web_app/app/theme/custom_text_style.dart';
import 'package:flutter/material.dart';

class ErrorMessageWidget extends StatelessWidget {
  final String? errorMessage;

  const ErrorMessageWidget({super.key, required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Color(0xFFE53935)),
            const SizedBox(height: 12),
            Text(
              'Ошибка',
              style: CustomTextStyle.titleRegular.copyWith(fontSize: 22),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            SelectableText(
              errorMessage ?? 'Неизвестная ошибка',
              style: CustomTextStyle.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

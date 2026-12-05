/// Убирает техническое `Exception: ` из текста ошибки для показа пользователю.
String errorText(Object error) {
  final text = error.toString();
  const prefix = 'Exception: ';
  return text.startsWith(prefix) ? text.substring(prefix.length) : text;
}

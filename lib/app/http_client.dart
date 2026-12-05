import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class HttpClient {
  final http.Client _client;
  final String apiKey;

  static const Duration _timeout = Duration(seconds: 15);

  HttpClient({http.Client? client, this.apiKey = ''})
    : _client = client ?? http.Client();

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    if (apiKey.isNotEmpty) 'X-API-KEY': apiKey,
  };

  Future<Map<String, dynamic>> getData(Uri uri) async {
    http.Response response;
    try {
      response = await _client.get(uri, headers: _headers).timeout(_timeout);
    } on TimeoutException {
      throw Exception('Сервер не ответил за ${_timeout.inSeconds} с');
    } on http.ClientException catch (error) {
      throw Exception('Не удалось соединиться с сервером: ${error.message}');
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Сервер ответил ${response.statusCode}: ${_errorDetail(response)}',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw Exception('Сервер вернул не-JSON');
    }

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw Exception('Неожиданный формат ответа: ожидался JSON-объект');
  }

  String _errorDetail(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map && decoded['detail'] != null) {
        return decoded['detail'].toString();
      }
    } on FormatException {
      // Тело не JSON
    }
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  void close() => _client.close();
}

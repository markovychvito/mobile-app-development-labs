import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:my_project/data/remote/api_errors.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';

/// Повертає JWT поточної сесії (або null, якщо користувач не увійшов).
typedef TokenProvider = Future<String?> Function();

/// Тонка обгортка над пакетом `http`.
///
/// Кожен запит: додає `Authorization: Bearer <jwt>`, обмежений таймаутом,
/// а будь-яка проблема перетворюється на [NetworkException] або
/// [ApiException] із зрозумілим текстом — застосунок ніколи не «падає».
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.tokenProvider,
    this.timeout = const Duration(seconds: 8),
    http.Client? client,
  }) : _http = client ?? http.Client();

  final String baseUrl;
  final TokenProvider tokenProvider;
  final Duration timeout;
  final http.Client _http;

  Future<Object?> get(String path) => _send('GET', path);

  Future<Object?> post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body);

  Future<Object?> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body);

  Future<Object?> patch(String path, Map<String, dynamic> body) =>
      _send('PATCH', path, body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(String method, String path, [Object? body]) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['accept'] = 'application/json';
    final token = await tokenProvider();
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['content-type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on TimeoutException {
      throw const NetworkException('Сервер не відповідає. Спробуйте пізніше');
    } on http.ClientException {
      // Сюди потрапляють і SocketException (немає мережі / сервер вимкнено).
      throw const NetworkException("Немає зв'язку з сервером");
    }

    final json = await _decode(utf8.decode(response.bodyBytes));
    final status = response.statusCode;
    if (status >= 200 && status < 300) return json;
    throw ApiException(ApiErrors.messageFor(status, json), statusCode: status);
  }

  /// Великі відповіді парсимо в окремому ізоляті ([compute]), щоб
  /// не блокувати UI-потік і не пропускати кадри анімацій.
  static Future<Object?> _decode(String body) async {
    if (body.isEmpty) return null;
    try {
      if (body.length > 50 * 1024) return await compute(_parseJson, body);
      return _parseJson(body);
    } on FormatException {
      return null; // напр. HTML-сторінка помилки від проксі
    }
  }

  static Object? _parseJson(String body) => jsonDecode(body);
}

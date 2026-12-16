import 'dart:convert';

import 'package:shelf/shelf.dart';

/// Помилка, яку сервер віддає клієнту як `{"error": message}`.
class ApiError implements Exception {
  const ApiError(this.status, this.message);

  final int status;
  final String message;
}

const Map<String, String> _jsonHeaders = {
  'content-type': 'application/json; charset=utf-8',
};

Response jsonResponse(Object? body, {int status = 200}) {
  return Response(status, body: jsonEncode(body), headers: _jsonHeaders);
}

/// Читає тіло запиту як JSON-об'єкт або кидає 400.
Future<Map<String, dynamic>> readJson(Request request) async {
  try {
    final body = jsonDecode(await request.readAsString());
    if (body is Map<String, dynamic>) return body;
  } on FormatException {
    // впадемо в throw нижче
  }
  throw const ApiError(400, 'Тіло запиту має бути JSON-об\'єктом');
}

/// Рядкове поле з тіла запиту (обрізане) або 400.
String requireString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value.trim();
  throw ApiError(400, 'Поле "$key" є обов\'язковим');
}

/// Перетворює [ApiError] і будь-які збої на JSON-відповіді:
/// клієнт завжди отримує зрозуміле повідомлення, а сервер не падає.
Middleware errorHandler() {
  return (inner) => (request) async {
    try {
      return await inner(request);
    } on ApiError catch (e) {
      return jsonResponse({'error': e.message}, status: e.status);
    } on Object catch (e, stack) {
      print('500 ${request.method} ${request.url}: $e\n$stack');
      return jsonResponse({'error': 'Внутрішня помилка сервера'}, status: 500);
    }
  };
}

const Map<String, String> _corsHeaders = {
  'access-control-allow-origin': '*',
  'access-control-allow-methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
  'access-control-allow-headers': 'authorization, content-type',
};

/// CORS потрібен лише для веб-версії застосунку (браузер), мобільному
/// клієнту він не заважає.
Middleware cors() {
  return (inner) => (request) async {
    if (request.method == 'OPTIONS') {
      return Response.ok(null, headers: _corsHeaders);
    }
    final response = await inner(request);
    return response.change(headers: _corsHeaders);
  };
}

/// Штучна затримка (змінна SIMULATED_DELAY_MS), щоб на демонстрації
/// було видно індикатор завантаження в застосунку.
Middleware delay(Duration duration) {
  return (inner) => (request) async {
    if (duration > Duration.zero) await Future<void>.delayed(duration);
    return inner(request);
  };
}

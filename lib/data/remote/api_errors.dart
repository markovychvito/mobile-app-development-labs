import 'package:my_project/domain/exceptions/app_exception.dart';

/// Переклад HTTP-статусів у повідомлення для користувача.
abstract final class ApiErrors {
  static String messageFor(int status, Object? json) {
    // Для 4xx сервер сам пояснює, що не так (напр. «пошта вже існує»).
    if (status < 500 && json is Map<String, dynamic>) {
      final error = json['error'];
      if (error is String && error.isNotEmpty) return error;
    }
    return switch (status) {
      400 => 'Некоректний запит',
      401 => 'Сесія завершилась. Увійдіть знову',
      403 => 'Доступ заборонено',
      404 => 'Не знайдено',
      409 => 'Конфлікт даних',
      429 => 'Забагато запитів. Зачекайте хвилинку',
      >= 500 => 'Сервер тимчасово недоступний (код $status)',
      _ => 'Помилка сервера (код $status)',
    };
  }

  /// Відповідь не відповідає очікуваній схемі (зламаний JSON тощо).
  static const ApiException malformed = ApiException(
    'Сервер повернув некоректні дані',
    statusCode: 200,
  );

  /// Безпечний парсинг: помилка формату → [malformed], а не краш.
  static T parse<T>(Object? json, T Function(Map<String, dynamic>) fromJson) {
    if (json is! Map<String, dynamic>) throw malformed;
    try {
      return fromJson(json);
    } on Object {
      throw malformed;
    }
  }

  static List<T> parseList<T>(
    Object? json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (json is! List<dynamic>) throw malformed;
    return [for (final item in json) parse(item, fromJson)];
  }
}

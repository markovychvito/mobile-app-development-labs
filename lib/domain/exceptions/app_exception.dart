/// Очікувана помилка бізнес-логіки з повідомленням для користувача.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Помилка реєстрації чи входу (зайнята пошта, невірний пароль тощо).
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Немає зв'язку з сервером: офлайн, таймаут або сервер вимкнено.
/// Саме на неї реагує offline-first логіка (віддає кеш).
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// Сервер відповів статусом, відмінним від 2xx.
class ApiException extends AppException {
  const ApiException(super.message, {required this.statusCode});

  final int statusCode;

  bool get isUnauthorized => statusCode == 401;

  bool get isServerError => statusCode >= 500;
}

/// Ліхтарик недоступний: не та платформа, немає спалаху, камера зайнята.
class FlashlightUnavailableException extends AppException {
  const FlashlightUnavailableException(
    super.message, {
    required this.isUnsupportedPlatform,
  });

  /// `true` — iOS, Web чи ПК, де нативної реалізації немає взагалі.
  final bool isUnsupportedPlatform;
}

/// Адреса REST API. Задається при запуску:
///   flutter run --dart-define=API_URL=http://192.168.1.50:8080
/// Без параметра — localhost (веб-версія або сервер на цьому ж ПК).
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8080',
  );
}

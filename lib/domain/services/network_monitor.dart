/// Контракт перевірки мережі. UI не знає про connectivity_plus:
/// у тестах його підміняє фейк, якому можна «вимкнути» інтернет.
abstract interface class INetworkMonitor {
  /// Поточний стан: true, якщо є Wi-Fi, мобільні дані тощо.
  Future<bool> isOnline();

  /// Потік змін стану мережі (без повторів однакових значень).
  Stream<bool> get onStatusChanged;
}

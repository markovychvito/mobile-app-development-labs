/// Контракт апаратного ліхтарика (ЛР7). Реалізація — власний плагін
/// `homelab_flashlight`; Cubit, UI і тести не знають про Platform Channels.
abstract interface class IFlashlight {
  /// Перемикає ліхтарик і повертає новий стан (`true` — увімкнено).
  ///
  /// Кидає FlashlightUnavailableException, якщо платформа не
  /// підтримується, спалаху немає або камера зайнята.
  Future<bool> toggle();

  /// Вимикає ліхтарик. Ніколи не кидає.
  Future<void> turnOff();

  /// Стан ліхтарика при кожній зміні, зокрема зовнішній (шторка Android).
  Stream<bool> get onStateChanged;
}

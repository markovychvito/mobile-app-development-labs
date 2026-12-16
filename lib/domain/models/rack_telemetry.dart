/// Останні показники датчиків серверної стійки, отримані через MQTT.
///
/// Кожен топік приносить лише одну метрику, тому поля nullable:
/// null означає, що значення ще не надходило.
class RackTelemetry {
  const RackTelemetry({
    this.temperature,
    this.load,
    this.power,
    this.updatedAt,
  });

  static const RackTelemetry empty = RackTelemetry();

  /// Температура в стійці, °C.
  final double? temperature;

  /// Навантаження CPU, %.
  final double? load;

  /// Споживання, Вт.
  final double? power;

  /// Час отримання останнього повідомлення.
  final DateTime? updatedAt;

  bool get hasData => updatedAt != null;

  /// Накладає нові значення поверх уже відомих.
  RackTelemetry merge(RackTelemetry update) {
    return RackTelemetry(
      temperature: update.temperature ?? temperature,
      load: update.load ?? load,
      power: update.power ?? power,
      updatedAt: update.updatedAt ?? updatedAt,
    );
  }
}

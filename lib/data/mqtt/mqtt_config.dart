/// Параметри MQTT-брокера та топіків застосунку.
class MqttConfig {
  const MqttConfig({
    required this.host,
    required this.tcpPort,
    required this.webSocketPort,
    required this.topicPrefix,
  });

  /// Публічний брокер HiveMQ: без реєстрації, без пароля.
  static const MqttConfig hiveMq = MqttConfig(
    host: 'broker.hivemq.com',
    tcpPort: 1883,
    webSocketPort: 8884,
    topicPrefix: 'homelab-monitor/rack',
  );

  final String host;

  /// Звичайний TCP-порт (Android, iOS, desktop).
  final int tcpPort;

  /// Захищений WebSocket-порт (браузер не вміє «сирий» TCP).
  final int webSocketPort;

  /// Спільна частина топіків: `<prefix>/temperature`, `<prefix>/load`…
  final String topicPrefix;

  /// `+` — wildcard на один рівень: одна підписка на всі метрики стійки.
  String get topicFilter => '$topicPrefix/+';
}

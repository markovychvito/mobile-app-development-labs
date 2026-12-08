import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:my_project/data/mqtt/mqtt_client_factory.dart';
import 'package:my_project/data/mqtt/mqtt_config.dart';
import 'package:my_project/data/mqtt/telemetry_decoder.dart';
import 'package:my_project/domain/models/rack_telemetry.dart';
import 'package:my_project/domain/models/telemetry_status.dart';
import 'package:my_project/domain/services/telemetry_service.dart';

/// [ITelemetryService] поверх MQTT (пакет mqtt_client).
///
/// Уся робота з протоколом — тут: підключення, підписка на
/// `<prefix>/+`, декодування payload. Назовні віддаються лише
/// доменні [RackTelemetry] і [TelemetryStatus] через broadcast-потоки.
class MqttTelemetryService implements ITelemetryService {
  MqttTelemetryService({this.config = MqttConfig.hiveMq});

  final MqttConfig config;

  final StreamController<RackTelemetry> _telemetry =
      StreamController<RackTelemetry>.broadcast();
  final StreamController<TelemetryStatus> _statusChanges =
      StreamController<TelemetryStatus>.broadcast();

  MqttClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updates;
  RackTelemetry _latest = RackTelemetry.empty;
  TelemetryStatus _status = TelemetryStatus.disconnected;

  @override
  String get source => '${config.host} · ${config.topicFilter}';

  @override
  RackTelemetry get latest => _latest;

  @override
  TelemetryStatus get status => _status;

  @override
  Stream<RackTelemetry> get telemetry => _telemetry.stream;

  @override
  Stream<TelemetryStatus> get statusChanges => _statusChanges.stream;

  @override
  Future<void> connect() async {
    if (_status != TelemetryStatus.disconnected) return;
    _setStatus(TelemetryStatus.connecting);

    // Client ID має бути унікальним: брокер відключає старого
    // клієнта, якщо підключається новий з тим самим ID.
    final clientId = 'homelab-${Random().nextInt(0x7fffffff)}';
    final client = createMqttClient(config, clientId)
      ..logging(on: false)
      ..keepAlivePeriod = 20
      // Короткі збої брокера клієнт переживає сам і сам же
      // відновлює підписку (resubscribeOnAutoReconnect = true).
      ..autoReconnect = true
      ..onAutoReconnect = (() => _setStatus(TelemetryStatus.connecting))
      ..onAutoReconnected = (() => _setStatus(TelemetryStatus.connected))
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean();
    _client = client;

    try {
      await client.connect();
    } on Exception {
      // Немає мережі або брокер недоступний — лишаємось офлайн.
      if (identical(_client, client)) await disconnect();
      return;
    }
    // Поки чекали з'єднання, UI міг уже викликати disconnect().
    if (!identical(_client, client)) {
      client.disconnect();
      return;
    }
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      await disconnect();
      return;
    }

    client.subscribe(config.topicFilter, MqttQos.atMostOnce);
    _updates = client.updates?.listen(_onMessages);
    _setStatus(TelemetryStatus.connected);
  }

  @override
  Future<void> disconnect() async {
    final client = _client;
    _client = null;
    // Спершу закриваємо підписку на потік, потім саме з'єднання.
    await _updates?.cancel();
    _updates = null;
    client?.disconnect();
    _setStatus(TelemetryStatus.disconnected);
  }

  void _onMessages(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final message in messages) {
      final publish = message.payload;
      if (publish is! MqttPublishMessage) continue;
      final payload = utf8.decode(
        publish.payload.message,
        allowMalformed: true,
      );
      final update = TelemetryDecoder.decode(message.topic, payload);
      if (update == null) continue;
      _latest = _latest.merge(update);
      _telemetry.add(_latest);
    }
  }

  void _setStatus(TelemetryStatus status) {
    if (_status == status) return;
    _status = status;
    _statusChanges.add(status);
  }
}

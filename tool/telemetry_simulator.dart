// Симулятор датчиків серверної стійки для лабораторної №4.
//
// Кожні 2 секунди публікує в публічний брокер HiveMQ:
//   homelab-monitor/rack/temperature  -> температура, °C
//   homelab-monitor/rack/load         -> навантаження CPU, %
//   homelab-monitor/rack/power        -> споживання, Вт
//
// Запуск з кореня проєкту:  dart run tool/telemetry_simulator.dart
// Зупинка: Ctrl+C.
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

const String host = 'broker.hivemq.com';
const String prefix = 'homelab-monitor/rack';

Future<void> main() async {
  final random = Random();
  final clientId = 'homelab-sim-${random.nextInt(0x7fffffff)}';
  final client = MqttServerClient.withPort(host, clientId, 1883)
    ..logging(on: false)
    ..keepAlivePeriod = 20
    ..autoReconnect = true;

  stdout.writeln('Підключення до $host...');
  await client.connect();
  stdout.writeln('Підключено. Публікую в $prefix/* кожні 2 с (Ctrl+C — стоп)');

  var temperature = 26.0;
  var load = 20.0;
  Timer.periodic(const Duration(seconds: 2), (_) {
    // «Випадкове блукання»: значення змінюються плавно, як справжні.
    temperature = (temperature + random.nextDouble() - 0.5).clamp(20, 45);
    load = (load + random.nextDouble() * 10 - 5).clamp(0, 100);
    final power = 40 + load * 1.6;

    _publish(client, 'temperature', temperature.toStringAsFixed(1));
    _publish(client, 'load', load.toStringAsFixed(0));
    _publish(client, 'power', power.toStringAsFixed(0));
    stdout.writeln(
      '${DateTime.now().toIso8601String().substring(11, 19)}  '
      't=${temperature.toStringAsFixed(1)} °C  '
      'load=${load.toStringAsFixed(0)} %  '
      'power=${power.toStringAsFixed(0)} W',
    );
  });
}

void _publish(MqttClient client, String metric, String value) {
  final payload = MqttClientPayloadBuilder()..addString(value);
  client.publishMessage(
    '$prefix/$metric',
    MqttQos.atMostOnce,
    payload.payload!,
  );
}

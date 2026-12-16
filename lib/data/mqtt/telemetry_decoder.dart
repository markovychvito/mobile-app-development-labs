import 'dart:convert';

import 'package:my_project/domain/models/rack_telemetry.dart';

/// Декодує MQTT-повідомлення (топік + текстовий payload) у [RackTelemetry].
///
/// Підтримувані формати:
/// - `<prefix>/temperature`, `/load`, `/power` з payload `26.5`
///   або `{"value": 26.5}`;
/// - `<prefix>/telemetry` з JSON `{"temperature": 26.5, "load": 18}`.
///
/// Невідомий топік чи зіпсований payload повертає null — такі
/// повідомлення ігноруються і не ламають UI.
abstract final class TelemetryDecoder {
  static RackTelemetry? decode(
    String topic,
    String payload, {
    DateTime? receivedAt,
  }) {
    final json = _tryJson(payload.trim());
    final time = receivedAt ?? DateTime.now();
    final metric = topic.split('/').last;

    if (metric == 'telemetry') {
      if (json is! Map<String, dynamic>) return null;
      final update = RackTelemetry(
        temperature: _toDouble(json['temperature']),
        load: _toDouble(json['load']),
        power: _toDouble(json['power']),
      );
      if (update.temperature == null &&
          update.load == null &&
          update.power == null) {
        return null;
      }
      return RackTelemetry(updatedAt: time).merge(update);
    }

    final value = _toDouble(
      json is Map<String, dynamic> ? json['value'] : json,
    );
    if (value == null) return null;
    return switch (metric) {
      'temperature' => RackTelemetry(temperature: value, updatedAt: time),
      'load' => RackTelemetry(load: value, updatedAt: time),
      'power' => RackTelemetry(power: value, updatedAt: time),
      _ => null,
    };
  }

  static Object? _tryJson(String payload) {
    try {
      return jsonDecode(payload);
    } on FormatException {
      return null;
    }
  }

  static double? _toDouble(Object? value) {
    final number = switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s),
      _ => null,
    };
    return number != null && number.isFinite ? number : null;
  }
}

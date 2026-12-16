import 'package:my_project/domain/models/rack_telemetry.dart';
import 'package:my_project/domain/models/telemetry_status.dart';

/// Контракт джерела телеметрії. Реалізація (MQTT) живе в шарі data,
/// тож UI не залежить від протоколу.
abstract interface class ITelemetryService {
  /// Опис джерела для UI, напр. «broker.hivemq.com · homelab-monitor/rack/+».
  String get source;

  RackTelemetry get latest;

  TelemetryStatus get status;

  /// Кожне нове повідомлення — оновлений знімок усіх показників.
  Stream<RackTelemetry> get telemetry;

  Stream<TelemetryStatus> get statusChanges;

  /// Підключається до брокера й підписується на топік.
  /// Повторний виклик, поки з'єднання є, нічого не робить.
  Future<void> connect();

  Future<void> disconnect();
}

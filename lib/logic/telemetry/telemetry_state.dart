import 'package:equatable/equatable.dart';
import 'package:my_project/domain/models/rack_telemetry.dart';
import 'package:my_project/domain/models/telemetry_status.dart';

/// Знімок панелі «Серверна стійка». Незмінний: кожна зміна — новий
/// об'єкт через [copyWith].
final class TelemetryState extends Equatable {
  const TelemetryState({
    required this.telemetry,
    required this.status,
    required this.source,
    this.isOnline = true,
  });

  final RackTelemetry telemetry;
  final TelemetryStatus status;

  /// Опис джерела, напр. «broker.hivemq.com · homelab-monitor/rack/+».
  final String source;

  /// Чи є мережа на пристрої (без неї MQTT не підключається).
  final bool isOnline;

  TelemetryState copyWith({
    RackTelemetry? telemetry,
    TelemetryStatus? status,
    bool? isOnline,
  }) {
    return TelemetryState(
      telemetry: telemetry ?? this.telemetry,
      status: status ?? this.status,
      source: source,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  @override
  List<Object?> get props => [telemetry, status, source, isOnline];
}

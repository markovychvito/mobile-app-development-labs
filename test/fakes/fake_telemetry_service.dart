import 'dart:async';

import 'package:my_project/domain/models/rack_telemetry.dart';
import 'package:my_project/domain/models/telemetry_status.dart';
import 'package:my_project/domain/services/telemetry_service.dart';

/// Брокер-імітація: тест сам «публікує» показники через [emit].
class FakeTelemetryService implements ITelemetryService {
  final StreamController<RackTelemetry> _telemetry =
      StreamController<RackTelemetry>.broadcast();
  final StreamController<TelemetryStatus> _status =
      StreamController<TelemetryStatus>.broadcast();

  RackTelemetry _latest = RackTelemetry.empty;
  TelemetryStatus _current = TelemetryStatus.disconnected;
  int connectCalls = 0;
  int disconnectCalls = 0;

  bool get hasListeners => _telemetry.hasListener || _status.hasListener;

  void emit(RackTelemetry update) {
    _latest = _latest.merge(update);
    _telemetry.add(_latest);
  }

  @override
  String get source => 'test-broker · homelab-monitor/rack/+';

  @override
  RackTelemetry get latest => _latest;

  @override
  TelemetryStatus get status => _current;

  @override
  Stream<RackTelemetry> get telemetry => _telemetry.stream;

  @override
  Stream<TelemetryStatus> get statusChanges => _status.stream;

  @override
  Future<void> connect() async {
    connectCalls++;
    _setStatus(TelemetryStatus.connected);
  }

  @override
  Future<void> disconnect() async {
    disconnectCalls++;
    _setStatus(TelemetryStatus.disconnected);
  }

  void _setStatus(TelemetryStatus status) {
    _current = status;
    _status.add(status);
  }
}

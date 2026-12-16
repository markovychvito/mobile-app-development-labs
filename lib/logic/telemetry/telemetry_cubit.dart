import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/services/network_monitor.dart';
import 'package:my_project/domain/services/telemetry_service.dart';
import 'package:my_project/logic/common/safe_emit.dart';
import 'package:my_project/logic/telemetry/telemetry_state.dart';

/// Живі показники стійки з MQTT.
///
/// Слухає три потоки: показники, статус з'єднання і мережу. Мережа
/// з'явилась — підключається до брокера, зникла — відключається.
/// Усі підписки та саме з'єднання закриваються в [close].
class TelemetryCubit extends Cubit<TelemetryState> with SafeEmit {
  TelemetryCubit(this._service, this._network)
    : super(
        TelemetryState(
          telemetry: _service.latest,
          status: _service.status,
          source: _service.source,
        ),
      ) {
    _subscriptions = [
      _service.telemetry.listen((t) => emit(state.copyWith(telemetry: t))),
      _service.statusChanges.listen((s) => emit(state.copyWith(status: s))),
      _network.onStatusChanged.listen(_onNetworkChanged),
    ];
    unawaited(_checkNetwork());
  }

  final ITelemetryService _service;
  final INetworkMonitor _network;
  late final List<StreamSubscription<Object?>> _subscriptions;

  Future<void> _checkNetwork() async {
    _onNetworkChanged(await _network.isOnline());
  }

  void _onNetworkChanged(bool isOnline) {
    if (isClosed) return;
    emit(state.copyWith(isOnline: isOnline));
    unawaited(isOnline ? _service.connect() : _service.disconnect());
  }

  @override
  Future<void> close() async {
    await Future.wait([for (final sub in _subscriptions) sub.cancel()]);
    await _service.disconnect();
    return super.close();
  }
}

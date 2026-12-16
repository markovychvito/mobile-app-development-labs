import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/domain/models/rack_telemetry.dart';
import 'package:my_project/domain/models/telemetry_status.dart';
import 'package:my_project/logic/common/toggle_cubit.dart';
import 'package:my_project/logic/network/network_cubit.dart';
import 'package:my_project/logic/telemetry/telemetry_cubit.dart';
import 'package:my_project/logic/telemetry/telemetry_state.dart';

import '../fakes/fake_network_monitor.dart';
import '../fakes/fake_telemetry_service.dart';

void main() {
  blocTest<ToggleCubit, bool>(
    'ToggleCubit перемикає bool',
    build: ToggleCubit.new,
    act: (cubit) => cubit
      ..toggle()
      ..toggle(),
    expect: () => [true, false],
  );

  test('NetworkCubit стежить за мережею і відписується в close', () async {
    final network = FakeNetworkMonitor();
    final cubit = NetworkCubit(network);
    await pumpEventQueue();
    expect(cubit.state, NetworkStatus.online);

    network.setOnline(isOnline: false);
    await pumpEventQueue();
    expect(cubit.state, NetworkStatus.offline);

    await cubit.close();
    expect(network.hasListeners, isFalse);
  });

  test(
    'TelemetryCubit: мережа → MQTT, дані → стан, close → відключення',
    () async {
      final network = FakeNetworkMonitor(isOnline: false);
      final service = FakeTelemetryService();
      final cubit = TelemetryCubit(service, network);
      await pumpEventQueue();
      expect(cubit.state.isOnline, isFalse);
      expect(service.connectCalls, 0);

      network.setOnline(isOnline: true);
      await pumpEventQueue();
      expect(service.connectCalls, 1);
      expect(cubit.state.status, TelemetryStatus.connected);

      service.emit(RackTelemetry(temperature: 30.5, updatedAt: DateTime(2026)));
      await pumpEventQueue();
      expect(cubit.state.telemetry.temperature, 30.5);

      await cubit.close();
      expect(service.hasListeners, isFalse);
      expect(network.hasListeners, isFalse);
      expect(service.status, TelemetryStatus.disconnected);
    },
  );

  test('стани порівнюються за значенням (Equatable)', () {
    const a = TelemetryState(
      telemetry: RackTelemetry.empty,
      status: TelemetryStatus.connected,
      source: 'x',
    );
    expect(a.copyWith(), a);
    expect(a.copyWith(isOnline: false), isNot(a));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/app/app_dependencies.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:my_project/domain/repositories/device_repository.dart';

import 'test_harness.dart';

/// Перший запит падає (немає мережі й кешу), наступні — успішні.
class FlakyDeviceRepository implements IDeviceRepository {
  FlakyDeviceRepository(this._inner);

  final IDeviceRepository _inner;
  int failuresLeft = 1;

  @override
  Future<List<Device>> fetchAll(String ownerId) async {
    if (failuresLeft-- > 0) {
      throw const NetworkException("Немає зв'язку з сервером");
    }
    return _inner.fetchAll(ownerId);
  }

  @override
  Future<Device> add(
    String ownerId, {
    required String name,
    required String location,
    required DeviceType type,
  }) => _inner.add(ownerId, name: name, location: location, type: type);

  @override
  Future<Device> update(String ownerId, Device device) =>
      _inner.update(ownerId, device);

  @override
  Future<void> delete(String ownerId, String deviceId) =>
      _inner.delete(ownerId, deviceId);
}

void main() {
  testWidgets('error state offers a retry that loads the data', (tester) async {
    final base = await createDependencies();
    await seedUser(base, deviceNames: ['pi-node-01']);
    final deps = AppDependencies(
      authRepository: base.authRepository,
      deviceRepository: FlakyDeviceRepository(base.deviceRepository),
      networkMonitor: base.networkMonitor,
      telemetryService: base.telemetryService,
      flashlight: base.flashlight,
    );

    await pumpApp(tester, deps);
    expect(find.text('Не вдалося завантажити дані'), findsOne);
    expect(find.text("Немає зв'язку з сервером"), findsOne);

    await tapAndSettle(tester, find.text('Спробувати знову'));
    expect(find.text('Не вдалося завантажити дані'), findsNothing);
    expect(find.text('pi-node-01'), findsOne);
  });
}

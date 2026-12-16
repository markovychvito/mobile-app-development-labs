import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/app/app_dependencies.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:my_project/logic/dashboard/dashboard_cubit.dart';
import 'package:my_project/logic/dashboard/dashboard_state.dart';

import '../ui/load_error_retry_test.dart' show FlakyDeviceRepository;
import '../ui/test_harness.dart';

/// Бізнес-логіка головного екрана тестується без жодного віджета.
void main() {
  late AppDependencies deps;

  setUp(() async {
    deps = await createDependencies();
    await seedUser(deps, deviceNames: ['pi-node-01']);
  });

  DashboardCubit build() =>
      DashboardCubit(deps.authRepository, deps.deviceRepository);

  blocTest<DashboardCubit, DashboardState>(
    'load: Loading → Loaded з пристроями користувача',
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      const DashboardLoading(),
      isA<DashboardLoaded>()
          .having((s) => s.devices.single.name, 'device', 'pi-node-01')
          .having((s) => s.user.email, 'user', testEmail),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'load без сесії → SignedOut',
    setUp: () => deps.authRepository.logout(),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [const DashboardLoading(), const DashboardSignedOut()],
  );

  blocTest<DashboardCubit, DashboardState>(
    'помилка мережі без кешу → Failure з текстом',
    build: () => DashboardCubit(
      deps.authRepository,
      FlakyDeviceRepository(deps.deviceRepository),
    ),
    act: (cubit) => cubit.load(),
    expect: () => [
      const DashboardLoading(),
      const DashboardFailure("Немає зв'язку з сервером"),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'addDevice: isBusy → новий список',
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.addDevice(
        name: 'nas-home',
        location: 'Шафа',
        type: DeviceType.nas,
      );
    },
    // Пропускаємо Loading і Loaded від load().
    skip: 2,
    expect: () => [
      isA<DashboardLoaded>().having((s) => s.isBusy, 'busy', isTrue),
      isA<DashboardLoaded>()
          .having((s) => s.isBusy, 'busy', isFalse)
          .having((s) => s.devices.length, 'count', 2),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'toggle і delete змінюють стан, старий список не мутується',
    build: build,
    act: (cubit) async {
      await cubit.load();
      final before = (cubit.state as DashboardLoaded).devices;
      await cubit.toggle(before.single, isOn: true);
      final toggled = cubit.state as DashboardLoaded;
      expect(toggled.devices.single.isOn, isTrue);
      expect(before.single.isOn, isFalse, reason: 'immutable');
      await cubit.deleteDevice(toggled.devices.single);
    },
    verify: (cubit) {
      expect((cubit.state as DashboardLoaded).devices, isEmpty);
    },
  );
}

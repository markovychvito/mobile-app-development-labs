import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/logic/flashlight/flashlight_cubit.dart';
import 'package:my_project/logic/flashlight/flashlight_state.dart';

import '../fakes/fake_flashlight.dart';

void main() {
  late FakeFlashlight flashlight;

  setUp(() => flashlight = FakeFlashlight());

  blocTest<FlashlightCubit, FlashlightState>(
    'toggle switches the flashlight on and off',
    build: () => FlashlightCubit(flashlight),
    act: (cubit) async {
      await cubit.toggle();
      await cubit.toggle();
    },
    expect: () => const [
      FlashlightState(isBusy: true),
      FlashlightState(isOn: true),
      FlashlightState(isOn: true, isBusy: true),
      FlashlightState(),
    ],
  );

  blocTest<FlashlightCubit, FlashlightState>(
    'unsupported platform becomes a failure state, not a crash',
    build: () => FlashlightCubit(FakeFlashlight(supported: false)),
    act: (cubit) => cubit.toggle(),
    expect: () => const [
      FlashlightState(isBusy: true),
      FlashlightState(failure: 'Ліхтарик працює лише на Android.'),
    ],
  );

  blocTest<FlashlightCubit, FlashlightState>(
    'external change (Android shade) is reflected in the state',
    build: () => FlashlightCubit(flashlight),
    act: (_) => flashlight.switchExternally(isOn: true),
    expect: () => const [FlashlightState(isOn: true)],
  );

  test('close turns the flashlight off and stops listening', () async {
    final cubit = FlashlightCubit(flashlight);
    await cubit.toggle();
    expect(flashlight.hasListeners, isTrue);

    await cubit.close();

    expect(flashlight.isOn, isFalse);
    expect(flashlight.turnOffCalls, 1);
    expect(flashlight.hasListeners, isFalse);
  });
}

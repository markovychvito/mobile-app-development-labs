import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/app/app_dependencies.dart';
import 'package:my_project/logic/auth/auth_form_cubit.dart';
import 'package:my_project/logic/auth/auth_form_state.dart';

import '../fakes/fake_network_monitor.dart';
import '../ui/test_harness.dart';

void main() {
  late AppDependencies deps;

  setUp(() async {
    deps = await createDependencies();
    await seedUser(deps);
    await deps.authRepository.logout();
  });

  const submitting = AuthFormState(status: AuthFormStatus.submitting);

  blocTest<LoginCubit, AuthFormState>(
    'правильний пароль → success',
    build: () => LoginCubit(deps.authRepository, deps.networkMonitor),
    act: (cubit) => cubit.login(email: testEmail, password: testPassword),
    expect: () => [
      submitting,
      const AuthFormState(status: AuthFormStatus.success),
    ],
  );

  blocTest<LoginCubit, AuthFormState>(
    'невірний пароль → failure з повідомленням',
    build: () => LoginCubit(deps.authRepository, deps.networkMonitor),
    act: (cubit) => cubit.login(email: testEmail, password: 'wrong123'),
    expect: () => [
      submitting,
      const AuthFormState(
        status: AuthFormStatus.failure,
        error: 'Невірна пошта або пароль',
      ),
    ],
  );

  blocTest<RegistrationCubit, AuthFormState>(
    'без мережі запит не надсилається → offline',
    build: () => RegistrationCubit(
      deps.authRepository,
      FakeNetworkMonitor(isOnline: false),
    ),
    act: (cubit) => cubit.register(
      name: 'Олена Коваль',
      email: 'olena@mail.com',
      password: testPassword,
    ),
    expect: () => [
      submitting,
      const AuthFormState(status: AuthFormStatus.offline),
    ],
    verify: (_) async {
      expect(await deps.authRepository.currentUser(), isNull);
    },
  );
}

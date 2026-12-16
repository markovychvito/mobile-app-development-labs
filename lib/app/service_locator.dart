import 'package:get_it/get_it.dart';
import 'package:my_project/app/app_dependencies.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';
import 'package:my_project/domain/repositories/device_repository.dart';
import 'package:my_project/domain/services/flashlight.dart';
import 'package:my_project/domain/services/network_monitor.dart';
import 'package:my_project/domain/services/telemetry_service.dart';
import 'package:my_project/logic/auth/auth_form_cubit.dart';
import 'package:my_project/logic/dashboard/dashboard_cubit.dart';
import 'package:my_project/logic/flashlight/flashlight_cubit.dart';
import 'package:my_project/logic/network/network_cubit.dart';
import 'package:my_project/logic/profile/profile_cubit.dart';
import 'package:my_project/logic/startup/startup_cubit.dart';
import 'package:my_project/logic/telemetry/telemetry_cubit.dart';

/// DI-контейнер (Service Locator) на базі get_it.
final GetIt sl = GetIt.instance;

/// Реєструє залежності застосунку.
///
/// * Репозиторії та сервіси — **singleton**: один екземпляр на весь
///   життєвий цикл (одне HTTP-з'єднання, одне MQTT-з'єднання, один кеш).
/// * Cubit-и — **factory**: кожен екран отримує свіжий екземпляр, а
///   BlocProvider закриває його разом з екраном.
///
/// Конструктори Cubit-ів отримують залежності через `sl()`, тому жоден
/// Cubit чи віджет не створює репозиторій сам.
Future<void> registerDependencies(AppDependencies deps) async {
  await sl.reset();
  sl
    ..registerSingleton<IAuthRepository>(deps.authRepository)
    ..registerSingleton<IDeviceRepository>(deps.deviceRepository)
    ..registerSingleton<INetworkMonitor>(deps.networkMonitor)
    ..registerSingleton<ITelemetryService>(deps.telemetryService)
    ..registerSingleton<IFlashlight>(deps.flashlight)
    ..registerFactory<StartupCubit>(() => StartupCubit(sl()))
    ..registerFactory<LoginCubit>(() => LoginCubit(sl(), sl()))
    ..registerFactory<RegistrationCubit>(() => RegistrationCubit(sl(), sl()))
    ..registerFactory<DashboardCubit>(() => DashboardCubit(sl(), sl()))
    ..registerFactory<ProfileCubit>(() => ProfileCubit(sl(), sl()))
    ..registerFactory<NetworkCubit>(() => NetworkCubit(sl()))
    ..registerFactory<TelemetryCubit>(() => TelemetryCubit(sl(), sl()))
    ..registerFactory<FlashlightCubit>(() => FlashlightCubit(sl()));
}

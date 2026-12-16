import 'package:my_project/domain/repositories/auth_repository.dart';
import 'package:my_project/domain/repositories/device_repository.dart';
import 'package:my_project/domain/services/flashlight.dart';
import 'package:my_project/domain/services/network_monitor.dart';
import 'package:my_project/domain/services/telemetry_service.dart';

/// Граф залежностей, зібраний у composition root. Типи полів —
/// абстракції; кожен об'єкт створюється один раз і реєструється
/// в DI-контейнері як singleton (див. service_locator.dart).
class AppDependencies {
  const AppDependencies({
    required this.authRepository,
    required this.deviceRepository,
    required this.networkMonitor,
    required this.telemetryService,
    required this.flashlight,
  });

  final IAuthRepository authRepository;
  final IDeviceRepository deviceRepository;
  final INetworkMonitor networkMonitor;
  final ITelemetryService telemetryService;
  final IFlashlight flashlight;
}

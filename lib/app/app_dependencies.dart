import 'package:my_project/domain/repositories/auth_repository.dart';
import 'package:my_project/domain/repositories/device_repository.dart';
import 'package:my_project/domain/services/network_monitor.dart';
import 'package:my_project/domain/services/telemetry_service.dart';

/// Набір залежностей застосунку. Типи полів — абстракції, тому
/// екрани не знають, яка саме реалізація під ними.
class AppDependencies {
  const AppDependencies({
    required this.authRepository,
    required this.deviceRepository,
    required this.networkMonitor,
    required this.telemetryService,
  });

  final IAuthRepository authRepository;
  final IDeviceRepository deviceRepository;
  final INetworkMonitor networkMonitor;
  final ITelemetryService telemetryService;
}

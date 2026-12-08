import 'package:material_ui/material_ui.dart';
import 'package:my_project/app/app.dart';
import 'package:my_project/app/app_dependencies.dart';
import 'package:my_project/data/mqtt/mqtt_telemetry_service.dart';
import 'package:my_project/data/network/connectivity_network_monitor.dart';
import 'package:my_project/data/session/secure_session_storage.dart';
import 'package:my_project/data/shared_prefs_auth_repository.dart';
import 'package:my_project/data/shared_prefs_device_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: єдине місце, де обираються конкретні реалізації.
/// Решта застосунку працює лише з абстракціями з AppDependencies.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final dependencies = AppDependencies(
    authRepository: SharedPrefsAuthRepository(
      prefs,
      sessionStorage: const SecureSessionStorage(),
    ),
    deviceRepository: SharedPrefsDeviceRepository(prefs),
    networkMonitor: ConnectivityNetworkMonitor(),
    telemetryService: MqttTelemetryService(),
  );
  runApp(HomeLabApp(dependencies: dependencies));
}

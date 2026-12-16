import 'package:my_project/app/api_config.dart';
import 'package:my_project/app/app_dependencies.dart';
import 'package:my_project/data/cache/device_cache.dart';
import 'package:my_project/data/cache/user_cache.dart';
import 'package:my_project/data/flashlight/plugin_flashlight.dart';
import 'package:my_project/data/mqtt/mqtt_telemetry_service.dart';
import 'package:my_project/data/network/connectivity_network_monitor.dart';
import 'package:my_project/data/offline_first_device_repository.dart';
import 'package:my_project/data/remote/api_client.dart';
import 'package:my_project/data/remote/remote_auth_repository.dart';
import 'package:my_project/data/remote/remote_device_repository.dart';
import 'package:my_project/data/session/secure_session_storage.dart';
import 'package:my_project/data/shared_prefs_auth_repository.dart';
import 'package:my_project/data/shared_prefs_device_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dependency Injection: єдине місце, де обирається, ЗВІДКИ беруться дані.
///
/// За замовчуванням — REST API з offline-first кешем. Запуск із
/// `--dart-define=LOCAL_ONLY=true` повертає локальні репозиторії з ЛР3:
/// екрани ті самі, бо залежать лише від інтерфейсів.
AppDependencies buildDependencies(SharedPreferences prefs) {
  const sessions = SecureSessionStorage();
  const localOnly = bool.fromEnvironment('LOCAL_ONLY');

  if (localOnly) {
    return AppDependencies(
      authRepository: SharedPrefsAuthRepository(
        prefs,
        sessionStorage: sessions,
      ),
      deviceRepository: SharedPrefsDeviceRepository(prefs),
      networkMonitor: ConnectivityNetworkMonitor(),
      telemetryService: MqttTelemetryService(),
      flashlight: const PluginFlashlight(),
    );
  }

  final api = ApiClient(
    baseUrl: ApiConfig.baseUrl,
    tokenProvider: () async => (await sessions.read())?.token,
  );
  return AppDependencies(
    authRepository: RemoteAuthRepository(
      api: api,
      sessions: sessions,
      cache: UserCache(prefs),
    ),
    deviceRepository: OfflineFirstDeviceRepository(
      remote: RemoteDeviceRepository(api),
      cache: DeviceCache(prefs),
    ),
    networkMonitor: ConnectivityNetworkMonitor(),
    telemetryService: MqttTelemetryService(),
    flashlight: const PluginFlashlight(),
  );
}

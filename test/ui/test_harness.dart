import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/app/app.dart';
import 'package:my_project/app/app_dependencies.dart';
import 'package:my_project/app/service_locator.dart';
import 'package:my_project/data/shared_prefs_auth_repository.dart';
import 'package:my_project/data/shared_prefs_device_repository.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_flashlight.dart';
import '../fakes/fake_network_monitor.dart';
import '../fakes/fake_telemetry_service.dart';
import '../fakes/in_memory_session_storage.dart';

const String testEmail = 'andrii@homelab.ua';
const String testPassword = 'smart123';

InMemorySessionStorage _sessions = InMemorySessionStorage();

/// Справжні репозиторії поверх in-memory сховищ, без затримки.
/// [resetStorage] = false імітує перезапуск: сховища лишаються тими самими.
/// Мережу й MQTT підміняють фейки, якими керує тест.
Future<AppDependencies> createDependencies({
  bool resetStorage = true,
  FakeNetworkMonitor? network,
  FakeTelemetryService? telemetry,
  FakeFlashlight? flashlight,
}) async {
  if (resetStorage) {
    SharedPreferences.setMockInitialValues({});
    _sessions = InMemorySessionStorage();
  }
  final prefs = await SharedPreferences.getInstance();
  return AppDependencies(
    authRepository: SharedPrefsAuthRepository(
      prefs,
      sessionStorage: _sessions,
      latency: Duration.zero,
    ),
    deviceRepository: SharedPrefsDeviceRepository(
      prefs,
      latency: Duration.zero,
    ),
    networkMonitor: network ?? FakeNetworkMonitor(),
    telemetryService: telemetry ?? FakeTelemetryService(),
    flashlight: flashlight ?? FakeFlashlight(),
  );
}

/// Реєструє тестового користувача (сесія відкрита) і додає пристрої.
Future<void> seedUser(
  AppDependencies deps, {
  List<String> deviceNames = const [],
}) async {
  await deps.authRepository.register(
    name: 'Андрій Шевченко',
    email: testEmail,
    password: testPassword,
  );
  for (final name in deviceNames) {
    await deps.deviceRepository.add(
      testEmail,
      name: name,
      location: 'Кабінет',
      type: DeviceType.raspberryPi,
    );
  }
}

void setScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Реєструє [deps] у DI-контейнері (як main.dart) і запускає застосунок.
Future<void> pumpApp(WidgetTester tester, AppDependencies deps) async {
  setScreenSize(tester, const Size(400, 900));
  await registerDependencies(deps);
  await tester.pumpWidget(const HomeLabApp());
  await tester.pumpAndSettle();
}

Future<void> enterField(WidgetTester tester, String label, String text) {
  return tester.enterText(find.widgetWithText(TextFormField, label), text);
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

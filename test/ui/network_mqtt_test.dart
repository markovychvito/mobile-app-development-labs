import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models/rack_telemetry.dart';

import '../fakes/fake_network_monitor.dart';
import '../fakes/fake_telemetry_service.dart';
import 'test_harness.dart';

const String offlineTitle = "Немає з'єднання з мережею";

void main() {
  late FakeNetworkMonitor network;
  late FakeTelemetryService telemetry;

  setUp(() {
    network = FakeNetworkMonitor();
    telemetry = FakeTelemetryService();
  });

  Future<void> pumpWithUser(WidgetTester tester, {bool loggedIn = true}) async {
    final deps = await createDependencies(
      network: network,
      telemetry: telemetry,
    );
    await seedUser(deps);
    if (!loggedIn) await deps.authRepository.logout();
    await pumpApp(tester, deps);
  }

  testWidgets('login without network is blocked with a SnackBar', (
    tester,
  ) async {
    network = FakeNetworkMonitor(isOnline: false);
    await pumpWithUser(tester, loggedIn: false);

    await enterField(tester, 'Електронна пошта', testEmail);
    await enterField(tester, 'Пароль', testPassword);
    await tapAndSettle(tester, find.text('Увійти'));

    expect(find.textContaining('Немає підключення до інтернету'), findsOne);
    expect(find.text('Моя лабораторія'), findsNothing);
  });

  testWidgets('offline auto-login opens dashboard with a warning', (
    tester,
  ) async {
    network = FakeNetworkMonitor(isOnline: false);
    await pumpWithUser(tester);

    expect(find.text('Моя лабораторія'), findsOne);
    expect(find.text(offlineTitle), findsOne);
    expect(find.text('Немає мережі'), findsOne);
    expect(telemetry.connectCalls, 0);

    // Мережа повернулась — плашка зникає, MQTT підключається.
    network.setOnline(isOnline: true);
    await tester.pumpAndSettle();
    expect(find.text(offlineTitle), findsNothing);
    expect(find.text('MQTT онлайн'), findsOne);
    expect(telemetry.connectCalls, 1);
  });

  testWidgets('losing network in real time shows the banner', (tester) async {
    await pumpWithUser(tester);
    expect(find.text(offlineTitle), findsNothing);

    network.setOnline(isOnline: false);
    await tester.pumpAndSettle();
    expect(find.text(offlineTitle), findsOne);
    expect(telemetry.disconnectCalls, greaterThan(0));
  });

  testWidgets('MQTT messages are shown on the dashboard', (tester) async {
    await pumpWithUser(tester);
    expect(find.text('—'), findsNWidgets(3));

    telemetry.emit(
      RackTelemetry(
        temperature: 27.4,
        load: 42,
        power: 107,
        updatedAt: DateTime(2026, 12, 8, 20, 31, 5),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('27.4 °C'), findsOne);
    expect(find.text('42%'), findsOne);
    expect(find.text('107 Вт'), findsOne);
    expect(find.textContaining('Оновлено о 20:31:05'), findsOne);
  });

  testWidgets('logout asks for confirmation and closes all streams', (
    tester,
  ) async {
    await pumpWithUser(tester);
    expect(network.hasListeners, isTrue);
    expect(telemetry.hasListeners, isTrue);

    await tapAndSettle(tester, find.byTooltip('Профіль'));
    await tapAndSettle(tester, find.text('Вийти з акаунта'));
    expect(find.text('Вийти з акаунта?'), findsOne);

    // «Скасувати» лишає користувача в профілі.
    await tapAndSettle(tester, find.text('Скасувати'));
    expect(find.text('Профіль'), findsOne);

    await tapAndSettle(tester, find.text('Вийти з акаунта'));
    await tapAndSettle(tester, find.widgetWithText(TextButton, 'Вийти'));

    expect(find.text('Вхід'), findsOne);
    // Екрани закрито — жодної «забутої» підписки на потоки.
    expect(network.hasListeners, isFalse);
    expect(telemetry.hasListeners, isFalse);
  });
}

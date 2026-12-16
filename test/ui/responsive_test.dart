import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/app/service_locator.dart';
import 'package:my_project/ui/screens/auth/login_screen.dart';
import 'package:my_project/ui/screens/auth/registration_screen.dart';
import 'package:my_project/ui/screens/dashboard/dashboard_screen.dart';
import 'package:my_project/ui/screens/profile/profile_screen.dart';
import 'package:my_project/ui/theme/app_theme.dart';

import '../fakes/fake_network_monitor.dart';
import 'test_harness.dart';

/// iPhone SE (1st gen), iPhone 8, планшет.
const Map<String, Size> screenSizes = {
  'iPhone SE': Size(320, 568),
  'iPhone 8': Size(375, 667),
  'Tablet': Size(1024, 1366),
};

final Map<String, Widget> screens = {
  'Login': const LoginScreen(),
  'Registration': const RegistrationScreen(),
  'Dashboard': const DashboardScreen(),
  'Profile': const ProfileScreen(),
};

void main() {
  group('Responsive layout (no RenderFlex overflow)', () {
    // Офлайн-режим: червона плашка теж не повинна ламати розмітку.
    for (final isOnline in [true, false]) {
      for (final screen in screens.entries) {
        for (final size in screenSizes.entries) {
          final mode = isOnline ? '' : ' (offline)';
          testWidgets('${screen.key}$mode on ${size.key}', (tester) async {
            final deps = await createDependencies(
              network: FakeNetworkMonitor(isOnline: isOnline),
            );
            await seedUser(
              deps,
              deviceNames: [
                'pi-node-01',
                'Дуже довга назва пристрою 2026',
                'router-main',
                'nas-home',
                'ups-rack',
              ],
            );
            setScreenSize(tester, size.value);
            await registerDependencies(deps);
            await tester.pumpWidget(
              MaterialApp(theme: AppTheme.light, home: screen.value),
            );
            await tester.pumpAndSettle();

            // Overflow під час layout кидає виняток, який тест перехоплює.
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}

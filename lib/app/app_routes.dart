import 'package:material_ui/material_ui.dart';
import 'package:my_project/ui/screens/auth/login_screen.dart';
import 'package:my_project/ui/screens/auth/registration_screen.dart';
import 'package:my_project/ui/screens/dashboard/dashboard_screen.dart';
import 'package:my_project/ui/screens/profile/profile_screen.dart';
import 'package:my_project/ui/screens/startup/startup_screen.dart';

/// Іменовані маршрути (Navigator 1.0). Екрани не отримують залежностей:
/// кожен сам бере свій Cubit із DI-контейнера через BlocProvider.
abstract final class AppRoutes {
  static const String startup = '/';
  static const String login = '/login';
  static const String registration = '/registration';
  static const String dashboard = '/dashboard';
  static const String profile = '/profile';

  static final Map<String, WidgetBuilder> routes = {
    startup: (_) => const StartupScreen(),
    login: (_) => const LoginScreen(),
    registration: (_) => const RegistrationScreen(),
    dashboard: (_) => const DashboardScreen(),
    profile: (_) => const ProfileScreen(),
  };
}

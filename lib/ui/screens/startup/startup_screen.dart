import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/app/app_routes.dart';
import 'package:my_project/app/service_locator.dart';
import 'package:my_project/logic/startup/startup_cubit.dart';
import 'package:my_project/ui/theme/app_spacing.dart';
import 'package:my_project/ui/widgets/app_logo.dart';

/// Перший екран: StartupCubit перевіряє сесію, а екран лише
/// реагує на результат переходом на головний екран або на вхід.
class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StartupCubit>()..checkSession(),
      child: BlocListener<StartupCubit, StartupStatus>(
        listener: (context, status) {
          if (status == StartupStatus.checking) return;
          Navigator.pushReplacementNamed(
            context,
            status == StartupStatus.authenticated
                ? AppRoutes.dashboard
                : AppRoutes.login,
          );
        },
        child: const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppLogo(),
                SizedBox(height: AppSpacing.l),
                CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

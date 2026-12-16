import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/app/app_routes.dart';
import 'package:my_project/app/service_locator.dart';
import 'package:my_project/logic/dashboard/dashboard_cubit.dart';
import 'package:my_project/logic/dashboard/dashboard_state.dart';
import 'package:my_project/logic/flashlight/flashlight_cubit.dart';
import 'package:my_project/logic/network/network_cubit.dart';
import 'package:my_project/logic/telemetry/telemetry_cubit.dart';
import 'package:my_project/ui/screens/dashboard/dashboard_app_bar.dart';
import 'package:my_project/ui/screens/dashboard/dashboard_body.dart';
import 'package:my_project/ui/screens/dashboard/device_actions.dart';
import 'package:my_project/ui/widgets/error_view.dart';
import 'package:my_project/ui/widgets/loading_view.dart';
import 'package:my_project/ui/widgets/offline_aware_body.dart';
import 'package:my_project/ui/widgets/snackbar_extension.dart';

/// Головний екран. Створює Cubit-и екрана (з DI) і закриває їх разом
/// з собою: BlocProvider викликає close(), а той скасовує підписки.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<DashboardCubit>()..load()),
        BlocProvider(create: (_) => sl<NetworkCubit>()),
        BlocProvider(create: (_) => sl<TelemetryCubit>()),
        BlocProvider(create: (_) => sl<FlashlightCubit>()),
      ],
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  Future<void> _openProfile(BuildContext context) async {
    final cubit = context.read<DashboardCubit>();
    await Navigator.pushNamed(context, AppRoutes.profile);
    // Ім'я могло змінитися на екрані профілю — перечитуємо дані.
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardCubit, DashboardState>(
      listener: (context, state) {
        switch (state) {
          case DashboardSignedOut():
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          case DashboardLoaded(:final notice?):
            context.showMessage(notice);
          case _:
            break;
        }
      },
      builder: (context, state) {
        final cubit = context.read<DashboardCubit>();
        final loaded = state is DashboardLoaded ? state : null;
        return Scaffold(
          appBar: DashboardAppBar(
            isBusy: loaded?.isBusy ?? false,
            onProfile: loaded == null ? null : () => _openProfile(context),
          ),
          floatingActionButton: loaded == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: loaded.isBusy ? null : () => addDevice(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Додати пристрій'),
                ),
          body: OfflineAwareBody(
            child: switch (state) {
              DashboardFailure(:final message) => ErrorView(
                message: message,
                onRetry: cubit.load,
              ),
              DashboardLoaded() => DashboardBody(
                state: state,
                onRefresh: cubit.load,
                onOpen: (device) => openDevice(context, device),
                onToggle: (device, isOn) => cubit.toggle(device, isOn: isOn),
              ),
              DashboardLoading() || DashboardSignedOut() => const LoadingView(),
            },
          ),
        );
      },
    );
  }
}

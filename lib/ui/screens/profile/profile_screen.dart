import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/app/app_routes.dart';
import 'package:my_project/app/service_locator.dart';
import 'package:my_project/logic/network/network_cubit.dart';
import 'package:my_project/logic/profile/profile_cubit.dart';
import 'package:my_project/logic/profile/profile_state.dart';
import 'package:my_project/ui/screens/profile/edit_name_dialog.dart';
import 'package:my_project/ui/screens/profile/profile_body.dart';
import 'package:my_project/ui/widgets/confirm_dialog.dart';
import 'package:my_project/ui/widgets/error_view.dart';
import 'package:my_project/ui/widgets/loading_view.dart';
import 'package:my_project/ui/widgets/offline_aware_body.dart';
import 'package:my_project/ui/widgets/snackbar_extension.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ProfileCubit>()..load()),
        BlocProvider(create: (_) => sl<NetworkCubit>()),
      ],
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  Future<void> _editName(BuildContext context, String current) async {
    final cubit = context.read<ProfileCubit>();
    final name = await showEditNameDialog(context, initialName: current);
    if (name != null) await cubit.updateName(name);
  }

  Future<void> _logout(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Вийти з акаунта?',
      message: 'Щоб повернутися, потрібно буде знову ввести пароль.',
      confirmLabel: 'Вийти',
    );
    if (confirmed) await cubit.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: OfflineAwareBody(
        child: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
            switch (state) {
              case ProfileSignedOut():
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              case ProfileLoaded(:final notice?):
                context.showMessage(notice);
              case _:
                break;
            }
          },
          builder: (context, state) => switch (state) {
            ProfileFailure(:final message) => ErrorView(
              message: message,
              onRetry: context.read<ProfileCubit>().load,
            ),
            ProfileLoaded(:final user, :final deviceCount) => ProfileBody(
              user: user,
              deviceCount: deviceCount,
              onEditName: () => _editName(context, user.name),
              onLogout: () => _logout(context),
            ),
            ProfileLoading() || ProfileSignedOut() => const LoadingView(),
          },
        ),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/logic/auth/auth_form_cubit.dart';
import 'package:my_project/logic/auth/auth_form_state.dart';
import 'package:my_project/ui/widgets/snackbar_extension.dart';

/// Одноразові реакції форми на зміну стану: SnackBar без мережі
/// та перехід після успішного входу чи реєстрації.
class AuthFormListener<C extends AuthFormCubit> extends StatelessWidget {
  const AuthFormListener({
    required this.onSuccess,
    required this.child,
    super.key,
  });

  final void Function(BuildContext context) onSuccess;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<C, AuthFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case AuthFormStatus.offline:
            context.showMessage(
              'Немає підключення до інтернету. Увімкніть Wi-Fi або мобільні '
              'дані та спробуйте ще раз.',
            );
          case AuthFormStatus.success:
            onSuccess(context);
          case AuthFormStatus.idle ||
              AuthFormStatus.submitting ||
              AuthFormStatus.failure:
            break;
        }
      },
      child: child,
    );
  }
}

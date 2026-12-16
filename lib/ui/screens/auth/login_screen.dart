import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/app/app_routes.dart';
import 'package:my_project/app/service_locator.dart';
import 'package:my_project/domain/validation/validators.dart';
import 'package:my_project/logic/auth/auth_form_cubit.dart';
import 'package:my_project/logic/auth/auth_form_state.dart';
import 'package:my_project/ui/screens/auth/auth_form_listener.dart';
import 'package:my_project/ui/theme/app_spacing.dart';
import 'package:my_project/ui/widgets/app_text_field.dart';
import 'package:my_project/ui/widgets/auth_layout.dart';
import 'package:my_project/ui/widgets/error_banner.dart';
import 'package:my_project/ui/widgets/link_prompt.dart';
import 'package:my_project/ui/widgets/primary_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: AuthFormListener<LoginCubit>(
        onSuccess: (context) =>
            Navigator.pushReplacementNamed(context, AppRoutes.dashboard),
        child: const _LoginForm(),
      ),
    );
  }
}

/// Stateful лише заради TextEditingController-ів (локальний UI-стан).
/// Стан запиту (спінер, помилка) приходить із LoginCubit.
class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  void _submit() {
    // Невалідна форма блокує операцію: Cubit навіть не викликається.
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LoginCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LoginCubit>().state;
    return Form(
      key: _formKey,
      child: AuthLayout(
        title: 'Вхід',
        subtitle: 'Стежте за своєю домашньою лабораторією звідусіль',
        children: [
          if (state case AuthFormState(
            status: AuthFormStatus.failure,
            :final error?,
          ))
            ErrorBanner(message: error),
          AppTextField(
            controller: _email,
            enabled: !state.isSubmitting,
            label: 'Електронна пошта',
            hint: 'name@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          AppTextField(
            controller: _password,
            enabled: !state.isSubmitting,
            label: 'Пароль',
            icon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: Validators.loginPassword,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.s),
          PrimaryButton(
            label: 'Увійти',
            icon: Icons.login,
            isLoading: state.isSubmitting,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.m),
          LinkPrompt(
            question: 'Немає акаунта?',
            actionLabel: 'Зареєструватися',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.registration),
          ),
        ],
      ),
    );
  }
}

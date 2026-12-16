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

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegistrationCubit>(),
      child: AuthFormListener<RegistrationCubit>(
        // Очищаємо стек: після реєстрації назад на форми не повертаємось.
        onSuccess: (context) => Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.dashboard,
          (route) => false,
        ),
        child: const _RegistrationForm(),
      ),
    );
  }
}

/// Stateful лише заради TextEditingController-ів (локальний UI-стан).
class _RegistrationForm extends StatefulWidget {
  const _RegistrationForm();

  @override
  State<_RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<_RegistrationForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<RegistrationCubit>().register(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RegistrationCubit>().state;
    final enabled = !state.isSubmitting;
    return Form(
      key: _formKey,
      child: AuthLayout(
        title: 'Реєстрація',
        subtitle: 'Створіть акаунт, щоб додати свої сервери',
        children: [
          if (state case AuthFormState(
            status: AuthFormStatus.failure,
            :final error?,
          ))
            ErrorBanner(message: error),
          AppTextField(
            controller: _name,
            enabled: enabled,
            label: "Ім'я",
            icon: Icons.person_outline,
            validator: Validators.name,
          ),
          AppTextField(
            controller: _email,
            enabled: enabled,
            label: 'Електронна пошта',
            hint: 'name@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          AppTextField(
            controller: _password,
            enabled: enabled,
            label: 'Пароль',
            hint: 'Мінімум 8 символів, літери та цифри',
            icon: Icons.lock_outline,
            isPassword: true,
            validator: Validators.password,
          ),
          AppTextField(
            controller: _confirm,
            enabled: enabled,
            label: 'Підтвердіть пароль',
            icon: Icons.lock_reset,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: (value) =>
                Validators.confirmPassword(value, _password.text),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.s),
          PrimaryButton(
            label: 'Створити акаунт',
            icon: Icons.person_add_alt_1,
            isLoading: state.isSubmitting,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.m),
          LinkPrompt(
            question: 'Вже маєте акаунт?',
            actionLabel: 'Увійти',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/logic/common/toggle_cubit.dart';
import 'package:my_project/ui/theme/app_spacing.dart';

/// Уніфіковане текстове поле. Для паролів має кнопку
/// «показати / приховати»; її стан тримає [ToggleCubit], не setState.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    required this.icon,
    this.controller,
    this.hint,
    this.keyboardType,
    this.validator,
    this.onSubmitted,
    this.isPassword = false,
    this.enabled = true,
    this.textInputAction = TextInputAction.next,
    super.key,
  });

  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final bool isPassword;
  final bool enabled;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    if (!isPassword) return _field(obscured: false);
    return BlocProvider(
      create: (_) => ToggleCubit(initial: true),
      child: BlocBuilder<ToggleCubit, bool>(
        builder: (context, obscured) => _field(
          obscured: obscured,
          suffix: IconButton(
            tooltip: obscured ? 'Показати пароль' : 'Приховати пароль',
            onPressed: context.read<ToggleCubit>().toggle,
            icon: Icon(obscured ? Icons.visibility : Icons.visibility_off),
          ),
        ),
      ),
    );
  }

  Widget _field({required bool obscured, Widget? suffix}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        validator: validator,
        onFieldSubmitted: onSubmitted,
        obscureText: obscured,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          errorMaxLines: 2,
          prefixIcon: Icon(icon),
          suffixIcon: suffix,
        ),
      ),
    );
  }
}

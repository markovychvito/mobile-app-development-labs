import 'package:equatable/equatable.dart';

enum AuthFormStatus {
  /// Форма чекає на введення.
  idle,

  /// Запит на сервер у процесі: кнопка показує спінер.
  submitting,

  /// Немає мережі — запит навіть не надсилався.
  offline,

  /// Сервер відмовив (невірний пароль, зайнята пошта…): є [error].
  failure,

  /// Успішний вхід або реєстрація: UI переходить на головний екран.
  success,
}

/// Стан форми входу / реєстрації. Незмінний: `final` поля, `const`
/// конструктор, порівняння за значенням через Equatable.
final class AuthFormState extends Equatable {
  const AuthFormState({this.status = AuthFormStatus.idle, this.error});

  final AuthFormStatus status;
  final String? error;

  bool get isSubmitting => status == AuthFormStatus.submitting;

  @override
  List<Object?> get props => [status, error];
}

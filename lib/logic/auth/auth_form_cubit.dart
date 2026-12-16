import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';
import 'package:my_project/domain/services/network_monitor.dart';
import 'package:my_project/logic/auth/auth_form_state.dart';
import 'package:my_project/logic/common/safe_emit.dart';

/// Спільний сценарій входу й реєстрації:
/// перевірити мережу → викликати репозиторій → видати новий стан.
abstract class AuthFormCubit extends Cubit<AuthFormState> with SafeEmit {
  AuthFormCubit(this.auth, this.network) : super(const AuthFormState());

  final IAuthRepository auth;
  final INetworkMonitor network;

  Future<void> submitWith(Future<void> Function() request) async {
    if (state.isSubmitting) return;
    emit(const AuthFormState(status: AuthFormStatus.submitting));
    if (!await network.isOnline()) {
      emit(const AuthFormState(status: AuthFormStatus.offline));
      return;
    }
    try {
      await request();
      emit(const AuthFormState(status: AuthFormStatus.success));
    } on AppException catch (e) {
      emit(AuthFormState(status: AuthFormStatus.failure, error: e.message));
    }
  }
}

class LoginCubit extends AuthFormCubit {
  LoginCubit(super.auth, super.network);

  Future<void> login({required String email, required String password}) {
    return submitWith(() => auth.login(email: email, password: password));
  }
}

class RegistrationCubit extends AuthFormCubit {
  RegistrationCubit(super.auth, super.network);

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) {
    return submitWith(
      () => auth.register(name: name, email: email, password: password),
    );
  }
}

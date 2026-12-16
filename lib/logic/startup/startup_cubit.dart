import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';
import 'package:my_project/logic/common/safe_emit.dart';

enum StartupStatus { checking, authenticated, unauthenticated }

/// Автологін: перевіряє збережену сесію при старті застосунку.
class StartupCubit extends Cubit<StartupStatus> with SafeEmit {
  StartupCubit(this._auth) : super(StartupStatus.checking);

  final IAuthRepository _auth;

  Future<void> checkSession() async {
    try {
      final user = await _auth.currentUser();
      emit(
        user == null
            ? StartupStatus.unauthenticated
            : StartupStatus.authenticated,
      );
    } on Object {
      emit(StartupStatus.unauthenticated);
    }
  }
}

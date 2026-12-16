import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';
import 'package:my_project/domain/repositories/device_repository.dart';
import 'package:my_project/logic/common/error_message.dart';
import 'package:my_project/logic/common/safe_emit.dart';
import 'package:my_project/logic/profile/profile_state.dart';

/// Профіль: дані користувача, зміна імені, вихід.
class ProfileCubit extends Cubit<ProfileState> with SafeEmit {
  ProfileCubit(this._auth, this._devices) : super(const ProfileLoading());

  final IAuthRepository _auth;
  final IDeviceRepository _devices;

  Future<void> load() async {
    emit(const ProfileLoading());
    try {
      final user = await _auth.currentUser();
      if (user == null) {
        emit(const ProfileSignedOut());
        return;
      }
      final devices = await _devices.fetchAll(user.email);
      emit(ProfileLoaded(user: user, deviceCount: devices.length));
    } on Object catch (e) {
      emit(ProfileFailure(errorMessage(e)));
    }
  }

  Future<void> updateName(String name) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    // Скидаємо попереднє повідомлення, щоб однакова помилка показалась знову.
    emit(current.copyWith());
    try {
      final updated = await _auth.updateName(name);
      emit(current.copyWith(user: updated));
    } on AppException catch (e) {
      emit(current.copyWith(notice: e.message));
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    emit(const ProfileSignedOut());
  }
}

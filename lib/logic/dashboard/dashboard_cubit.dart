import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:my_project/domain/models/device_list.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';
import 'package:my_project/domain/repositories/device_repository.dart';
import 'package:my_project/logic/common/error_message.dart';
import 'package:my_project/logic/common/safe_emit.dart';
import 'package:my_project/logic/dashboard/dashboard_state.dart';

/// Бізнес-логіка головного екрана: завантаження і CRUD пристроїв.
///
/// UI лише викликає методи й перемальовується за новим станом;
/// про репозиторії, мережу та кеш він не знає.
class DashboardCubit extends Cubit<DashboardState> with SafeEmit {
  DashboardCubit(this._auth, this._devices) : super(const DashboardLoading());

  final IAuthRepository _auth;
  final IDeviceRepository _devices;

  /// Read: користувач сесії та його пристрої (із сервера або з кешу).
  /// Повторний виклик (pull-to-refresh) не ховає вже показані дані.
  Future<void> load() async {
    final previous = state;
    emit(
      previous is DashboardLoaded
          ? previous.copyWith(isBusy: previous.isBusy)
          : const DashboardLoading(),
    );
    try {
      final user = await _auth.currentUser();
      if (user == null) {
        emit(const DashboardSignedOut());
        return;
      }
      final devices = await _devices.fetchAll(user.email);
      emit(DashboardLoaded(user: user, devices: devices));
    } on Object catch (e) {
      final message = errorMessage(e);
      emit(
        previous is DashboardLoaded
            ? previous.copyWith(notice: message)
            : DashboardFailure(message),
      );
    }
  }

  Future<void> addDevice({
    required String name,
    required String location,
    required DeviceType type,
  }) {
    return _mutate(
      (owner) =>
          _devices.add(owner, name: name, location: location, type: type),
      (devices, added) => [...devices, added],
    );
  }

  Future<void> updateDevice(Device device) {
    return _mutate(
      (owner) => _devices.update(owner, device),
      (devices, saved) => devices.replacing(saved),
    );
  }

  Future<void> toggle(Device device, {required bool isOn}) {
    return updateDevice(device.copyWith(isOn: isOn));
  }

  Future<void> deleteDevice(Device device) {
    return _mutate<void>(
      (owner) => _devices.delete(owner, device.id),
      (devices, _) => devices.without(device.id),
    );
  }

  /// Спільна схема Create / Update / Delete:
  /// isBusy → запит → новий список або повідомлення про помилку.
  Future<void> _mutate<R>(
    Future<R> Function(String ownerId) request,
    List<Device> Function(List<Device> devices, R result) apply,
  ) async {
    final current = state;
    if (current is! DashboardLoaded || current.isBusy) return;
    emit(current.copyWith(isBusy: true));
    try {
      final result = await request(current.user.email);
      emit(
        current.copyWith(
          devices: apply(current.devices, result),
          isBusy: false,
        ),
      );
    } on AppException catch (e) {
      emit(current.copyWith(isBusy: false, notice: e.message));
    }
  }
}

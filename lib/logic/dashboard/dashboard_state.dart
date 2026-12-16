import 'package:equatable/equatable.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:my_project/domain/models/user.dart';

/// Стани головного екрана. `sealed`: компілятор перевіряє, що UI
/// обробив кожен варіант у `switch`.
sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => const [];
}

/// Перше завантаження (або повтор після помилки).
final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// Немає ні мережі, ні кешу — показуємо помилку з кнопкою повтору.
final class DashboardFailure extends DashboardState {
  const DashboardFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Сесія закінчилась (401 або вихід) — UI веде на екран входу.
final class DashboardSignedOut extends DashboardState {
  const DashboardSignedOut();
}

/// Дані завантажено.
final class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.user,
    required this.devices,
    this.isBusy = false,
    this.notice,
  });

  final User user;
  final List<Device> devices;

  /// Триває зміна (додавання, оновлення, видалення).
  final bool isBusy;

  /// Одноразове повідомлення для SnackBar (помилка операції).
  final String? notice;

  int get onCount => devices.where((device) => device.isOn).length;

  int get locationCount =>
      devices.map((device) => device.location).toSet().length;

  /// [notice] не переноситься: кожне повідомлення показується один раз.
  DashboardLoaded copyWith({
    User? user,
    List<Device>? devices,
    bool? isBusy,
    String? notice,
  }) {
    return DashboardLoaded(
      user: user ?? this.user,
      devices: devices ?? this.devices,
      isBusy: isBusy ?? this.isBusy,
      notice: notice,
    );
  }

  @override
  List<Object?> get props => [user, devices, isBusy, notice];
}

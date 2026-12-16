import 'package:equatable/equatable.dart';
import 'package:my_project/domain/models/user.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => const [];
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Користувач вийшов або сесія закінчилась — UI веде на екран входу.
final class ProfileSignedOut extends ProfileState {
  const ProfileSignedOut();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded({
    required this.user,
    required this.deviceCount,
    this.notice,
  });

  final User user;
  final int deviceCount;

  /// Одноразове повідомлення для SnackBar.
  final String? notice;

  ProfileLoaded copyWith({User? user, String? notice}) {
    return ProfileLoaded(
      user: user ?? this.user,
      deviceCount: deviceCount,
      notice: notice,
    );
  }

  @override
  List<Object?> get props => [user, deviceCount, notice];
}

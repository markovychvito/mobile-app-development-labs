import 'package:equatable/equatable.dart';

/// Стан ліхтарика. [failure] — одноразове повідомлення для діалогу.
class FlashlightState extends Equatable {
  const FlashlightState({this.isOn = false, this.isBusy = false, this.failure});

  final bool isOn;

  /// Нативний виклик ще триває — повторні натискання ігноруються.
  final bool isBusy;
  final String? failure;

  @override
  List<Object?> get props => [isOn, isBusy, failure];
}

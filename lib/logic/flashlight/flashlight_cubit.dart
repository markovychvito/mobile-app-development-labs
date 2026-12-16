import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/services/flashlight.dart';
import 'package:my_project/logic/common/safe_emit.dart';
import 'package:my_project/logic/flashlight/flashlight_state.dart';

/// Логіка пасхалки-ліхтарика. Помилки плагіна не «падають» у UI:
/// вони стають станом із [FlashlightState.failure], і екран показує діалог.
class FlashlightCubit extends Cubit<FlashlightState> with SafeEmit {
  FlashlightCubit(this._flashlight) : super(const FlashlightState()) {
    // Ліхтарик могли вимкнути ззовні (шторка, згортання застосунку).
    _subscription = _flashlight.onStateChanged.listen(
      (isOn) => emit(FlashlightState(isOn: isOn, isBusy: state.isBusy)),
    );
  }

  final IFlashlight _flashlight;
  late final StreamSubscription<bool> _subscription;

  Future<void> toggle() async {
    if (state.isBusy) return;
    emit(FlashlightState(isOn: state.isOn, isBusy: true));
    try {
      emit(FlashlightState(isOn: await _flashlight.toggle()));
    } on FlashlightUnavailableException catch (e) {
      emit(FlashlightState(failure: e.message));
    }
  }

  /// Екран закрито (вихід із акаунта) — ліхтарик не лишається увімкненим.
  @override
  Future<void> close() async {
    await _subscription.cancel();
    await _flashlight.turnOff();
    return super.close();
  }
}

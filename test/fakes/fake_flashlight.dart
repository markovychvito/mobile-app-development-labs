import 'dart:async';

import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/services/flashlight.dart';

/// Ліхтарик без заліза. [supported] = false імітує iOS / Web.
class FakeFlashlight implements IFlashlight {
  FakeFlashlight({this.supported = true});

  final bool supported;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  bool isOn = false;
  int turnOffCalls = 0;

  bool get hasListeners => _controller.hasListener;

  /// Ліхтарик вимкнули ззовні (шторка Android).
  void switchExternally({required bool isOn}) {
    this.isOn = isOn;
    _controller.add(isOn);
  }

  @override
  Future<bool> toggle() async {
    if (!supported) {
      throw const FlashlightUnavailableException(
        'Ліхтарик працює лише на Android.',
        isUnsupportedPlatform: true,
      );
    }
    return isOn = !isOn;
  }

  @override
  Future<void> turnOff() async {
    turnOffCalls++;
    isOn = false;
  }

  @override
  Stream<bool> get onStateChanged => _controller.stream;
}

import 'package:homelab_flashlight/homelab_flashlight.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/services/flashlight.dart';

/// Адаптер плагіна `homelab_flashlight` до контракту [IFlashlight].
///
/// Застосунок імпортує лише Dart-API плагіна (`HomeLabFlashlight`):
/// MethodChannel, EventChannel і Kotlin-код живуть усередині плагіна.
class PluginFlashlight implements IFlashlight {
  const PluginFlashlight();

  @override
  Future<bool> toggle() async {
    try {
      return await HomeLabFlashlight.toggle();
    } on FlashlightException catch (e) {
      throw FlashlightUnavailableException(
        _messageFor(e.error),
        isUnsupportedPlatform: e.error == FlashlightError.unsupportedPlatform,
      );
    }
  }

  @override
  Future<void> turnOff() async {
    try {
      await HomeLabFlashlight.turnOff();
    } on FlashlightException {
      // Ліхтарик і так не працює — вимикати нічого.
    }
  }

  @override
  Stream<bool> get onStateChanged => HomeLabFlashlight.onStateChanged;

  static String _messageFor(FlashlightError error) => switch (error) {
    FlashlightError.unsupportedPlatform =>
      'Ліхтарик працює лише на Android. На цій платформі '
          '(iOS, Web чи ПК) функція не підтримується.',
    FlashlightError.noFlash => 'На цьому пристрої немає спалаху.',
    FlashlightError.cameraUnavailable =>
      'Камера зайнята іншим застосунком. Спробуйте пізніше.',
  };
}

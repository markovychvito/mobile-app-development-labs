import 'package:homelab_api/src/http_utils.dart';

/// Ті самі правила, що й у застосунку: сервер не довіряє клієнту.
abstract final class Validation {
  static const Set<String> deviceTypes = {
    'raspberryPi',
    'miniPc',
    'nas',
    'router',
    'ups',
    'sensor',
  };

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _name = RegExp(r"^[\p{L}' -]{2,50}$", unicode: true);

  static void user({required String name, required String email}) {
    if (!_name.hasMatch(name)) {
      throw const ApiError(400, "Ім'я: лише літери, від 2 до 50 символів");
    }
    if (!_email.hasMatch(email)) {
      throw const ApiError(400, 'Некоректна електронна пошта');
    }
  }

  static void password(String password) {
    final strong =
        password.length >= 8 &&
        password.contains(RegExp('[A-Za-zА-Яа-яІіЇїЄєҐґ]')) &&
        password.contains(RegExp('[0-9]')) &&
        !password.contains(' ');
    if (!strong) {
      throw const ApiError(
        400,
        'Пароль: від 8 символів, літера й цифра, без пробілів',
      );
    }
  }

  static void device({
    required String name,
    required String location,
    required String type,
  }) {
    if (name.length < 2 || name.length > 30) {
      throw const ApiError(400, 'Назва пристрою: від 2 до 30 символів');
    }
    if (location.length < 2 || location.length > 30) {
      throw const ApiError(400, 'Розташування: від 2 до 30 символів');
    }
    if (!deviceTypes.contains(type)) {
      throw ApiError(400, 'Невідомий тип пристрою: $type');
    }
  }
}

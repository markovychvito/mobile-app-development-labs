import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Хешування паролів: SHA-256 від `сіль:пароль`, 10 000 ітерацій.
///
/// Ітерації роблять перебір дорожчим. У реальному продакшені
/// варто взяти спеціалізований алгоритм (bcrypt / Argon2).
abstract final class Passwords {
  static const int _iterations = 10000;

  static String newSalt() {
    final random = Random.secure();
    return base64Url.encode([for (var i = 0; i < 16; i++) random.nextInt(256)]);
  }

  static String hash(String password, String salt) {
    var digest = sha256.convert(utf8.encode('$salt:$password')).bytes;
    for (var i = 1; i < _iterations; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64Url.encode(digest);
  }
}

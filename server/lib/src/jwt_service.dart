import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Мінімальна реалізація JWT (алгоритм HS256).
///
/// Токен = `base64url(header).base64url(payload).base64url(підпис)`,
/// де підпис — HMAC-SHA256 від перших двох частин із секретом сервера.
/// Підробити токен без секрету неможливо, а `exp` обмежує строк дії.
class JwtService {
  JwtService(String secret, {this.lifetime = const Duration(days: 7)})
    : _hmac = Hmac(sha256, utf8.encode(secret));

  final Hmac _hmac;
  final Duration lifetime;

  String sign(String subject, {DateTime? now}) {
    final issuedAt = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    final header = _encode({'alg': 'HS256', 'typ': 'JWT'});
    final payload = _encode({
      'sub': subject,
      'iat': issuedAt,
      'exp': issuedAt + lifetime.inSeconds,
    });
    return '$header.$payload.${_signature('$header.$payload')}';
  }

  /// Повертає `sub` (email) або null, якщо підпис невірний чи строк минув.
  ///
  /// Алгоритм із заголовка свідомо ігнорується: сервер завжди
  /// перевіряє HS256 (захист від атаки `alg: none`).
  String? verify(String token, {DateTime? now}) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final expected = _signature('${parts[0]}.${parts[1]}');
    if (!_safeEquals(expected, parts[2])) return null;
    try {
      final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final payload = jsonDecode(json) as Map<String, dynamic>;
      final nowSeconds = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
      if ((payload['exp'] as int) < nowSeconds) return null;
      return payload['sub'] as String;
    } on FormatException {
      return null;
    }
  }

  String _encode(Map<String, Object> json) =>
      _base64(utf8.encode(jsonEncode(json)));

  String _signature(String input) {
    return _base64(_hmac.convert(utf8.encode(input)).bytes);
  }

  static String _base64(List<int> bytes) {
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  /// Порівняння за сталий час: не підказує, скільки символів збіглося.
  static bool _safeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

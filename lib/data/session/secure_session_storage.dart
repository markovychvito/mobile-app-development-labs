import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/data/session/session.dart';
import 'package:my_project/data/session/session_storage.dart';

/// Зберігає сесію в захищеному сховищі платформи:
/// Android Keystore, iOS Keychain, а у вебі — шифрування WebCrypto.
///
/// На відміну від SharedPreferences, токен тут не лежить відкритим
/// текстом, тому його не прочитати з бекапу чи root-доступом.
class SecureSessionStorage implements ISessionStorage {
  const SecureSessionStorage([this._storage = const FlutterSecureStorage()]);

  static const String _key = 'auth.session';

  final FlutterSecureStorage _storage;

  @override
  Future<Session?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    return Session.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> write(Session session) {
    return _storage.write(key: _key, value: jsonEncode(session.toJson()));
  }

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

import 'dart:convert';

import 'package:my_project/data/remote/dto/user_dto.dart';
import 'package:my_project/domain/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Локальна копія профілю: дозволяє автологін і показ профілю офлайн.
class UserCache {
  const UserCache(this._prefs);

  static const String _key = 'cache.user';

  final SharedPreferences _prefs;

  User? load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    return UserDto.fromJson(jsonDecode(raw) as Map<String, dynamic>).toDomain();
  }

  Future<void> save(User user) {
    return _prefs.setString(
      _key,
      jsonEncode(UserDto.fromDomain(user).toJson()),
    );
  }

  Future<void> clear() => _prefs.remove(_key);
}

import 'package:my_project/data/cache/user_cache.dart';
import 'package:my_project/data/remote/api_client.dart';
import 'package:my_project/data/remote/api_errors.dart';
import 'package:my_project/data/remote/dto/user_dto.dart';
import 'package:my_project/data/session/session.dart';
import 'package:my_project/data/session/session_storage.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/models/user.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';

/// [IAuthRepository] поверх REST API з JWT.
///
/// Токен від сервера зберігається в [ISessionStorage] (Keystore), а
/// профіль — у [UserCache], тож автологін працює і без інтернету.
class RemoteAuthRepository implements IAuthRepository {
  RemoteAuthRepository({
    required this._api,
    required this._sessions,
    required this._cache,
  });

  final ApiClient _api;
  final ISessionStorage _sessions;
  final UserCache _cache;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final json = await _api.post('/auth/register', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    });
    return _startSession(json);
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final json = await _api.post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    return _startSession(json);
  }

  /// Онлайн — свіжий профіль із `/me` (і оновлення кешу).
  /// Офлайн чи збій сервера — профіль із кешу (offline-first).
  /// 401 — токен прострочений або відкликаний: сесію закриваємо.
  @override
  Future<User?> currentUser() async {
    if (await _sessions.read() == null) return null;
    try {
      final user = ApiErrors.parse(await _api.get('/me'), UserDto.fromJson);
      await _cache.save(user.toDomain());
      return user.toDomain();
    } on ApiException catch (e) {
      if (!e.isUnauthorized) return _cache.load();
      await logout();
      return null;
    } on NetworkException {
      return _cache.load();
    }
  }

  @override
  Future<User> updateName(String name) async {
    final json = await _api.patch('/me', {'name': name.trim()});
    final user = ApiErrors.parse(json, UserDto.fromJson).toDomain();
    await _cache.save(user);
    return user;
  }

  @override
  Future<void> logout() async {
    await _sessions.clear();
    await _cache.clear();
  }

  Future<User> _startSession(Object? json) async {
    final response = ApiErrors.parse(json, AuthResponseDto.fromJson);
    final user = response.user.toDomain();
    await _sessions.write(
      Session(
        token: response.token,
        email: user.email,
        createdAt: DateTime.now(),
      ),
    );
    await _cache.save(user);
    return user;
  }
}

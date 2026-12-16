import 'package:homelab_api/src/database.dart';
import 'package:homelab_api/src/http_utils.dart';
import 'package:homelab_api/src/jwt_service.dart';
import 'package:homelab_api/src/passwords.dart';
import 'package:homelab_api/src/validation.dart';
import 'package:shelf/shelf.dart';

/// Реєстрація, вхід і профіль поточного користувача.
class AuthRoutes {
  AuthRoutes(this._db, this._jwt);

  final Database _db;
  final JwtService _jwt;

  /// POST /auth/register → 201 {token, user}
  Future<Response> register(Request request) async {
    final body = await readJson(request);
    final name = requireString(body, 'name');
    final email = requireString(body, 'email').toLowerCase();
    final password = requireString(body, 'password');
    Validation.user(name: name, email: email);
    Validation.password(password);
    if (_db.users.containsKey(email)) {
      throw const ApiError(409, 'Користувач з такою поштою вже існує');
    }

    final salt = Passwords.newSalt();
    final user = {
      'name': name,
      'email': email,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'salt': salt,
      'passwordHash': Passwords.hash(password, salt),
    };
    _db.users[email] = user;
    _db.save();
    return _session(user, status: 201);
  }

  /// POST /auth/login → 200 {token, user} або 401
  Future<Response> login(Request request) async {
    final body = await readJson(request);
    final email = requireString(body, 'email').toLowerCase();
    final password = requireString(body, 'password');
    final user = _db.users[email];
    final valid =
        user != null &&
        Passwords.hash(password, user['salt'] as String) ==
            user['passwordHash'];
    // Однакова відповідь для «немає пошти» і «невірний пароль».
    if (!valid) throw const ApiError(401, 'Невірна пошта або пароль');
    return _session(user);
  }

  /// GET /me
  Response me(Request request, String email) {
    return jsonResponse(publicUser(_userOrThrow(email)));
  }

  /// PATCH /me {name}
  Future<Response> updateMe(Request request, String email) async {
    final user = _userOrThrow(email);
    final name = requireString(await readJson(request), 'name');
    Validation.user(name: name, email: email);
    user['name'] = name;
    _db.save();
    return jsonResponse(publicUser(user));
  }

  Map<String, dynamic> _userOrThrow(String email) {
    final user = _db.users[email];
    if (user == null) throw const ApiError(404, 'Користувача не знайдено');
    return user;
  }

  Response _session(Map<String, dynamic> user, {int status = 200}) {
    final token = _jwt.sign(user['email'] as String);
    return jsonResponse({
      'token': token,
      'user': publicUser(user),
    }, status: status);
  }

  /// Без хешу та солі: вони ніколи не залишають сервер.
  static Map<String, dynamic> publicUser(Map<String, dynamic> user) => {
    'name': user['name'],
    'email': user['email'],
    'createdAt': user['createdAt'],
  };
}

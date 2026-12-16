import 'package:homelab_api/src/auth_routes.dart';
import 'package:homelab_api/src/database.dart';
import 'package:homelab_api/src/device_routes.dart';
import 'package:homelab_api/src/http_utils.dart';
import 'package:homelab_api/src/jwt_service.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

export 'package:homelab_api/src/database.dart';
export 'package:homelab_api/src/jwt_service.dart';

/// Збирає весь API: маршрути + middleware.
Handler createApi(
  Database db,
  JwtService jwt, {
  Duration responseDelay = Duration.zero,
}) {
  final auth = AuthRoutes(db, jwt);
  final devices = DeviceRoutes(db);

  /// Перевіряє заголовок `Authorization: Bearer <jwt>`.
  String requireUser(Request request) {
    final header = request.headers['authorization'] ?? '';
    final token = header.startsWith('Bearer ') ? header.substring(7) : '';
    final email = jwt.verify(token);
    if (email == null || !db.users.containsKey(email)) {
      throw const ApiError(401, 'Сесія завершилась. Увійдіть знову');
    }
    return email;
  }

  final router = Router()
    ..get('/health', (Request _) => jsonResponse({'status': 'ok'}))
    ..post('/auth/register', auth.register)
    ..post('/auth/login', auth.login)
    ..get('/me', (Request r) => auth.me(r, requireUser(r)))
    ..patch('/me', (Request r) => auth.updateMe(r, requireUser(r)))
    ..get('/devices', (Request r) => devices.list(r, requireUser(r)))
    ..post('/devices', (Request r) => devices.create(r, requireUser(r)))
    ..put(
      '/devices/<id>',
      (Request r, String id) => devices.update(r, requireUser(r), id),
    )
    ..delete(
      '/devices/<id>',
      (Request r, String id) => devices.delete(r, requireUser(r), id),
    );

  return const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(cors())
      .addMiddleware(errorHandler())
      .addMiddleware(delay(responseDelay))
      .addHandler(router.call);
}

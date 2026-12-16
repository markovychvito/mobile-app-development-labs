import 'dart:io';

import 'package:homelab_api/homelab_api.dart';
import 'package:shelf/shelf_io.dart' as io;

/// Точка входу. Налаштування — через змінні середовища:
///   PORT                порт (8080)
///   DATA_FILE           файл бази (data/db.json)
///   JWT_SECRET          секрет підпису токенів (обов'язково змінити!)
///   SIMULATED_DELAY_MS  штучна затримка відповідей (0)
Future<void> main() async {
  final env = Platform.environment;
  final port = int.parse(env['PORT'] ?? '8080');
  final secret = env['JWT_SECRET'] ?? 'dev-secret-change-me';
  if (!env.containsKey('JWT_SECRET')) {
    stderr.writeln('УВАГА: JWT_SECRET не задано, використано dev-секрет');
  }

  final db = Database.open(env['DATA_FILE'] ?? 'data/db.json');
  final handler = createApi(
    db,
    JwtService(secret),
    responseDelay: Duration(
      milliseconds: int.parse(env['SIMULATED_DELAY_MS'] ?? '0'),
    ),
  );

  // 0.0.0.0 — слухаємо всі інтерфейси, щоб телефон у мережі бачив сервер.
  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  print('HomeLab API: http://${server.address.host}:${server.port}');
}

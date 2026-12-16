import 'dart:convert';
import 'dart:io';

/// Найпростіше сховище: увесь стан у JSON-файлі.
///
/// Для лабораторної цього досить; у продакшені тут була б
/// PostgreSQL чи SQLite. У Docker файл лежить у volume, тому
/// дані переживають перезапуск контейнера.
class Database {
  Database._(this._file);

  /// Читає стан з [path] (або створює порожній, якщо файлу немає).
  factory Database.open(String path) {
    final db = Database._(File(path));
    db._load();
    return db;
  }

  /// Без файлу — для тестів.
  factory Database.inMemory() => Database._(null);

  final File? _file;

  /// Користувачі за email (з хешем і сіллю пароля).
  final Map<String, Map<String, dynamic>> users = {};

  /// Пристрої за id; поле `owner` — email власника.
  final Map<String, Map<String, dynamic>> devices = {};

  void _load() {
    final file = _file;
    if (file == null || !file.existsSync()) return;
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final user in json['users'] as List<dynamic>) {
      final row = user as Map<String, dynamic>;
      users[row['email'] as String] = row;
    }
    for (final device in json['devices'] as List<dynamic>) {
      final row = device as Map<String, dynamic>;
      devices[row['id'] as String] = row;
    }
  }

  /// Атомарний запис: спершу тимчасовий файл, потім rename,
  /// щоб збій посеред запису не зіпсував базу.
  void save() {
    final file = _file;
    if (file == null) return;
    file.parent.createSync(recursive: true);
    final tmp = File('${file.path}.tmp');
    tmp.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'users': users.values.toList(),
        'devices': devices.values.toList(),
      }),
    );
    tmp.renameSync(file.path);
  }
}

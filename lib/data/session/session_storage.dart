import 'package:my_project/data/session/session.dart';

/// Сховище сесії. Окремий контракт, щоб у тестах замінити
/// захищене сховище платформи на звичайне in-memory.
abstract interface class ISessionStorage {
  Future<Session?> read();

  Future<void> write(Session session);

  Future<void> clear();
}

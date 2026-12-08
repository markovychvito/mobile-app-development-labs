import 'package:my_project/data/session/session.dart';
import 'package:my_project/data/session/session_storage.dart';

/// Замінює захищене сховище платформи, якого немає у тестах.
class InMemorySessionStorage implements ISessionStorage {
  Session? session;

  @override
  Future<Session?> read() async => session;

  @override
  Future<void> write(Session session) async => this.session = session;

  @override
  Future<void> clear() async => session = null;
}

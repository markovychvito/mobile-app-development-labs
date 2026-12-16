import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/data/cache/device_cache.dart';
import 'package:my_project/data/cache/user_cache.dart';
import 'package:my_project/data/offline_first_device_repository.dart';
import 'package:my_project/data/remote/remote_auth_repository.dart';
import 'package:my_project/data/remote/remote_device_repository.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_api.dart';
import '../fakes/in_memory_session_storage.dart';

void main() {
  const owner = 'v@homelab.ua';
  late FakeApi api;
  late InMemorySessionStorage sessions;
  late RemoteAuthRepository auth;
  late OfflineFirstDeviceRepository devices;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    api = FakeApi();
    sessions = InMemorySessionStorage();
    auth = RemoteAuthRepository(
      api: api.client,
      sessions: sessions,
      cache: UserCache(prefs),
    );
    devices = OfflineFirstDeviceRepository(
      remote: RemoteDeviceRepository(api.client),
      cache: DeviceCache(prefs),
    );
  });

  group('RemoteAuthRepository', () {
    test('login stores the JWT and caches the profile', () async {
      final user = await auth.login(email: owner, password: 'smart123');
      expect(user.name, 'Віталій');
      expect(sessions.session?.token, 'jwt-1');
    });

    test('offline auto-login returns the cached profile', () async {
      await auth.login(email: owner, password: 'smart123');
      api.online = false;
      expect((await auth.currentUser())?.email, owner);
    });

    test('401 from the server closes the session', () async {
      await auth.login(email: owner, password: 'smart123');
      api.forcedStatus = 401;
      expect(await auth.currentUser(), isNull);
      expect(sessions.session, isNull);
    });
  });

  group('OfflineFirstDeviceRepository', () {
    Future<void> addPi() => devices.add(
      owner,
      name: 'pi-node-01',
      location: 'Стійка',
      type: DeviceType.raspberryPi,
    );

    test('online data is cached and served when offline', () async {
      await addPi();
      expect(await devices.fetchAll(owner), hasLength(1));

      api.online = false;
      final cached = await devices.fetchAll(owner);
      expect(cached.single.name, 'pi-node-01');
      expect(cached.single.type, DeviceType.raspberryPi);
    });

    test('server 5xx also falls back to the cache', () async {
      await addPi();
      await devices.fetchAll(owner);
      api.forcedStatus = 503;
      expect(await devices.fetchAll(owner), hasLength(1));
    });

    test('offline without any cache reports the error honestly', () async {
      api.online = false;
      await expectLater(
        devices.fetchAll(owner),
        throwsA(isA<NetworkException>()),
      );
    });

    test('changes are not possible offline', () async {
      api.online = false;
      await expectLater(addPi(), throwsA(isA<NetworkException>()));
    });

    test('broken server data becomes a readable error', () async {
      api.devices.add({'id': 1, 'name': null});
      await expectLater(
        devices.fetchAll(owner),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('некоректні дані'),
          ),
        ),
      );
    });
  });
}

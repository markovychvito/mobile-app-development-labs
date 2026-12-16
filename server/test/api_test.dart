import 'dart:convert';

import 'package:homelab_api/homelab_api.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late Handler api;
  late JwtService jwt;

  setUp(() {
    jwt = JwtService('test-secret');
    api = createApi(Database.inMemory(), jwt);
  });

  Future<(int, dynamic)> call(
    String method,
    String path, {
    Object? body,
    String? token,
  }) async {
    final response = await api(
      Request(
        method,
        Uri.parse('http://localhost$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': ?token == null ? null : 'Bearer $token'},
      ),
    );
    final text = await response.readAsString();
    return (response.statusCode, text.isEmpty ? null : jsonDecode(text));
  }

  Future<String> register() async {
    final (status, json) = await call(
      'POST',
      '/auth/register',
      body: {
        'name': 'Віталій',
        'email': 'V@homelab.ua',
        'password': 'smart123',
      },
    );
    expect(status, 201);
    return (json as Map<String, dynamic>)['token'] as String;
  }

  test('register, login and /me', () async {
    final token = await register();
    expect(jwt.verify(token), 'v@homelab.ua');

    final (status, json) = await call(
      'POST',
      '/auth/login',
      body: {'email': 'v@homelab.ua', 'password': 'smart123'},
    );
    expect(status, 200);
    final user = (json as Map<String, dynamic>)['user'] as Map;
    expect(user['name'], 'Віталій');
    expect(user.containsKey('passwordHash'), isFalse);

    final (meStatus, me) = await call('GET', '/me', token: token);
    expect(meStatus, 200);
    expect((me as Map)['email'], 'v@homelab.ua');
  });

  test('errors have proper status codes and messages', () async {
    await register();
    final (dup, dupJson) = await call(
      'POST',
      '/auth/register',
      body: {'name': 'Інший', 'email': 'v@homelab.ua', 'password': 'smart123'},
    );
    expect(dup, 409);
    expect((dupJson as Map)['error'], contains('вже існує'));

    final (wrong, _) = await call(
      'POST',
      '/auth/login',
      body: {'email': 'v@homelab.ua', 'password': 'wrong1234'},
    );
    expect(wrong, 401);
    expect((await call('GET', '/devices')).$1, 401);
    expect((await call('GET', '/devices', token: 'a.b.c')).$1, 401);
    expect((await call('POST', '/auth/login', body: 'oops')).$1, 400);
  });

  test('expired token is rejected', () {
    final old = jwt.sign('v@homelab.ua', now: DateTime(2020));
    expect(jwt.verify(old), isNull);
  });

  test('device CRUD is scoped to the owner', () async {
    final token = await register();
    final (created, device) = await call(
      'POST',
      '/devices',
      token: token,
      body: {'name': 'pi-node-01', 'location': 'Стійка', 'type': 'raspberryPi'},
    );
    expect(created, 201);
    final id = (device as Map)['id'] as String;

    final (updated, json) = await call(
      'PUT',
      '/devices/$id',
      token: token,
      body: {...device, 'isOn': true},
    );
    expect(updated, 200);
    expect((json as Map)['isOn'], isTrue);

    final other = jwt.sign('someone@else.ua');
    expect((await call('DELETE', '/devices/$id', token: other)).$1, 401);

    expect((await call('DELETE', '/devices/$id', token: token)).$1, 204);
    final (_, list) = await call('GET', '/devices', token: token);
    expect(list, isEmpty);
  });
}

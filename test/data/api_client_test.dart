import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_project/data/remote/api_client.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';

ApiClient clientFor(MockClientHandler handler, {String? token}) {
  return ApiClient(
    baseUrl: 'http://api.test',
    tokenProvider: () async => token,
    timeout: const Duration(milliseconds: 200),
    client: MockClient(handler),
  );
}

http.Response json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('2xx: parses JSON and sends the bearer token', () async {
    late http.Request sent;
    final api = clientFor((request) async {
      sent = request;
      return json({'name': 'Віталій'}, 200);
    }, token: 'jwt-123');

    expect(await api.get('/me'), {'name': 'Віталій'});
    expect(sent.headers['authorization'], 'Bearer jwt-123');
    expect(sent.url.toString(), 'http://api.test/me');
  });

  test('4xx: server error message is shown to the user', () async {
    final api = clientFor(
      (_) async => json({'error': 'Користувач з такою поштою вже існує'}, 409),
    );
    await expectLater(
      api.post('/auth/register', {}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'status', 409)
            .having((e) => e.message, 'message', contains('вже існує')),
      ),
    );
  });

  test('5xx and non-JSON bodies get a generic message', () async {
    final api = clientFor(
      (_) async => http.Response('<h1>Bad gateway</h1>', 502),
    );
    await expectLater(
      api.get('/devices'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.isServerError, 'server error', isTrue)
            .having((e) => e.message, 'message', contains('код 502')),
      ),
    );
  });

  test('401 without a body means the session is over', () async {
    final api = clientFor((_) async => http.Response('', 401));
    await expectLater(
      api.get('/me'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.isUnauthorized, 'unauthorized', isTrue)
            .having((e) => e.message, 'message', contains('Сесія')),
      ),
    );
  });

  test('connection errors and timeouts become NetworkException', () async {
    final offline = clientFor((_) => throw http.ClientException('no route'));
    await expectLater(
      offline.get('/devices'),
      throwsA(isA<NetworkException>()),
    );

    final slow = clientFor((_) => Completer<http.Response>().future);
    await expectLater(slow.get('/devices'), throwsA(isA<NetworkException>()));
  });
}

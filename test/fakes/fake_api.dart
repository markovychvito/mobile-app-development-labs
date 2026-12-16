import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_project/data/remote/api_client.dart';

/// Мінімальний «сервер» для тестів репозиторіїв: можна вимкнути
/// мережу ([online] = false) або змусити відповідати певним статусом.
class FakeApi {
  bool online = true;
  int? forcedStatus;
  String token = 'jwt-1';
  final List<Map<String, dynamic>> devices = [];

  late final ApiClient client = ApiClient(
    baseUrl: 'http://api.test',
    tokenProvider: () async => token,
    client: MockClient(_handle),
  );

  static const Map<String, dynamic> user = {
    'name': 'Віталій',
    'email': 'v@homelab.ua',
    'createdAt': '2026-12-08T10:00:00.000Z',
  };

  Future<http.Response> _handle(http.Request request) async {
    if (!online) throw http.ClientException('offline');
    final status = forcedStatus;
    if (status != null) return _json({'error': 'forced'}, status);
    return switch ((request.method, request.url.path)) {
      ('POST', '/auth/login') => _json({'token': token, 'user': user}, 200),
      ('GET', '/me') => _json(user, 200),
      ('GET', '/devices') => _json(devices, 200),
      ('POST', '/devices') => _json(_created(request), 201),
      _ => _json({'error': 'not found'}, 404),
    };
  }

  Map<String, dynamic> _created(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final device = {...body, 'id': 'd${devices.length + 1}', 'isOn': false};
    devices.add(device);
    return device;
  }

  static http.Response _json(Object body, int status) {
    return http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }
}

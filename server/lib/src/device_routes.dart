import 'dart:math';

import 'package:homelab_api/src/database.dart';
import 'package:homelab_api/src/http_utils.dart';
import 'package:homelab_api/src/validation.dart';
import 'package:shelf/shelf.dart';

/// CRUD пристроїв. Користувач бачить і змінює лише власні пристрої:
/// власник визначається з JWT, а не з тіла запиту.
class DeviceRoutes {
  DeviceRoutes(this._db);

  final Database _db;
  final Random _random = Random.secure();

  /// GET /devices
  Response list(Request request, String owner) {
    final devices = [
      for (final device in _db.devices.values)
        if (device['owner'] == owner) _public(device),
    ];
    return jsonResponse(devices);
  }

  /// POST /devices {name, location, type} → 201
  Future<Response> create(Request request, String owner) async {
    final body = await readJson(request);
    final device = <String, dynamic>{
      'id': _newId(),
      'owner': owner,
      ..._fields(body),
      'isOn': false,
    };
    _db.devices[device['id'] as String] = device;
    _db.save();
    return jsonResponse(_public(device), status: 201);
  }

  /// PUT /devices/{id} {name, location, type, isOn}
  Future<Response> update(Request request, String owner, String id) async {
    final device = _ownedOrThrow(owner, id);
    final body = await readJson(request);
    final isOn = body['isOn'];
    if (isOn is! bool) throw const ApiError(400, 'Поле "isOn" має бути bool');
    device
      ..addAll(_fields(body))
      ..['isOn'] = isOn;
    _db.save();
    return jsonResponse(_public(device));
  }

  /// DELETE /devices/{id} → 204
  Response delete(Request request, String owner, String id) {
    _ownedOrThrow(owner, id);
    _db.devices.remove(id);
    _db.save();
    return Response(204);
  }

  Map<String, dynamic> _fields(Map<String, dynamic> body) {
    final name = requireString(body, 'name');
    final location = requireString(body, 'location');
    final type = requireString(body, 'type');
    Validation.device(name: name, location: location, type: type);
    return {'name': name, 'location': location, 'type': type};
  }

  /// Чужий пристрій — теж 404: не розкриваємо, що такий id існує.
  Map<String, dynamic> _ownedOrThrow(String owner, String id) {
    final device = _db.devices[id];
    if (device == null || device['owner'] != owner) {
      throw const ApiError(404, 'Пристрій не знайдено');
    }
    return device;
  }

  String _newId() {
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return '$time-${_random.nextInt(1 << 30).toRadixString(36)}';
  }

  static Map<String, dynamic> _public(Map<String, dynamic> device) => {
    for (final key in ['id', 'name', 'location', 'type', 'isOn'])
      key: device[key],
  };
}

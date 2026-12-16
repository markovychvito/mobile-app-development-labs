import 'package:my_project/data/remote/api_client.dart';
import 'package:my_project/data/remote/api_errors.dart';
import 'package:my_project/data/remote/dto/device_dto.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:my_project/domain/repositories/device_repository.dart';

/// [IDeviceRepository] поверх REST API — той самий контракт, що й у
/// локальної реалізації з ЛР3, тому UI не змінюється.
///
/// `ownerId` серверу не передається: власника сервер бере з JWT,
/// тож підставити чужий id неможливо.
class RemoteDeviceRepository implements IDeviceRepository {
  const RemoteDeviceRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Device>> fetchAll(String ownerId) async {
    final json = await _api.get('/devices');
    return [
      for (final dto in ApiErrors.parseList(json, DeviceDto.fromJson))
        _toDomain(dto),
    ];
  }

  @override
  Future<Device> add(
    String ownerId, {
    required String name,
    required String location,
    required DeviceType type,
  }) async {
    final json = await _api.post('/devices', {
      'name': name.trim(),
      'location': location.trim(),
      'type': type.name,
    });
    return _toDomain(ApiErrors.parse(json, DeviceDto.fromJson));
  }

  @override
  Future<Device> update(String ownerId, Device device) async {
    final body = DeviceDto.fromDomain(device).toJson();
    final json = await _api.put('/devices/${device.id}', body);
    return _toDomain(ApiErrors.parse(json, DeviceDto.fromJson));
  }

  @override
  Future<void> delete(String ownerId, String deviceId) {
    return _api.delete('/devices/$deviceId');
  }

  static Device _toDomain(DeviceDto dto) {
    try {
      return dto.toDomain();
    } on ArgumentError {
      throw ApiErrors.malformed;
    }
  }
}

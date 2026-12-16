import 'package:my_project/data/cache/device_cache.dart';
import 'package:my_project/domain/exceptions/app_exception.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:my_project/domain/models/device_list.dart';
import 'package:my_project/domain/repositories/device_repository.dart';

/// Offline-first декоратор: сам реалізує [IDeviceRepository] і
/// обгортає мережеву реалізацію [remote], додаючи локальний кеш.
///
/// Читання: мережа → зберегти в кеш → віддати. Немає мережі або
/// сервер «лежить» (5xx) → віддати останні збережені дані.
/// Зміни робляться лише онлайн (так дозволяє методичка), після
/// успіху кеш оновлюється, щоб офлайн-дані були актуальними.
class OfflineFirstDeviceRepository implements IDeviceRepository {
  const OfflineFirstDeviceRepository({
    required this._remote,
    required this._cache,
  });

  final IDeviceRepository _remote;
  final DeviceCache _cache;

  @override
  Future<List<Device>> fetchAll(String ownerId) async {
    try {
      final devices = await _remote.fetchAll(ownerId);
      await _cache.save(ownerId, devices);
      return devices;
    } on AppException catch (e) {
      final canUseCache =
          e is NetworkException || (e is ApiException && e.isServerError);
      final cached = _cache.load(ownerId);
      // Кешу ще немає — показати помилку чесно (екран дасть «Повторити»).
      if (!canUseCache || cached == null) rethrow;
      return cached;
    }
  }

  @override
  Future<Device> add(
    String ownerId, {
    required String name,
    required String location,
    required DeviceType type,
  }) async {
    final device = await _remote.add(
      ownerId,
      name: name,
      location: location,
      type: type,
    );
    await _cache.update(ownerId, (devices) => [...devices, device]);
    return device;
  }

  @override
  Future<Device> update(String ownerId, Device device) async {
    final saved = await _remote.update(ownerId, device);
    await _cache.update(ownerId, (devices) => devices.replacing(saved));
    return saved;
  }

  @override
  Future<void> delete(String ownerId, String deviceId) async {
    await _remote.delete(ownerId, deviceId);
    await _cache.update(ownerId, (devices) => devices.without(deviceId));
  }
}

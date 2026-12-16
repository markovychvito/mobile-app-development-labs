import 'dart:convert';

import 'package:my_project/data/remote/dto/device_dto.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Локальна копія останнього успішного списку пристроїв з сервера
/// (окремо для кожного користувача). Формат той самий, що в API.
class DeviceCache {
  const DeviceCache(this._prefs);

  final SharedPreferences _prefs;

  String _key(String ownerId) => 'cache.devices.$ownerId';

  /// null — кешу ще немає (жодного разу не завантажували онлайн).
  List<Device>? load(String ownerId) {
    final raw = _prefs.getString(_key(ownerId));
    if (raw == null) return null;
    return [
      for (final item in jsonDecode(raw) as List<dynamic>)
        DeviceDto.fromJson(item as Map<String, dynamic>).toDomain(),
    ];
  }

  Future<void> save(String ownerId, List<Device> devices) {
    final json = [
      for (final device in devices) DeviceDto.fromDomain(device).toJson(),
    ];
    return _prefs.setString(_key(ownerId), jsonEncode(json));
  }

  /// Застосовує зміну до кешу після успішного запиту на сервер.
  Future<void> update(
    String ownerId,
    List<Device> Function(List<Device> devices) change,
  ) async {
    final cached = load(ownerId);
    if (cached != null) await save(ownerId, change(cached));
  }
}

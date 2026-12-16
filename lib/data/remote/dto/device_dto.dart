import 'package:my_project/domain/models/device.dart';

/// DTO пристрою — JSON-формат API:
/// `{"id", "name", "location", "type": "raspberryPi", "isOn": true}`.
///
/// Мапери [toDomain] / [DeviceDto.fromDomain] відокремлюють формат
/// мережі від доменної моделі: зміна API не зачепить UI.
class DeviceDto {
  const DeviceDto({
    required this.id,
    required this.name,
    required this.location,
    required this.type,
    required this.isOn,
  });

  factory DeviceDto.fromJson(Map<String, dynamic> json) => DeviceDto(
    id: json['id'] as String,
    name: json['name'] as String,
    location: json['location'] as String,
    type: json['type'] as String,
    isOn: json['isOn'] as bool,
  );

  factory DeviceDto.fromDomain(Device device) => DeviceDto(
    id: device.id,
    name: device.name,
    location: device.location,
    type: device.type.name,
    isOn: device.isOn,
  );

  final String id;
  final String name;
  final String location;
  final String type;
  final bool isOn;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'type': type,
    'isOn': isOn,
  };

  /// Невідомий тип (новіша версія сервера) кидає ArgumentError,
  /// який [ApiErrors.parse] перетворить на зрозуміле повідомлення.
  Device toDomain() => Device(
    id: id,
    name: name,
    location: location,
    type: DeviceType.values.byName(type),
    isOn: isOn,
  );
}

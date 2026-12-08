import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/data/mqtt/telemetry_decoder.dart';
import 'package:my_project/domain/models/rack_telemetry.dart';

void main() {
  final time = DateTime(2026, 12, 8, 20, 30);

  RackTelemetry? decode(String metric, String payload) {
    return TelemetryDecoder.decode(
      'homelab-monitor/rack/$metric',
      payload,
      receivedAt: time,
    );
  }

  test('plain number payload is decoded by topic name', () {
    expect(decode('temperature', '26.5')?.temperature, 26.5);
    expect(decode('load', ' 42 ')?.load, 42);
    expect(decode('power', '"86"')?.power, 86);
    expect(decode('temperature', '26.5')?.updatedAt, time);
  });

  test('{"value": x} payload is supported', () {
    expect(decode('temperature', '{"value": 31.2}')?.temperature, 31.2);
  });

  test('combined telemetry JSON fills several metrics', () {
    final result = decode('telemetry', '{"temperature": 27, "load": 15}');
    expect(result?.temperature, 27);
    expect(result?.load, 15);
    expect(result?.power, isNull);
    expect(result?.updatedAt, time);
  });

  test('broken payloads and unknown topics are ignored', () {
    expect(decode('temperature', 'hot'), isNull);
    expect(decode('temperature', ''), isNull);
    expect(decode('temperature', '{"temp": 20}'), isNull);
    expect(decode('telemetry', '[1, 2]'), isNull);
    expect(decode('telemetry', '{"other": 1}'), isNull);
    expect(decode('humidity', '40'), isNull);
  });

  test('merge keeps previous metrics', () {
    final first = decode('temperature', '25')!;
    final merged = first.merge(decode('load', '60')!);
    expect(merged.temperature, 25);
    expect(merged.load, 60);
  });
}

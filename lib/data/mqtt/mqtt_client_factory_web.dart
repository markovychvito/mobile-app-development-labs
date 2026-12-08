import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:my_project/data/mqtt/mqtt_config.dart';

MqttClient createMqttClient(MqttConfig config, String clientId) {
  return MqttBrowserClient.withPort(
    'wss://${config.host}/mqtt',
    clientId,
    config.webSocketPort,
  );
}

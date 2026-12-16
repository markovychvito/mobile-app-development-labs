import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:my_project/data/mqtt/mqtt_config.dart';

MqttClient createMqttClient(MqttConfig config, String clientId) {
  return MqttServerClient.withPort(config.host, clientId, config.tcpPort);
}

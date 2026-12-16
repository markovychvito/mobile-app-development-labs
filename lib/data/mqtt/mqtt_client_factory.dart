// Умовний експорт: у браузері — WebSocket-клієнт, на решті
// платформ — TCP-клієнт (він використовує dart:io, якого у вебі немає).
export 'package:my_project/data/mqtt/mqtt_client_factory_io.dart'
    if (dart.library.js_interop) 'package:my_project/data/mqtt/mqtt_client_factory_web.dart';

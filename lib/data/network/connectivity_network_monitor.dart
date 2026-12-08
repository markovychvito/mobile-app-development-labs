import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:my_project/domain/services/network_monitor.dart';

/// [INetworkMonitor] на основі плагіна connectivity_plus.
///
/// Плагін повідомляє, які мережеві інтерфейси активні (Wi-Fi,
/// мобільні дані, Ethernet…). Порожній список або лише `none`
/// означає, що мережі немає.
class ConnectivityNetworkMonitor implements INetworkMonitor {
  ConnectivityNetworkMonitor([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isOnline() async {
    return _hasNetwork(await _connectivity.checkConnectivity());
  }

  @override
  Stream<bool> get onStatusChanged {
    return _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();
  }

  static bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}

import 'dart:async';

import 'package:my_project/domain/services/network_monitor.dart';

/// Мережа, яку тест може «вимикати» й «вмикати».
class FakeNetworkMonitor implements INetworkMonitor {
  FakeNetworkMonitor({this._isOnline = true});

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  bool _isOnline;

  /// Чи хтось досі підписаний — для перевірки відсутності витоків.
  bool get hasListeners => _controller.hasListener;

  void setOnline({required bool isOnline}) {
    _isOnline = isOnline;
    _controller.add(isOnline);
  }

  @override
  Future<bool> isOnline() async => _isOnline;

  @override
  Stream<bool> get onStatusChanged => _controller.stream;
}

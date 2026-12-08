import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/services/network_monitor.dart';

/// Слухає стан мережі й перебудовує [builder] при кожній зміні.
///
/// Підписка на потік зберігається в [StreamSubscription] і обов'язково
/// скасовується в [State.dispose]: інакше після закриття екрана потік
/// і далі тримав би посилання на State — це витік пам'яті.
class NetworkAware extends StatefulWidget {
  const NetworkAware({required this.monitor, required this.builder, super.key});

  final INetworkMonitor monitor;
  final Widget Function(BuildContext context, bool isOnline) builder;

  @override
  State<NetworkAware> createState() => _NetworkAwareState();
}

class _NetworkAwareState extends State<NetworkAware> {
  StreamSubscription<bool>? _subscription;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _subscription = widget.monitor.onStatusChanged.listen(_update);
    unawaited(_checkNow());
  }

  Future<void> _checkNow() async => _update(await widget.monitor.isOnline());

  void _update(bool isOnline) {
    if (mounted && isOnline != _isOnline) {
      setState(() => _isOnline = isOnline);
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isOnline);
}

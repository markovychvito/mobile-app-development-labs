import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/services/network_monitor.dart';
import 'package:my_project/logic/common/safe_emit.dart';

enum NetworkStatus { unknown, online, offline }

/// Стан мережі для червоної плашки «Немає з'єднання».
///
/// Підписка на потік живе в Cubit, а не у віджеті, і скасовується в
/// [close] — його викликає BlocProvider, коли екран закривається.
class NetworkCubit extends Cubit<NetworkStatus> with SafeEmit {
  NetworkCubit(this._monitor) : super(NetworkStatus.unknown) {
    _subscription = _monitor.onStatusChanged.listen(_update);
    unawaited(_checkNow());
  }

  final INetworkMonitor _monitor;
  late final StreamSubscription<bool> _subscription;

  Future<void> _checkNow() async => _update(await _monitor.isOnline());

  void _update(bool isOnline) {
    emit(isOnline ? NetworkStatus.online : NetworkStatus.offline);
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

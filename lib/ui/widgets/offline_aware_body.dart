import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/services/network_monitor.dart';
import 'package:my_project/ui/widgets/network_aware.dart';
import 'package:my_project/ui/widgets/offline_banner.dart';

/// Тіло екрана з перманентною плашкою «Немає мережі» зверху.
/// [builder] отримує поточний стан мережі, щоб вимикати онлайн-функції.
class OfflineAwareBody extends StatelessWidget {
  const OfflineAwareBody({
    required this.monitor,
    required this.builder,
    super.key,
  });

  final INetworkMonitor monitor;
  final Widget Function(BuildContext context, bool isOnline) builder;

  @override
  Widget build(BuildContext context) {
    return NetworkAware(
      monitor: monitor,
      builder: (context, isOnline) => Column(
        children: [
          OfflineBanner(visible: !isOnline),
          Expanded(child: builder(context, isOnline)),
        ],
      ),
    );
  }
}

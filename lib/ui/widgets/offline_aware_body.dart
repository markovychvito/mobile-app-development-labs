import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/logic/network/network_cubit.dart';
import 'package:my_project/ui/widgets/offline_banner.dart';

/// Тіло екрана з плашкою «Немає мережі» зверху.
/// Стан мережі береться з [NetworkCubit] вище в дереві.
class OfflineAwareBody extends StatelessWidget {
  const OfflineAwareBody({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BlocBuilder<NetworkCubit, NetworkStatus>(
          builder: (context, status) =>
              OfflineBanner(visible: status == NetworkStatus.offline),
        ),
        Expanded(child: child),
      ],
    );
  }
}

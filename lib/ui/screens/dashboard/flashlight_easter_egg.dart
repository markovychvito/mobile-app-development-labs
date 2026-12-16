import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/logic/flashlight/flashlight_cubit.dart';
import 'package:my_project/logic/flashlight/flashlight_state.dart';

/// Пасхалка ЛР7: довге натискання на [child] (заголовок головного
/// екрана) вмикає ліхтарик — підсвітити серверну шафу в темряві.
///
/// Якщо ліхтарик недоступний (iOS, Web, немає спалаху), показує
/// діалог-попередження замість крашу.
class FlashlightEasterEgg extends StatelessWidget {
  const FlashlightEasterEgg({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlashlightCubit, FlashlightState>(
      listenWhen: (_, state) => state.failure != null,
      listener: (context, state) => _showUnavailable(context, state.failure!),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () {
          unawaited(HapticFeedback.mediumImpact());
          unawaited(context.read<FlashlightCubit>().toggle());
        },
        child: child,
      ),
    );
  }

  static Future<void> _showUnavailable(BuildContext context, String message) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.flashlight_off_outlined),
        title: const Text('Ліхтарик недоступний'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Зрозуміло'),
          ),
        ],
      ),
    );
  }
}

/// Кнопка в AppBar, яка з'являється лише при ввімкненому ліхтарику —
/// щоб його було видно і можна було вимкнути одним дотиком.
class FlashlightIndicator extends StatelessWidget {
  const FlashlightIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final isOn = context.select<FlashlightCubit, bool>((c) => c.state.isOn);
    if (!isOn) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Вимкнути ліхтарик',
      icon: const Icon(Icons.flashlight_on),
      onPressed: context.read<FlashlightCubit>().toggle,
    );
  }
}

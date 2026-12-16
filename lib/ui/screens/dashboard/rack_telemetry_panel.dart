import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models/telemetry_status.dart';
import 'package:my_project/logic/telemetry/telemetry_cubit.dart';
import 'package:my_project/logic/telemetry/telemetry_state.dart';
import 'package:my_project/ui/theme/app_colors.dart';
import 'package:my_project/ui/theme/app_spacing.dart';
import 'package:my_project/ui/widgets/section_title.dart';
import 'package:my_project/ui/widgets/stat_tile.dart';
import 'package:my_project/ui/widgets/stats_row.dart';
import 'package:my_project/ui/widgets/status_chip.dart';

/// Живі показники стійки з MQTT.
///
/// Stateless: усі підписки на потоки живуть у [TelemetryCubit], а
/// панель лише перемальовується, коли той видає новий стан.
class RackTelemetryPanel extends StatelessWidget {
  const RackTelemetryPanel({super.key});

  static (String, Color) _statusView(TelemetryState state) {
    return switch (state.status) {
      _ when !state.isOnline => ('Немає мережі', AppColors.danger),
      TelemetryStatus.connected => ('MQTT онлайн', AppColors.online),
      TelemetryStatus.connecting => ('Підключення…', AppColors.warning),
      TelemetryStatus.disconnected => ('Офлайн', AppColors.offline),
    };
  }

  static String _caption(TelemetryState state) {
    return switch (state.telemetry.updatedAt) {
      final time? => 'Оновлено о ${_formatTime(time)} · ${state.source}',
      null => 'Очікуємо дані з ${state.source}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TelemetryCubit>().state;
    final telemetry = state.telemetry;
    final (label, color) = _statusView(state);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Серверна стійка',
          trailing: StatusChip(label: label, color: color),
        ),
        StatsRow(
          children: [
            StatTile(
              icon: Icons.thermostat,
              value: _format(telemetry.temperature, ' °C'),
              label: 'Температура',
            ),
            StatTile(
              icon: Icons.memory,
              value: _format(telemetry.load, '%', digits: 0),
              label: 'Навантаження',
            ),
            StatTile(
              icon: Icons.bolt,
              value: _format(telemetry.power, ' Вт', digits: 0),
              label: 'Споживання',
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s),
          child: Text(
            _caption(state),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }

  static String _format(double? value, String unit, {int digits = 1}) {
    return value == null ? '—' : '${value.toStringAsFixed(digits)}$unit';
  }

  static String _formatTime(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }
}

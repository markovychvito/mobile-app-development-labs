import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models/rack_telemetry.dart';
import 'package:my_project/domain/models/telemetry_status.dart';
import 'package:my_project/domain/services/telemetry_service.dart';
import 'package:my_project/ui/theme/app_colors.dart';
import 'package:my_project/ui/theme/app_spacing.dart';
import 'package:my_project/ui/widgets/section_title.dart';
import 'package:my_project/ui/widgets/stat_tile.dart';
import 'package:my_project/ui/widgets/stats_row.dart';
import 'package:my_project/ui/widgets/status_chip.dart';

/// Живі показники стійки з MQTT.
///
/// Віджет лише підписується на потоки [ITelemetryService]; протокол
/// інкапсульовано в сервісі. Обидві підписки скасовуються в dispose.
class RackTelemetryPanel extends StatefulWidget {
  const RackTelemetryPanel({
    required this.service,
    required this.isOnline,
    super.key,
  });

  final ITelemetryService service;
  final bool isOnline;

  @override
  State<RackTelemetryPanel> createState() => _RackTelemetryPanelState();
}

class _RackTelemetryPanelState extends State<RackTelemetryPanel> {
  StreamSubscription<RackTelemetry>? _telemetrySub;
  StreamSubscription<TelemetryStatus>? _statusSub;
  late RackTelemetry _telemetry = widget.service.latest;
  late TelemetryStatus _status = widget.service.status;

  @override
  void initState() {
    super.initState();
    _telemetrySub = widget.service.telemetry.listen(
      (telemetry) => setState(() => _telemetry = telemetry),
    );
    _statusSub = widget.service.statusChanges.listen(
      (status) => setState(() => _status = status),
    );
    _syncConnection();
  }

  @override
  void didUpdateWidget(RackTelemetryPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOnline != widget.isOnline) _syncConnection();
  }

  /// Мережа з'явилась — підключаємось; зникла — закриваємо з'єднання.
  void _syncConnection() {
    unawaited(
      widget.isOnline ? widget.service.connect() : widget.service.disconnect(),
    );
  }

  @override
  void dispose() {
    unawaited(_telemetrySub?.cancel());
    unawaited(_statusSub?.cancel());
    unawaited(widget.service.disconnect());
    super.dispose();
  }

  (String, Color) get _statusView => switch (_status) {
    _ when !widget.isOnline => ('Немає мережі', AppColors.danger),
    TelemetryStatus.connected => ('MQTT онлайн', AppColors.online),
    TelemetryStatus.connecting => ('Підключення…', AppColors.warning),
    TelemetryStatus.disconnected => ('Офлайн', AppColors.offline),
  };

  String get _caption {
    final source = widget.service.source;
    return switch (_telemetry.updatedAt) {
      final time? => 'Оновлено о ${_formatTime(time)} · $source',
      null => 'Очікуємо дані з $source',
    };
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = _statusView;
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
              value: _format(_telemetry.temperature, ' °C'),
              label: 'Температура',
            ),
            StatTile(
              icon: Icons.memory,
              value: _format(_telemetry.load, '%', digits: 0),
              label: 'Навантаження',
            ),
            StatTile(
              icon: Icons.bolt,
              value: _format(_telemetry.power, ' Вт', digits: 0),
              label: 'Споживання',
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s),
          child: Text(
            _caption,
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

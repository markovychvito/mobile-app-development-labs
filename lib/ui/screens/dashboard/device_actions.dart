import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:my_project/ui/screens/dashboard/device_form_result.dart';
import 'package:my_project/ui/screens/dashboard/device_form_sheet.dart';
import 'package:my_project/ui/widgets/confirm_dialog.dart';

/// Відкриває форму наявного пристрою. Якщо обрано видалення —
/// додатково просить підтвердження; без нього повертає null.
Future<DeviceFormResult?> showDeviceActions(
  BuildContext context,
  Device device,
) async {
  final result = await showDeviceFormSheet(context, initial: device);
  if (result is! DeviceFormDeleted) return result;
  if (!context.mounted) return null;
  final confirmed = await showConfirmDialog(
    context,
    title: 'Видалити пристрій?',
    message: '«${device.name}» буде видалено без можливості відновлення.',
    confirmLabel: 'Видалити',
  );
  return confirmed ? result : null;
}

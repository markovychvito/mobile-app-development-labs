import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models/device.dart';
import 'package:my_project/logic/dashboard/dashboard_cubit.dart';
import 'package:my_project/ui/screens/dashboard/device_form_result.dart';
import 'package:my_project/ui/screens/dashboard/device_form_sheet.dart';
import 'package:my_project/ui/widgets/confirm_dialog.dart';

/// Діалоги пристроїв. UI лише збирає введення користувача і передає
/// його в [DashboardCubit]; запити до репозиторію робить Cubit.

/// Create: форма нового пристрою → `addDevice`.
Future<void> addDevice(BuildContext context) async {
  final cubit = context.read<DashboardCubit>();
  final result = await showDeviceFormSheet(context);
  if (result is! DeviceFormSaved) return;
  await cubit.addDevice(
    name: result.name,
    location: result.location,
    type: result.type,
  );
}

/// Update / Delete: форма наявного пристрою. Видалення — лише після
/// підтвердження в діалозі.
Future<void> openDevice(BuildContext context, Device device) async {
  final cubit = context.read<DashboardCubit>();
  final result = await showDeviceFormSheet(context, initial: device);
  switch (result) {
    case final DeviceFormSaved saved:
      await cubit.updateDevice(saved.applyTo(device));
    case DeviceFormDeleted():
      if (!context.mounted) return;
      final confirmed = await showConfirmDialog(
        context,
        title: 'Видалити пристрій?',
        message: '«${device.name}» буде видалено без можливості відновлення.',
        confirmLabel: 'Видалити',
      );
      if (confirmed) await cubit.deleteDevice(device);
    case null:
      return;
  }
}

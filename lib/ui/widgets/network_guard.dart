import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/services/network_monitor.dart';
import 'package:my_project/ui/widgets/snackbar_extension.dart';

/// Блокує дію без інтернету: якщо мережі немає, показує SnackBar
/// і повертає false, тож запит навіть не надсилається.
Future<bool> ensureOnline(BuildContext context, INetworkMonitor monitor) async {
  if (await monitor.isOnline()) return true;
  if (context.mounted) {
    context.showMessage(
      'Немає підключення до інтернету. Увімкніть Wi-Fi або мобільні '
      'дані та спробуйте ще раз.',
    );
  }
  return false;
}

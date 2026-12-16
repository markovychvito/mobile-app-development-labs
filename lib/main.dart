import 'package:material_ui/material_ui.dart';
import 'package:my_project/app/app.dart';
import 'package:my_project/app/composition.dart';
import 'package:my_project/app/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Точка входу: один раз будує граф залежностей і реєструє його в DI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await registerDependencies(buildDependencies(prefs));
  runApp(const HomeLabApp());
}

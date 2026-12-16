import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_flashlight.dart';
import 'test_harness.dart';

void main() {
  final title = find.text('Моя лабораторія');

  testWidgets('long press on the title toggles the flashlight', (tester) async {
    final flashlight = FakeFlashlight();
    final deps = await createDependencies(flashlight: flashlight);
    await seedUser(deps);
    await pumpApp(tester, deps);

    expect(find.byIcon(Icons.flashlight_on), findsNothing);
    await tester.longPress(title);
    await tester.pumpAndSettle();

    expect(flashlight.isOn, isTrue);
    expect(find.byIcon(Icons.flashlight_on), findsOneWidget);

    // Кнопка-індикатор в AppBar вимикає ліхтарик.
    await tapAndSettle(tester, find.byTooltip('Вимкнути ліхтарик'));
    expect(flashlight.isOn, isFalse);
    expect(find.byIcon(Icons.flashlight_on), findsNothing);
  });

  testWidgets('unsupported platform shows a warning dialog', (tester) async {
    final deps = await createDependencies(
      flashlight: FakeFlashlight(supported: false),
    );
    await seedUser(deps);
    await pumpApp(tester, deps);

    await tester.longPress(title);
    await tester.pumpAndSettle();

    expect(find.text('Ліхтарик недоступний'), findsOneWidget);
    expect(find.text('Ліхтарик працює лише на Android.'), findsOneWidget);

    await tapAndSettle(tester, find.text('Зрозуміло'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a plain tap does nothing (it is a secret)', (tester) async {
    final flashlight = FakeFlashlight();
    final deps = await createDependencies(flashlight: flashlight);
    await seedUser(deps);
    await pumpApp(tester, deps);

    await tapAndSettle(tester, title);
    expect(flashlight.isOn, isFalse);
  });
}

// U25: the save button of "Utensil bearbeiten" reads "Speichern".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

void main() {
  testWidgets('U25: the button reads "Speichern", not "Bearbeiten"', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Sieb', grams: 300);
    await openPage(tester, setup);
    await openEditSheet(tester, name: 'Sieb');

    expect(find.widgetWithText(FilledButton, 'Speichern'), findsOneWidget);
    expect(find.text('Bearbeiten'), findsNothing);
  });
}

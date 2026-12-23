// U17: a tap on a tile opens "Utensil bearbeiten", which holds
// "Utensil löschen".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';

import 'acceptance_harness.dart';
import 'rueckfrage_harness.dart';
import 'tile_harness.dart';

void main() {
  testWidgets('U17: a tap opens the edit sheet in the layout of U18', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(), id: 'pot-24');
    await seedPot24(tester, setup, imagePath: full);
    await openPage(tester, setup);
    expect(menuButton(), findsNothing, reason: 'no menu on the tile');

    await openEditSheet(tester, name: potName);

    expect(find.text('Utensil bearbeiten'), findsOneWidget);
    final sheetPhoto = find.byType(AppCachedNetworkImage).last;
    final other = find.text('Anderes Foto');
    final nameField = find.widgetWithText(TextField, 'Name');
    final weightField = find.widgetWithText(TextField, 'Leer, in g');
    final save = find.widgetWithText(FilledButton, 'Speichern');
    final delete = find.text('Utensil löschen');
    expect(other, findsOneWidget, reason: 'the button "Anderes Foto"');
    expect(nameField, findsOneWidget);
    expect(weightField, findsOneWidget);
    expect(save, findsOneWidget, reason: 'the button to save, as today');
    expect(delete, findsOneWidget, reason: '"Utensil löschen" in the sheet');
    expect(
      tester.widget<TextField>(nameField).controller?.text,
      potName,
      reason: 'the name stands in the field',
    );
    expect(tester.widget<TextField>(weightField).controller?.text, '850');
    final order = [
      tester.getRect(sheetPhoto).top,
      tester.getRect(other).top,
      tester.getRect(nameField).top,
      tester.getRect(save).top,
      tester.getRect(delete).top,
    ];
    expect(
      order,
      orderedEquals([...order]..sort()),
      reason: 'photo, "Anderes Foto", name and weight, save, delete',
    );
    expect(
      (tester.getRect(nameField).top - tester.getRect(weightField).top).abs(),
      lessThan(2),
      reason: 'name and weight side by side',
    );
  });

  testWidgets('U17: "Utensil löschen" in the sheet asks first (D1)', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await seedPot24(tester, setup);
    await openPage(tester, setup);

    await deleteFromEditSheet(tester);

    expect(find.text('Topf 24 cm löschen?'), findsOneWidget);
    expect(await stored(tester, setup), hasLength(1));
  });
}

// U17: a tap on a tile opens "Utensil bearbeiten", which holds
// "Utensil löschen".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';
import 'rueckfrage_harness.dart';
import 'sheet_harness.dart';
import 'tile_harness.dart';

void main() {
  testWidgets('U17: a tap opens the edit sheet in the layout of U18, with the '
      'photo of the utensil', (tester) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(), id: 'pot-24');
    await seedPot24(tester, setup, imagePath: full);
    await openPage(tester, setup);
    expect(menuButton(), findsNothing, reason: 'no menu on the tile');

    await openEditSheet(tester, name: potName);

    expect(find.text('Utensil bearbeiten'), findsOneWidget);
    expectSheetLayout(
      tester,
      title: 'Utensil bearbeiten',
      save: 'Speichern',
      below: 'Utensil löschen',
    );
    expect(
      tester.widget<TextField>(nameField()).controller?.text,
      potName,
      reason: 'the name stands in the field',
    );
    expect(tester.widget<TextField>(weightField()).controller?.text, '850');
    expect(shownPhoto(), findsOneWidget, reason: 'the photo fills the square');
    expect(
      tester.getRect(shownPhoto()),
      tester.getRect(photoSquare()),
      reason: 'the photo fills the square',
    );
    expect(removeX(), findsOneWidget, reason: 'the x "Foto entfernen"');
    expect(find.text('Utensil löschen'), findsOneWidget);
  });

  testWidgets('U17: the x stands on the top right corner of the photo', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(), id: 'pot-24');
    await seedPot24(tester, setup, imagePath: full);
    await openPage(tester, setup);
    await openEditSheet(tester, name: potName);

    final square = tester.getRect(photoSquare());
    final x = tester.getCenter(removeX());
    expect(x.dx, greaterThan(square.center.dx), reason: 'on the right half');
    expect(x.dy, lessThan(square.center.dy), reason: 'on the top half');
    expect(
      (x - square.topRight).distance,
      lessThan(square.width / 3),
      reason: 'near the top right corner',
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

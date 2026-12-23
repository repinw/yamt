// A device without a camera: the sheet offers only "Galerie", and a tap on the
// empty photo square opens the gallery.
import 'package:flutter_test/flutter_test.dart';

import '../acceptance/acceptance_harness.dart';

void main() {
  testWidgets('without a camera only "Galerie" shows, no "Foto machen"', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    setup.picker.hasCamera = false;
    await openPage(tester, setup);

    await openAddSheet(tester);

    expect(find.text('Galerie'), findsOneWidget);
    expect(find.text('Foto machen'), findsNothing);
  });

  testWidgets('without a camera a tap on the empty square opens the gallery', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    setup.picker.hasCamera = false;
    setup.picker.next = redJpeg();
    await openPage(tester, setup);
    await openAddSheet(tester);

    await tester.tap(find.byKey(photoSquareKey));
    await settle(tester, seconds: 1);

    expect(setup.picker.galleryCalls, 1);
    expect(setup.picker.cameraCalls, 0);
    expect(removeX(), findsOneWidget, reason: 'the picked photo shows');
  });

  testWidgets('with a camera a tap on the empty square opens the camera', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    setup.picker.next = redJpeg();
    await openPage(tester, setup);
    await openAddSheet(tester);

    await tester.tap(find.byKey(photoSquareKey));
    await settle(tester, seconds: 1);

    expect(setup.picker.cameraCalls, 1);
    expect(setup.picker.galleryCalls, 0);
  });
}

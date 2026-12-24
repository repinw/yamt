import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';
import 'photo_http.dart';
import 'sheet_harness.dart';
import 'tile_harness.dart';

void main() {
  testWidgets(
    'U12: a photo that does not load shows the pot icon, then itself',
    (tester) async {
      final setup = await createSetup(tester);
      // Never shown on this device: seeded, not added through the page.
      final path = setup.seedPhoto(redJpeg());
      await tester.runAsync(() => setup.seedUtensil(imagePath: path));

      setup.storage.offline = true;
      await openPage(tester, setup);

      expect(coverUrls(tester), isEmpty);
      expect(potIcons(), findsOneWidget);

      setup.storage.offline = false;
      for (var i = 0; i < 120 && coverUrls(tester).isEmpty; i++) {
        await settle(tester, seconds: 1);
      }

      final url = singleUrl(tester, 'the photo never appeared by itself');
      expect(setup.fake.files, contains(url.replaceFirst(urlOf(''), '')));
    },
  );

  testWidgets('U13: a utensil whose photo is gone shows the pot icon', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    // Never shown on this device: seeded, then removed from storage.
    final full = setup.seedPhoto(redJpeg());
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));
    setup.fake.files.remove(full);
    setup.fake.contents.remove(full);

    await openPage(tester, setup);
    await settle(tester, seconds: 10);

    expect(coverUrls(tester), isEmpty);
    expect(potIcons(), findsOneWidget);
  });

  testWidgets('U13: an old utensil whose photo was never stored shows the '
      'pot icon', (tester) async {
    final setup = await createSetup(tester);
    await tester.runAsync(
      () => setup.seedUtensil(
        imagePath:
            'households/$householdId/kitchen_utensils/pot-1/images/gone.jpg',
      ),
    );

    await openPage(tester, setup);
    await settle(tester, seconds: 10);

    expect(coverUrls(tester), isEmpty);
    expect(potIcons(), findsOneWidget);
  });

  testWidgets('U12: while a photo loads the cover shows the pot, never a '
      'general picture icon, on every opening of the page', (tester) async {
    final setup = await createSetup(tester);
    final path = setup.seedPhoto(redJpeg());
    await tester.runAsync(() => setup.seedUtensil(imagePath: path));

    for (final opening in ['first', 'second']) {
      photoGate = Completer<void>();
      await openPage(tester, setup);

      expect(
        potIcons(),
        findsOneWidget,
        reason: 'the pot while the photo loads, $opening opening',
      );
      expect(
        generalPictureIcon(),
        findsNothing,
        reason: 'no general picture icon, $opening opening',
      );
      expect(find.text('T'), findsNothing, reason: 'no first letter');

      photoGate!.complete();
      await photosShown(tester, 1);
      expect(coverUrls(tester), hasLength(1), reason: 'then the photo');
    }
  });

  testWidgets('U12: in "Utensil bearbeiten" the square shows the pot while '
      'the photo loads, then the photo', (tester) async {
    final setup = await createSetup(tester);
    final path = setup.seedPhoto(redJpeg());
    await tester.runAsync(() => setup.seedUtensil(imagePath: path));
    photoGate = Completer<void>();
    await openPage(tester, setup);

    await openEditSheet(tester);

    expect(
      find.descendant(of: photoSquare(), matching: potIcons()),
      findsOneWidget,
      reason: 'the pot in the square while the photo loads',
    );
    expect(
      find.descendant(of: photoSquare(), matching: generalPictureIcon()),
      findsNothing,
    );

    photoGate!.complete();
    await photosShown(tester, 2);
    expect(shownPhoto(), findsOneWidget, reason: 'then the photo');
  });
}

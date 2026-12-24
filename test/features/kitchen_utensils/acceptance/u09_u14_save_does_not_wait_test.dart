import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('U9: the utensil appears at once while the small picture hangs', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    // The small picture never gets made.
    await openPage(
      tester,
      setup,
      makeThumbnail: (_) => Completer<Uint8List>().future,
    );

    // addUtensil lets 4 s of app time pass after the tap; saving that waits
    // for the small picture would still hang at 15 s.
    await addUtensil(tester, setup, photo: photo);

    expect(find.text('Utensil hinzufügen'), findsNothing);
    expect(find.text(utensilName), findsOneWidget);
    final full = setup.pathOfBytes(photo);
    expect(full, isNotNull, reason: 'the full photo is not stored');
    expect(singleUrl(tester, 'no photo on the tile'), urlOf(full!));
    final stored = (await tester.runAsync(setup.storedUtensils))!;
    expect(stored, hasLength(1), reason: 'the utensil is not saved');
  });

  testWidgets('U14: a photo shown once stays visible offline after restart', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await addUtensil(tester, setup, photo: redJpeg());
    singleUrl(tester, 'shown online');
    await settle(tester);

    // The app is closed; the phone goes into airplane mode; the app opens.
    setup.storage.offline = true;
    await openPage(tester, setup);
    await settle(tester);

    await photosShown(tester, 1);
    singleUrl(tester, 'the tile loses its photo offline');
    expect(potIcons(), findsNothing);

    await openEditSheet(tester);
    await photosShown(tester, 2);
    expect(coverUrls(tester), hasLength(2), reason: 'tile and sheet offline');
    expect(potIcons(), findsNothing);
  });

  testWidgets(
    'U14: a photo never shown shows the pot icon next to a shown one',
    (tester) async {
      final setup = await createSetup(tester);
      await openPage(tester, setup);
      await addUtensil(tester, setup, photo: redJpeg());
      await settle(tester);
      final other = setup.seedPhoto(blueJpeg(), id: 'pot-2');
      await tester.runAsync(
        () => setup.seedUtensil(imagePath: other, id: 'pot-2'),
      );

      setup.storage.offline = true;
      await openPage(tester, setup);
      await settle(tester);

      await photosShown(tester, 1);
      expect(
        coverUrls(tester),
        hasLength(1),
        reason: 'the shown photo stays, the never shown one has no url',
      );
      expect(potIcons(), findsOneWidget);

      setup.storage.offline = false;
      await settleUntil(
        tester,
        () => coverUrls(tester).length == 2,
        maxSeconds: 60,
      );
      expect(
        coverUrls(tester),
        hasLength(2),
        reason: 'the never shown photo appears once the network is back',
      );
    },
  );
}

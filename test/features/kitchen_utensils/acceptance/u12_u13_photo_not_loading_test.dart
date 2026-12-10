import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets(
    'U12: a photo that does not load shows the first letter, then itself',
    (tester) async {
      final setup = await createSetup(tester);
      // Never shown on this device: seeded, not added through the page.
      final path = setup.seedPhoto(redJpeg());
      await tester.runAsync(() => setup.seedUtensil(imagePath: path));

      setup.storage.offline = true;
      await openPage(tester, setup);

      expect(coverUrls(tester).single, isNull);
      expect(initialOnCover(), findsOneWidget);

      setup.storage.offline = false;
      String? url;
      for (var i = 0; i < 120 && url == null; i++) {
        await settle(tester, seconds: 1);
        url = coverUrls(tester).single;
      }

      expect(url, isNotNull, reason: 'the photo never appeared by itself');
      expect(setup.fake.files, contains(url!.replaceFirst(urlOf(''), '')));
    },
  );

  testWidgets('U13: a utensil whose photo is gone shows the first letter', (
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

    expect(coverUrls(tester).single, isNull);
    expect(initialOnCover(), findsOneWidget);
  });

  testWidgets('U13: an old utensil whose photo was never stored shows the '
      'first letter', (tester) async {
    final setup = await createSetup(tester);
    await tester.runAsync(
      () => setup.seedUtensil(
        imagePath:
            'households/$householdId/kitchen_utensils/pot-1/images/gone.jpg',
      ),
    );

    await openPage(tester, setup);
    await settle(tester, seconds: 10);

    expect(coverUrls(tester).single, isNull);
    expect(initialOnCover(), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('U5: a new utensil with a photo gets a small picture too', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    await openPage(tester, setup);

    await addUtensil(tester, setup, photo: photo);
    await settleUntilSmallPicture(tester, setup, photo);

    final full = setup.pathOfBytes(photo);
    expect(full, isNotNull, reason: 'the full photo is not stored');
    final small = setup.besides(full!);
    expect(small, hasLength(1), reason: 'no small picture next to the photo');
    final decoded = decodePicture(setup.fake.contents[small.single]);
    expect(decoded, isNotNull, reason: 'the small picture is no image');
    expect(
      dominantColor(decoded!, decoded.width ~/ 2, decoded.height ~/ 2),
      'red',
    );
    expect(setup.fake.contents[small.single], isNot(photo));
  });

  testWidgets('U5: a new photo from "Foto ändern" gets a small picture too', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await addUtensil(tester, setup, photo: redJpeg());
    final blue = blueJpeg();

    await openEditSheet(tester);
    setup.picker.next = blue;
    await tester.tap(find.text('Foto ändern'));
    await settle(tester, seconds: 1);
    await tester.tap(find.widgetWithText(FilledButton, 'Bearbeiten'));
    await settle(tester);
    await settleUntilSmallPicture(tester, setup, blue);

    final full = setup.pathOfBytes(blue);
    expect(full, isNotNull, reason: 'the new photo is not stored');
    final blueSmall = [
      for (final file in setup.besides(full!))
        if (decodePicture(setup.fake.contents[file]) case final image?)
          if (dominantColor(image, image.width ~/ 2, image.height ~/ 2) ==
              'blue')
            file,
    ];
    expect(blueSmall, hasLength(1), reason: 'no blue small picture stored');
  });

  testWidgets('U5: a utensil without a photo gets no small picture', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);

    await addUtensil(tester, setup);

    expect(find.text(utensilName), findsOneWidget);
    expect(setup.fake.uploads, isEmpty);
    expect(setup.fake.files, isEmpty);
  });

  testWidgets('U11: the small picture is stored next to the full photo', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    await openPage(tester, setup);

    await addUtensil(tester, setup, photo: photo);
    await settleUntilSmallPicture(tester, setup, photo);

    final full = setup.pathOfBytes(photo)!;
    final stored = (await tester.runAsync(setup.storedUtensils))!.single;
    expect(stored['image_storage_path'], full);
    expect(full, startsWith('households/$householdId/kitchen_utensils/'));
    final small = setup.besides(full);
    expect(small, hasLength(1));
    expect(small.single, isNot(full));
    final folder = full.substring(0, full.lastIndexOf('/'));
    expect(
      small.single.substring(0, small.single.lastIndexOf('/')),
      folder,
      reason: 'the small picture is in another folder',
    );
    expect(setup.fake.files, contains(full));
    expect(setup.fake.contents[full], photo);
  });
}

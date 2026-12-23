import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('U6: the list card cover loads the small picture', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    await openPage(tester, setup);
    await addUtensil(tester, setup, photo: photo);
    final full = setup.pathOfBytes(photo)!;

    // U9: right after saving, the cover shows the full photo.
    expect(singleUrl(tester, 'no photo on the tile'), urlOf(full));

    // Once the small picture exists, a page that opens again shows it.
    await settleUntilSmallPicture(tester, setup, photo);
    final small = setup.besides(full).single;
    await openPage(tester, setup);
    expect(singleUrl(tester, 'no photo on the tile'), urlOf(small));
    expect(coverUrls(tester).single, isNot(urlOf(full)));
  });

  testWidgets('U6: the cover in "Utensil bearbeiten" loads the small picture', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    await openPage(tester, setup);
    await addUtensil(tester, setup, photo: photo);
    final full = setup.pathOfBytes(photo)!;
    await settleUntilSmallPicture(tester, setup, photo);
    final small = setup.besides(full).single;
    await openPage(tester, setup);

    await openEditSheet(tester);

    expect(find.text('Utensil bearbeiten'), findsOneWidget);
    expect(coverUrls(tester).last, urlOf(small));
    // The tile and the sheet use the same small picture.
    expect(coverUrls(tester).first, urlOf(small));
  });
}

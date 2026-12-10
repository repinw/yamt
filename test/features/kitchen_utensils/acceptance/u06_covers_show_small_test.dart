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
    final small = setup.besides(full).single;

    expect(coverUrls(tester).single, urlOf(small));
    expect(coverUrls(tester).single, isNot(urlOf(full)));

    // Also when the page opens again on the saved utensil.
    await openPage(tester, setup);
    expect(coverUrls(tester).single, urlOf(small));
  });

  testWidgets('U6: the cover in "Utensil bearbeiten" loads the small picture', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    await openPage(tester, setup);
    await addUtensil(tester, setup, photo: photo);
    final full = setup.pathOfBytes(photo)!;
    final small = setup.besides(full).single;

    await openEditSheet(tester);

    expect(find.text('Utensil bearbeiten'), findsOneWidget);
    expect(coverUrls(tester).last, urlOf(small));
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

/// The path a cover URL points to, or null.
String? _pathOf(String? url) {
  const prefix = 'https://example.test/';
  return url != null && url.startsWith(prefix)
      ? url.substring(prefix.length)
      : null;
}

void main() {
  testWidgets('U1: a new utensil shows its photo in the list', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);

    await addUtensil(tester, setup, photo: redJpeg());

    final url = coverUrls(tester).single;
    expect(url, isNotNull, reason: 'the card cover has no photo');
    expect(setup.fake.files, contains(_pathOf(url)));
  });

  testWidgets('U2: the photo shows in "Utensil bearbeiten"', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await addUtensil(tester, setup, photo: redJpeg());

    await openEditSheet(tester);

    expect(find.text('Utensil bearbeiten'), findsOneWidget);
    final urls = coverUrls(tester);
    expect(urls, hasLength(2));
    expect(urls.last, isNotNull, reason: 'the sheet cover has no photo');
    expect(setup.fake.files, contains(_pathOf(urls.last)));
  });

  testWidgets('U3: the photo shows again after leaving and coming back', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final app = await openPage(tester, setup);
    await addUtensil(tester, setup, photo: redJpeg());

    app.router.go('/away');
    await settle(tester, seconds: 1);
    expect(find.text('away'), findsOneWidget);
    app.router.go('/');
    await settle(tester);

    final url = coverUrls(tester).single;
    expect(url, isNotNull, reason: 'the card cover lost its photo');
    expect(setup.fake.files, contains(_pathOf(url)));
  });

  testWidgets('U3: the photo shows when the page opens on saved data', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await addUtensil(tester, setup, photo: redJpeg());

    await openPage(tester, setup);

    final url = coverUrls(tester).single;
    expect(url, isNotNull);
    expect(setup.fake.files, contains(_pathOf(url)));
  });
}

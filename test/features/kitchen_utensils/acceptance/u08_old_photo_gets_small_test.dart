import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

/// Pumps frames without letting real time pass until a cover has a photo.
String? _firstCoverUrl(WidgetTester tester) {
  return coverUrls(tester).firstOrNull;
}

Future<String?> _waitForFirstUrl(WidgetTester tester) async {
  for (var i = 0; i < 200; i++) {
    final url = _firstCoverUrl(tester);
    if (url != null) return url;
    await tester.pump(const Duration(milliseconds: 5));
  }
  return null;
}

void main() {
  testWidgets('U8: an old photo shows in full and gets a small picture', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    final full = setup.seedPhoto(photo);
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));

    await tester.pumpWidget(buildApp(setup).widget);
    final first = await _waitForFirstUrl(tester);

    expect(first, urlOf(full), reason: 'the old cover shows no full photo');

    await settle(tester);
    await settleUntil(tester, () => setup.besides(full).isNotEmpty);

    final small = setup.besides(full);
    expect(small, hasLength(1), reason: 'no small picture was made');
    expect(setup.fake.files, contains(full));
    expect(setup.fake.contents[full], photo);
    final decoded = decodePicture(setup.fake.contents[small.single]);
    expect(decoded, isNotNull, reason: 'the small picture is no image');
    expect(
      dominantColor(decoded!, decoded.width ~/ 2, decoded.height ~/ 2),
      'red',
    );
  });

  testWidgets('U8: later the cover of the old photo loads the small picture', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg());
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));
    await tester.pumpWidget(buildApp(setup).widget);
    await settle(tester);
    await settleUntil(tester, () => setup.besides(full).isNotEmpty);
    final small = setup.besides(full);
    expect(small, hasLength(1), reason: 'no small picture was made');

    await openPage(tester, setup);

    expect(coverUrls(tester).single, urlOf(small.single));
  });

  testWidgets('U8: the old photo in "Utensil bearbeiten" shows', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg());
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));
    await openPage(tester, setup);

    await openEditSheet(tester);

    expect(find.text('Utensil bearbeiten'), findsOneWidget);
    final url = coverUrls(tester).last;
    expect(url, isNotNull);
    expect([urlOf(full), ...setup.besides(full).map(urlOf)], contains(url));
    expect(setup.besides(full), hasLength(1));
  });
}

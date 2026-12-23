import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';

/// Pumps frames without letting real time pass until a cover has a photo.
String? _firstCoverUrl(WidgetTester tester) {
  return coverUrls(tester).firstOrNull;
}

/// Whether a stored file next to [full] is a 640 x 640 picture.
bool _has640(Setup setup, String full) {
  for (final file in setup.besides(full)) {
    final image = decodePicture(setup.fake.contents[file]);
    if (image != null && image.width == 640 && image.height == 640) {
      return true;
    }
  }
  return false;
}

Future<String?> _waitForFirstUrl(WidgetTester tester) async {
  for (var i = 0; i < 200; i++) {
    final url = _firstCoverUrl(tester);
    if (url != null) return url;
    await tester.pump(const Duration(milliseconds: 5));
  }
  return null;
}

/// The stored files of the old photo [full] and its small pictures.
Set<String> _oldFiles(Setup setup, String full) {
  final base = full.replaceFirst(RegExp(r'\.jpg$'), '');
  return {
    for (final file in setup.fake.files)
      if (file.startsWith(base)) file,
  };
}

/// Seeds a utensil with an old photo and both small pictures stored,
/// replaces the photo, and saves.
Future<(Setup, String)> _replacePhoto(WidgetTester tester) async {
  final setup = await createSetup(tester);
  final full = setup.seedPhoto(redJpeg(1600, 1200));
  setup.seedOldSmall(full);
  await tester.runAsync(() => setup.seedUtensil(imagePath: full));
  await openPage(tester, setup);
  await settleUntil(tester, () => _has640(setup, full));
  expect(_oldFiles(setup, full), hasLength(3), reason: 'photo + two small');

  await openEditSheet(tester);
  await changePhoto(tester, setup, blueJpeg(1600, 1200));
  await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
  await settle(tester);
  await settleUntil(
    tester,
    () => setup.pathOfBytes(blueJpeg(1600, 1200)) != null,
  );
  return (setup, full);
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

  testWidgets('U8: an old 256 small picture counts as none: the full photo '
      'shows, a 640 one is made', (tester) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(1600, 1200));
    setup.seedOldSmall(full);
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));

    await tester.pumpWidget(buildApp(setup).widget);
    final first = await _waitForFirstUrl(tester);

    expect(first, urlOf(full), reason: 'the cover shows no full photo');
    await settleUntil(tester, () => _has640(setup, full));
    expect(_has640(setup, full), isTrue, reason: 'no 640 small picture made');

    // Later the cover loads a small picture that is not the old 256 one.
    await openPage(tester, setup);
    final url = singleUrl(tester, 'no photo on the tile');
    expect(url, isNot(urlOf(full)));
    final shown = url.replaceFirst(urlOf(''), '');
    final image = decodePicture(setup.fake.contents[shown]);
    expect(image?.width, 640, reason: 'the later cover loads the 640 one');
  });

  testWidgets('U8: a utensil with the 640 small picture makes nothing new', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(1600, 1200));
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));
    await tester.pumpWidget(buildApp(setup).widget);
    await settleUntil(tester, () => _has640(setup, full));
    expect(_has640(setup, full), isTrue);
    final files = Set.of(setup.fake.files);
    final uploads = setup.fake.uploads.length;

    await openPage(tester, setup);
    await settle(tester);

    expect(setup.fake.files, files, reason: 'something was stored again');
    expect(setup.fake.uploads.length, uploads);
    final shown = singleUrl(tester, 'no photo on the tile');
    expect(shown, isNot(urlOf(full)), reason: 'the 640 one shows');
  });

  testWidgets('U8: a replaced photo and its small pictures stay stored while '
      '"Rückgängig" is offered, and are gone once the snack bar closes', (
    tester,
  ) async {
    final (setup, full) = await _replacePhoto(tester);

    expect(find.text('Rückgängig'), findsOneWidget);
    expect(
      _oldFiles(setup, full),
      hasLength(3),
      reason: 'photo and both small pictures stay for the undo',
    );

    await tester.pump(const Duration(seconds: 30));
    await settle(tester, seconds: 2);

    expect(find.text('Rückgängig'), findsNothing);
    expect(
      _oldFiles(setup, full),
      isEmpty,
      reason: 'photo and both small names are gone after the snack bar',
    );
  });

  testWidgets('U8: after "Rückgängig" the old small picture is the same '
      'stored file, not made again', (tester) async {
    final (setup, full) = await _replacePhoto(tester);
    final before = _oldFiles(setup, full);
    final contents = {for (final f in before) f: setup.fake.contents[f]};
    final uploadsBefore = setup.fake.uploads.length;

    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 30));
    await settle(tester, seconds: 2);

    expect(_oldFiles(setup, full), before, reason: 'nothing was deleted');
    for (final file in before) {
      expect(setup.fake.contents[file], contents[file], reason: file);
    }
    expect(
      setup.fake.uploads.skip(uploadsBefore).where(before.contains),
      isEmpty,
      reason: 'the old small picture was not made again',
    );
    final stored = (await tester.runAsync(setup.storedUtensils))!.single;
    expect(stored['image_storage_path'], full, reason: 'the old photo is back');
  });

  testWidgets('U8: a deleted utensil leaves no small picture of its photo', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(1600, 1200));
    setup.seedOldSmall(full);
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));
    await openPage(tester, setup);
    await settleUntil(tester, () => _has640(setup, full));

    await openEditSheet(tester);
    await tester.tap(find.text('Utensil löschen'));
    await settle(tester, seconds: 1);
    await tester.tap(find.text('Utensil löschen').last);
    await settle(tester);
    await tester.pump(const Duration(seconds: 12));
    await settle(tester, seconds: 1);

    expect(
      [
        for (final file in setup.fake.files)
          if (file != full && file.contains('/pot-1/images/')) file,
      ],
      isEmpty,
      reason: 'a picture of the deleted utensil stays stored',
    );
  });

  testWidgets('U8: the photo path of a utensil stays the full photo, for an '
      'older app version', (tester) async {
    final setup = await createSetup(tester);
    final photo = redJpeg(1600, 1200);
    await openPage(tester, setup);
    await addUtensil(tester, setup, photo: photo);
    await settleUntilSmallPicture(tester, setup, photo);

    final stored = (await tester.runAsync(setup.storedUtensils))!.single;
    expect(stored['image_storage_path'], setup.pathOfBytes(photo));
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

    expect(singleUrl(tester, 'no photo on the tile'), urlOf(small.single));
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
    expect([urlOf(full), ...setup.besides(full).map(urlOf)], contains(url));
    expect(setup.besides(full), hasLength(1));
  });
}

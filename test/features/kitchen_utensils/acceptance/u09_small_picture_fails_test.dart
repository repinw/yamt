import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

Future<void> _expectSavedWithFullPhoto(
  WidgetTester tester,
  Setup setup,
  Uint8List photo,
) async {
  expect(find.text('Utensil bearbeiten'), findsNothing);
  expect(find.text('Utensil hinzufügen'), findsNothing);
  expect(find.text('Utensil konnte nicht gespeichert werden.'), findsNothing);
  expect(find.text('Foto konnte nicht hochgeladen werden.'), findsNothing);
  final full = setup.pathOfBytes(photo);
  expect(full, isNotNull, reason: 'the full photo is not stored');
  final stored = (await tester.runAsync(setup.storedUtensils))!;
  expect(stored, hasLength(1), reason: 'the utensil is not saved');
  expect(stored.single['image_storage_path'], full);
  expect(singleUrl(tester, 'no photo on the tile'), urlOf(full!));
}

void main() {
  testWidgets('U9: saving works when the small picture cannot be uploaded', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    setup.storage.onlyUploadBytes = photo;
    await openPage(tester, setup);

    await addUtensil(tester, setup, photo: photo);

    await _expectSavedWithFullPhoto(tester, setup, photo);
    final full = setup.pathOfBytes(photo)!;
    expect(setup.besides(full), isEmpty);

    // The small picture is made later, when the cover shows (U8).
    setup.storage.onlyUploadBytes = null;
    await openPage(tester, setup);
    await settleUntil(tester, () => setup.besides(full).isNotEmpty);
    expect(setup.besides(full), hasLength(1), reason: 'no later small picture');
  });

  testWidgets('U9: saving works when the small picture cannot be made', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final photo = redJpeg();
    await openPage(
      tester,
      setup,
      makeThumbnail: (_) async => throw const FormatException('broken'),
    );

    await addUtensil(tester, setup, photo: photo);

    await _expectSavedWithFullPhoto(tester, setup, photo);
    final full = setup.pathOfBytes(photo)!;
    expect(setup.besides(full), isEmpty);

    await openPage(tester, setup);
    await settleUntil(tester, () => setup.besides(full).isNotEmpty);
    expect(setup.besides(full), hasLength(1), reason: 'no later small picture');
  });
}

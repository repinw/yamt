// U18: "Utensil hinzufügen": the photo beside the fields, two photo buttons,
// the x that removes a photo.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'sheet_harness.dart';
import 'tile_harness.dart';

void main() {
  testWidgets('U18: the sheet: square with the drawn pot left, fields on its '
      'right, two grey buttons, the green button', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);

    await openAddSheet(tester);

    expect(find.text('Utensil hinzufügen'), findsOneWidget);
    expectSheetLayout(tester, title: 'Utensil hinzufügen', save: 'Hinzufügen');
    expect(
      find.descendant(of: photoSquare(), matching: potIcons()),
      findsOneWidget,
      reason: 'the drawn pot stands in the empty square',
    );
    expect(removeX(), findsNothing, reason: 'no x without a photo');
    expect(cabinetIcon(), findsNothing, reason: 'no cabinet icon');
    expect(
      find.descendant(of: photoSquare(), matching: generalPictureIcon()),
      findsNothing,
      reason: 'no general picture icon in the square',
    );
  });

  testWidgets('U18: "Foto machen" opens the camera, "Galerie" the gallery; '
      'the photo fills the square, the x stands on it', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);

    final photo = redJpeg();
    await takePhoto(tester, setup, photo);

    expect(setup.picker.cameraCalls, 1, reason: 'the camera opened');
    expect(setup.picker.galleryCalls, 0);
    expect(shownPhoto(), findsOneWidget, reason: 'the square shows the photo');
    expect(
      tester.getRect(shownPhoto()),
      tester.getRect(photoSquare()),
      reason: 'the photo fills the square',
    );
    expect(listEquals(shownBytes(tester), photo), isTrue);
    expect(removeX(), findsOneWidget, reason: 'the x "Foto entfernen"');
    expect(find.text('Foto machen'), findsOneWidget, reason: 'stays');
    expect(find.text('Galerie'), findsOneWidget, reason: 'stays');
    expect(
      find.descendant(of: photoSquare(), matching: potIcons()),
      findsNothing,
    );

    final other = blueJpeg();
    await pickFromGallery(tester, setup, other);

    expect(setup.picker.galleryCalls, 1, reason: 'the gallery opened');
    expect(
      listEquals(shownBytes(tester), other),
      isTrue,
      reason: 'taking or choosing another photo replaces the one shown',
    );
    expect(removeX(), findsOneWidget);
    expect(find.text('Foto machen'), findsOneWidget);
    expect(find.text('Galerie'), findsOneWidget);
  });

  testWidgets('U18: the x removes the photo at once, no question; the square '
      'shows the pot again, the buttons stay', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    await pickFromGallery(tester, setup, redJpeg());

    await removePhoto(tester);

    expect(questionIsOpen(), isFalse, reason: 'no question');
    expect(removeX(), findsNothing);
    expect(shownPhoto(), findsNothing);
    expect(
      find.descendant(of: photoSquare(), matching: potIcons()),
      findsOneWidget,
      reason: 'the drawn pot again',
    );
    expect(find.text('Foto machen'), findsOneWidget);
    expect(find.text('Galerie'), findsOneWidget);
    expect(find.text('Utensil hinzufügen'), findsOneWidget);
  });

  testWidgets('U18: after the x, saving stores no photo and no small '
      'picture; the tile shows the pot icon', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    await pickFromGallery(tester, setup, redJpeg());
    await removePhoto(tester);

    await typeName(tester, 'Sieb');
    await typeWeight(tester, '300');
    await saveAdd(tester);

    expect(potIcons(), findsOneWidget);
    expect(coverUrls(tester), isEmpty);
    await settle(tester);
    expect(setup.fake.files, isEmpty, reason: 'no photo or small picture');
  });

  testWidgets('U18: removing the photo of a saved utensil is stored only on '
      '"Speichern"; then the tile shows the pot icon and no small picture '
      'stays', (tester) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(1600, 1200));
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));
    await openPage(tester, setup);
    await settleUntil(tester, () => setup.besides(full).isNotEmpty);
    expect(setup.besides(full), isNotEmpty, reason: 'a small picture exists');

    await openEditSheet(tester);
    await removePhoto(tester);
    final before = (await tester.runAsync(setup.storedUtensils))!.single;
    expect(
      before['image_storage_path'],
      full,
      reason: 'nothing is stored before "Speichern"',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await settle(tester);

    expect(potIcons(), findsOneWidget, reason: 'the tile shows the pot icon');
    expect(coverUrls(tester), isEmpty);
    expect(find.text('Rückgängig'), findsOneWidget);
    expect(setup.fake.files, contains(full), reason: 'stays for the undo');
    expect(
      setup.besides(full),
      isNotEmpty,
      reason: 'the small pictures stay for the undo',
    );

    await tester.pump(const Duration(seconds: 30));
    await settle(tester, seconds: 2);

    expect(setup.fake.files, isNot(contains(full)));
    expect(
      setup.besides(full),
      isEmpty,
      reason: 'a small picture of the removed photo stays stored',
    );
    final stored = (await tester.runAsync(setup.storedUtensils))!.single;
    expect(stored['image_storage_path'], isNull);
  });

  testWidgets('U18: a tap on the empty square does what "Foto machen" does: '
      'it opens the camera', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    setup.picker.next = redJpeg();

    await tester.tap(photoSquare());
    await settle(tester, seconds: 1);

    expect(setup.picker.cameraCalls, 1, reason: 'the camera opened');
    expect(setup.picker.galleryCalls, 0);
    expect(shownPhoto(), findsOneWidget, reason: 'the photo shows');
  });

  testWidgets('U18: with a photo, a tap on the photo does nothing', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    await pickFromGallery(tester, setup, redJpeg());
    final cameraBefore = setup.picker.cameraCalls;
    final galleryBefore = setup.picker.galleryCalls;

    await tester.tap(photoSquare(), warnIfMissed: false);
    await settle(tester, seconds: 1);

    expect(setup.picker.cameraCalls, cameraBefore, reason: 'no camera');
    expect(setup.picker.galleryCalls, galleryBefore, reason: 'no gallery');
    expect(removeX(), findsOneWidget, reason: 'the photo stays');
    expect(find.text('Utensil hinzufügen'), findsOneWidget);
  });

  testWidgets('U18: "Große Pfanne", 1077, with a photo makes the tile '
      '"1.077 g" with the photo', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    await takePhoto(tester, setup, redJpeg());
    await typeName(tester, 'Große Pfanne');
    await typeWeight(tester, '1077');

    await saveAdd(tester);

    expect(find.text('Utensil hinzufügen'), findsNothing, reason: 'closed');
    expect(find.text('Große Pfanne'), findsOneWidget);
    expect(weightText('1.077'), findsOneWidget);
    expect(coverUrls(tester), hasLength(1), reason: 'the tile has the photo');
  });

  testWidgets('U18: a utensil without a photo can be added, it shows the pot '
      'icon', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);

    await addUtensil(tester, setup, name: 'Sieb', grams: '300');

    expect(find.text('Sieb'), findsOneWidget);
    expect(potIcons(), findsOneWidget);
  });

  // The table of "Hinzufügen" works (U18).
  for (final (name, photo, weight, works) in [
    ('Große Pfanne', false, '1077', true),
    ('', true, '1077', true),
    ('', false, '1077', false),
    ('Große Pfanne', true, '', false),
  ]) {
    testWidgets('U18: name "$name", photo $photo, weight "$weight": '
        '${works ? 'saves' : 'saves nothing'}', (tester) async {
      final setup = await createSetup(tester);
      await openPage(tester, setup);
      await openAddSheet(tester);
      if (name.isNotEmpty) await typeName(tester, name);
      if (weight.isNotEmpty) await typeWeight(tester, weight);
      if (photo) await pickFromGallery(tester, setup, redJpeg());

      await tester.tap(find.widgetWithText(FilledButton, 'Hinzufügen').last);
      await settle(tester);

      final saved = (await tester.runAsync(setup.storedUtensils))!;
      expect(saved, hasLength(works ? 1 : 0));
      expect(
        find.text('Utensil hinzufügen'),
        works ? findsNothing : findsOneWidget,
        reason: works ? 'the sheet closes' : 'the sheet stays open',
      );
    });
  }

  testWidgets('U18: a utensil without a name shows "Unbenanntes Utensil" '
      'under its photo, then the weight', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);

    await addUtensil(tester, setup, name: '', grams: '1077', photo: redJpeg());

    final name = find.text('Unbenanntes Utensil');
    expect(name, findsOneWidget);
    final photo = tester.getRect(find.byType(AppCachedNetworkImage).first);
    expect(tester.getRect(name).top, greaterThanOrEqualTo(photo.bottom - 1));
    final weight = weightText('1.077');
    expect(weight, findsOneWidget);
    expect(
      tester.getRect(weight).top,
      greaterThanOrEqualTo(tester.getRect(name).bottom - 1),
    );
  });
}

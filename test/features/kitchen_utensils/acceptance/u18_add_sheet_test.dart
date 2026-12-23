// U18: "Utensil hinzufügen": a large photo area, then name and empty weight.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

Finder _cameraIcon() => find.byWidgetPredicate(
  (widget) =>
      widget is Icon &&
      (widget.icon == Icons.photo_camera ||
          widget.icon == Icons.photo_camera_rounded ||
          widget.icon == Icons.photo_camera_outlined ||
          widget.icon == Icons.camera_alt ||
          widget.icon == Icons.camera_alt_rounded ||
          widget.icon == Icons.camera_alt_outlined),
);

void main() {
  testWidgets('U18: the sheet from top to bottom', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);

    await openAddSheet(tester);

    expect(find.text('Utensil hinzufügen'), findsOneWidget);
    final area = find.text('Foto machen');
    final gallery = find.text('Aus der Galerie');
    final name = find.widgetWithText(TextField, 'Name');
    final weight = find.widgetWithText(TextField, 'Leer, in g');
    final save = find.widgetWithText(FilledButton, 'Hinzufügen');
    expect(area, findsOneWidget, reason: 'the large area "Foto machen"');
    expect(_cameraIcon(), findsOneWidget, reason: 'a camera icon in the area');
    expect(gallery, findsOneWidget);
    expect(name, findsOneWidget);
    expect(weight, findsOneWidget);
    expect(save, findsOneWidget);
    expect(
      tester.getRect(gallery).top,
      greaterThan(tester.getRect(area).bottom - 1),
    );
    expect(
      tester.getRect(name).top,
      greaterThan(tester.getRect(gallery).bottom - 1),
    );
    expect(
      tester.getRect(save).top,
      greaterThan(tester.getRect(name).bottom - 1),
    );
    expect(
      tester.getRect(name).top,
      closeTo(tester.getRect(weight).top, 2),
      reason: 'name and weight side by side',
    );
    expect(tester.getRect(name).left, lessThan(tester.getRect(weight).left));
    expect(find.text('Foto'), findsNothing, reason: 'no heading "Foto"');
    expect(find.text('Foto hinzufügen'), findsNothing);
    expect(
      find.textContaining('damit du das Utensil später erkennst'),
      findsNothing,
      reason: 'no hint over several lines',
    );
    expect(cabinetIcon(), findsNothing, reason: 'no cabinet icon');
    expect(find.text('Anderes Foto'), findsNothing);
  });

  testWidgets('U18: the empty area opens the camera at once, "Aus der '
      'Galerie" the gallery; the photo then shows with "Anderes Foto"', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    expect(find.text('Foto entfernen'), findsNothing, reason: 'no choice');

    setup.picker.next = redJpeg();
    await tester.tap(find.text('Foto machen'));
    await settle(tester, seconds: 1);

    expect(setup.picker.cameraCalls, 1, reason: 'the camera opened');
    expect(setup.picker.galleryCalls, 0);
    expect(find.text('Anderes Foto'), findsOneWidget);
    expect(find.text('Foto machen'), findsNothing);

    await tester.binding.handlePopRoute();
    await settle(tester, seconds: 1);
    if (find.text('Verwerfen').evaluate().isNotEmpty) {
      await tester.tap(find.text('Verwerfen'));
      await settle(tester, seconds: 1);
    }
    await openAddSheet(tester);
    setup.picker.next = redJpeg();
    await tester.tap(find.text('Aus der Galerie'));
    await settle(tester, seconds: 1);
    expect(setup.picker.galleryCalls, 1, reason: 'the gallery opened');
    expect(find.text('Anderes Foto'), findsOneWidget);
  });

  for (final onPhoto in [false, true]) {
    testWidgets('U18: a tap on ${onPhoto ? 'the photo' : '"Anderes Foto"'} '
        'opens the choice in this order', (tester) async {
      final setup = await createSetup(tester);
      await openPage(tester, setup);
      await openAddSheet(tester);
      await pickFromGallery(tester, setup, redJpeg());
      final galleryBefore = setup.picker.galleryCalls;

      await openPhotoChoice(tester, onPhoto: onPhoto);

      expect(setup.picker.galleryCalls, galleryBefore, reason: 'only a choice');
      expect(setup.picker.cameraCalls, 0);
      final make = find.text('Foto machen');
      final gallery = find.text('Aus der Galerie').last;
      final remove = find.text('Foto entfernen');
      expect(make, findsOneWidget, reason: '"Foto machen" in the choice');
      expect(
        tester.getRect(make).top,
        lessThan(tester.getRect(gallery).top),
        reason: 'order: Foto machen, Aus der Galerie',
      );
      expect(
        tester.getRect(gallery).top,
        lessThan(tester.getRect(remove).top),
        reason: 'order: Aus der Galerie, Foto entfernen',
      );
    });
  }

  testWidgets('U18: "Foto entfernen" brings back the empty area; after '
      'saving the tile shows the pot icon and nothing is stored', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    await pickFromGallery(tester, setup, redJpeg());
    await removePhoto(tester);

    expect(find.text('Foto machen'), findsOneWidget, reason: 'empty area');
    expect(find.text('Aus der Galerie'), findsOneWidget);
    expect(find.text('Anderes Foto'), findsNothing);

    await typeName(tester, 'Sieb');
    await typeWeight(tester, '300');
    await saveAdd(tester);

    expect(potIcons(), findsOneWidget);
    expect(coverUrls(tester), isEmpty);
    await settle(tester);
    expect(setup.fake.files, isEmpty, reason: 'no photo or small picture');
  });

  testWidgets('U18: removing the photo of a saved utensil leaves the pot '
      'icon and no small picture', (tester) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(1600, 1200));
    await tester.runAsync(() => setup.seedUtensil(imagePath: full));
    await openPage(tester, setup);
    await settleUntil(tester, () => setup.besides(full).isNotEmpty);
    expect(setup.besides(full), isNotEmpty, reason: 'a small picture exists');

    await openEditSheet(tester);
    await removePhoto(tester);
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

  testWidgets('U18: "Große Pfanne", 1077, with a photo makes the tile '
      '"1.077 g" with the photo', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    setup.picker.next = redJpeg();
    await tester.tap(find.text('Foto machen'));
    await settle(tester, seconds: 1);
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

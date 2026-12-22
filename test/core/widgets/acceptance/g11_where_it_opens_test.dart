// G11, "Where it opens": a tap on the picture opens "Icon ändern" on the
// Vorrat page of an item and in the details sheet of a shopping list entry,
// only without a photo, and nowhere else.
//
// Each test first shows what works today (the page or the details sheet
// opens, the item shows its icon), then asks for the sheet. Red for the right
// reason: the picture has no screen reader name "Icon ändern" and a tap opens
// no sheet.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';

Future<void> _openDetails(WidgetTester tester, String id) async {
  final tile = find.byKey(ShoppingListPageKeys.tile(id));
  expect(tile, findsOneWidget, reason: 'The entry "$id" is on the list.');
  await tester.longPress(tile);
  await settle(tester);
  expect(
    find.byType(BottomSheet),
    findsOneWidget,
    reason: 'A long press opens the details sheet (K9).',
  );
}

Future<void> _openVorratPage(
  WidgetTester tester,
  IconWorld world,
  String name,
) async {
  await world.goTo(tester, AppRoutes.homeInventory);
  final row = find.text(name);
  expect(row, findsWidgets, reason: 'The Vorrat lists "$name".');
  await tester.tap(row.first);
  await settle(tester);
}

void main() {
  testWidgets('G11: the details sheet of an entry without a photo opens '
      '"Icon ändern" from its picture', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [shoppingEntry('Olivenöl', icon: 'oel')],
    );
    await world.start(tester);
    await _openDetails(tester, 'Olivenöl');
    expect(iconOnScreen('oel'), findsWidgets, reason: 'It shows its icon.');

    expect(changePicture, findsOneWidget);
    await tester.tap(changePicture);
    await settle(tester);

    expect(find.text('Welches Icon passt?'), findsOneWidget);
    expect(find.text('Fertig'), findsOneWidget);
    await drain(tester);
  });

  testWidgets('G11: the picture of the details sheet is at least 48 x 48 dp '
      'and has the screen reader name "Icon ändern"', (tester) async {
    final handle = tester.ensureSemantics();
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [shoppingEntry('Olivenöl', icon: 'oel')],
    );
    await world.start(tester);
    await _openDetails(tester, 'Olivenöl');

    expect(changePicture, findsOneWidget);
    final size = tester.getSize(changePicture);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    handle.dispose();
    await drain(tester);
  });

  testWidgets('G11: an entry with a product photo does nothing on a tap on '
      'its picture', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [shoppingEntry('Olivenöl', icon: 'oel', photo: true)],
    );
    await world.start(tester);
    await _openDetails(tester, 'Olivenöl');

    expect(changePicture, findsNothing);
    await drain(tester);
  });

  testWidgets('G11: the Vorrat page of an item without a photo opens '
      '"Icon ändern" from its picture', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(tester, vorrat: [vorratItem('Olivenöl', icon: 'oel')]);
    await world.start(tester, location: AppRoutes.homeInventory);
    await _openVorratPage(tester, world, 'Olivenöl');
    expect(iconOnScreen('oel'), findsWidgets, reason: 'It shows its icon.');

    expect(changePicture, findsOneWidget);
    await tester.tap(changePicture);
    await settle(tester);

    expect(find.text('Welches Icon passt?'), findsOneWidget);
    await drain(tester);
  });

  testWidgets('G11: an item that shows only its letter opens the sheet with '
      'the letter in the header and no icon framed', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(tester, vorrat: [vorratItem('Pandanblatt')]);
    await world.start(tester, location: AppRoutes.homeInventory);
    await _openVorratPage(tester, world, 'Pandanblatt');

    expect(changePicture, findsOneWidget);
    await tester.tap(changePicture);
    await settle(tester);

    expect(find.text('Welches Icon passt?'), findsOneWidget);
    expect(letterIn(iconSheet, 'P'), findsOneWidget);
    expect(anyFramed(tester), isFalse, reason: 'No icon is framed.');
    await drain(tester);
  });

  testWidgets('G11: the Vorrat page of an item estimated by the AI opens '
      '"Icon ändern" from its picture', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      vorrat: [vorratItem('Olivenöl', icon: 'oel', aiEstimated: true)],
    );
    await world.start(tester, location: AppRoutes.homeInventory);
    await _openVorratPage(tester, world, 'Olivenöl');
    expect(iconOnScreen('oel'), findsWidgets, reason: 'It shows its icon.');

    expect(changePicture, findsOneWidget);
    await tester.tap(changePicture);
    await settle(tester);

    expect(find.text('Welches Icon passt?'), findsOneWidget);
    await drain(tester);
  });

  testWidgets('G11: an item whose product photo fails to load and that '
      'shows its icon instead does nothing on a tap on its picture', (
    tester,
  ) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      vorrat: [vorratItem('Olivenöl', icon: 'oel', photo: true)],
    );
    await world.start(tester, location: AppRoutes.homeInventory);
    await _openVorratPage(tester, world, 'Olivenöl');

    // The test client answers every request with an error: the photo fails
    // and the page may show the icon in its place. Either way the picture
    // is the one of an item with a photo.
    for (var i = 0; i < 3 && iconOnScreen('oel').evaluate().isEmpty; i++) {
      await settle(tester);
    }
    final picture = iconOnScreen('oel').evaluate().isNotEmpty
        ? iconOnScreen('oel')
        : find.byType(AppCachedNetworkImage);
    expect(picture, findsWidgets, reason: 'The page shows a picture.');
    expect(changePicture, findsNothing);
    await tester.tap(picture.first, warnIfMissed: false);
    await settle(tester);
    expect(find.text('Welches Icon passt?'), findsNothing);
    await drain(tester);
  });

  testWidgets('G11: the Vorrat page of an item with a product photo does '
      'nothing on a tap on its picture', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      vorrat: [vorratItem('Olivenöl', icon: 'oel', photo: true)],
    );
    await world.start(tester, location: AppRoutes.homeInventory);
    await _openVorratPage(tester, world, 'Olivenöl');

    expect(changePicture, findsNothing);
    await drain(tester);
  });

  testWidgets('G11: a recipe line, a list tile and a diary entry never open '
      'the sheet from their pictures', (tester) async {
    final world = await IconWorld.open(tester);
    await world.showFoodListAs(DiaryTileModes.list);
    await world.seed(
      tester,
      shopping: [shoppingEntry('Olivenöl', icon: 'oel')],
      recipes: [recipeOf('Olivenöl')],
      diary: [diaryEntry('Olivenöl')],
    );
    await world.start(tester);

    // The tile on the list: no "Icon ändern" there.
    expect(changePicture, findsNothing);
    // The recipe line.
    await world.goTo(tester, AppRoutes.homeRecipePath('r1'));
    final line = find.byKey(const ValueKey<String>('recipe-ingredient-0'));
    expect(line, findsOneWidget, reason: 'The recipe page opens.');
    expect(changePicture, findsNothing);
    final picture = anyIconIn(line).evaluate().isNotEmpty
        ? anyIconIn(line)
        : find.descendant(of: line, matching: find.byType(AppImagePlaceholder));
    expect(picture, findsWidgets, reason: 'The line shows a picture.');
    await tester.tap(picture.first, warnIfMissed: false);
    await settle(tester);
    expect(find.text('Welches Icon passt?'), findsNothing);
    // The diary.
    await world.goTo(tester, AppRoutes.homeDiary);
    expect(changePicture, findsNothing);
    final entryPicture = iconOnScreen('oel');
    expect(entryPicture, findsWidgets, reason: 'The entry shows its icon.');
    await tester.tap(entryPicture.first, warnIfMissed: false);
    await settle(tester);
    expect(find.text('Welches Icon passt?'), findsNothing);
    await drain(tester);
  });
}

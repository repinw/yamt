// What a user does with "Icon ändern" in the tests of G12 (see
// icon_choice_harness.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'icon_choice_harness.dart';

/// The tile of the shopping list entry called [name] (the key is the name).
Finder listTile(String name) => find.byKey(ShoppingListPageKeys.tile(name));

/// Closes what is left of the details sheet by a tap beside it.
Future<void> _closeDetails(WidgetTester tester) async {
  if (find.byType(BottomSheet).evaluate().isNotEmpty) {
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
  }
}

/// Opens the details of the list entry [name], then "Icon ändern", picks
/// [icon] and taps "Fertig". The page shows the list again afterwards.
Future<void> chooseOnList(WidgetTester tester, String name, String icon) async {
  expect(
    listTile(name),
    findsOneWidget,
    reason: 'The entry "$name" is listed.',
  );
  await tester.longPress(listTile(name));
  await settle(tester);
  expect(
    changePicture,
    findsOneWidget,
    reason: 'The details sheet offers "Icon ändern".',
  );
  await tester.tap(changePicture);
  await settle(tester);
  await choose(tester, icon);
  await _closeDetails(tester);
}

/// Opens the Vorrat page of the item called [name], then "Icon ändern", picks
/// [icon] and taps "Fertig".
Future<void> chooseOnVorratPage(
  WidgetTester tester,
  IconWorld world,
  String name,
  String icon,
) async {
  await world.goTo(tester, AppRoutes.homeInventory);
  expect(find.text(name), findsWidgets, reason: 'The Vorrat lists "$name".');
  await tester.tap(find.text(name).first);
  await settle(tester);
  expect(changePicture, findsOneWidget, reason: 'The page offers it.');
  await tester.tap(changePicture);
  await settle(tester);
  await choose(tester, icon);
}

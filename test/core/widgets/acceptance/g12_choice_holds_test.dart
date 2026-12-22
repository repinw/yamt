// G12: my own choice holds for every item of that name, in every place, and
// G8: it does not change the stored icon of an item.
//
// The choice is made through the sheet "Icon ändern" on the shopping list (or
// the Vorrat page). Red for the right reason: that sheet does not open, so no
// choice is ever made; each test asserts first what works today.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'icon_choice_actions.dart';
import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';

Future<IconWorld> _household(
  WidgetTester tester, {
  FakeItemIconServer? server,
  String foodListView = DiaryTileModes.list,
}) async {
  final world = await IconWorld.open(tester, server: server);
  await world.showFoodListAs(foodListView);
  await world.seed(
    tester,
    shopping: [
      shoppingEntry('Olivenöl', id: 'a', icon: 'butter'),
      shoppingEntry(' olivenöl ', id: 'b', icon: 'essig'),
      shoppingEntry('Natives Olivenöl extra', id: 'n', icon: 'kaese'),
    ],
    vorrat: [vorratItem('OLIVENÖL', icon: 'butter')],
    recipes: [recipeOf('Olivenöl')],
    diary: [diaryEntry('olivenöl')],
  );
  await world.start(tester);
  expect(
    iconIn(listTile('Olivenöl'), 'butter'),
    findsOneWidget,
    reason: 'Before the choice each entry shows its own icon.',
  );
  return world;
}

void main() {
  testWidgets('G12: list, Vorrat, recipe line and diary entry of the same '
      'name show the choice; "Natives Olivenöl extra" does not', (
    tester,
  ) async {
    final world = await _household(tester);

    await chooseOnList(tester, 'Olivenöl', 'oel');

    expect(iconIn(listTile('Olivenöl'), 'oel'), findsOneWidget);
    expect(
      iconIn(listTile(' olivenöl '), 'oel'),
      findsOneWidget,
      reason: 'Case, spaces',
    );
    expect(
      iconIn(listTile('Natives Olivenöl extra'), 'kaese'),
      findsOneWidget,
      reason: 'Untouched',
    );
    await world.goTo(tester, AppRoutes.homeInventory);
    expect(iconOnScreen('oel'), findsOneWidget, reason: 'The Vorrat item.');
    await world.goTo(tester, AppRoutes.homeRecipePath('r1'));
    expect(
      iconIn(find.byKey(const ValueKey<String>('recipe-ingredient-0')), 'oel'),
      findsOneWidget,
      reason: 'The recipe line.',
    );
    await world.goTo(tester, AppRoutes.homeDiary);
    expect(
      iconOnScreen('oel'),
      findsOneWidget,
      reason: 'The diary entry, in the view "Liste".',
    );
    await drain(tester);
  });

  testWidgets('G12: the image row of "Balken" in the diary shows the choice', (
    tester,
  ) async {
    final world = await _household(tester, foodListView: DiaryTileModes.bars);

    await chooseOnList(tester, 'Olivenöl', 'oel');

    await world.goTo(tester, AppRoutes.homeDiary);
    final row = find.byKey(DiaryMealBarKeys.imageRow(MealType.lunch));
    expect(row, findsOneWidget, reason: 'The view "Balken" shows the row.');
    expect(
      iconIn(row, 'oel'),
      findsOneWidget,
      reason: 'The picture of the entry in the image row.',
    );
    await drain(tester);
  });

  testWidgets('G12: the household key comes after the page is shown: then the '
      'choice shows, not the stored icon', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [shoppingEntry('Olivenöl', icon: 'butter')],
    );
    await world.seedChoice(tester, 'Olivenöl', 'oel');
    world.holdKey();
    await world.start(tester);

    expect(
      find.byKey(ShoppingListPageKeys.tile('Olivenöl')),
      findsNothing,
      reason: 'Without the household key nothing of the list can be read.',
    );
    expect(changePicture, findsNothing);

    world.releaseKey();
    await settle(tester);

    expect(listTile('Olivenöl'), findsOneWidget, reason: 'The list loads.');
    expect(iconIn(listTile('Olivenöl'), 'oel'), findsOneWidget);
    expect(iconIn(listTile('Olivenöl'), 'butter'), findsNothing);
    await drain(tester);
  });

  testWidgets('G12: a recipe line "500 g Weizenmehl Type 405" shows the choice '
      'for the food and sends nothing', (tester) async {
    final server = FakeItemIconServer(
      answers: {'Weizenmehl Type 405': 'essig'},
    );
    final world = await IconWorld.open(tester, server: server);
    await world.seed(
      tester,
      recipes: [recipeOf('Weizenmehl Type 405', amount: '500 g')],
    );
    await world.seedChoice(tester, 'Weizenmehl Type 405', 'oel');
    await world.start(tester, location: AppRoutes.homeRecipePath('r1'));

    final line = find.byKey(const ValueKey<String>('recipe-ingredient-0'));
    expect(line, findsOneWidget, reason: 'The recipe page opens.');
    expect(iconIn(line, 'oel'), findsOneWidget, reason: 'The choice shows.');
    expect(
      server.askedNames.where((name) => name.contains('Weizenmehl')),
      isEmpty,
      reason: 'A food with a choice is not asked.',
    );
    await drain(tester);
  });

  testWidgets('G12: an item with a product photo shows the photo', (
    tester,
  ) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [
        shoppingEntry('Olivenöl', id: 'a', icon: 'butter'),
        shoppingEntry('olivenöl', id: 'p', photo: true),
      ],
    );
    await world.start(tester);

    await chooseOnList(tester, 'Olivenöl', 'oel');

    expect(iconIn(listTile('Olivenöl'), 'oel'), findsOneWidget);
    expect(
      find.descendant(
        of: listTile('olivenöl'),
        matching: find.byType(AppCachedNetworkImage),
      ),
      findsOneWidget,
      reason: 'The photo stays.',
    );
    await drain(tester);
  });

  testWidgets('G12: an "Olivenöl" added later shows `oel` at once and is not '
      'sent to the server', (tester) async {
    final server = FakeItemIconServer(answers: {'Olivenöl': 'essig'});
    final world = await IconWorld.open(tester, server: server);
    await world.seed(tester, vorrat: [vorratItem('Olivenöl')]);
    await world.start(tester);
    await chooseOnVorratPage(tester, world, 'Olivenöl', 'oel');
    await world.goTo(tester, AppRoutes.homeShopping);
    server.requests.clear();

    expect(
      find.byKey(ShoppingListPageKeys.addButton),
      findsOneWidget,
      reason: 'The button "Artikel hinzufügen" is there.',
    );
    await tester.tap(find.byKey(ShoppingListPageKeys.addButton));
    await settle(tester);
    final addInput = find.byType(EditableText);
    expect(addInput, findsOneWidget, reason: 'The add line has its input.');
    await tester.enterText(addInput, 'olivenöl');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(listTile('olivenöl'), findsOneWidget, reason: 'The entry is added.');
    expect(
      iconIn(listTile('olivenöl'), 'oel'),
      findsOneWidget,
      reason: 'The new entry shows the choice at once.',
    );
    expect(iconOnScreen('essig'), findsNothing);
    expect(
      server.askedNames.where((n) => n.trim().toLowerCase() == 'olivenöl'),
      isEmpty,
      reason: 'A name with an own choice is not asked.',
    );
    await drain(tester);
  });

  testWidgets('G12: the choice holds after a restart and offline', (
    tester,
  ) async {
    final world = await _household(tester);
    await chooseOnList(tester, 'Olivenöl', 'oel');

    world.firestore.offline = true;
    await world.start(tester);

    expect(iconIn(listTile('Olivenöl'), 'oel'), findsOneWidget);
    expect(iconIn(listTile(' olivenöl '), 'oel'), findsOneWidget);
    world.firestore.offline = false;
    await drain(tester);
  });

  testWidgets('G12: another member sees the choice', (tester) async {
    final world = await _household(tester);
    await chooseOnList(tester, 'Olivenöl', 'oel');

    await world.start(tester, uid: 'user-2');

    expect(iconIn(listTile('Olivenöl'), 'oel'), findsOneWidget);
    expect(iconIn(listTile(' olivenöl '), 'oel'), findsOneWidget);
    await drain(tester);
  });

  testWidgets('G12: a later choice of another member wins', (tester) async {
    final world = await _household(tester);
    await chooseOnList(tester, 'Olivenöl', 'oel');
    await world.start(tester, uid: 'user-2');

    await chooseOnList(tester, 'Olivenöl', 'essig');
    await world.start(tester);

    expect(iconIn(listTile('Olivenöl'), 'essig'), findsOneWidget);
    expect(iconIn(listTile(' olivenöl '), 'essig'), findsOneWidget);
    await drain(tester);
  });

  testWidgets('G12: two members choosing for different names: both stay', (
    tester,
  ) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [
        shoppingEntry('Olivenöl', id: 'a'),
        shoppingEntry('Butter', id: 'bu'),
      ],
    );
    await world.start(tester);
    await chooseOnList(tester, 'Olivenöl', 'oel');
    await world.start(tester, uid: 'user-2');
    await chooseOnList(tester, 'Butter', 'butter');

    await world.start(tester);

    expect(iconIn(listTile('Olivenöl'), 'oel'), findsOneWidget);
    expect(iconIn(listTile('Butter'), 'butter'), findsOneWidget);
    await drain(tester);
  });

  testWidgets('G8: a choice on the Vorrat page does not change the stored '
      'icon of the item', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(tester, vorrat: [vorratItem('Olivenöl', icon: 'butter')]);
    await world.start(tester, location: AppRoutes.homeInventory);

    await chooseOnVorratPage(tester, world, 'Olivenöl', 'oel');

    expect(iconOnScreen('oel'), findsWidgets, reason: 'It shows the choice.');
    final all = await world.storedVorrat(tester);
    expect(all, hasLength(1), reason: 'One item is stored.');
    final stored = all.single;
    expect(stored.icon?.name, 'butter', reason: 'The stored icon is its own.');
    await drain(tester);
  });
}

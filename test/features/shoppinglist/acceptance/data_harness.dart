// Helpers of the tests about stored data and the ways onto the list
// (K113, K124, K130, K131, and the changed old criteria). The page helpers
// are in `home_shop_harness.dart`; nothing here changes them.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cryptography/cryptography.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meals_controller.dart';
import 'package:yamt/features/kochmodus/application/cook_run_shopping_service.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../kochmodus/application/cook_services_harness.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

/// A time in the past: [minutes] after midnight two days before
/// [acceptanceNow], so that tests can order "added" and "ticked" times.
DateTime past(int minutes) => DateTime(
  acceptanceNow.year,
  acceptanceNow.month,
  acceptanceNow.day - 2,
).add(Duration(minutes: minutes));

// --------------------------------------------------------------- recipe chips

/// The chip "Alles" of the row of recipe chips.
Finder get recipeChipAll => keyed('shopping_list_recipe_chip_all');

/// The chip of the recipe [name].
Finder recipeChip(String name) => keyed('shopping_list_recipe_chip_$name');

/// Asserts under which recipe chips the entry [entry] shows on "Zuhause".
///
/// [pageChips] are all recipe chips that the page holds, [under] the ones
/// that must show [entry] (the others must not). With no recipe on the page
/// at all, pass an empty [pageChips]: then there is no row of chips.
Future<void> expectUnderChips(
  WidgetTester tester,
  String entry, {
  required Set<String> under,
  required Set<String> pageChips,
}) async {
  expect(homeTile(entry), findsOneWidget, reason: 'the entry "$entry" is open');
  if (pageChips.isEmpty) {
    expect(
      recipeChipAll,
      findsNothing,
      reason: 'no recipe on the list: no chips, not even "Alles"',
    );
    return;
  }
  expect(recipeChipAll, findsOneWidget, reason: 'the row of chips is there');
  for (final chip in pageChips) {
    expect(recipeChip(chip), findsOneWidget, reason: 'a chip "$chip"');
  }
  for (final chip in pageChips) {
    await tapAndSettle(tester, recipeChip(chip));
    expect(
      homeTile(entry),
      under.contains(chip) ? findsOneWidget : findsNothing,
      reason:
          '"$entry" ${under.contains(chip) ? 'shows' : 'does not show'} '
          'under the chip "$chip"',
    );
    await tapAndSettle(tester, recipeChipAll);
  }
}

// -------------------------------------------- other features, then the page

/// What [repository] holds, as stored maps.
Future<List<Map<String, dynamic>>> storedMapsOf(
  FakeShoppingListRepository repository,
) async => [for (final item in await repository.readAll()) item.toJson()];

/// Opens the list page on what [repository] holds now: the way back from the
/// page of another feature that put something on the list. The repository
/// is the one that feature wrote to.
Future<ShoppingAcceptance> openListOn(
  WidgetTester tester,
  FakeShoppingListRepository repository, {
  int members = 1,
}) async {
  final stored = await storedMapsOf(repository);
  // Leaves the pages of an earlier flow.
  await tester.pumpWidget(const SizedBox.shrink());
  return await pumpListPage(tester, stored: stored, members: members);
}

/// Opens the list page of a household with [members] members, with the
/// stored entries of the household list and of my private list.
Future<ShoppingAcceptance> pumpShared(
  WidgetTester tester, {
  List<Map<String, dynamic>> household = const [],
  List<Map<String, dynamic>> private = const [],
  int members = 2,
}) => pumpShoppingPage(
  tester,
  items: [
    for (final json in household) ShoppingListItem.fromJson(json),
    for (final json in private)
      ShoppingListItem.fromJson(json, isPrivate: true),
  ],
  members: members,
  phone: const Size(390, 844),
  appTheme: true,
);

/// The segment of the switch for [scope]: "household", "private" or "both".
Finder scopeSegment(String scope) => keyed('shopping_list_scope_$scope');

/// A cook run of the recipe [name] with one line to buy, [line].
CookRun cookRunOf(String name, {required String id, String line = 'Zwiebeln'}) {
  final base = buildCookRun(
    id: id,
    lines: [textLine('line-0', line, settlement: const LineShopping())],
  );
  return CookRun.fromJson({...base.toJson(), 'name': name});
}

/// The cooking mode of [runs] pauses because of what is missing, on the list
/// [onto]: the seam is `CookRunShoppingService.pause`, which the page of the
/// cooking mode calls.
Future<void> pauseCooking(
  WidgetTester tester,
  List<CookRun> runs, {
  required FakeShoppingListRepository onto,
}) async {
  await tester.runAsync(() async {
    final harness = await CookHarness.open();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final service = CookRunShoppingService(
      runs: harness.runs,
      shopping: ShoppingListNamesService(
        onto,
        ShoppingListWriter(onto, iconOfItem: (_) => null),
        now: () => acceptanceNow,
      ),
      parser: const TemplateIngredientParser(),
      icons: container.read(itemIconsProvider.notifier),
    );
    for (final run in runs) {
      await harness.start(run);
      await service.pause(run.id);
      await harness.settle();
    }
  });
}

/// The missing row [row] of the prepared meal [mealName] goes on the list
/// [onto]: the seam is
/// `PreparedMealsController.putPendingIngredientOnShoppingList`.
Future<void> putMealRowOnList(
  WidgetTester tester,
  String mealName,
  String row, {
  required FakeShoppingListRepository onto,
}) async {
  final now = DateTime(2026, 11, 10);
  final meal = PreparedMeal(
    id: 'meal-1',
    name: mealName,
    totalPortions: 4,
    remainingPortions: 4,
    totalKcal: 400,
    totalProtein: 20,
    totalCarbs: 40,
    totalFat: 10,
    createdAt: now,
    updatedAt: now,
    components: const [],
    pendingRecipeIngredients: [row],
  );
  // The container lives in the real-async zone: its providers schedule
  // their work there, and the test awaits it there.
  await tester.runAsync(() async {
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository(const []),
        ),
        preparedMealRepositoryProvider.overrideWithValue(
          FakePreparedMealRepository(meals: [meal]),
        ),
        shoppingListRepositoryProvider.overrideWithValue(onto),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(preparedMealsControllerProvider, (_, _) {})
      ..listen(preparedMealsProvider, (_, _) {});
    await container.read(preparedMealsProvider.future);
    expect(
      await container
          .read(preparedMealsControllerProvider.notifier)
          .putPendingIngredientOnShoppingList('meal-1', row),
      isTrue,
    );
  });
}

/// The texts on the tile [name] besides its name and its stand-in letter:
/// the amount line.
List<String> tileLines(WidgetTester tester, String name) => [
  for (final text in paragraphTexts(tester, homeTile(name)))
    if (!isNameText(text, name)) text,
];

// --------------------------------------------------------------- stored data

/// A household of the real repositories on `fake_cloud_firestore`.
class StoredHousehold {
  new _(this.firestore, this.key) : cipher = PayloadCipher(key);

  /// Opens a household with a fresh key.
  static Future<StoredHousehold> open() async => StoredHousehold._(
    FakeFirebaseFirestore(),
    await PayloadCipher.newDataKey(),
  );

  /// The fake database.
  final FakeFirebaseFirestore firestore;

  /// The household key.
  final SecretKey key;

  /// The cipher of the household key.
  final PayloadCipher cipher;

  /// The household as the repositories get it.
  HouseholdCipher get householdCipher =>
      (householdId: 'household-1', key: key, cipher: cipher);

  /// The collection of the household's entries.
  SealedCollection get entries => SealedCollection(
    firestore
        .collection('households')
        .doc('household-1')
        .collection('shopping_list_items'),
    cipher: cipher,
  );

  /// The shelf choices of the household, one sealed document.
  DocumentReference<Map<String, dynamic>> get shelfChoices => firestore
      .collection('households')
      .doc('household-1')
      .collection('shopping_shelf_choices')
      .doc('all');

  /// Writes [map] as one stored entry, exactly as given (no key is added).
  Future<void> putEntry(Map<String, dynamic> map) async {
    final id = map['id']! as String;
    await entries.reference.doc(id).set(await entries.seal(id, map));
  }

  /// Writes a stored shelf choice document.
  Future<void> putShelfChoices() async {
    final collection = SealedCollection(shelfChoices.parent, cipher: cipher);
    await shelfChoices.set(
      await collection.seal('all', {
        'choices': {'milch': 'chilled', 'brot': 'bakery'},
      }),
    );
  }

  /// Whether the shelf choice document is stored.
  Future<bool> hasShelfChoices() async => (await shelfChoices.get()).exists;

  /// A repository of the entries on this household.
  ShoppingListRepository get repository => ShoppingListRepository(
    firestore: firestore,
    householdCipher: householdCipher,
  );
}

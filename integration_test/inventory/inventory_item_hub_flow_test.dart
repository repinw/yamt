import 'dart:async';

import 'package:cryptography/cryptography.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_progress_button.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/household/data/item_icon_choice_repository_provider.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_flow.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_page.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_item_hub_action.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_item_hub_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_amount_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_combine_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_food_estimate_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_inedible_line.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_item_actions_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_missing_values_hint.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_item_row/inventory_item_amount_input_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/helpers/auth_user_data_key_session.dart';
import '../../test/helpers/fake_inventory_item_repository.dart';
import '../../test/helpers/fake_item_icon_server.dart';
import '../../test/helpers/item_icon_finders.dart';

const _openKey = Key('open_item_hub');
const _confirmKey = Key('inventory_item_amount_dialog_confirm_button');
const _mealToDiaryKey = Key('inventory_item_amount_dialog_add_more_button');

/// Eggs in stock from OFF: "10 Stück" without grams per piece, no salt.
final InventoryItem _eggs = InventoryItem.create(
  id: 'item-eggs',
  name: 'Eier',
  entryDate: DateTime.utc(2026, 10, 2),
  storeName: 'Aldi',
  quantity: 1,
  weight: '10 Stück',
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 137,
    per100Fat: 9.3,
    per100SaturatedFat: 2.7,
    per100Carbs: 0.7,
    per100Sugar: 0.7,
    per100Protein: 12.6,
  ),
).withDerivedAmount();

/// Chicken legs in grams: their bones are an inedible part.
final InventoryItem _chicken = InventoryItem.create(
  id: 'item-chicken',
  name: 'Hähnchenschenkel',
  entryDate: DateTime.utc(2026, 10, 2),
  storeName: 'Aldi',
  quantity: 1,
  initialAmount: 1000,
  currentAmount: 1000,
  amountUnit: InventoryAmountUnit.gram,
  weight: '1000 g',
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 200,
    per100Fat: 14,
    per100SaturatedFat: 4,
    per100Carbs: 0,
    per100Sugar: 0,
    per100Protein: 18,
    per100Salt: 0.2,
  ),
);

/// A food counted in grams with [stock] g left of 500 g.
InventoryItem _gramFood(String id, String name, {required int stock}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime.utc(2026, 10, 2),
    storeName: 'Aldi',
    quantity: 1,
    initialAmount: 500,
    currentAmount: stock,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 370,
      per100Fat: 7,
      per100Carbs: 59,
      per100Protein: 13,
    ),
  );
}

/// A food in stock with 500 g left, which joins a meal with 100 g.
InventoryItem _gramItem(String name, GlobalFoodNutrition nutrition) {
  return InventoryItem.create(
    id: 'item-$name',
    name: name,
    entryDate: DateTime.utc(2026, 10, 2),
    storeName: 'Aldi',
    quantity: 1,
    weight: '500 g',
    initialAmount: 500,
    currentAmount: 500,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: nutrition,
  );
}

/// Skyr without fiber.
final InventoryItem _skyr = _gramItem(
  'Skyr',
  const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 63,
    per100Fat: 0.2,
    per100Carbs: 4,
    per100Sugar: 4,
    per100Protein: 11,
    per100Salt: 0.1,
  ),
);

/// Blueberries without salt.
final InventoryItem _blueberries = _gramItem(
  'Heidelbeeren',
  const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 57,
    per100Fat: 0.3,
    per100Carbs: 14,
    per100Sugar: 10,
    per100Fiber: 2.4,
    per100Protein: 0.7,
  ),
);

final InventoryItem _oats = _gramFood('item-oats', 'Haferflocken', stock: 500);
final InventoryItem _rice = _gramFood('item-rice', 'Reis', stock: 250);

/// An AI food with a normal preparation.
final InventoryItem _bowl = () {
  final item = _gramFood('item-bowl', 'Rice bowl', stock: 400);
  return item.copyWith(
    aiEstimated: true,
    productSnapshot: item.productSnapshot.copyWith(
      aiEstimate: SavedFoodEstimate(
        estimate: FoodEstimate(
          name: 'Rice bowl',
          portionGrams: 200,
          kcalLean: 600,
          kcalRich: 900,
          per100: item.nutrition!,
          ingredients: const [
            FoodEstimateIngredient(name: 'Rice', grams: 200, kcal: 740),
          ],
        ),
        level: FoodEstimateLevel.normal,
        description: '',
      ),
    ),
  );
}();

/// Opens a hub from the harness button.
typedef _HubOpener = Future<void> Function(BuildContext context, WidgetRef ref);

/// Opens the hub page of [item] alone, with [initialPicks] combined; its
/// actions only land in [actions], and the page's result goes to
/// [onResult].
_HubOpener _openRecording(
  List<InventoryItemHubAction> actions, {
  InventoryItem? item,
  List<InventoryItem> initialPicks = const <InventoryItem>[],
  ValueChanged<InventoryItemHubResult?>? onResult,
}) {
  return (context, _) async {
    final result = await Navigator.of(context).push<InventoryItemHubResult>(
      MaterialPageRoute<InventoryItemHubResult>(
        fullscreenDialog: true,
        builder: (_) => InventoryItemHubPage(
          item: item ?? _eggs,
          initialPicks: initialPicks,
          onAction: (_, action) async {
            actions.add(action);
            return false;
          },
        ),
      ),
    );
    onResult?.call(result);
  };
}

/// Opens the hub through its flow, which runs the real action dialogs.
Future<void> _openFlow(BuildContext context, WidgetRef ref) =>
    InventoryItemHubFlow.open(context: context, ref: ref, item: _eggs);

Widget _buildHarness({
  required _HubOpener open,
  FakeInventoryItemRepository? items,
  ItemIconChoiceRepository? choices,
}) {
  // Signed out: the hub's shopping list and serving reads stay empty.
  final container = ProviderContainer(
    overrides: [
      if (items != null) ...[
        firebaseFirestoreProvider.overrideWith((ref) => null),
        inventoryItemRepositoryProvider.overrideWithValue(items),
      ],
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
      userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
      if (choices != null) ...[
        iconServerOverride(FakeItemIconServer()),
        itemIconChoiceRepositoryProvider.overrideWithValue(choices),
      ],
    ],
  );
  addTearDown(container.dispose);
  // As lib/app.dart does: the choices of the household go to the icons.
  if (choices != null) {
    container.listen<ItemIconChoiceRepository>(
      itemIconChoiceRepositoryProvider,
      (_, repository) =>
          container.read(itemIconsProvider.notifier).useChoices(repository),
      fireImmediately: true,
    );
  }
  // The app keeps the Vorrat warm, so a chip's save outlives its tap.
  if (items != null) {
    container.listen(inventoryItemsControllerProvider, (_, _) {});
  }

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Consumer(
        builder: (context, ref, _) => Scaffold(
          body: Center(
            child: FilledButton(
              key: _openKey,
              onPressed: () => open(context, ref),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _pumpVisibleStep(WidgetTester tester) async {
  await tester.pump();
  await Future<void>.delayed(const Duration(milliseconds: 600));
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('a stock item without grams per piece names it and opens the '
      'editor from the line', (tester) async {
    final actions = <InventoryItemHubAction>[];
    await tester.pumpWidget(_buildHarness(open: _openRecording(actions)));
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);
    expect(find.byType(InventoryItemHubPage), findsOneWidget);

    await tester.ensureVisible(find.byKey(EatMissingValuesHint.buttonKey));
    await tester.tap(find.byKey(EatMissingValuesHint.buttonKey));
    await _pumpVisibleStep(tester);

    expect(actions, [InventoryItemHubAction.edit]);
    expect(find.byType(InventoryItemHubPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a meal adds up a value that one food lacks and marks it as '
      'a minimum', (tester) async {
    await tester.pumpWidget(
      _buildHarness(
        open: _openRecording(
          <InventoryItemHubAction>[],
          item: _oats,
          initialPicks: [_skyr, _blueberries],
        ),
      ),
    );
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);
    // Without the hub's oats the meal is 100 g each of skyr and blueberries.
    await tester.ensureVisible(find.byKey(EatCombineSection.removeHubItemKey));
    await tester.tap(find.byKey(EatCombineSection.removeHubItemKey));
    await _pumpVisibleStep(tester);

    final table = find.byKey(EatMealTable.tableKey);
    await tester.ensureVisible(table);
    await _pumpVisibleStep(tester);
    Finder inTable(String text) =>
        find.descendant(of: table, matching: find.text(text));
    // Only the blueberries list fiber and only the skyr lists salt: per
    // 100 g and in total, each is at least the known part.
    expect(inTable('≥ 1.2\u00A0g'), findsOneWidget);
    expect(inTable('≥ 2.4\u00A0g'), findsOneWidget);
    // One decimal (K97): 0.05 g per 100 g and 0.1 g in total both show as
    // "0.1 g".
    expect(inTable('≥ 0.1\u00A0g'), findsNWidgets(2));
    // Both list sugar, so its sum is exact.
    expect(inTable('7 g'), findsOneWidget);
    expect(inTable('14 g'), findsOneWidget);
    expect(inTable('–'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the picture of an item without a photo opens "Icon ändern", '
      'and the icon that is picked shows', (tester) async {
    final choices = ItemIconChoiceRepository(
      firestore: FakeFirebaseFirestore(),
      household: (
        id: 'household-1',
        cipher: PayloadCipher(SecretKey(List<int>.filled(32, 2))),
      ),
    );
    await tester.pumpWidget(
      _buildHarness(
        choices: choices,
        open: _openRecording(
          <InventoryItemHubAction>[],
          item: withStoredIcon(_eggs, 'oel'),
        ),
      ),
    );
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);
    final before = find.byKey(AppItemPicture.iconKey('oel'));
    expect(before, findsWidgets, reason: 'The item shows its icon.');

    await tester.tap(before.first);
    await _pumpVisibleStep(tester);
    final sheet = find.byType(BottomSheet);
    expect(sheet, findsOneWidget, reason: 'The picture opens the sheet.');
    final tomato = find.descendant(
      of: sheet,
      matching: find.byKey(AppItemPicture.iconKey('tomate')),
    );
    expect(tomato, findsWidgets, reason: 'The grid holds the other icon.');
    await tester.ensureVisible(tomato.last);
    await tester.tap(tomato.last);
    await _pumpVisibleStep(tester);
    await tester.tap(
      find.descendant(of: sheet, matching: find.byType(AppProgressButton)),
    );
    await _pumpVisibleStep(tester);

    expect(find.byType(BottomSheet), findsNothing, reason: 'The sheet closed.');
    expect(find.byKey(AppItemPicture.iconKey('tomate')), findsWidgets);
    expect(find.byKey(AppItemPicture.iconKey('oel')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the inedible part opens from the item card', (tester) async {
    InventoryItemHubResult? result;
    await tester.pumpWidget(
      _buildHarness(
        open: _openRecording(
          <InventoryItemHubAction>[],
          item: _chicken,
          onResult: (value) => result = value,
        ),
      ),
    );
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);

    // The page keeps only the amount; the rare actions wait in the card.
    expect(find.byKey(EatInedibleLine.toggleKey), findsNothing);
    expect(find.byKey(EatCombineSection.addKey), findsNothing);
    expect(find.byKey(EatItemActionsCard.inedibleKey), findsOneWidget);
    expect(find.byKey(EatItemActionsCard.combineKey), findsOneWidget);

    await tester.enterText(find.byKey(EatAmountRuler.fieldKey), '120');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpVisibleStep(tester);

    await tester.ensureVisible(find.byKey(EatItemActionsCard.inedibleKey));
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(EatItemActionsCard.inedibleKey));
    await _pumpVisibleStep(tester);
    expect(find.byKey(EatInedibleLine.fieldKey), findsOneWidget);
    expect(find.byKey(EatItemActionsCard.inedibleKey), findsNothing);

    await tester.enterText(find.byKey(EatInedibleLine.fieldKey), '20');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpVisibleStep(tester);

    await tester.ensureVisible(find.byKey(_confirmKey));
    await tester.tap(find.byKey(_confirmKey));
    await _pumpVisibleStep(tester);

    final eat = result! as InventoryItemHubEat;
    expect(eat.request.inventoryAmount, 120);
    expect(eat.request.calorieAmount, 100);
    expect(tester.takeException(), isNull);
  });

  testWidgets('combining closes the hub for the Vorrat selection', (
    tester,
  ) async {
    InventoryItemHubResult? result;
    await tester.pumpWidget(
      _buildHarness(
        open: _openRecording(
          <InventoryItemHubAction>[],
          item: _chicken,
          onResult: (value) => result = value,
        ),
      ),
    );
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);
    await tester.ensureVisible(find.byKey(EatItemActionsCard.combineKey));
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(EatItemActionsCard.combineKey));
    await _pumpVisibleStep(tester);

    expect(find.byKey(_openKey), findsOneWidget);
    final combine = result! as InventoryItemHubCombine;
    expect(combine.includesItem, isTrue);
    expect(combine.picks, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the trash button runs the remove action; the item card no '
      'longer lists it', (tester) async {
    final actions = <InventoryItemHubAction>[];
    await tester.pumpWidget(_buildHarness(open: _openRecording(actions)));
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);

    final trash = find.byKey(EatPageScaffold.deleteButtonKey);
    expect(trash, findsOneWidget);
    expect(tester.widget<IconButton>(trash).tooltip, 'Remove');
    expect(find.byType(EatItemActionsCard), findsOneWidget);
    expect(find.byKey(const Key('eat_item_action_remove')), findsNothing);
    expect(find.byKey(const Key('eat_item_action_edit')), findsOneWidget);

    await tester.tap(trash);
    await _pumpVisibleStep(tester);

    expect(actions, [InventoryItemHubAction.remove]);
    expect(find.byType(InventoryItemHubPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the trash button opens the amount dialog over the hub, and '
      'cancelling returns to the hub', (tester) async {
    await tester.pumpWidget(_buildHarness(open: _openFlow));
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);

    await tester.tap(find.byKey(EatPageScaffold.deleteButtonKey));
    await _pumpVisibleStep(tester);
    final dialog = find.byType(InventoryItemAmountInputDialog);
    expect(dialog, findsOneWidget);
    expect(find.byType(InventoryItemHubPage), findsOneWidget);

    // The hub's own button shares the key, so the dialog's is the last.
    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_cancel_button')).last,
    );
    await _pumpVisibleStep(tester);

    expect(dialog, findsNothing);
    expect(find.byType(InventoryItemHubPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  /// The key is shared with the hub's own buttons, so the dialog's is last.
  Finder inAmountDialog(String key) => find.byKey(Key(key)).last;

  testWidgets('the trash takes a part of the stock at once, without a '
      'question', (tester) async {
    final items = FakeInventoryItemRepository([_eggs]);
    await tester.pumpWidget(_buildHarness(open: _openFlow, items: items));
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(EatPageScaffold.deleteButtonKey));
    await _pumpVisibleStep(tester);

    await tester.enterText(
      inAmountDialog('inventory_item_amount_dialog_field'),
      '3',
    );
    await tester.tap(
      inAmountDialog('inventory_item_amount_dialog_confirm_button'),
    );
    await _pumpVisibleStep(tester);

    expect(find.byKey(AppConfirmDialog.deedKey), findsNothing);
    // Pieces count in thousandths: 7 of the 10 eggs are left.
    expect(items.items.single.currentAmount, 7000);
    expect(find.byType(InventoryItemHubPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the trash asks once before it removes everything, and the '
      'deed deletes the item', (tester) async {
    final items = FakeInventoryItemRepository([_eggs]);
    await tester.pumpWidget(_buildHarness(open: _openFlow, items: items));
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(EatPageScaffold.deleteButtonKey));
    await _pumpVisibleStep(tester);

    await tester.tap(
      inAmountDialog('inventory_item_amount_dialog_fill_button'),
    );
    await _pumpVisibleStep(tester);
    await tester.tap(
      inAmountDialog('inventory_item_amount_dialog_confirm_button'),
    );
    await _pumpVisibleStep(tester);

    expect(find.byKey(AppConfirmDialog.deedKey), findsOneWidget);
    expect(items.items, hasLength(1), reason: 'not gone before the deed');

    await tester.tap(find.byKey(AppConfirmDialog.deedKey));
    await _pumpVisibleStep(tester);

    expect(items.items, isEmpty);
    expect(find.byType(InventoryItemHubPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a combined food takes typed grams, and its ruler follows', (
    tester,
  ) async {
    final results = <InventoryItemHubResult?>[];
    await tester.pumpWidget(
      _buildHarness(
        open: _openRecording(
          <InventoryItemHubAction>[],
          item: _oats,
          initialPicks: [_rice],
          onResult: results.add,
        ),
      ),
    );
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);

    // Tapping the amount opens the row with its field ready to type.
    final amount = find.byKey(EatCombineSection.amountKey(_rice.id));
    await tester.ensureVisible(amount);
    await _pumpVisibleStep(tester);
    await tester.tap(amount);
    await _pumpVisibleStep(tester);
    final field = find.byKey(EatCombineSection.amountFieldKey(_rice.id));
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isTrue);

    await tester.enterText(field, '137');
    await _pumpVisibleStep(tester);
    expect(_rulerValue(tester), 137);
    expect(
      find.descendant(
        of: find.byKey(ValueKey<String>(_rice.id)),
        matching: find.text('137 g'),
      ),
      findsOneWidget,
    );

    // The ruler moves the typed amount, and the field follows.
    final ruler = find.byKey(EatRuler.sliderKey);
    await tester.ensureVisible(ruler);
    await _pumpVisibleStep(tester);
    await tester.drag(ruler, const Offset(-80, 0));
    await _pumpVisibleStep(tester);
    final dragged = _rulerValue(tester).round();
    expect(dragged, lessThan(137));
    expect(_fieldText(tester, field), '$dragged');

    // Dragging the ruler is a tap beside the field, which closes the
    // keyboard (#827); a tap on the field opens it again.
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isFalse);
    await tester.ensureVisible(field);
    await _pumpVisibleStep(tester);
    await tester.tap(field);
    await _pumpVisibleStep(tester);
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isTrue);

    // More than the 250 g in stock keeps the amount.
    await tester.enterText(field, '300');
    await _pumpVisibleStep(tester);
    expect(_rulerValue(tester).round(), dragged);

    await tester.enterText(field, '137');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpVisibleStep(tester);
    await tester.ensureVisible(find.byKey(_mealToDiaryKey));
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(_mealToDiaryKey));
    await _pumpVisibleStep(tester);

    final meal = results.single;
    expect(meal, isA<InventoryItemHubMeal>());
    final picks = (meal! as InventoryItemHubMeal).picks;
    expect(picks.single.item.id, _rice.id);
    expect(picks.single.request.inventoryAmount, 137);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an AI food saves a new level from its chip and eats the '
      'amount entered before (#763)', (tester) async {
    final items = FakeInventoryItemRepository([_bowl]);
    final results = <InventoryItemHubResult?>[];
    await tester.pumpWidget(
      _buildHarness(
        open: _openRecording(
          <InventoryItemHubAction>[],
          item: _bowl,
          onResult: results.add,
        ),
        items: items,
      ),
    );
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);

    await tester.enterText(find.byKey(EatAmountRuler.fieldKey), '120');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpVisibleStep(tester);
    final rich = find.byKey(
      EatFoodEstimateHeader.levelKey(FoodEstimateLevel.rich),
    );
    await tester.ensureVisible(rich);
    await _pumpVisibleStep(tester);
    await tester.tap(rich);
    await _pumpVisibleStep(tester);

    final saved = items.items.single;
    expect(saved.productSnapshot.aiEstimate!.level, FoodEstimateLevel.rich);
    expect(
      saved.nutrition,
      saved.productSnapshot.aiEstimate!.estimate.per100At(
        FoodEstimateLevel.rich,
      ),
    );
    expect(_fieldText(tester, find.byKey(EatAmountRuler.fieldKey)), '120');
    await tester.tap(find.byKey(_confirmKey));
    await _pumpVisibleStep(tester);

    final eat = results.single;
    expect(eat, isA<InventoryItemHubEat>());
    expect((eat! as InventoryItemHubEat).request.inventoryAmount, 120);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an AI food offers to estimate it again from the item card '
      '(#763)', (tester) async {
    final actions = <InventoryItemHubAction>[];
    await tester.pumpWidget(
      _buildHarness(
        open: _openRecording(actions, item: _bowl),
        items: FakeInventoryItemRepository([_bowl]),
      ),
    );
    await _pumpVisibleStep(tester);
    await tester.tap(find.byKey(_openKey));
    await _pumpVisibleStep(tester);

    final reanalyze = find.byKey(EatItemActionsCard.reanalyzeKey);
    await tester.ensureVisible(reanalyze);
    await _pumpVisibleStep(tester);
    await tester.tap(reanalyze);
    await _pumpVisibleStep(tester);

    expect(actions, [InventoryItemHubAction.reanalyze]);
    expect(tester.takeException(), isNull);
  });
}

double _rulerValue(WidgetTester tester) {
  return tester.widget<Slider>(find.byKey(EatRuler.sliderKey)).value;
}

String? _fieldText(WidgetTester tester, Finder field) {
  return tester.widget<TextField>(field).controller?.text;
}

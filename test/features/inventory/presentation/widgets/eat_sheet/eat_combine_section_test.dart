import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_hub_page.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_hub_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_combine_section.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/auth_user_data_key_session.dart';
import '../../../acceptance/eat_dock_handles.dart';
import '../../../acceptance/eat_head_handles.dart';

const _openKey = Key('open_item_hub');
const Key _confirmKey = eatDockMainButtonKey;
const _mealToDiaryKey = Key('inventory_item_amount_dialog_add_more_button');
const _invalidAmount = 'Please enter valid numbers.';
const _onlyLeft = 'Only 250 g left.';
const _onlyLeft500 = 'Only 500 g left.';

final _now = DateTime(2026, 10, 12, 12);

/// A food counted in grams with [stock] g left of 500 g.
InventoryItem _food(String id, String name, {required int stock}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime(2026, 10),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 500,
    currentAmount: stock,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 200,
      per100Protein: 10,
      per100Carbs: 20,
      per100Fat: 5,
    ),
  );
}

final InventoryItem _oats = _food('oats', 'Oats', stock: 500);
final InventoryItem _rice = _food('rice', 'Rice', stock: 250);

/// Opens the item hub of oats with [picks], rice by default, and records
/// what it closes with in [results].
Widget _buildHarness(
  List<InventoryItemHubResult?> results, {
  List<InventoryItem>? picks,
}) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      // Signed out: the hub's shopping list and serving reads stay empty.
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
      userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
    ],
  );
  addTearDown(container.dispose);

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: _openKey,
              onPressed: () async {
                results.add(
                  await Navigator.of(context).push<InventoryItemHubResult>(
                    MaterialPageRoute(
                      fullscreenDialog: true,
                      builder: (_) => InventoryItemHubPage(
                        item: _oats,
                        initialPicks: picks ?? [_rice],
                        onAction: (_, _) async => false,
                      ),
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _openHub(
  WidgetTester tester, [
  List<InventoryItemHubResult?>? results,
  List<InventoryItem>? picks,
]) async {
  await tester.pumpWidget(_buildHarness(results ?? [], picks: picks));
  await tester.tap(find.byKey(_openKey));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Types [text] into the focused field, as the keyboard does.
Future<void> _type(WidgetTester tester, String text) async {
  tester.testTextInput.enterText(text);
  await tester.pump();
}

/// Focuses the amount field of [itemId] and types [text] into it.
Future<void> _enter(WidgetTester tester, String itemId, String text) async {
  await tester.enterText(
    find.byKey(EatCombineSection.amountFieldKey(itemId)),
    text,
  );
  await tester.pump();
}

TextField _field(WidgetTester tester, String itemId) {
  return tester.widget<TextField>(
    find.byKey(EatCombineSection.amountFieldKey(itemId)),
  );
}

/// The row of the food [name] ("Rice": the Vorrat item "rice").
Finder _rowOf(String name) =>
    find.byKey(Key('eat_ingredient_row_${name.toLowerCase()}'));

Finder _inRow(String name, String text) {
  return find.descendant(of: _rowOf(name), matching: find.text(text));
}

/// Calories of the whole meal in the strip of the head (K139: not on the
/// main button).
int _mealKcal(WidgetTester tester) =>
    int.parse(stripText(tester, eatHeadStrip).split(' ').first);

void main() {
  testWidgets('a picked food without calories leaves the meal kcal off the '
      'button instead of the hub item kcal', (tester) async {
    final water = InventoryItem.create(
      id: 'water',
      name: 'Water',
      entryDate: DateTime(2026, 10),
      storeName: 'Store',
      quantity: 1,
      initialAmount: 500,
      currentAmount: 500,
      amountUnit: InventoryAmountUnit.gram,
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Sugar: 1,
      ),
    );
    await _openHub(tester, null, [water]);
    expect(_inRow('Water', 'Water'), findsOneWidget);

    expect(eatHeadStrip, findsNothing, reason: 'no kcal of the meal');
    expect(
      find.descendant(
        of: find.byKey(_confirmKey),
        matching: find.textContaining('kcal'),
      ),
      findsNothing,
    );
  });

  testWidgets('tapping the amount of a food types its grams', (tester) async {
    await _openHub(tester);
    expect(_inRow('Rice', '100 g'), findsOneWidget);
    final kcalBefore = _mealKcal(tester);

    await _tap(tester, find.byKey(EatCombineSection.amountKey('rice')));

    final field = _field(tester, 'rice');
    expect(field.focusNode!.hasFocus, isTrue);
    expect(field.controller!.text, '100');

    await _type(tester, '137');

    expect(_inRow('Rice', '137 g'), findsOneWidget);
    expect(_inRow('Rice', '274 kcal'), findsOneWidget);
    expect(_mealKcal(tester), kcalBefore + 74);
    expect(find.text(_invalidAmount), findsNothing);
  });

  testWidgets('a tap on the row opens the field with the keyboard (K158); a '
      'decimal stays as typed, the stock takes whole grams', (tester) async {
    await _openHub(tester);

    await _tap(tester, find.text('Rice'));
    expect(_field(tester, 'rice').focusNode!.hasFocus, isTrue);
    expect(find.byType(Slider), findsNothing, reason: 'no ruler (K149)');

    await _enter(tester, 'rice', '37,5');

    expect(_field(tester, 'rice').controller!.text, '37,5');
    expect(_inRow('Rice', '38 g'), findsOneWidget);
  });

  testWidgets('an amount the food cannot take shows an error and keeps the '
      'amount', (tester) async {
    final results = <InventoryItemHubResult?>[];
    await _openHub(tester, results);
    await _tap(tester, find.byKey(EatCombineSection.amountKey('rice')));

    // Only 250 g of rice are left.
    await _type(tester, '300');

    expect(_inRow('Rice', _onlyLeft), findsOneWidget);
    expect(_inRow('Rice', '100 g'), findsOneWidget);

    await _type(tester, '0');
    expect(_inRow('Rice', _invalidAmount), findsOneWidget);

    // K155: an emptied field shows no text and the amount from opening.
    await _type(tester, '');
    expect(find.text(_invalidAmount), findsNothing);
    expect(_inRow('Rice', '100 g'), findsOneWidget);

    await _type(tester, 'abc');
    expect(_inRow('Rice', _invalidAmount), findsOneWidget);

    // A number the food takes again clears the text.
    await _enter(tester, 'rice', '250');
    expect(find.text(_invalidAmount), findsNothing);
    expect(_inRow('Rice', '250 g'), findsOneWidget);

    await _tap(tester, find.byKey(_mealToDiaryKey));

    final meal = results.single! as InventoryItemHubMeal;
    expect(meal.picks.single.request.inventoryAmount, 250);
  });

  testWidgets('an amount typed digit by digit past the stock goes back to '
      'the amount before typing', (tester) async {
    final results = <InventoryItemHubResult?>[];
    await _openHub(tester, results);
    await _tap(tester, find.byKey(EatCombineSection.amountKey('rice')));

    // "3" and "30" are fine, "300" is more than the 250 g left.
    for (final text in ['3', '30', '300']) {
      await _type(tester, text);
    }

    expect(_inRow('Rice', _onlyLeft), findsOneWidget);
    expect(_field(tester, 'rice').controller!.text, '300');

    await _tap(tester, find.byKey(_mealToDiaryKey));

    final meal = results.single! as InventoryItemHubMeal;
    expect(meal.picks.single.request.inventoryAmount, 100);
  });

  testWidgets('the hub item types its amount like its eat page', (
    tester,
  ) async {
    final results = <InventoryItemHubResult?>[];
    await _openHub(tester, results);

    await _tap(tester, find.byKey(EatCombineSection.amountKey('oats')));
    expect(_field(tester, 'oats').focusNode!.hasFocus, isTrue);

    await _type(tester, '137');

    expect(_inRow('Oats', '137 g'), findsOneWidget);
    expect(_inRow('Oats', '274 kcal'), findsOneWidget);

    // More than the 500 g in stock is refused once the meal is confirmed,
    // as on the eat page.
    await _type(tester, '600');
    await _tap(tester, find.byKey(_mealToDiaryKey));

    expect(results, isEmpty);
    expect(_inRow('Oats', _onlyLeft500), findsOneWidget);

    await _tap(tester, find.byKey(EatCombineSection.amountKey('oats')));
    await _type(tester, '137');
    await _tap(tester, find.byKey(_mealToDiaryKey));

    final meal = results.single! as InventoryItemHubMeal;
    expect(meal.request.inventoryAmount, 137);
    expect(meal.picks.single.request.inventoryAmount, 100);
  });
}

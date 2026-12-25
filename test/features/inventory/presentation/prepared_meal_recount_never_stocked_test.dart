import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_amount_page.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_pending_food_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/stock_amount/stock_amount_inputs.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/no_last_cook.dart';
import '../../kochmodus/application/cook_services_harness.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';

// P43: "Ändern" on the entered card counts what the cook has at home, which is
// stock even for a food that only "Nicht wiegen" made (`neverStocked`): the
// rest of it stays after finishing.

const _openKey = ValueKey<String>('open');

final InventoryItem _estimate = InventoryItem.create(
  id: 'flour',
  name: 'Flour',
  entryDate: DateTime(2026, 11, 12),
  storeName: 'Store',
  quantity: 1,
).copyWith(neverStocked: true);

const _need = TemplateIngredientRequirement(
  amount: 250,
  unit: TemplateIngredientUnit.gram,
  name: 'Flour',
);

void main() {
  testWidgets('P43: recounting an estimate food makes it stock', (
    tester,
  ) async {
    final stock = FakeInventoryItemRepository([_estimate]);
    InventoryItem? saved;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [inventoryItemRepositoryProvider.overrideWithValue(stock)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                key: _openKey,
                onPressed: () async {
                  saved = await PreparedMealPendingFoodFlow.recount(
                    context: context,
                    item: _estimate,
                    need: _need,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(_openKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(StockAmountField.fieldKey), '750');
    await tester.pump();
    await tester.tap(find.byKey(InventoryStockAmountPage.applyKey));
    await tester.pumpAndSettle();

    expect(saved?.neverStocked, isFalse);
    expect(stock.items.single.neverStocked, isFalse);
    expect(stock.items.single.currentAmount, 750);
  });

  test('P43: the food that was recounted gives what the line needs; after '
      'finishing the rest stays', () async {
    // As recount saves it: stock of 750 g, not marked.
    final counted = _estimate.copyWith(
      neverStocked: false,
      nutrition: completeNutrition,
      initialAmount: 750,
      currentAmount: 750,
      amountUnit: InventoryAmountUnit.gram,
    );
    final harness = await CookHarness.open();
    final service = CookRunFinishService(
      runs: harness.runs,
      inventory: harness.inventory,
      meals: harness.meals,
      templates: harness.templates,
      clock: () => DateTime.utc(2026, 12, 25, 12),
      lastCook: noLastCook(),
      utensils: FakeKitchenUtensilRepository(),
    );
    final run = buildCookRun(
      step: CookRunStep.portion,
      pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
      meals: const [
        CookMealDraft(
          potId: 'pot-a',
          name: 'Eintopf',
          count: 2,
          inPieces: false,
          grossWeight: 1500,
        ),
      ],
      lines: [
        textLine(
          'a',
          '250 g Flour',
          settlement: assigned({counted.id: 250}),
          addedItemIds: [counted.id],
        ),
      ],
    );
    await harness.stock([counted]);
    await harness.start(run);

    await service.finish(run.id);
    await harness.settle();

    final left = await harness.storedItem(counted.id);
    expect(left, isNotNull, reason: 'the rest stays in the Vorrat');
    expect(left!.currentAmount, 500);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_flow.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_page.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_stock_add_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../shoppinglist/support/fake_shopping_list_repository.dart';

final _now = DateTime(2026, 5, 13, 12, 30);

InventoryItem _milk() => InventoryItem.create(
  id: 'milk',
  name: 'Vollmilch',
  entryDate: DateTime.utc(2026, 5, 13),
  storeName: 'Store',
  quantity: 1,
  initialAmount: 1000,
  currentAmount: 1000,
  amountUnit: InventoryAmountUnit.milliliter,
);

Future<List<InventoryStockAddResult?>> _open(
  WidgetTester tester, {
  required bool offersEat,
  FakeShoppingListRepository? shoppingList,
}) async {
  final results = <InventoryStockAddResult?>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        // With a list, its real line watches the shopping list controller.
        if (shoppingList != null)
          shoppingListRepositoryProvider.overrideWithValue(shoppingList)
        else
          sourceItemInActiveShoppingListProvider.overrideWith(
            (ref, _) => false,
          ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await showInventoryStockAddPage(
                context: context,
                item: _milk(),
                offersEat: offersEat,
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  testWidgets('offers eating or planning only when asked to', (tester) async {
    await _open(tester, offersEat: false);

    expect(find.byKey(EatPageScaffold.planButtonKey), findsNothing);
    expect(find.byKey(EatPageScaffold.diaryButtonKey), findsNothing);
  });

  testWidgets('"Ins Tagebuch" eats the product instead', (tester) async {
    final results = await _open(tester, offersEat: true);

    await tester.tap(find.byKey(EatPageScaffold.diaryButtonKey));
    await tester.pumpAndSettle();

    expect(results.single, isA<InventoryStockAddEat>());
  });

  testWidgets('"Planen" plans the picked packages from today on, at the '
      'time of now', (tester) async {
    final results = await _open(tester, offersEat: true);

    await tester.ensureVisible(find.byKey(InventoryStockAddPage.increaseKey));
    await tester.tap(find.byKey(InventoryStockAddPage.increaseKey));
    await tester.pump();
    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await tester.pumpAndSettle();
    // The picker starts on today, like every plan button.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final plan = results.single! as InventoryStockAddPlan;
    expect(plan.day, _now);
    expect(plan.packages, 2);
  });

  testWidgets('the page stays open while "buy again" saves', (tester) async {
    final shoppingList = FakeShoppingListRepository()
      ..saveDelay = const Duration(seconds: 2);
    addTearDown(shoppingList.dispose);
    final results = await _open(
      tester,
      offersEat: false,
      shoppingList: shoppingList,
    );

    await tester.tap(find.byKey(const Key('eat_item_action_shopping_list')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('inventory_stock_add_close')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(results, isEmpty, reason: 'X waits for the save');
    await tester.tap(
      find.byKey(InventoryStockAddPage.confirmKey),
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(results, isEmpty, reason: 'confirm waits for the save too');

    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byKey(const Key('inventory_stock_add_close')));
    await tester.pumpAndSettle();
    expect(results, [null]);
  });

  testWidgets('K174: the calendar that plans is titled "Plan for"', (
    tester,
  ) async {
    await _open(tester, offersEat: true);
    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await tester.pumpAndSettle();
    expect(find.text('Plan for'), findsOneWidget);
  });
}

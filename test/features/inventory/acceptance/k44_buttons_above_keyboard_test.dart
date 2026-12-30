import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_flow.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_add_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../shoppinglist/support/fake_shopping_list_repository.dart';

// Source: K44 in lib/features/inventory/CRITERIA.md (#1061): the pages whose
// buttons stand without a dock, here "Vorrat aufgefüllt".
void main() {
  testWidgets('K44: "Vorrat aufgefüllt": the open keyboard covers no button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final shopping = FakeShoppingListRepository();
    addTearDown(shopping.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 9, 12)),
          shoppingListRepositoryProvider.overrideWithValue(shopping),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showInventoryStockAddPage(
                context: context,
                item: InventoryItem.create(
                  id: 'milk',
                  name: 'Vollmilch',
                  entryDate: DateTime.utc(2026, 12, 9),
                  storeName: 'Store',
                  quantity: 1,
                  initialAmount: 1000,
                  currentAmount: 1000,
                  amountUnit: InventoryAmountUnit.milliliter,
                ),
                offersEat: true,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final confirm = find.byKey(InventoryStockAddPage.confirmKey);
    final closed = tester.getRect(confirm);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    final open = tester.getRect(confirm);
    expect(open.bottom, lessThanOrEqualTo(480));
    // Lifted once, not twice.
    expect(open.bottom, closed.bottom - 300);
    expect(tester.takeException(), isNull);
  });
}

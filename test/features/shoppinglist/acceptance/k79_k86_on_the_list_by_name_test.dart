import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/application/inventory_low_stock_shopping_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/application/shopping_plan_needs.dart';
import 'package:yamt/features/shoppinglist/application/shopping_suggestions.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_hits.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_import_reading.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_import_review.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

// Source: K79-K86 in lib/features/shoppinglist/CRITERIA.md (user decision
// 2026-12-11: "Milch ist Milch. marke ist egal"). Every page decides
// "already on the list" by the name alone. The Vorrat item page and the
// stock add page (K80, K81) ask through `isSourceItemInActiveShoppingList`
// with the keys of the open household entries, as their provider does.

ShoppingListSourceItem _source(OnTheListRow row) =>
    (name: row.askName, brand: row.askBrand, initialQuantity: 1, unitPrice: 0);

ShoppingImportRow _importRow(String name, List<ShoppingListItem> items) =>
    ShoppingImportRow.of(
      ShoppingImportLine(name: name, quantity: 1, shelf: ShoppingShelf.other),
      items,
    );

/// A used up pack of [name] of [brand] in the Vorrat.
InventoryItem _usedUp(String id, String name, String? brand) =>
    InventoryItem.create(
      id: id,
      name: name,
      brand: brand,
      entryDate: acceptanceNow.subtract(const Duration(days: 3)),
      storeName: 'Aldi',
      quantity: 0,
    );

void main() {
  group('K80 / K81: the Vorrat item page and the stock add page', () {
    for (final row in onTheListTable) {
      test('K80/K81: ${describeRow(row)} -> ${row.listed}', () {
        final keys = computeActiveShoppingListItemKeys(listOfRow(row));

        expect(
          isSourceItemInActiveShoppingList(
            item: _source(row),
            activeItemKeys: keys,
          ),
          row.listed,
        );
      });
    }
  });

  group('K82: a plan need is not missing when its name is on the list', () {
    ShoppingPlanNeed need() => ShoppingPlanNeed(
      name: 'Milch',
      brand: 'Weihenstephan',
      day: DateTime(2026, 11, 17, 8),
      mealType: MealType.breakfast,
      amount: 200,
      inMilliliters: true,
      isPartial: false,
    );

    test('K82: Milch by Alpro on the list: Milch is not missing', () {
      final keys = computeActiveShoppingListItemKeys([
        entry('Milch', brand: 'Alpro'),
      ]);

      expect(groupShoppingPlanNeeds([need()], keys), isEmpty);
    });

    test('K82: the keys the app reads fresh (reminder, dialog) say the same '
        'as the live ones ("Vorschläge")', () async {
      final repository = FakeShoppingListRepository(
        initialItems: [entry('Milch', brand: 'Alpro')],
      );
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          shoppingListRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final keys = await container
          .read(shoppingListNamesServiceProvider)
          .listedKeys();

      expect(groupShoppingPlanNeeds([need()], keys), isEmpty);
    });

    test('K82: Milch not on the list in any brand: it is missing', () {
      final keys = computeActiveShoppingListItemKeys([entry('Milchreis')]);

      expect(
        groupShoppingPlanNeeds([need()], keys).single.needs.single.name,
        'Milch',
      );
    });
  });

  group('K83: "Vorschläge" leaves out what is on the list in any brand', () {
    for (final row in onTheListTable) {
      test('K83: ${describeRow(row)} -> ${row.listed}', () {
        expect(
          isSuggestionAlreadyListed(
            listOfRow(row),
            ShoppingSuggestion(
              name: row.askName,
              brand: row.askBrand,
              isLowStock: true,
            ),
          ),
          row.listed,
        );
      });
    }

    for (final onList in <(String, String?)>[
      ('Räucherlachs', 'Marke C'),
      ('Räucherlachs', null),
    ]) {
      testWidgets(
        'K83: Räucherlachs on the list as ${onList.$2 ?? 'no brand'}: '
        'no tile, the tab does not count it',
        (tester) async {
          useTallScreen(tester);
          final vorrat = FakeInventoryItemRepository([
            _usedUp('s1', 'Räucherlachs', 'Marke A'),
            _usedUp('s2', 'Räucherlachs', 'Marke B'),
            _usedUp('q1', 'Magerquark', 'Marke A'),
          ]);
          final list = FakeShoppingListRepository(
            initialItems: [entry(onList.$1, brand: onList.$2)],
          );
          addTearDown(list.dispose);
          final container = ProviderContainer(
            overrides: [
              inventoryItemRepositoryProvider.overrideWithValue(vorrat),
              shoppingListRepositoryProvider.overrideWithValue(list),
              plannedEntryRepositoryProvider.overrideWithValue(
                FakePlannedEntryRepository(),
              ),
              clockProvider.overrideWithValue(() => acceptanceNow),
            ],
          );
          addTearDown(container.dispose);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const MaterialApp(
                locale: Locale('de'),
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: InventoryShoppingListPage(),
              ),
            ),
          );
          await settle(tester);
          addTearDown(() async {
            await tester.pumpWidget(const SizedBox.shrink());
          });

          expect(textWords('Vorschläge · 1'), findsOneWidget);
          await openTab(tester, 'Vorschläge · 1');
          expect(find.text('Magerquark'), findsOneWidget);
          expect(find.text('Räucherlachs'), findsNothing);
        },
      );
    }
  });

  group('K84: the low-stock question does not come when the name is on the '
      'list', () {
    InventoryItem pack(String id, int left, String? brand) =>
        InventoryItem.create(
          id: id,
          name: 'Milch',
          brand: brand,
          entryDate: DateTime(2026, 11),
          storeName: 'Aldi',
          quantity: 1,
          initialAmount: 500,
          currentAmount: left,
          amountUnit: InventoryAmountUnit.gram,
          lastConsumedAt: acceptanceNow.subtract(const Duration(minutes: 1)),
        );

    Future<bool> asks(List<ShoppingListItem> onList) async {
      final vorrat = FakeInventoryItemRepository([
        pack('a', 125, 'Weihenstephan'),
      ]);
      final list = FakeShoppingListRepository(initialItems: onList);
      addTearDown(list.dispose);
      final container = ProviderContainer(
        overrides: [
          inventoryItemRepositoryProvider.overrideWithValue(vorrat),
          shoppingListRepositoryProvider.overrideWithValue(list),
          clockProvider.overrideWithValue(() => acceptanceNow),
        ],
      );
      addTearDown(container.dispose);
      // 325 g before, 200 g eaten, 125 g left: running low now.
      return await container
          .read(inventoryLowStockShoppingServiceProvider)
          .shouldAsk(pack('a', 325, 'Weihenstephan'), 200);
    }

    test('K84: Milch without brand on the list: no question', () async {
      expect(await asks([entry('Milch')]), isFalse);
    });

    test('K84: Milch by Alpro on the list: no question', () async {
      expect(await asks([entry('Milch', brand: 'Alpro')]), isFalse);
    });

    test('K84: only Milchreis on the list: the question comes', () async {
      expect(await asks([entry('Milchreis')]), isTrue);
    });

    for (final row in onTheListTable) {
      test('K84: ${describeRow(row)} -> ${row.listed}', () async {
        final list = FakeShoppingListRepository(initialItems: listOfRow(row));
        addTearDown(list.dispose);
        final container = ProviderContainer(
          overrides: [shoppingListRepositoryProvider.overrideWithValue(list)],
        );
        addTearDown(container.dispose);

        expect(
          await container
              .read(shoppingListNamesServiceProvider)
              .isListed(row.askName),
          row.listed,
        );
      });
    }
  });

  group('K85: the add line leaves out a product whose name is on the list', () {
    for (final row in onTheListTable) {
      test('K85: ${describeRow(row)} -> ${row.listed}', () {
        final hits = shoppingAddHits(
          '',
          items: listOfRow(row),
          suggestions: [
            ShoppingSuggestion(
              name: row.askName,
              brand: row.askBrand,
              isLowStock: true,
            ),
          ],
        );

        expect(hits.isEmpty, row.listed);
      });
    }

    for (final onList in <ShoppingListItem>[
      entry('Milch', brand: 'Alpro', id: 'on-list'),
      entry('Milch', id: 'on-list'),
    ]) {
      testWidgets('K85: Milch on the list as ${onList.brand ?? 'no brand'}: '
          'Skyr shows, no row Milch', (tester) async {
        useTallScreen(tester);
        await pumpShoppingPage(
          tester,
          items: [
            entry(
              'Milch',
              id: 'fav',
              brand: 'Weihenstephan',
              isFavorite: true,
              isArchived: true,
            ),
            onList,
          ],
          suggestions: const AsyncData([
            ShoppingSuggestion(
              name: 'Skyr',
              brand: 'Ehrmann',
              isOutOfStock: true,
            ),
          ]),
        );
        await openAddLine(tester);

        expect(addLineRow('Skyr'), findsOneWidget);
        expect(addLineRow('Milch'), findsNothing);
      });
    }
  });

  group('K86: the import review finds an entry whatever its brand', () {
    test('K86: Milch by Alpro, 2: not selected, listed 2x', () {
      final row = _importRow('Milch', [
        entry('Milch', brand: 'Alpro', quantity: 2),
      ]);

      expect(row.isSelected, isFalse);
      expect(row.listedQuantity, 2);
    });

    test('K86: Milch without brand, 2, import reads "milch": listed 2x', () {
      final row = _importRow('milch', [entry('Milch', quantity: 2)]);

      expect(row.isSelected, isFalse);
      expect(row.listedQuantity, 2);
    });

    test('K86: Milch 1 and Milch by Alpro 2: listed 3x', () {
      final row = _importRow('Milch', [
        entry('Milch', id: 'plain'),
        entry('Milch', id: 'alpro', brand: 'Alpro', quantity: 2),
      ]);

      expect(row.isSelected, isFalse);
      expect(row.listedQuantity, 3);
    });

    test('K86: only Milchreis on the list: selected, no such line', () {
      final row = _importRow('Milch', [entry('Milchreis')]);

      expect(row.isSelected, isTrue);
      expect(row.listedQuantity, isNull);
    });
  });
}

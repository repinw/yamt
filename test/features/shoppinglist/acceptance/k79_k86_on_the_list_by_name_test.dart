import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_low_stock_shopping_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/application/shopping_plan_needs.dart';
import 'package:yamt/features/shoppinglist/application/shopping_suggestions.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart';

// Source: K79 to K86 in lib/features/shoppinglist/CRITERIA.md (user decision
// 2026-12-11: "Milch ist Milch. marke ist egal"). Every page decides
// "already on the list" by the name alone, and an entry that is ticked (under
// "Zuletzt verwendet") is not on the list (user decision 2026-12-20 (#1068)).
// The Vorrat item page and the stock add page (K80, K81) ask through
// `isSourceItemInActiveShoppingList` with the keys of the open household
// entries, as their provider does.
//
// Left out ("Not decided"): whether an entry of the private list counts;
// whether typed hits leave out items already on the list (K85).

/// One row of K79 plus the new last row: `isTicked` puts the entry under
/// "Zuletzt verwendet" only.
typedef _Row = ({OnTheListRow row, bool isTicked});

final List<_Row> _rows = [
  for (final row in onTheListTable) (row: row, isTicked: false),
  (
    row: (
      entryName: 'Milch',
      entryBrand: null,
      askName: 'Milch',
      askBrand: null,
      listed: false,
    ),
    isTicked: true,
  ),
];

List<ShoppingListItem> _itemsOf(_Row row) => [
  if (row.row.entryName != null)
    entry(
      row.row.entryName!,
      id: 'on-list',
      brand: row.row.entryBrand,
      isDone: row.isTicked,
    ),
];

String _describe(_Row row) =>
    '${describeRow(row.row)}${row.isTicked ? ' (ticked)' : ''}';

ShoppingListSourceItem _source(OnTheListRow row) =>
    (name: row.askName, brand: row.askBrand, initialQuantity: 1, unitPrice: 0);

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

/// The list page with the tray, on a Vorrat and the plans [plans].
Future<void> _openTrayPage(
  WidgetTester tester, {
  required List<InventoryItem> stock,
  required List<ShoppingListItem> onTheList,
  List<CalorieEntry> plans = const [],
}) async {
  final list = FakeShoppingListRepository(initialItems: onTheList);
  addTearDown(list.dispose);
  final container = ProviderContainer(
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(
        FakeInventoryItemRepository(stock),
      ),
      shoppingListRepositoryProvider.overrideWithValue(list),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(plans: plans),
      ),
      clockProvider.overrideWithValue(() => acceptanceNow),
      ...householdMembersOverrides(memberCount: 1),
    ],
  );
  addTearDown(container.dispose);
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: const InventoryShoppingListPage(),
      ),
    ),
  );
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

/// The names of the tiles under [word] of the tray.
Future<List<String>> _under(WidgetTester tester, TrayWord word) async {
  await pickTrayWord(tester, word);
  expect(keyed('shopping_list_tray_tiles'), findsOneWidget);
  return trayNames(tester);
}

CalorieEntry _plan(String name, {String? brand}) => CalorieEntry.create(
  id: 'plan-$name',
  userId: 'user-1',
  name: name,
  brand: brand,
  mealType: MealType.breakfast,
  consumedAmount: 300,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 67,
  per100Protein: 12,
  per100Carbs: 4,
  per100Fat: 0.2,
  loggedAt: DateTime(2026, 11, 18, 8),
  sourceInventoryItemId: 'stock-$name',
);

/// Opens the review of an import that reads [reading] on a list holding
/// [onTheList].
Future<void> _openReview(
  WidgetTester tester, {
  required List<Map<String, Object?>> reading,
  required List<ShoppingListItem> onTheList,
}) async {
  useTallScreen(tester);
  await pumpShoppingPage(
    tester,
    items: onTheList,
    appTheme: true,
    aiAnswer: jsonEncode({'items': reading, 'skipped': <String>[]}),
  );
  await tapAndSettle(tester, keyed('shopping_list_import_button'));
  await tester.enterText(find.byKey(ShoppingImportKeys.textField), '- Milch');
  await settle(tester);
  await tapAndSettle(tester, find.byKey(ShoppingImportKeys.readButton));
}

Map<String, Object?> _read(String name) => {
  'name': name,
  'quantity': 1,
  'shelf': 'chilled',
};

bool _isSelected(WidgetTester tester) => tester
    .widget<Checkbox>(find.byKey(ShoppingImportKeys.rowCheckbox(0)))
    .value!;

void main() {
  setUpAll(loadAppFonts);

  group('K80 / K81: the Vorrat item page and the stock add page', () {
    for (final row in _rows) {
      test('K80/K81: ${_describe(row)} -> ${row.row.listed}', () {
        final keys = computeActiveShoppingListItemKeys(_itemsOf(row));

        expect(
          isSourceItemInActiveShoppingList(
            item: _source(row.row),
            activeItemKeys: keys,
          ),
          row.row.listed,
        );
      });
    }
  });

  group('K82: a plan need is not missing when its name is on the list', () {
    ShoppingPlanNeed need() => ShoppingPlanNeed(
      name: 'Milch',
      brand: 'Weihenstephan',
      day: DateTime(2026, 11, 18, 8),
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

    test('K82: Milch ticked only: Milch is missing', () {
      final keys = computeActiveShoppingListItemKeys([
        entry('Milch', brand: 'Alpro', isDone: true),
      ]);

      expect(groupShoppingPlanNeeds([need()], keys), hasLength(1));
    });

    test('K82: the name the app asks fresh says Milch is on the list '
        'when Milch by Alpro is', () async {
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
      final listed = await container
          .read(shoppingListNamesServiceProvider)
          .isListed('Milch');

      expect(listed, isTrue);
    });

    test('K82: Milch not on the list in any brand: it is missing', () {
      final keys = computeActiveShoppingListItemKeys([entry('Milchreis')]);

      expect(
        groupShoppingPlanNeeds([need()], keys).single.needs.single.name,
        'Milch',
      );
    });

    testWidgets('K82: the plan need under "Geht aus" is not there when Milch '
        'by Alpro is on the list', (tester) async {
      await _openTrayPage(
        tester,
        stock: [
          _usedUp('skyr', 'Skyr', 'Ehrmann'),
          InventoryItem.create(
            id: 'stock-Milch',
            name: 'Milch',
            brand: 'Weihenstephan',
            entryDate: acceptanceNow.subtract(const Duration(days: 3)),
            storeName: 'Aldi',
            quantity: 1,
            initialAmount: 500,
            currentAmount: 100,
            amountUnit: InventoryAmountUnit.gram,
          ),
        ],
        onTheList: [entry('Milch', brand: 'Alpro')],
        plans: [_plan('Milch', brand: 'Weihenstephan')],
      );

      final tiles = await _under(tester, TrayWord.stock);

      expect(tiles, contains('Skyr'), reason: 'the tray holds its tiles');
      expect(tiles, isNot(contains('Milch')));
    });

    testWidgets('K82: the plan need "Milch" shows under "Geht aus" when Milch '
        'is not on the list in any brand', (tester) async {
      await _openTrayPage(
        tester,
        stock: [
          _usedUp('skyr', 'Skyr', 'Ehrmann'),
          InventoryItem.create(
            id: 'stock-Milch',
            name: 'Milch',
            brand: 'Weihenstephan',
            entryDate: acceptanceNow.subtract(const Duration(days: 3)),
            storeName: 'Aldi',
            quantity: 1,
            initialAmount: 500,
            currentAmount: 100,
            amountUnit: InventoryAmountUnit.gram,
          ),
        ],
        onTheList: [entry('Milchreis')],
        plans: [_plan('Milch', brand: 'Weihenstephan')],
      );

      final tiles = await _under(tester, TrayWord.stock);

      expect(tiles, containsAll(['Milch', 'Skyr']));
    });
  });

  group('K83: the tray leaves out what is on the list in any brand', () {
    for (final row in _rows) {
      test('K83: ${_describe(row)} -> ${row.row.listed}', () {
        expect(
          isSuggestionAlreadyListed(
            _itemsOf(row),
            ShoppingSuggestion(
              name: row.row.askName,
              brand: row.row.askBrand,
              isLowStock: true,
            ),
          ),
          row.row.listed,
        );
      });
    }

    for (final onList in <(String, String?)>[
      ('Räucherlachs', 'Marke C'),
      ('Räucherlachs', null),
    ]) {
      testWidgets(
        'K83: Räucherlachs on the list as ${onList.$2 ?? 'no brand'}: '
        'no tile under "Geht aus" or "Zuletzt verwendet"',
        (tester) async {
          await _openTrayPage(
            tester,
            stock: [
              _usedUp('s1', 'Räucherlachs', 'Marke A'),
              _usedUp('s2', 'Räucherlachs', 'Marke B'),
              _usedUp('q1', 'Magerquark', 'Marke A'),
            ],
            onTheList: [entry(onList.$1, brand: onList.$2)],
          );

          final stock = await _under(tester, TrayWord.stock);
          final recent = await _under(tester, TrayWord.recent);

          expect(stock, contains('Magerquark'));
          expect(recent, contains('Magerquark'));
          expect(stock, isNot(contains('Räucherlachs')));
          expect(recent, isNot(contains('Räucherlachs')));
        },
      );
    }

    testWidgets('K83: Räucherlachs on the list and a plan needs it too: no '
        'plan need under "Geht aus"', (tester) async {
      await _openTrayPage(
        tester,
        stock: [
          _usedUp('stock-Räucherlachs', 'Räucherlachs', 'Marke A'),
          _usedUp('q1', 'Magerquark', 'Marke A'),
        ],
        onTheList: [entry('Räucherlachs', brand: 'Marke C')],
        plans: [_plan('Räucherlachs', brand: 'Marke A')],
      );

      final stock = await _under(tester, TrayWord.stock);

      expect(stock, contains('Magerquark'));
      expect(stock, isNot(contains('Räucherlachs')));
    });

    testWidgets('K83: a favorite on the list stays under "Favoriten", with a '
        'check', (tester) async {
      await _openTrayPage(
        tester,
        stock: [_usedUp('q1', 'Magerquark', 'Marke A')],
        onTheList: [entry('Räucherlachs', isFavorite: true)],
      );

      final favorites = await _under(tester, TrayWord.favorites);

      expect(favorites, ['Räucherlachs']);
      expect(keyed('shopping_list_tray_check_Räucherlachs'), findsOneWidget);
    });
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
              .shortageToAsk(pack('a', 325, 'Weihenstephan'), 200) !=
          null;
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

    test('K84: Milch ticked only: the question comes', () async {
      expect(await asks([entry('Milch', isDone: true)]), isTrue);
    });

    for (final row in _rows) {
      test('K84: ${_describe(row)} -> ${row.row.listed}', () async {
        final list = FakeShoppingListRepository(initialItems: _itemsOf(row));
        addTearDown(list.dispose);
        final container = ProviderContainer(
          overrides: [shoppingListRepositoryProvider.overrideWithValue(list)],
        );
        addTearDown(container.dispose);

        expect(
          await container
              .read(shoppingListNamesServiceProvider)
              .isListed(row.row.askName),
          row.row.listed,
        );
      });
    }
  });

  group('K85: the tray decides "on the list" by the name', () {
    for (final onList in <ShoppingListItem>[
      entry('Milch', brand: 'Alpro', id: 'on-list'),
      entry('Milch', id: 'on-list'),
    ]) {
      testWidgets('K85: Milch on the list as ${onList.brand ?? 'no brand'}: '
          'Skyr shows, no tile Milch, under both words', (tester) async {
        await _openTrayPage(
          tester,
          stock: [
            _usedUp('m1', 'Milch', 'Weihenstephan'),
            _usedUp('s1', 'Skyr', 'Ehrmann'),
          ],
          onTheList: [onList],
        );

        final recent = await _under(tester, TrayWord.recent);
        final stock = await _under(tester, TrayWord.stock);

        expect(recent, contains('Skyr'));
        expect(stock, contains('Skyr'));
        expect(recent, isNot(contains('Milch')));
        expect(stock, isNot(contains('Milch')));
      });
    }
  });

  group('K86: the import review finds an entry whatever its brand', () {
    Future<void> expectListed(
      WidgetTester tester, {
      required List<ShoppingListItem> onTheList,
      required String reads,
      required int count,
    }) async {
      await _openReview(tester, reading: [_read(reads)], onTheList: onTheList);
      expect(_isSelected(tester), isFalse);
      expect(
        textIn(
          find.byKey(ShoppingImportKeys.row(0)),
          'Steht schon auf der Liste ($count×)',
        ),
        findsOneWidget,
      );
    }

    testWidgets('K86: Milch by Alpro, 2: not selected, listed 2x', (
      tester,
    ) async {
      await expectListed(
        tester,
        onTheList: [entry('Milch', brand: 'Alpro', quantity: 2)],
        reads: 'Milch',
        count: 2,
      );
    });

    testWidgets('K86: Milch without brand, 2, import reads "milch": listed '
        '2x', (tester) async {
      await expectListed(
        tester,
        onTheList: [entry('Milch', quantity: 2)],
        reads: 'milch',
        count: 2,
      );
    });

    testWidgets('K86: Milch 1 and Milch by Alpro 2: listed 3x', (tester) async {
      await expectListed(
        tester,
        onTheList: [
          entry('Milch', id: 'plain'),
          entry('Milch', id: 'alpro', brand: 'Alpro', quantity: 2),
        ],
        reads: 'Milch',
        count: 3,
      );
    });

    testWidgets('K86: only Milchreis on the list: selected, no such line', (
      tester,
    ) async {
      await _openReview(
        tester,
        reading: [_read('Milch')],
        onTheList: [entry('Milchreis')],
      );

      expect(_isSelected(tester), isTrue);
      expect(find.textContaining('Steht schon auf der Liste'), findsNothing);
    });

    testWidgets('K86: Milch ticked only, under "Zuletzt verwendet": selected, '
        'no such line', (tester) async {
      await _openReview(
        tester,
        reading: [_read('Milch')],
        onTheList: [entry('Milch', isDone: true)],
      );

      expect(_isSelected(tester), isTrue);
      expect(find.textContaining('Steht schon auf der Liste'), findsNothing);
    });

    testWidgets('K86: a row renamed to "Milch" on the review page finds Milch '
        'by Alpro', (tester) async {
      await _openReview(
        tester,
        reading: [_read('Milchreis')],
        onTheList: [entry('Milch', brand: 'Alpro', quantity: 2)],
      );
      expect(_isSelected(tester), isTrue);

      await tapAndSettle(tester, find.byKey(ShoppingImportKeys.rowName(0)));
      await tester.enterText(find.byKey(AppInputSheet.fieldKey), 'Milch');
      await settle(tester);
      await tapAndSettle(tester, find.byKey(AppInputSheet.submitKey));

      expect(_isSelected(tester), isFalse);
      expect(
        textIn(
          find.byKey(ShoppingImportKeys.row(0)),
          'Steht schon auf der Liste (2×)',
        ),
        findsOneWidget,
      );
    });
  });
}

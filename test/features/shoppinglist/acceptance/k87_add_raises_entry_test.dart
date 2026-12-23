import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_keys.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';

// Source: K87 in lib/features/shoppinglist/CRITERIA.md (building session
// 2026-12-11; K75; K79). Adding a name that is open on the same list raises
// that entry, whatever the brand. "Not decided" lines (ticked-off entries)
// are not tested.

typedef _Kept = (String? brand, int quantity, bool isPrivate);

List<_Kept> _kept(List<ShoppingListItem> items) => [
  for (final item in items) (item.brand, item.quantity, item.isPrivate),
];

List<ShoppingListItem> _add(
  List<ShoppingListItem> open, {
  required String? brand,
  bool isPrivate = false,
  String name = 'Milch',
}) {
  const addition = ShoppingListAddition();
  return addition.mergeAddedItem(
    previousItems: open,
    input: addition.parseAddItemInput(
      name: name,
      brand: brand,
      quantity: 1,
      estimatedUnitPrice: 0,
      isPrivate: isPrivate,
    )!,
    generatedId: 'new',
  );
}

void main() {
  setUpAll(loadAppFonts);

  group('K87: the table', () {
    test('K87: WS,1 + WS,1 -> one entry WS,2', () {
      final result = _add([
        entry('Milch', brand: 'Weihenstephan'),
      ], brand: 'Weihenstephan');

      expect(_kept(result), [('Weihenstephan', 2, false)]);
    });

    test('K87: WS,1 + no brand,1 -> one entry WS,2', () {
      final result = _add([
        entry('Milch', brand: 'Weihenstephan'),
      ], brand: null);

      expect(_kept(result), [('Weihenstephan', 2, false)]);
    });

    test('K87: WS,1 + Alpro,1 -> one entry WS,2', () {
      final result = _add([
        entry('Milch', brand: 'Weihenstephan'),
      ], brand: 'Alpro');

      expect(_kept(result), [('Weihenstephan', 2, false)]);
    });

    test('K87: no brand,1 + Alpro,1 -> one entry without brand,2', () {
      final result = _add([entry('Milch')], brand: 'Alpro');

      expect(_kept(result), [(null, 2, false)]);
    });

    test('K87: no brand,2 + no brand,1 -> 3 (K75)', () {
      final result = _add([entry('Milch', quantity: 2)], brand: null);

      expect(_kept(result), [(null, 3, false)]);
    });

    test('K87: Milch,1 and Alpro,1 + Alpro -> the same brand wins', () {
      final result = _add([
        entry('Milch', id: 'plain'),
        entry('Milch', id: 'alpro', brand: 'Alpro'),
      ], brand: 'Alpro');

      expect(_kept(result), [(null, 1, false), ('Alpro', 2, false)]);
    });

    test('K87: Alpro,1 then Milch,1 + Weihenstephan -> the first in list '
        'order', () {
      final result = _add([
        entry('Milch', id: 'alpro', brand: 'Alpro'),
        entry('Milch', id: 'plain'),
      ], brand: 'Weihenstephan');

      expect(_kept(result), [('Alpro', 2, false), (null, 1, false)]);
    });

    test('K87: household Milch + my private Milch -> two entries', () {
      final result = _add([entry('Milch')], brand: null, isPrivate: true);

      expect(_kept(result), [(null, 1, false), (null, 1, true)]);
    });

    test('K87: the raised entry keeps its name and brand, the brand of the '
        'added item is not stored', () {
      final result = _add([
        entry('Milch', brand: 'Weihenstephan'),
      ], brand: 'Alpro');

      expect(result, hasLength(1), reason: 'no second entry');
      expect(result.single.name, 'Milch');
      expect(result.single.brand, 'Weihenstephan');
      expect(result.single.normalizedBrand, 'weihenstephan');
    });
  });

  testWidgets('K87: typing "Milch" + OK in the tray raises the open Milch by '
      'Weihenstephan', (tester) async {
    final app = await pumpListPage(
      tester,
      stored: [storedEntry('Milch', brand: 'Weihenstephan', addedAt: past(1))],
    );

    await addInTray(tester, 'Milch');

    final milk = (await app.stored()).where((item) => item.name == 'Milch');
    expect(milk, hasLength(1), reason: 'no second entry');
    expect(milk.single.brand, 'Weihenstephan');
    expect(milk.single.quantity, 2);
  });

  testWidgets('K87: raising keeps the place of the entry in the order (K101, '
      'proposal 2026-12-22)', (tester) async {
    await pumpListPage(
      tester,
      stored: [
        storedEntry('Milch', addedAt: past(1)),
        storedEntry('Eier', addedAt: past(2)),
      ],
    );

    await addInTray(tester, 'Milch');

    expect(homeNames(tester), ['Milch', 'Eier']);
  });

  testWidgets('K87: "+1 dazu" of the import raises Milch by Weihenstephan', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Milch', brand: 'Weihenstephan')],
      appTheme: true,
      aiAnswer: jsonEncode({
        'items': [
          {'name': 'Milch', 'quantity': 1, 'shelf': 'chilled'},
        ],
        'skipped': <String>[],
      }),
    );
    await tapAndSettle(tester, keyed('shopping_list_import_button'));
    await tester.enterText(
      find.byKey(ShoppingImportKeys.textField),
      '- 1 Milch',
    );
    await settle(tester);
    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.readButton));
    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.rowCheckbox(0)));
    expect(find.text('+1 dazu'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(ShoppingImportKeys.addButton));

    final milk = (await app.stored()).where((item) => item.name == 'Milch');
    expect(milk, hasLength(1), reason: 'no second entry');
    expect(milk.single.brand, 'Weihenstephan');
    expect(milk.single.quantity, 2);
  });
}

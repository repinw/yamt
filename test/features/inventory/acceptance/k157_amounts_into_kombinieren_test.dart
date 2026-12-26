import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_combine_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_item_actions_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_home_shell_top_chrome.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import 'combine_harness.dart' show combineTap;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'unified_look_harness.dart' as look;

// Source: K157 in the criteria of the inventory feature (#1062, phone test
// 2026-12-26): the amounts entered on the eat page and on Kombinieren survive
// the way through the Vorrat selection. The way is the real one: eat page of
// "Skyr" with 500 g, its link "Mit anderem Lebensmittel kombinieren", the
// selection in the Vorrat, the check mark, Kombinieren.

// "Skyr" has no portion and was never eaten, so its eat page starts with 1
// "Gramm" (K110, last row of its table). That is "its default amount" for the
// page's own food. A food that only joined the selection (a long press) starts
// at 100 g, as "Haferflocken" does; the food of the long press opens the page.
InventoryItem _skyr({int left = 500, double? serving}) =>
    stockFood('Skyr', id: 'skyr', left: left, initial: 500, serving: serving);
final InventoryItem _hafer = stockFood('Haferflocken', id: 'hafer');
final InventoryItem _milch = stockFood('Milch', id: 'milch');

Future<FakeInventoryItemRepository> _open(
  WidgetTester tester, {
  double? serving,
}) async {
  final items = [_skyr(serving: serving), _hafer, _milch];
  final repository = FakeInventoryItemRepository(items);
  await look.pumpVorratPage(tester, items: items, repository: repository);
  return repository;
}

/// Opens the eat page of "Skyr" and enters [amount] grams ("" for an empty
/// field).
Future<void> _eatPage(WidgetTester tester, {String? amount}) async {
  await tester.tap(look.rowOf('skyr'));
  await look.settle(tester);
  if (amount != null) {
    if (amount.isEmpty) {
      await dockEnterNumber(tester, '');
    } else {
      await dockEnterAmount(tester, amount);
    }
  }
}

Future<void> _tapCombineLink(WidgetTester tester) async {
  final link = find.byKey(EatItemActionsCard.combineKey);
  expect(link, findsOneWidget, reason: 'the eat page offers the combine link');
  await tester.ensureVisible(link);
  await tester.tap(link);
  await look.settle(tester);
}

Future<void> _toggle(WidgetTester tester, String id) async {
  await tester.ensureVisible(look.rowOf(id));
  await tester.tap(look.rowOf(id));
  await look.settle(tester);
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey));
  await look.settle(tester);
}

Finder _row(String id) => find.byKey(Key('eat_ingredient_row_$id'));

void _expectAmount(String id, String amount) {
  final shown = [
    for (final text
        in find
            .descendant(of: _row(id), matching: find.byType(Text))
            .evaluate()
            .map((e) => e.widget as Text))
      text.data,
  ];
  expect(
    find.descendant(of: _row(id), matching: find.text(amount)),
    findsOneWidget,
    reason: '"$id" counts $amount; the row shows $shown',
  );
}

/// Every text of the row [id], for the reasons of the failures.
List<String?> _shownIn(String id) => [
  for (final element
      in find.descendant(of: _row(id), matching: find.byType(Text)).evaluate())
    (element.widget as Text).data,
];

/// The kcal text of the row [id], as the row shows it.
String? _kcalOf(String id) {
  final texts = find
      .descendant(of: _row(id), matching: find.byType(Text))
      .evaluate()
      .map((e) => norm((e.widget as Text).data ?? ''))
      .where((text) => text.endsWith('kcal'));
  return texts.isEmpty ? null : texts.first;
}

/// Opens Kombinieren from the eat page of "Skyr" with [amount] and "Hafer"
/// picked.
Future<void> _toKombinieren(
  WidgetTester tester, {
  String? amount = '200',
}) async {
  await _eatPage(tester, amount: amount);
  await _tapCombineLink(tester);
  await _toggle(tester, 'hafer');
  await _confirm(tester);
  expect(_row('skyr'), findsOneWidget, reason: 'Kombinieren shows "Skyr"');
}

Future<void> _typeAmount(WidgetTester tester, String id, String text) async {
  await combineTap(tester, find.byKey(EatCombineSection.amountKey(id)));
  tester.testTextInput.enterText(text);
  await tester.pumpAndSettle();
  // Closes the field again.
  await combineTap(
    tester,
    find.descendant(
      of: _row(id),
      matching: find.text(
        const {'hafer': 'Haferflocken', 'banane': 'Banane'}[id] ?? 'Skyr',
      ),
    ),
  );
}

Future<void> _addFood(WidgetTester tester) async {
  await combineTap(tester, find.byKey(EatCombineSection.addKey));
  await look.settle(tester);
}

void main() {
  testWidgets('K157: 200 g entered, "Haferflocken" picked: "Skyr" 200 g, '
      '"Haferflocken" 100 g', (tester) async {
    final vorrat = await _open(tester);

    await _toKombinieren(tester);

    _expectAmount('skyr', '200 g');
    _expectAmount('hafer', '100 g');
    expect(
      vorrat.items.firstWhere((item) => item.id == 'skyr').currentAmount,
      500,
      reason: 'nothing is written to the Vorrat',
    );
  });

  testWidgets('K157: a portion picked on the eat page: "Skyr" counts the '
      'same amount', (tester) async {
    await _open(tester, serving: 150);
    await tester.tap(look.rowOf('skyr'));
    await look.settle(tester);
    await openPortionList(tester);
    const units = ['Gramm', 'Milliliter', 'Stück', '+ Neue Portion'];
    final portion = portionRows(tester).firstWhere((r) => !units.contains(r));
    await pickPortion(tester, portion);
    // Two portions of 150 g.
    await dockEnterNumber(tester, '2');
    await _tapCombineLink(tester);
    await _toggle(tester, 'hafer');
    await _confirm(tester);

    _expectAmount('skyr', '300 g');
  });

  testWidgets('K157: "Banane" 150 g with 30 g inedible: the row counts 150 g '
      'with the values of 120 g; typing 20 counts 20 g whole; "In Vorrat" '
      'works', (tester) async {
    final items = [stockFood('Banane', id: 'banane', kcal: 100), _hafer];
    await look.pumpVorratPage(
      tester,
      items: items,
      repository: FakeInventoryItemRepository(items),
    );
    await tester.tap(look.rowOf('banane'));
    await look.settle(tester);
    await dockEnterAmount(tester, '150');
    final inedible = find.byKey(const Key('eat_item_action_inedible'));
    await tester.ensureVisible(inedible);
    await tester.tap(inedible);
    await look.settle(tester);
    final field = find.byKey(
      const Key('inventory_item_inedible_amount_dialog_field'),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, '30');
    await look.settle(tester);
    await _tapCombineLink(tester);
    await _toggle(tester, 'hafer');
    await _confirm(tester);

    _expectAmount('banane', '150 g');
    expect(
      _kcalOf('banane'),
      '120 kcal',
      reason: 'the values of 120 g; the row shows ${_shownIn('banane')}',
    );

    await _typeAmount(tester, 'banane', '20');

    _expectAmount('banane', '20 g');
    expect(
      _kcalOf('banane'),
      '20 kcal',
      reason: 'the values of 20 g; the row shows ${_shownIn('banane')}',
    );

    await tester.tap(find.text('In Vorrat'));
    await look.settle(tester);
    expect(
      find.byKey(EatCombineSection.addKey),
      findsNothing,
      reason: '"In Vorrat" does something: Kombinieren is closed',
    );
  });

  testWidgets('K157: the field on the eat page was empty: "Skyr" at its '
      'default amount', (tester) async {
    await _open(tester);

    await _toKombinieren(tester, amount: '');

    _expectAmount('skyr', '1 g');
  });

  testWidgets('K157: "Haferflocken" set to 60 g, then "+ Lebensmittel '
      'hinzufügen", "Milch" picked: 200 g, 60 g, "Milch" default', (
    tester,
  ) async {
    await _open(tester);
    await _toKombinieren(tester);
    await _typeAmount(tester, 'hafer', '60');
    _expectAmount('hafer', '60 g');

    await _addFood(tester);
    await _toggle(tester, 'milch');
    await _confirm(tester);

    _expectAmount('skyr', '200 g');
    _expectAmount('hafer', '60 g');
    _expectAmount('milch', '100 g');
  });

  testWidgets('K157: "Haferflocken" deselected and selected again: it is at '
      'its default amount, "Skyr" keeps 200 g', (tester) async {
    await _open(tester);
    await _toKombinieren(tester);
    await _typeAmount(tester, 'hafer', '60');
    await _addFood(tester);

    await _toggle(tester, 'hafer');
    await _toggle(tester, 'hafer');
    await _confirm(tester);

    _expectAmount('skyr', '200 g');
    _expectAmount('hafer', '100 g');
  });

  testWidgets('K157: Kombinieren closed with back, confirmed again: the '
      'amounts that came with the selection', (tester) async {
    await _open(tester);
    await _toKombinieren(tester);

    await tester.binding.handlePopRoute();
    await look.settle(tester);
    expect(
      find.byKey(InventoryHomeShellTopChrome.confirmSelectionKey),
      findsOneWidget,
    );
    await _confirm(tester);

    _expectAmount('skyr', '200 g');
  });

  testWidgets('K157: the selection ended, a new one started with a long '
      'press: every food at its default amount', (tester) async {
    await _open(tester);
    await _toKombinieren(tester);
    await tester.binding.handlePopRoute();
    await look.settle(tester);
    // The X of the selection ends it.
    await tester.tap(
      find.descendant(
        of: find.byType(InventoryHomeShellTopChrome),
        matching: find.byIcon(Icons.close_rounded),
      ),
    );
    await look.settle(tester);

    await look.enterSelectionByLongPress(tester, 'skyr');
    await _toggle(tester, 'hafer');
    await _confirm(tester);

    // The food that opened the page counts as the page's own food.
    _expectAmount('skyr', '1 g');
    _expectAmount('hafer', '100 g');
  });

  testWidgets('K157: "Skyr" drops to 150 g in the Vorrat before I confirm: '
      '"Skyr" at its default amount', (tester) async {
    final vorrat = await _open(tester);
    await _eatPage(tester, amount: '200');
    await _tapCombineLink(tester);
    await _toggle(tester, 'hafer');
    await tester.runAsync(
      () => vorrat.replaceItems([_skyr(left: 150), _hafer, _milch]),
    );
    await look.settle(tester);

    await _confirm(tester);

    // Nothing of the 200 g stays: they were more than the 150 g left.
    _expectAmount('skyr', '1 g');
  });

  testWidgets('K156: 1 onion as the page\'s own food: Kombinieren shows '
      '"Zwiebel" 1 Stück and a tap on the row opens no field', (tester) async {
    final items = [
      stockFood('Zwiebel', id: 'zwiebel', unit: InventoryAmountUnit.piece),
      _hafer,
    ];
    await look.pumpVorratPage(
      tester,
      items: items,
      repository: FakeInventoryItemRepository(items),
    );
    await tester.tap(look.rowOf('zwiebel'));
    await look.settle(tester);
    await _tapCombineLink(tester);
    await _toggle(tester, 'hafer');
    await _confirm(tester);

    expect(
      find.descendant(of: _row('zwiebel'), matching: find.text('1 Stück')),
      findsOneWidget,
      reason:
          '"Zwiebel" 1 Stück, not 1000 Stück; the row shows '
          '${_shownIn('zwiebel')}',
    );
    expect(find.textContaining('000 Stück'), findsNothing);
    await tester.tap(
      find.descendant(of: _row('zwiebel'), matching: find.text('Zwiebel')),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.byKey(EatCombineSection.amountFieldKey('zwiebel')),
      findsNothing,
      reason: 'a tap on a food in pieces opens nothing',
    );
  });
}

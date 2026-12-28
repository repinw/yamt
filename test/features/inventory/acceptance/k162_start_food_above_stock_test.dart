import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ButtonStyleButton;
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'combine_harness.dart';
import 'eat_dock_harness.dart' show stockFood;

// Source: K162 in lib/features/inventory/CRITERIA.md (#1062, bug of
// 2026-12-26): on Kombinieren the start food above its stock says
// "Nur noch ... da.", not "Bitte gültige Zahlen eingeben.". The start food is
// the food whose eat page Kombinieren started from; "Reis" and "Linsen" are
// picked. The text comes when "In Vorrat" or "Mahlzeit ins Tagebuch" is
// tapped, not while typing.

const _invalid = 'Bitte gültige Zahlen eingeben.';
const _buttons = ['In Vorrat', 'Mahlzeit ins Tagebuch'];

InventoryItem _skyr() => stockFood('Skyr', id: 'skyr', initial: 500, kcal: 60);

/// What the table of K162 gives one start food.
typedef _Row = ({
  String label,
  InventoryItem Function() food,
  // What was entered on the eat page before Kombinieren, or null.
  Future<void> Function(WidgetTester, CombineApp, InventoryItem)? carried,
  // What is typed into the row of the start food, in states; null: nothing.
  List<String>? typed,
  String? text,
  // The text the field must keep after the tap, when something was typed.
  String? fieldKeeps,
  // What the row of the start food shows as its amount, null: not checked.
  String? shows,
});

Future<void> _carry(
  WidgetTester tester,
  CombineApp app,
  InventoryItem food,
  String amount, {
  String? inedible,
}) async {
  final eat = carriedIn(tester, app, food)..setAmountText(amount);
  if (inedible != null) eat.setInedibleAmountText(inedible);
  await tester.pumpAndSettle();
}

Finder _inRow(String text) =>
    find.descendant(of: combineRow('skyr'), matching: find.text(text));

/// Every text of the row [id], for the reasons of the failures.
List<String?> _shownIn(String id) => [
  for (final element
      in find
          .descendant(of: combineRow(id), matching: find.byType(Text))
          .evaluate())
    (element.widget as Text).data,
];

/// Every text on the page, in order: the totals and rows before and after a
/// tap.
List<String?> _pageTexts() => [
  for (final element in find.byType(Text).evaluate())
    (element.widget as Text).data,
];

/// K109: a start food in pieces keeps the dock line of its stock.
void _expectDockLine() => expect(
  find.text('Nur noch 3 Stück da'),
  findsOneWidget,
  reason: 'the dock says "Nur noch 3 Stück da"',
);

String _fieldText(WidgetTester tester, String id) {
  final editable = find.descendant(
    of: combineField(id),
    matching: find.byType(EditableText),
  );
  final finder = editable.evaluate().isEmpty ? combineField(id) : editable;
  return tester.widget<EditableText>(finder.first).controller.text;
}

void main() {
  final rows = <_Row>[
    (
      label: 'Skyr 500 g: 600 typed',
      food: _skyr,
      carried: null,
      typed: ['6', '60', '600'],
      text: 'Nur noch 500 g da.',
      fieldKeeps: '600',
      shows: '600 g',
    ),
    (
      label: 'Skyr 500 g: 501 typed',
      food: _skyr,
      carried: null,
      typed: ['5', '50', '501'],
      text: 'Nur noch 500 g da.',
      fieldKeeps: '501',
      shows: '501 g',
    ),
    (
      label: 'Milch 1000 ml: 1200 typed',
      food: () => stockFood(
        'Milch',
        id: 'skyr',
        left: 1000,
        initial: 1000,
        unit: InventoryAmountUnit.milliliter,
      ),
      carried: null,
      typed: ['1', '12', '120', '1200'],
      text: 'Nur noch 1000 ml da.',
      fieldKeeps: '1200',
      shows: '1200 ml',
    ),
    (
      label: 'Banane 500 g, 150 g with 30 g inedible carried in: 600 typed',
      food: () => stockFood('Banane', id: 'skyr', initial: 500, kcal: 100),
      carried: (t, app, food) => _carry(t, app, food, '150', inedible: '30'),
      typed: ['6', '60', '600'],
      text: 'Nur noch 500 g da.',
      fieldKeeps: '600',
      shows: '600 g',
    ),
    (
      label: 'Skyr 500 g: 600 g carried in',
      food: _skyr,
      carried: (t, app, food) => _carry(t, app, food, '600'),
      typed: null,
      text: 'Nur noch 500 g da.',
      fieldKeeps: null,
      shows: '600 g',
    ),
    (
      label: 'Eier 3 Stück, in pieces: 4 carried in',
      food: () => stockFood(
        'Eier',
        id: 'skyr',
        left: 3,
        initial: 10,
        unit: InventoryAmountUnit.piece,
      ),
      carried: (t, app, food) async {
        carriedIn(t, app, food).pickAmount(4, inPieces: true);
        await t.pumpAndSettle();
      },
      typed: null,
      text: 'Nur noch 3 Stk da.',
      fieldKeeps: null,
      shows: null,
    ),
    (
      label: 'Skyr 500 g: 0 typed',
      food: _skyr,
      carried: null,
      typed: ['0'],
      text: _invalid,
      fieldKeeps: '0',
      shows: null,
    ),
    (
      label: 'Skyr 500 g: only "," typed',
      food: _skyr,
      carried: null,
      typed: [','],
      text: _invalid,
      fieldKeeps: ',',
      shows: null,
    ),
    (
      label: 'Skyr 500 g: field emptied',
      food: _skyr,
      carried: null,
      typed: ['1', '12', '120', '12', '1', ''],
      text: _invalid,
      fieldKeeps: '',
      shows: null,
    ),
  ];

  Future<CombineApp> open(WidgetTester tester, _Row row) async {
    final food = row.food();
    final app = await pumpCombine(tester, start: food);
    await row.carried?.call(tester, app, food);
    if (row.typed != null) {
      await combineType(tester, food.id, row.typed!);
    }
    return app;
  }

  for (final button in _buttons) {
    for (final row in rows) {
      // A start food in pieces keeps the dock: "In Vorrat" stays locked there
      // (K109); its own test is below.
      if (button == 'In Vorrat' && row.label.startsWith('Eier')) continue;
      testWidgets('K162: ${row.label}: "${row.text}" under "$button", the '
          'page stays open and nothing is saved', (tester) async {
        final app = await open(tester, row);
        final text = row.text!;
        expect(
          find.text(text),
          findsNothing,
          reason: 'the text comes with the tap, not while typing',
        );
        if (row.label.startsWith('Eier')) _expectDockLine();
        final before = _pageTexts();

        await combineTap(tester, find.text(button));

        expect(
          find.descendant(of: combineRow('skyr'), matching: find.text(text)),
          findsOneWidget,
          reason:
              '"$text" stands in the row of the start food; the row shows '
              '${_shownIn('skyr')}',
        );
        if (text != _invalid) {
          expect(find.text(_invalid), findsNothing, reason: 'not the old text');
        }
        expect(combineRow('skyr'), findsOneWidget, reason: 'the page is open');
        expect(app.results, isEmpty, reason: 'nothing closed the page');
        expect(app.amountOf('reis'), 125, reason: 'the picked foods stay');
        final shows = row.shows;
        if (shows != null) {
          expect(
            find.descendant(of: combineRow('skyr'), matching: find.text(shows)),
            findsOneWidget,
            reason:
                'the row keeps the amount, not the amount from opening; '
                'the row shows ${_shownIn('skyr')}',
          );
        }
        final after = _pageTexts()..remove(text);
        expect(after, before, reason: 'the totals stay as before the tap');
        if (row.fieldKeeps != null) {
          expect(
            _fieldText(tester, 'skyr'),
            row.fieldKeeps,
            reason: 'the field keeps what I typed',
          );
        }
      });
    }
  }

  testWidgets('K162: Eier 3 Stück, 4 carried in: "In Vorrat" is locked, a tap '
      'closes nothing and brings no text in the row', (tester) async {
    final row = rows.firstWhere((r) => r.label.startsWith('Eier'));
    final app = await open(tester, row);

    _expectDockLine();
    await tester.ensureVisible(find.text('In Vorrat'));
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('In Vorrat'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(button.onPressed, isNull, reason: '"In Vorrat" is disabled');
    await tester.tap(find.text('In Vorrat'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(app.results, isEmpty, reason: 'nothing closed the page');
    expect(combineRow('skyr'), findsOneWidget, reason: 'the page is open');
    expect(find.text('Nur noch 3 Stk da.'), findsNothing);
    expect(find.text(_invalid), findsNothing);
    _expectDockLine();
  });

  testWidgets('K162: Skyr 500 g: 500 typed: no text, the meal is saved', (
    tester,
  ) async {
    final app = await pumpCombine(tester, start: _skyr());

    await combineType(tester, 'skyr', ['5', '50', '500']);
    await combineTap(tester, find.text('In Vorrat'));

    expect(find.text(_invalid), findsNothing);
    expect(find.textContaining('Nur noch'), findsNothing);
    expect(
      combineRow('skyr'),
      findsNothing,
      reason: 'the page closed after saving',
    );
    expect(app.results, hasLength(1));
  });

  testWidgets('K162: 600 typed, "In Vorrat" tapped, then 450 typed: the text '
      'goes', (tester) async {
    await pumpCombine(tester, start: _skyr());
    await combineType(tester, 'skyr', ['6', '60', '600']);
    await combineTap(tester, find.text('In Vorrat'));
    expect(_inRow('Nur noch 500 g da.'), findsOneWidget);

    await combineType(tester, 'skyr', ['4', '45', '450']);

    expect(find.textContaining('Nur noch'), findsNothing);
    expect(find.text(_invalid), findsNothing);
  });
}

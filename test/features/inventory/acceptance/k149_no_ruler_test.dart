import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'combine_harness.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'meal_edit_harness.dart';

// Source: K149 in lib/features/inventory/CRITERIA.md, section "Essen-Seite:
// Menge sofort offen, ohne Regler" (#1062).

/// The page has the number with a portion list, and none of what K149 removes.
void _expectNoRuler(WidgetTester tester) {
  expectDock(tester);
  for (final key in removedKeys) {
    expect(find.byKey(key), findsNothing, reason: 'no $key');
  }
  expect(find.byType(Slider), findsNothing, reason: 'no amount ruler');
  for (final text in removedTexts) {
    expect(find.textContaining(text), findsNothing, reason: 'no "$text"');
  }
  expect(find.text('0,5 / 1 ×'), findsNothing, reason: 'no count wheel');
  expect(find.textContaining(RegExp(r'^Portionen?\s*[−-]')), findsNothing);
  expect(find.text('¼'), findsNothing, reason: 'no mark ¼');
  expect(find.text('½'), findsNothing, reason: 'no mark ½');
}

void main() {
  testWidgets('K149: a Vorrat item has a number and a portion list, no ruler, '
      'no count wheel, no -/+ row, no remember links', (tester) async {
    await openItemPage(tester, magerquark());
    _expectNoRuler(tester);
  });

  testWidgets('K149: a Vorrat item in packs has no "Packungen - 1 +" row and '
      'no marks; the packages are rows of the list', (tester) async {
    await openItemPage(tester, skyr(left: 1000, initial: 1000, quantity: 2));
    _expectNoRuler(tester);
    final rows = await listOf(tester);
    expect(rows, contains('Packung (500 g)'));
  });

  testWidgets('K149: a cooked meal has no ruler and no "Portionen - 2 +" row', (
    tester,
  ) async {
    await openMealPage(tester, chili());
    _expectNoRuler(tester);
    expect(find.text('Portionen'), findsNothing);
  });

  testWidgets('K149: a food from the search has no ruler and no count wheel', (
    tester,
  ) async {
    await openApfelPage(tester);
    _expectNoRuler(tester);
  });

  testWidgets('K149: a piece food has no field for the weight of one piece', (
    tester,
  ) async {
    await openItemPage(tester, eier());
    _expectNoRuler(tester);
    expect(find.textContaining('Gewicht pro Stück'), findsNothing);
    expect(find.textContaining('Stückgröße'), findsNothing);
  });

  // Changed 2026-12-26 (#1062): no page of the app has an amount ruler.
  testWidgets('K149: Kombinieren has no ruler, also with a row open', (
    tester,
  ) async {
    await pumpCombine(tester);
    await combineTap(
      tester,
      find.descendant(of: combineRow('linsen'), matching: find.text('Linsen')),
    );

    expect(combineField('linsen'), findsOneWidget, reason: 'the field opens');
    expect(find.byType(Slider), findsNothing, reason: 'no amount ruler');
    expect(find.byKey(const Key('eat_page_amount_slider')), findsNothing);
  });

  testWidgets('K149: the meal editor has no ruler, also with a row open', (
    tester,
  ) async {
    await pumpMealEdit(
      tester,
      items: [flour('mehl', 200)],
      rows: [
        (name: 'Mehl', grams: 100, from: ['mehl']),
        (name: 'Mehl', grams: 50, from: ['mehl']),
      ],
    );
    await openEditor(tester);
    await openAmountField(tester, 0);

    expect(amountFieldOfRow(0), findsOneWidget, reason: 'the field opens');
    expect(find.byType(Slider), findsNothing, reason: 'no amount ruler');
    expect(find.byKey(const Key('eat_page_amount_slider')), findsNothing);
  });
}

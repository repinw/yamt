import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';

import 'am_harness.dart';

// Source: AM7 in lib/features/diary/CRITERIA.md, section "Essen-Seite aus dem
// Tagebuch" (#1062), and inventory K124: a tap on the page outside the fields
// closes the keyboard; the diary entry page and the plan page do the same.

void _raiseKeyboard(WidgetTester tester) {
  tester.view.viewInsets = FakeViewPadding(
    bottom: 250 * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.resetViewInsets);
}

/// "I tapped the number and typed 80; the keyboard is open", then a tap on
/// the nutrition table.
Future<void> _typeThenTapTable(WidgetTester tester, String button) async {
  expectDock(tester);
  await tapNumber(tester);
  await typeNumber(tester, '80');
  _raiseKeyboard(tester);
  await dockSettle(tester);
  expect(keyboardOpen(tester), isTrue, reason: 'the keyboard is open');
  expect(mainText(tester), contains(button));
  final table = find.byType(EatLabelTable);
  expect(table, findsOneWidget, reason: 'the nutrition table stands there');
  await tester.ensureVisible(table);
  await dockSettle(tester);

  await tester.tapAt(tester.getTopLeft(table) + const Offset(6, 6));
  await dockSettle(tester);
}

void main() {
  testWidgets('AM7: the entry "Haferflocken" 60 g, 80 typed: a tap on the '
      'nutrition table closes the keyboard, the number stays 80, the main '
      'button still reads "Speichern", nothing is saved, the page stays '
      'open', (tester) async {
    await openEntry(tester, haferflocken());

    await _typeThenTapTable(tester, 'Speichern');

    expect(keyboardOpen(tester), isFalse, reason: 'the keyboard is closed');
    expect(numberText(tester), '80');
    expect(mainText(tester), contains('Speichern'));
    expectDock(tester);
    expect(find.text('Eintrag aktualisiert'), findsNothing);
  });

  testWidgets('AM7: the plan page of Haferflocken 60 g, 80 typed: the same: '
      'the keyboard closes, 80 stays, "Plan speichern", nothing saved', (
    tester,
  ) async {
    final account = await openPlan(tester, plannedHaferflocken());

    await _typeThenTapTable(tester, 'Plan speichern');

    expect(keyboardOpen(tester), isFalse, reason: 'the keyboard is closed');
    expect(numberText(tester), '80');
    expect(mainText(tester), contains('Plan speichern'));
    expectDock(tester);
    expect(account.plans.plans.single.consumedAmount, 60);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: the end of K108 and the K147 row about "Stück" in
// lib/features/inventory/CRITERIA.md (#1062; code review 2026-12-24): in a
// stock of pieces a portion takes as many pieces as it weighs. "Eier",
// 10 Stück of 60 g, my own portion "Zwei Eier" of 120 g.

EatMemory _memory() =>
    EatMemory()..seedOwn('Eier', label: 'Zwei Eier', weight: 120);

void main() {
  testWidgets('K108: 1x "Zwei Eier (120 g)": the diary gets 120 g and the '
      'Vorrat 8 Stück', (tester) async {
    final world = await openItemPage(
      tester,
      eier(pieceWeight: 60),
      memory: _memory(),
    );
    expectDock(tester);
    await openPortionList(tester);
    await pickPortion(tester, 'Zwei Eier (120 g)');
    expect(numberText(tester), '1');
    await tapMain(tester);

    expect(world.diary.entries.single.consumedAmount, 120);
    expect(world.vorrat.items.single.currentAmount, 8 * 1000);
  });

  testWidgets('K108: 120 "Gramm": the diary gets 120 g and the Vorrat 8 '
      'Stück, the same', (tester) async {
    final world = await openItemPage(
      tester,
      eier(pieceWeight: 60),
      memory: _memory(),
    );
    expectDock(tester);
    await dockEnterAmount(tester, '120', unit: 'Gramm');
    await tapMain(tester);

    expect(world.diary.entries.single.consumedAmount, 120);
    expect(world.vorrat.items.single.currentAmount, 8 * 1000);
  });

  testWidgets('K108: 1x "Stück (60 g)", the item\'s own piece weight: 60 g '
      'and 9 Stück', (tester) async {
    final world = await openItemPage(
      tester,
      eier(pieceWeight: 60),
      memory: _memory(),
    );
    expectDock(tester);
    await openPortionList(tester);
    await pickPortion(tester, 'Stück (60 g)');
    await tapMain(tester);

    expect(world.diary.entries.single.consumedAmount, 60);
    expect(world.vorrat.items.single.currentAmount, 9 * 1000);
  });

  testWidgets('K108: 3x "Zwei Eier (120 g)" is 6 Stück: the Vorrat 4 left', (
    tester,
  ) async {
    final world = await openItemPage(
      tester,
      eier(pieceWeight: 60),
      memory: _memory(),
    );
    await openPortionList(tester);
    await pickPortion(tester, 'Zwei Eier (120 g)');
    await dockEnterNumber(tester, '3');
    await tapMain(tester);

    expect(world.diary.entries.single.consumedAmount, 360);
    expect(world.vorrat.items.single.currentAmount, 4 * 1000);
  });

  testWidgets('K108: 6x "Zwei Eier" is 12 Stück, more than the 10 there: '
      '"Nur noch 10 Stück da", the main button locked', (tester) async {
    await openItemPage(tester, eier(pieceWeight: 60), memory: _memory());
    await openPortionList(tester);
    await pickPortion(tester, 'Zwei Eier (120 g)');
    await dockEnterNumber(tester, '6');
    expect(find.textContaining('Nur noch 10 Stück da'), findsOneWidget);
    expect(mainEnabled(tester), isFalse);
  });

  testWidgets('K108: with 1 egg left the row "Zwei Eier (120 g)" is not '
      'offered', (tester) async {
    await openItemPage(
      tester,
      eier(left: 1, pieceWeight: 60),
      memory: _memory(),
    );
    expectDock(tester);
    final rows = await listOf(tester);
    expect(rows, isNot(contains('Zwei Eier (120 g)')));
    expect(rows, contains('Stück (60 g)'));
  });

  testWidgets('K147: "Eier", no piece weight, my "Stück (60 g)" is the only '
      'weight; the field reads it with 2; I delete it: the field becomes '
      '"Stück" with 2, not 120, and the main button can be tapped', (
    tester,
  ) async {
    final memory = EatMemory()..seedOwn('Eier', label: 'Stück', weight: 60);
    await openItemPage(tester, eier(), memory: memory);
    expectDock(tester);
    await openPortionList(tester);
    await pickPortion(tester, 'Stück (60 g)');
    await dockEnterNumber(tester, '2');
    expect(portionFieldText(tester), 'Stück (60 g)');

    await openPortionList(tester);
    await tester.tap(find.byKey(eatDockPortionDeleteKey('Stück')));
    await dockSettle(tester);
    await tester.tap(find.byKey(AppConfirmDialog.deedKey));
    await dockSettle(tester);

    expect(portionFieldText(tester), 'Stück');
    expect(numberText(tester), '2');
    expect(mainEnabled(tester), isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'k159_harness.dart';
import 'k160_harness.dart';
import 'meal_edit_harness.dart';

// Source: K160 in lib/features/inventory/CRITERIA.md (#1062), the rows for a
// meal without a weight of its own: the table counts the ingredients' sum as
// today. Guards, green today.

void main() {
  testWidgets('K160: never weighed, "Butter" to 70 g: 150 g, 798 kcal, 532 '
      'per 100 g', (tester) async {
    await pumpK160Meal(tester);
    await openEditor(tester);
    await butterIn(tester, 70);

    expectTable(tester, header: 'gesamt 150 g', kcal: '798', per100: '532');
  });

  testWidgets('K160: never weighed, 200 ml "Milch" added: "gesamt 170 g + 200 '
      'ml", no column "Je 100"', (tester) async {
    await pumpK160Meal(tester);
    await openEditor(tester);
    await addMilk(tester);

    expect(tableHeader(tester), 'gesamt 170 g + 200 ml');
    expect(theTable(tester).per100Header, isNull);
  });

  testWidgets('K160: "Stück" picked at "Gekocht": the ingredients\' sum, '
      '"gesamt 170 g", 556 per 100 g', (tester) async {
    await pumpK160Meal(
      tester,
      weighed: (m) => m.copyWith(servedInPieces: true, finalNetWeight: null),
    );
    await openEditor(tester);

    expectTable(tester, header: 'gesamt 170 g', kcal: '946', per100: '556');
  });

  testWidgets('K160: "Stück" picked, 2 portions: "Portion 85 g"', (
    tester,
  ) async {
    await pumpK160Meal(
      tester,
      portions: 2,
      weighed: (m) => m.copyWith(servedInPieces: true, finalNetWeight: null),
    );
    await openEditor(tester);

    expectTable(tester, header: 'Portion 85 g', kcal: '473', per100: '556');
  });

  testWidgets('K160: still "Im Topf": the ingredients\' sum, "gesamt 170 g"', (
    tester,
  ) async {
    await pumpK160Meal(
      tester,
      weighed: (m) => m.copyWith(inPot: true, finalNetWeight: null),
    );
    await openEditor(tester);

    expectTable(tester, header: 'gesamt 170 g', kcal: '946', per100: '556');
  });
}

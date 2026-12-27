import 'package:flutter_test/flutter_test.dart';

import 'eat_dock_handles.dart';
import 'k159_harness.dart';
import 'k160_harness.dart';
import 'meal_edit_harness.dart';

// Source: K160 in lib/features/inventory/CRITERIA.md (#1062), the first rows:
// the table in the meal editor shows the weight the weighed meal has after
// saving, and "Je 100 g" of that weight.

void main() {
  testWidgets('K160: "Gewicht ändern" to 200 g, "Butter" to 70 g: the editor '
      'and the saved meal say 200 g, 798 kcal, 399 kcal per 100 g', (
    tester,
  ) async {
    final app = await pumpK160Meal(tester, weighed: (m) => weighedAt(m, 200));
    await openEditor(tester);
    await butterIn(tester, 70);
    expectTable(tester, header: 'gesamt 200 g', kcal: '798', per100: '399');
    final inEditor = tableNow(tester);

    await saveEditor(tester);

    expect(app.meal.finalNetWeight, 200);
    await reopenMeal(tester);
    expect(portionFieldText(tester), 'Portion (200 g)');
    expect(per100Kcal(tester), contains('399 kcal'), reason: 'saved meal');
    expect(
      (kcal: eatenKcal(tester), per100: per100Kcal(tester)),
      (kcal: inEditor.kcal, per100: inEditor.per100),
      reason: 'the saved meal shows what the editor showed',
    );
    await expectVorratRowGrams(tester, app, 200);
  });

  testWidgets('K160: a pot weighed at "Gekocht", 300 g, "Butter" to 70 g: '
      '300 g, 798 kcal, 266 per 100 g', (tester) async {
    await pumpK160Meal(
      tester,
      weighed: (m) => m.copyWith(finalNetWeight: 300, potTareWeight: 500),
    );
    await openEditor(tester);
    await butterIn(tester, 70);

    expectTable(tester, header: 'gesamt 300 g', kcal: '798', per100: '266');
  });

  testWidgets('K160: the cooking mode put it into the Vorrat at 600 g, '
      '"Butter" to 70 g: 600 g, 798 kcal, 133 per 100 g', (tester) async {
    await pumpK160Meal(
      tester,
      weighed: (m) => m.copyWith(finalNetWeight: 600, fromCookingMode: true),
    );
    await openEditor(tester);
    await butterIn(tester, 70);

    expectTable(tester, header: 'gesamt 600 g', kcal: '798', per100: '133');
  });

  testWidgets('K160: "Gewicht ändern" to 200 g, portions to 2: "Portion 100 '
      'g", 473 kcal, 473 per 100 g', (tester) async {
    await pumpK160Meal(tester, weighed: (m) => weighedAt(m, 200));
    await openEditor(tester);
    await portionsTo(tester, 2);

    expectTable(tester, header: 'Portion 100 g', kcal: '473', per100: '473');
  });

  testWidgets('K160: "Gewicht ändern" to 200 g, 200 ml "Milch" added: '
      '200 g, 1074 kcal, 537 per 100 g', (tester) async {
    await pumpK160Meal(tester, weighed: (m) => weighedAt(m, 200));
    await openEditor(tester);
    await addMilk(tester);

    expectTable(tester, header: 'gesamt 200 g', kcal: '1074', per100: '537');
  });

  testWidgets('K160: "Gewicht ändern" to 200 g, a "Ei" in Stück in the meal: '
      '200 g, "Je 100 g" is the kcal on 200 g', (tester) async {
    // The editor offers only g and ml to add (K156), so the "Ei" is one of
    // the foods the meal has when the editor opens.
    await pumpK160EggMeal(tester, weighed: (m) => weighedAt(m, 200));
    await openEditor(tester);

    expect(tableHeader(tester), 'gesamt 200 g');
    final kcal = int.parse(
      RegExp(r'(\d+)\s*kcal').firstMatch(eatenKcal(tester))!.group(1)!,
    );
    expect(kcal, greaterThan(946), reason: 'the kcal count the "Ei"');
    expect(per100Kcal(tester), contains('${(kcal / 2).round()} kcal'));
  });

  testWidgets('K160: "Gewicht ändern" to 200 g, nothing changed: the same as '
      'the meal page, "Portion (200 g)"', (tester) async {
    await pumpK160Meal(tester, weighed: (m) => weighedAt(m, 200));
    await openMeal(tester);
    expect(portionFieldText(tester), 'Portion (200 g)');
    final onPage = tableNow(tester);
    await backToVorrat(tester);

    await openEditor(tester);

    expectTable(tester, header: 'gesamt 200 g', kcal: '946', per100: '473');
    expect(tableNow(tester), onPage, reason: 'the meal page');
  });
}

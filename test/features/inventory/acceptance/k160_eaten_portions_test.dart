import 'package:flutter_test/flutter_test.dart';

import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

import 'acceptance_harness.dart';
import 'eat_dock_handles.dart';
import 'k159_harness.dart';
import 'k160_harness.dart';
import 'meal_edit_harness.dart';

// Source: K160 in lib/features/inventory/CRITERIA.md (#1062), the table
// "Portions already eaten": a meal of 4 portions, 1000 kcal, weighed at 800 g
// at "Gekocht". The editor's table is the same as the meal's eat page.

Future<void> _editorSaysWhatThePageSays(WidgetTester tester) async {
  final inEditor = tableNow(tester);
  await backToVorrat(tester);
  await openMeal(tester);
  expect(inEditor, tableNow(tester), reason: 'the meal page');
}

void main() {
  testWidgets('K160: 1 portion eaten: "Portion 200 g", 250 kcal, 125 per '
      '100 g', (tester) async {
    await pumpK160Eaten(tester, state: (m) => m.copyWith(remainingPortions: 3));
    await openEditor(tester);

    expectTable(tester, header: 'Portion 200 g', kcal: '250', per100: '125');
    await _editorSaysWhatThePageSays(tester);
  });

  testWidgets('K160: 2 portions eaten, the pot weighed on the eat page, 300 '
      'g left: "Portion 150 g", 250 kcal, 167 per 100 g', (tester) async {
    await pumpK160Eaten(
      tester,
      state: (m) =>
          m.copyWith(remainingPortions: 2).withFoodWeighed(300, acceptanceNow),
    );
    await openEditor(tester);

    expectTable(tester, header: 'Portion 150 g', kcal: '250', per100: '167');
    await _editorSaysWhatThePageSays(tester);
  });

  testWidgets('K160: a meal of 1 portion, 400 g, half of it eaten: "gesamt '
      '400 g", the whole meal', (tester) async {
    await pumpK160Eaten(
      tester,
      portions: 1,
      state: (m) => m.copyWith(finalNetWeight: 400, remainingPortions: 0.5),
    );
    await openEditor(tester);

    expect(tableHeader(tester), 'gesamt 400 g');
  });

  testWidgets('K160: nothing eaten, 800 g at "Gekocht", the pot weighed on '
      'the eat page with all 4 portions, 300 g; portions to 2: "Portion 150 '
      'g" in the editor and on the saved meal', (tester) async {
    final app = await pumpK160Eaten(
      tester,
      state: (m) => m.withFoodWeighed(300, acceptanceNow),
    );
    await openEditor(tester);
    expect(tableHeader(tester), 'Portion 75 g', reason: 'before the change');

    await fewerPortions(tester, 2);

    expect(tableHeader(tester), 'Portion 150 g', reason: 'the editor');
    await saveEditor(tester);

    expect(app.meal.totalPortions, 2);
    expect(app.meal.potWeighing, isNotNull, reason: 'the weighing stays');
    await reopenMeal(tester);
    expect(portionFieldText(tester), 'Portion (150 g)');
  });

  testWidgets('K160: a meal of 1 portion, 401 g, half of it eaten: "gesamt '
      '401 g", not derived from the rounded food left', (tester) async {
    await pumpK160Eaten(
      tester,
      portions: 1,
      state: (m) => m.copyWith(finalNetWeight: 401, remainingPortions: 0.5),
    );
    await openEditor(tester);

    expect(tableHeader(tester), 'gesamt 401 g');
  });
}

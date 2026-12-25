import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_ruler.dart';

import '../acceptance/acceptance_harness.dart' show settle;
import '../acceptance/meal_edit_harness.dart';

// K60: "Bearbeiten" of a meal with an estimated food (made only for the
// cooking, no pack in the Vorrat): its ruler is not limited by the Vorrat, a
// save keeps the Vorrat as it was, and "Rückgängig" brings the meal back.
// A real food keeps its limit.

InventoryItem _paprika() =>
    flour('pap', 6, name: 'Paprikapulver').copyWith(neverStocked: true);

Future<MealEditApp> _open(WidgetTester tester) async {
  final app = await pumpMealEdit(
    tester,
    items: [
      _paprika(),
      flour('zw', 300, name: 'Zwiebeln'),
    ],
    rows: [
      (name: 'Paprikapulver', grams: 6, from: ['pap']),
      (name: 'Zwiebeln', grams: 100, from: ['zw']),
    ],
  );
  // Estimated food: no pack of it is in the Vorrat.
  app.vorrat.items = [
    for (final item in app.vorrat.items)
      if (item.id != 'pap') item,
  ];
  await tester.pump();
  return app;
}

Future<void> _openRuler(WidgetTester tester, String name) async {
  await tester.tap(
    find.descendant(
      of: editorRow(name == 'Paprikapulver' ? 0 : 1),
      matching: find.text(name),
    ),
  );
  await settle(tester);
}

void main() {
  testWidgets('K60: the estimated Paprikapulver goes above 6 g on the ruler, '
      'is saved with its values, the Vorrat stays, "Rückgängig" restores', (
    tester,
  ) async {
    final app = await _open(tester);
    final stockBefore = [
      for (final item in app.vorrat.items) (item.id, item.currentAmount),
    ];
    final kcalBefore = app.meal.totalKcal;
    await openEditor(tester);
    await _openRuler(tester, 'Paprikapulver');

    expect(openRulerMax(tester), greaterThan(6));
    await moveRuler(tester, 20);
    await saveEditor(tester);

    final pap = app.meal.components.firstWhere(
      (c) => c.name == 'Paprikapulver',
    );
    expect(pap.usedAmount, 20);
    expect(app.meal.totalKcal, greaterThan(kcalBefore));
    expect(pap.totalKcal, closeTo(67 * 20 / 100, 0.01));
    expect([
      for (final item in app.vorrat.items) (item.id, item.currentAmount),
    ], stockBefore);

    await tapUndo(tester);

    expect(
      app.meal.components
          .firstWhere((c) => c.name == 'Paprikapulver')
          .usedAmount,
      6,
    );
    expect(app.meal.totalKcal, closeTo(kcalBefore, 0.001));
    expect([
      for (final item in app.vorrat.items) (item.id, item.currentAmount),
    ], stockBefore);
  });

  testWidgets('K60: a real food, Zwiebeln, stays limited by the Vorrat', (
    tester,
  ) async {
    final app = await _open(tester);
    await openEditor(tester);
    await _openRuler(tester, 'Zwiebeln');

    // 100 g in the meal, 200 g left in the Vorrat.
    expect(app.stock('zw'), 200);
    expect(openRulerMax(tester), 300);
    expect(find.byKey(EatRuler.sliderKey), findsOneWidget);
    expect(find.byKey(PreparedMealEditPage.saveKey), findsOneWidget);
  });
}

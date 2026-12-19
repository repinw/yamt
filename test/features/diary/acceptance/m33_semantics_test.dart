// M33 of lib/features/diary/CRITERIA.md (#1015 step 2): what a screen reader
// reads on the macro tiles of the meal page and in the view choice. The
// spoken words come from the platform; the tests check name, value, button
// role, selected and enabled states.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

void main() {
  testWidgets('M33: each macro tile reads its name and its value', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    final harness = await mealDay(
      eaten: [
        food(
          'e1',
          'Putenbrust',
          MealType.lunch,
          kcal: 200,
          protein: 50,
          carbs: 40,
          fat: 10,
        ),
      ],
      view: FoodListView.bars,
    );
    await harness.pumpHome(tester);
    await tester.tap(find.byKey(MealBarKeys.heading('lunch')));
    await settle(tester);

    for (final (kind, name, value) in [
      (DiaryBudgetMacroKind.protein, 'Eiweiß', '50'),
      (DiaryBudgetMacroKind.carbs, 'Kohlenhydrate', '40'),
      (DiaryBudgetMacroKind.fat, 'Fett', '10'),
    ]) {
      final tile = find.byKey(MealPageKeys.macroTile(kind));
      final label = tester.getSemantics(tile).label;
      expect(label, contains(name), reason: 'the tile reads its name');
      expect(label, contains(value), reason: '$name reads its value');
      expect(label, contains('g'), reason: '$name reads its unit');
    }
  });

  testWidgets('M33: "Balken" and "Liste" read as buttons, the chosen one as '
      'selected; "Mit Bildern" and "Tabelle" as buttons that are not '
      'available', (tester) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    final harness = await mealDay(
      eaten: [food('e1', 'Putenbrust', MealType.lunch)],
      view: FoodListView.bars,
    );
    await harness.pumpHome(tester);
    await openViewChoice(tester);

    for (final view in FoodListView.values) {
      final node = tester.getSemantics(
        find.byKey(DiaryDashboardKeys.mode(view.id)),
      );
      expect(node.label, contains(view.label), reason: view.label);
      final chosen = view == FoodListView.bars;
      final available = view == FoodListView.bars || view == FoodListView.list;
      expect(
        node,
        isSemantics(
          isButton: true,
          hasSelectedState: true,
          isSelected: chosen,
          hasEnabledState: true,
          isEnabled: available,
        ),
        reason: '${view.label}: button, selected=$chosen, enabled=$available',
      );
    }
  });
}

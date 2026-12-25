// K72 (Look): while the values of a portion are estimated, the nutrition table
// says "≈" before the kJ and before the kcal, on "Alles bereit" and on
// "Fertig gekocht".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_nutrition_label.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_lines_harness.dart';
import 'vorbereiten_harness.dart';

const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 800,
  per100Protein: 1,
  per100Carbs: 1,
  per100Fat: 80,
);

final List<InventoryItem> _stock = [
  stockItem('oil', 500, nutrition: _nutrition).copyWith(name: 'Öl'),
];

// "2 EL Öl" from a bottle kept in grams is only guessed, "200 g Öl" is exact.
String _text(bool estimated) => estimated ? '2 EL Öl' : '200 g Öl';

// The portion's energy cell of the table under [table], white space joined:
// the last one, after the column per 100 g.
String _energy(WidgetTester tester, Finder table) => tester
    .widgetList<RichText>(
      find.descendant(of: table, matching: find.byType(RichText)),
    )
    .map((rich) => rich.text.toPlainText().replaceAll(RegExp(r'\s+'), ' '))
    .lastWhere((text) => text.contains('kJ'));

final Matcher _marked = matches(RegExp(r'^≈ [\d.]+ kJ ≈ [\d.]+ kcal$'));
final Matcher _plain = matches(RegExp(r'^[\d.]+ kJ [\d.]+ kcal$'));

void main() {
  for (final estimated in [true, false]) {
    final says = estimated ? '"≈" before kJ and kcal' : 'no "≈"';

    testWidgets('K72: "Alles bereit", '
        '${estimated ? 'estimated' : 'exact'} values: the table has $says', (
      tester,
    ) async {
      await Vorbereiten.open(
        tester,
        run: vorbereitenRun([
          textLine('l', _text(estimated), settlement: assigned({'oil': 40})),
        ]),
        stock: _stock,
      );

      expect(
        _energy(tester, find.byKey(KochmodusAssignStep.labelKey)),
        estimated ? _marked : _plain,
      );
    });

    testWidgets('K72: "Fertig gekocht", '
        '${estimated ? 'estimated' : 'exact'} values: the table has $says', (
      tester,
    ) async {
      final harness = await KochmodusCookingHarness.open();
      harness.utensils.utensils = [];
      await openLines(
        tester,
        harness,
        lines: [_text(estimated)],
        foods: const ['Öl'],
        settlements: [
          assigned({'oil': 40}),
        ],
        stock: _stock,
        at: CookRunStep.portion,
        meals: const [
          CookMealDraft(
            potId: 'pan',
            name: 'Eintopf',
            count: 2,
            inPieces: false,
            grossWeight: 1500,
          ),
        ],
      );

      expect(
        _energy(tester, find.byType(KochmodusNutritionLabel)),
        estimated ? _marked : _plain,
      );
    });
  }
}

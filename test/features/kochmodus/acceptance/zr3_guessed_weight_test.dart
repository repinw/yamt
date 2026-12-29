// ZR3 (core/widgets): while cooking, the kcal of a row whose weight is only a
// guess stand with "≈", on "Vorbereiten" and on "Fertig gekocht".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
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

// "2 EL Öl" from a bottle kept in grams is only guessed, "40 g Öl" is exact.
String _text(bool estimated) => estimated ? '2 EL Öl' : '40 g Öl';

// The kcal bar at the picture of a row.
Finder _bar(String kcal) => find.descendant(
  of: find.byType(AppKcalPicture),
  matching: find.text(kcal, findRichText: true),
);

void main() {
  for (final estimated in [true, false]) {
    final kcal = estimated ? '≈ 320 kcal' : '320 kcal';

    testWidgets('ZR3: "Alles bereit", "${_text(estimated)}" says "$kcal"', (
      tester,
    ) async {
      await Vorbereiten.open(
        tester,
        run: vorbereitenRun([
          textLine('l', _text(estimated), settlement: assigned({'oil': 40})),
        ]),
        stock: _stock,
      );

      await tester.scrollUntilVisible(
        _bar(kcal),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(_bar(kcal), findsOneWidget);
    });

    testWidgets('ZR3: "Fertig gekocht", "${_text(estimated)}" says "$kcal"', (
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

      expect(_bar(kcal), findsOneWidget);
    });
  }
}

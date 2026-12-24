// K65 (Look): on the last page the carbs are written "Kohlenhydrate" where
// the three macros fit on one line, else "Kohlenh.".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // The meal of K47: 16 g fat, 52 g carbs and 34 g protein per portion.
  Future<void> openEnd(
    WidgetTester tester, {
    required double width,
    double? textScale,
  }) async {
    harness.utensils.utensils = [];
    final run = buildCookRun(
      step: CookRunStep.portion,
      pots: CookPotsChosen(pots: const [pan], inCans: false),
      steps: const [],
      meals: const [
        CookMealDraft(
          potId: 'pan',
          name: kochenName,
          count: 4,
          inPieces: false,
          grossWeight: 1077 + 1892,
        ),
      ],
      lines: [
        textLine(
          'l-mix',
          '1000 g Mischung',
          settlement: assigned({'mix': 1000}),
        ),
      ],
    );
    await harness.stock(tester, [
      stockItem(
        'mix',
        5000,
        nutrition: const GlobalFoodNutrition(
          qualityStatus: GlobalFoodNutritionQualityStatus.verified,
          per100Kcal: 195.2,
          per100Protein: 13.6,
          per100Carbs: 20.8,
          per100Fat: 6.4,
        ),
      ),
    ]);
    await harness.store(tester, run);
    await harness.pumpRun(
      tester,
      run.id,
      locale: const Locale('de'),
      width: width,
      textScale: textScale,
      theme: AppTheme.light(),
    );
    await tester.ensureVisible(find.text('In den Vorrat legen'));
    await tester.tap(find.text('In den Vorrat legen'));
    await harness.idle(tester);
  }

  Finder macro(String text) => find.textContaining(text, findRichText: true);

  for (final (width, scale, word) in [
    (411.0, 1.0, 'Kohlenhydrate'),
    (360.0, 1.0, 'Kohlenhydrate'),
    (320.0, 1.0, 'Kohlenh.'),
    (411.0, 1.5, 'Kohlenh.'),
  ]) {
    testWidgets('K65: width $width, text scale $scale says "$word"', (
      tester,
    ) async {
      await openEnd(tester, width: width, textScale: scale);

      expect(macro('g $word'), findsOneWidget);
      expect(
        macro('Kohlenhydrate'),
        word == 'Kohlenhydrate' ? findsOneWidget : findsNothing,
      );
      final fat = tester.getTopLeft(macro('g Fett'));
      final carbs = tester.getTopLeft(macro('g $word'));
      final protein = tester.getTopLeft(macro('g Eiweiß'));
      bool before(Offset a, Offset b) =>
          b.dy > a.dy + 1 || ((b.dy - a.dy).abs() <= 1 && b.dx > a.dx);
      expect(before(fat, carbs) && before(carbs, protein), isTrue);
    });
  }
}

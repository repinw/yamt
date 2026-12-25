// B18: an estimated energy number carries the thousands separator of the
// locale: in the strip of values, in the menu "Fassung", on a recipe card of
// the Kochbuch, and in the recipe idea.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_planned_nutrition.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_recipe_card.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_estimate_line.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'recipe_page_harness.dart';

const RecipePortion _estimated = (
  values: (kcal: 1189, protein: 20, carbs: 30, fat: 10),
  estimated: true,
);
const RecipePortion _planned = (
  values: (kcal: 1039, protein: 20, carbs: 30, fat: 10),
  estimated: false,
);

Widget _german(Widget child) => MaterialApp(
  locale: const Locale('de'),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  setUpAll(loadRealFonts);

  testWidgets('B18: the kcal line of the recipe idea writes "≈ 1.189 kcal", '
      'without an estimate "1.039 kcal"', (tester) async {
    await tester.pumpWidget(
      _german(const RecipeEstimateLine(portion: _estimated)),
    );
    await tester.pumpAndSettle();
    expect(txtHas('≈ 1.189 kcal pro Portion'), findsOneWidget);

    await tester.pumpWidget(
      _german(const RecipeEstimateLine(portion: _planned)),
    );
    await tester.pumpAndSettle();
    expect(txtHas('1.039 kcal pro Portion'), findsOneWidget);
  });

  testWidgets('B18: a recipe card writes "≈ 1.189 kcal"', (tester) async {
    // The card reads the Kochbuch through the faked repositories: the recipe
    // holds the estimate of 1.189 kcal per portion.
    final meal = pageOriginal().copyWith(
      recipeEstimate: estimateOf(originalLines, 4, kcalPerPortion: 1189),
    );
    final app = (await tester.runAsync(() async {
      final app = await ShownApp.open(recipes: [meal], keepDraft: false);
      await loaded(app.container, preparedMealTemplatesProvider);
      return app;
    }))!;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: _german(
          SizedBox(
            width: 200,
            child: IntrinsicHeight(
              child: CookbookRecipeCard(
                entry: CookbookEntry(meal: meal, inStock: const [true]),
                onOpen: () {},
                onRemove: () {},
                onPlan: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(txtHas('≈ 1.189 kcal'), findsOneWidget);
  });

  testWidgets('B18: "≈ 1.189 kcal" in the strip and in the menu "Fassung"', (
    tester,
  ) async {
    final base = pageOriginal();
    await openRecipePage(
      tester,
      recipes: [
        base.copyWith(
          recipeEstimate: estimateOf(originalLines, 4, kcalPerPortion: 1189),
        ),
      ],
      versions: [haehnchen()],
    );

    final strip = find.byKey(key('recipe-values'));
    expect(txtHas('≈ 1.189 kcal', within: strip), findsOneWidget);

    await tester.tap(find.byKey(key('recipe-version')));
    await settlePage(tester);

    final original = find.byKey(key('recipe-version-original'));
    expect(txtHas('≈ 1.189 kcal', within: original), findsOneWidget);
  });
}

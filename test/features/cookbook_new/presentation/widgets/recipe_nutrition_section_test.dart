import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_view_builder.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_nutrition_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_nutrition_section.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../support/prepared_meal_test_data.dart';

const _lines = ['200 g Pasta', '100 g Tomaten'];

RecipeView _view({bool estimated = true, bool perLine = false}) {
  final recipe = preparedMealTestData(id: 'r1', name: 'Pasta').copyWith(
    totalPortions: 2,
    components: const [],
    recipeIngredients: _lines,
    recipeEstimate: estimated
        ? RecipeEstimate(
            kcal: 360,
            protein: 12,
            carbs: 72,
            fat: 2,
            portions: 2,
            linesKey: recipeLinesKey(_lines),
            createdAt: DateTime.utc(2026, 12, 4),
            lines: perLine
                ? const [
                    RecipeLineNutrition(
                      kcal: 700,
                      protein: 24,
                      carbs: 140,
                      fat: 4,
                    ),
                    RecipeLineNutrition(kcal: 20, protein: 1, carbs: 4, fat: 1),
                  ]
                : null,
          )
        : null,
  );
  return buildRecipeView(
    recipeId: 'r1',
    templates: AsyncData<List<PreparedMeal>>([recipe]),
    items: const AsyncData([]),
    parser: const TemplateIngredientParser(),
    localeCode: 'de',
    portions: null,
  ).requireValue!;
}

Future<void> _pump(
  WidgetTester tester,
  RecipeView view, {
  bool isEstimating = false,
  bool initiallyOpen = false,
}) => tester.pumpWidget(
  MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: RecipeNutritionSection(
          view: view,
          isEstimating: isEstimating,
          initiallyOpen: initiallyOpen,
        ),
      ),
    ),
  ),
);

void main() {
  final toggle = find.byKey(RecipeNutritionSection.toggleKey);
  final label = find.byKey(RecipeNutritionSection.labelKey);

  testWidgets('is closed at first: the row only, no label', (tester) async {
    await _pump(tester, _view());

    expect(find.text('Nährwerte im Detail'), findsOneWidget);
    expect(toggle, findsOneWidget);
    expect(label, findsNothing);
  });

  testWidgets('a tap opens the label of one estimated portion, a second tap '
      'closes it', (tester) async {
    await _pump(tester, _view());

    await tester.tap(toggle);
    await tester.pump();
    expect(label, findsOneWidget);
    expect(_header('1 Portion · geschätzt'), findsOneWidget);

    await tester.tap(toggle);
    await tester.pump();
    expect(label, findsNothing);
  });

  testWidgets('initiallyOpen starts with the label open', (tester) async {
    await _pump(tester, _view(), initiallyOpen: true);

    expect(label, findsOneWidget);
  });

  testWidgets('"Nährwerte je Zutat" stands under the label only when the '
      'estimate has values per line', (tester) async {
    await _pump(tester, _view(), initiallyOpen: true);
    expect(find.byKey(RecipeLineNutritionSection.toggleKey), findsNothing);

    await _pump(tester, _view(perLine: true), initiallyOpen: true);
    expect(find.byKey(RecipeLineNutritionSection.toggleKey), findsOneWidget);
  });

  testWidgets('while the estimate is made the row stands and opens to the '
      'wait text', (tester) async {
    await _pump(tester, _view(estimated: false), isEstimating: true);

    expect(toggle, findsOneWidget);
    expect(label, findsNothing);

    await tester.tap(toggle);
    await tester.pump();

    expect(find.text('Wir schätzen die Nährwerte …'), findsOneWidget);
    expect(label, findsNothing);
  });

  testWidgets('without an estimate and none on the way there is no row', (
    tester,
  ) async {
    await _pump(tester, _view(estimated: false));

    expect(toggle, findsNothing);
    expect(find.text('Nährwerte im Detail'), findsNothing);
  });
}

/// The table header that reads [text], whether its two parts stand on one
/// line or break at the dot, with its numbers kept to their units.
Finder _header(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.text
              .toPlainText()
              .replaceAll('\u00A0', ' ')
              .replaceAll('\n', ' · ') ==
          text,
  description: 'a header "$text"',
);

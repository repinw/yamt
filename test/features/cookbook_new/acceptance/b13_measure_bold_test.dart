import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_view_builder.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/recipe_ingredient_harness.dart';
import '../../../support/prepared_meal_test_data.dart';

RecipeIngredientLine _line(String text) => buildRecipeView(
  recipeId: 'r1',
  templates: AsyncData([
    preparedMealTestData(
      id: 'r1',
      name: 'Test',
      totalPortions: 2,
    ).copyWith(components: const [], recipeIngredients: [text]),
  ]),
  items: const AsyncData([]),
  parser: const TemplateIngredientParser(),
  localeCode: 'de',
  portions: null,
).requireValue!.lines.single;

/// Shows the row of [line].
Future<void> _pump(
  WidgetTester tester,
  String line, {
  RecipeLineState? state,
  bool isOmittedLastTime = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: recipeIngredientRows(
            [_line(line)],
            state: state,
            isOmittedLastTime: isOmittedLastTime,
          ),
        ),
      ),
    ),
  );
}

FontWeight? _weight(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).style?.fontWeight;

void main() {
  const measures = {
    '1 Prise Salz': ('1 Prise', 'Salz'),
    'etwas Öl': ('etwas', 'Öl'),
    'Schuss Milch': ('Schuss', 'Milch'),
    // Changed 2026-12-25: the endings the source writes belong to the measure.
    '1 Prise(n) Zucker': ('1 Prise(n)', 'Zucker'),
    '1,5 Stange/n Lauch': ('1,5 Stange/n', 'Lauch'),
    '1 Prise/n Salz': ('1 Prise/n', 'Salz'),
    '2 Stange(n) Lauch': ('2 Stange(n)', 'Lauch'),
  };
  for (final MapEntry(key: line, value: (measure, food)) in measures.entries) {
    testWidgets('B13: "$measure" of "$line" stands at the right, bold like '
        '"500 g"', (tester) async {
      await _pump(tester, '500 g Mehl');
      final bold = _weight(tester, 'ingredient_amount_recipe-0');
      expect(recipeRowAmount(tester), '500 g');

      await _pump(tester, line);

      expect(recipeRowAmount(tester), measure);
      expect(recipeRowFood(tester), food);
      expect(_weight(tester, 'ingredient_amount_recipe-0'), bold);
    });
  }

  testWidgets('B13: a line without a measure has no amount', (tester) async {
    await _pump(tester, 'Salz');

    expect(recipeRowAmount(tester), isNull);
    expect(recipeRowFood(tester), 'Salz');
  });

  testWidgets('B13: the food of a swapped line stays whole', (tester) async {
    await _pump(
      tester,
      '1 Prise Salz',
      state: const RecipeLineOpen('1 Prise Salz', swappedTo: 'etwas Kräuter'),
    );

    expect(recipeRowFood(tester), 'etwas Kräuter');
  });

  testWidgets('B13: a struck "Wie letztes Mal" line keeps its measure at the '
      'right', (tester) async {
    await _pump(tester, '1 Prise Salz', isOmittedLastTime: true);

    expect(recipeRowAmount(tester), '1 Prise');
    expect(recipeRowFood(tester), 'Salz (letztes Mal weggelassen)');
  });
}

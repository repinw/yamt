import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_view_builder.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_ingredient_tile.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../support/prepared_meal_test_data.dart';

// F16: a cooking that changed an amount shows it on the line, with "Im
// Rezept ..." under it, on an open line and on one that is left out; a line
// the cooking added is in no recipe, so nothing says "Im Rezept".
const _text = '500 g Rinderhack';

Future<void> _pump(
  WidgetTester tester, {
  RecipeLineState? state,
  bool isAdded = false,
}) async {
  final view = buildRecipeView(
    recipeId: 'r1',
    templates: AsyncData([
      preparedMealTestData(
        id: 'r1',
        name: 'Test',
        totalPortions: 4,
      ).copyWith(components: const [], recipeIngredients: const [_text]),
    ]),
    items: const AsyncData([]),
    parser: const TemplateIngredientParser(),
    localeCode: 'de',
    portions: null,
  ).requireValue!;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RecipeIngredientTile(
            line: view.lines.single,
            state: state,
            isAdded: isAdded,
          ),
        ),
      ),
    ),
  );
}

Finder _text_(String part) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.text.toPlainText().replaceAll('\u00a0', ' ').contains(part),
);

void main() {
  testWidgets('an open line with an own amount reads it and "Im Rezept '
      '500 g"', (tester) async {
    await _pump(
      tester,
      state: const RecipeLineOpen(_text, own: (amount: 400, unit: null)),
    );

    expect(_text_('400 g'), findsWidgets);
    expect(_text_('Im Rezept 500 g'), findsOneWidget);
  });

  testWidgets('a left-out line with an own amount reads it as well', (
    tester,
  ) async {
    await _pump(
      tester,
      state: const RecipeLineIgnored(_text, own: (amount: 400, unit: null)),
    );

    expect(_text_('400 g'), findsWidgets);
    expect(_text_('Im Rezept 500 g'), findsOneWidget);
  });

  testWidgets('a line without an own amount says nothing of the recipe', (
    tester,
  ) async {
    await _pump(tester, state: const RecipeLineOpen(_text));

    expect(_text_('Im Rezept'), findsNothing);
  });

  testWidgets('an added line is in no recipe: no "Im Rezept" under it', (
    tester,
  ) async {
    await _pump(
      tester,
      state: const RecipeLineOpen(_text, own: (amount: 400, unit: null)),
      isAdded: true,
    );

    expect(_text_('400 g'), findsWidgets);
    expect(_text_('Im Rezept'), findsNothing);
  });
}

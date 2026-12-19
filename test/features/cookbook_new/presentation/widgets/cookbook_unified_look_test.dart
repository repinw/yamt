import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_meal_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_card.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_grid.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_template_tile.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/look_text_checks.dart';
import '../../../../support/prepared_meal_test_data.dart';

Widget _app(Widget child) => ProviderScope(
  child: MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

PreparedMeal _meal(String id, String name) =>
    preparedMealTestData(id: id, name: name);

CookbookEntry _entry(PreparedMeal meal) =>
    CookbookEntry(meal: meal, inStock: const [true]);

void main() {
  group('CookbookMealPicture', () {
    testWidgets('a meal without a photo shows the calm placeholder with its '
        'first letter', (tester) async {
      final meal = _meal('pasta', 'Pasta').copyWith(components: const []);
      await tester.pumpWidget(
        _app(SizedBox(width: 120, child: CookbookMealPicture(meal: meal))),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppImagePlaceholder), findsOneWidget);
      expect(find.text('P'), findsOneWidget);
    });

    testWidgets('without showInitial a missing photo shows no placeholder '
        'letter', (tester) async {
      final meal = _meal('pasta', 'Pasta').copyWith(components: const []);
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 120,
            height: 120,
            child: CookbookMealPicture(meal: meal, showInitial: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppImagePlaceholder), findsNothing);
      expect(find.text('P'), findsNothing);
    });
  });

  group('CookbookTemplateTile', () {
    testWidgets('shows kcal and macros of one portion as an AppMacroLine', (
      tester,
    ) async {
      // 400 kcal, 20 g protein, 40 g carbs, 8 g fat over 2 portions.
      final meal = _meal('rice', 'Reisbowl').copyWith(totalPortions: 2);
      await tester.pumpWidget(
        _app(
          CookbookTemplateTile(
            entry: _entry(meal),
            onOpen: () {},
            onRemove: () {},
            onPlan: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppMacroLine), findsOneWidget);
      final rich = tester.widget<RichText>(
        find.descendant(
          of: find.byType(AppMacroLine),
          matching: find.byType(RichText),
        ),
      );
      expect(macroGroups(plainWords(rich.text.toPlainText())), [
        '200 kcal',
        'E 10',
        'K 20',
        'F 4',
      ]);
    });
  });

  group('CookbookRecipeGrid', () {
    testWidgets('the cards of one row end at the same height, whatever the '
        'length of the names', (tester) async {
      await tester.pumpWidget(
        _app(
          CookbookRecipeGrid(
            recipes: [
              _entry(_meal('short', 'Pasta')),
              _entry(
                _meal(
                  'long',
                  'One-pan pasta with roasted tomatoes and plenty of fresh '
                      'basil and more',
                ),
              ),
            ],
            onAdd: () {},
            onOpen: (_) {},
            onRemove: (_) {},
            onPlan: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final shortCard = find.byKey(CookbookRecipeCard.cardKey('short'));
      final longCard = find.byKey(CookbookRecipeCard.cardKey('long'));
      expect(tester.getTopLeft(shortCard).dy, tester.getTopLeft(longCard).dy);
      expect(
        tester.getBottomLeft(shortCard).dy,
        tester.getBottomLeft(longCard).dy,
      );
    });
  });
}

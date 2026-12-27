import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_syllable_text.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_head_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_hero.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_cover.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../support/prepared_meal_test_data.dart';

void main() {
  testWidgets('a long name in large text grows the photo below the back '
      'button and the menu', (tester) async {
    final recipe = preparedMealTestData(id: 'stew').copyWith(
      name: 'Low Carb Bauerntopf mit Hackfleisch, Karotten und Paprika',
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              textScaler: TextScaler.linear(2.5),
            ),
            child: Scaffold(
              body: ListView(
                children: [RecipeHero(recipe: recipe, onRemove: () {})],
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final back = tester.getRect(
      find.ancestor(
        of: find.byType(BackButtonIcon),
        matching: find.byType(IconButton),
      ),
    );
    final menu = tester.getRect(find.byKey(RecipeHeadBar.menuKey));
    // The name breaks at syllables (B8): its widget holds the whole name.
    final name = tester.getRect(
      find.byWidgetPredicate(
        (widget) => widget is AppSyllableText && widget.text == recipe.name,
      ),
    );
    expect(name.top, greaterThanOrEqualTo(back.bottom));
    expect(name.top, greaterThanOrEqualTo(menu.bottom));
    expect(
      tester.getSize(find.byType(RecipeHero)).height,
      greaterThan(AppGraphit.recipeHeroHeight),
    );
  });

  testWidgets('BI1: without a photo the hero shows the recipe picture, not '
      'a plain background and no cover', (tester) async {
    final recipe = preparedMealTestData(id: 'pan').copyWith(
      name: 'Buchweizen-Pfanne',
      imageUrl: null,
      imageAssetId: null,
      components: const [],
      recipeIngredients: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [RecipeHero(recipe: recipe, onRemove: () {})],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Buchweizen-Pfanne'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(RecipeHero),
        matching: find.byType(RecipePicture),
      ),
      findsOneWidget,
    );
    expect(find.byType(PreparedMealCover), findsNothing);
  });
}

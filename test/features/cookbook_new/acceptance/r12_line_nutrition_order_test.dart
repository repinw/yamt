// R12 of lib/features/cookbook_new/CRITERIA.md (#1043): "Nährwerte je Zutat"
// lists fat, carbs, protein.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_nutrition_section.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  testWidgets('R12: each value stands under its letter, F, KH, E', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RecipeLineNutritionSection(
            portions: 2,
            rows: [
              (
                food: 'Pasta',
                nutrition: RecipeLineNutrition(
                  kcal: 900,
                  protein: 24,
                  carbs: 141,
                  fat: 4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(RecipeLineNutritionSection.toggleKey));
    await tester.pump();

    double right(String text) => tester.getTopRight(find.text(text)).dx;
    expect(right('F'), lessThan(right('KH')));
    expect(right('KH'), lessThan(right('E')));
    expect(right('4'), right('F'));
    expect(right('141'), right('KH'));
    expect(right('24'), right('E'));
  });
}

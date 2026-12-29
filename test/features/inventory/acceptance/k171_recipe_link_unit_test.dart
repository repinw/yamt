import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_import_formatter.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

// K171: reading a recipe link, a unit counts only where the amount stands.
// Each line of the criterion's table: how the app shows it, and what the app
// then reads from it (amount, unit, and the spoon the amount counts).

const TemplateIngredientUnit _piece = TemplateIngredientUnit.piece;
const TemplateIngredientUnit _gram = TemplateIngredientUnit.gram;
const TemplateIngredientUnit _milliliter = TemplateIngredientUnit.milliliter;

void main() {
  for (final (line, shown, amount, unit, spoon) in [
    ('3 große Ei(er), Größe L', '3 große Ei(er), Größe L', 3, _piece, null),
    ('3 Eier, L', '3 Eier, L', 3, _piece, null),
    ('3 Eier L', '3 Eier L', 3, _piece, null),
    ('500 g Mehl', '500 g Mehl', 500, _gram, null),
    ('100g Zucker', '100 g Zucker', 100, _gram, null),
    ('½ TL Salz', '0,5 TL Salz', 1, _piece, 'TL'),
    ('1/2 TL Salz', '0,5 TL Salz', 1, _piece, 'TL'),
    ('1½ TL Salz', '1,5 TL Salz', 2, _piece, 'TL'),
    ('1 ½ TL Salz', '1,5 TL Salz', 2, _piece, 'TL'),
    ('1 1/2 TL Salz', '1,5 TL Salz', 2, _piece, 'TL'),
    ('1/2 l Milch', '0,5 l Milch', 500, _milliliter, null),
    ('250/300 g Mehl', '250 g Mehl', 250, _gram, null),
    ('250 g Mehl Type 405', '250 g Mehl Type 405', 250, _gram, null),
    ('1 L Milch', '1 L Milch', 1000, _milliliter, null),
    ('Prise Salz', 'Prise Salz', null, null, null),
    ('Eine Prise Salz', 'Eine Prise Salz', null, null, null),
    ('1 gehäufter EL Zucker', '1 EL gehäufter Zucker', 1, _piece, 'EL'),
    ('2 - 3 EL Öl', '2 EL - 3 Öl', 2, _piece, 'EL'),
    ('100 - 150 g Mehl', '100 g - 150 Mehl', 100, _gram, null),
    ('200 bis 300 ml Sahne', '200 ml bis 300 Sahne', 200, _milliliter, null),
    ('30 g 2 EL Butter', '30 g 2 EL Butter', 30, _gram, null),
    ('800 g 2 Dosen Tomaten', '800 g 2 Dosen Tomaten', 800, _gram, null),
    ('1 Dose (400 g) Tomaten', '1 Dose (400 g) Tomaten', 400, _gram, null),
    ('1 (400 g) Dose Tomaten', '1 Dose (400 g) Tomaten', 400, _gram, null),
    (
      '1 Zwiebel in Scheiben schneiden',
      '1 Zwiebel in Scheiben schneiden',
      1,
      _piece,
      null,
    ),
    (
      '1 Becher Sahne (200 ml )',
      '1 Becher Sahne (200 ml )',
      200,
      _milliliter,
      null,
    ),
    ('Mehl 500 g', 'Mehl 500 g', 500, _gram, null),
  ]) {
    test('K171: "$line"', () {
      final result = const PreparedMealRecipeImportFormatter()
          .formatIngredientLine(
            Ingredient.fromIngredientString(line),
            localeName: 'de',
          );
      expect(result, shown);

      final read = const TemplateIngredientParser().parseRequirement(
        ingredient: result,
        selectedPortions: 1,
        basePortions: 1,
      );
      expect(
        (read?.amount, read?.unit, read?.countMeasureLabel),
        (amount, unit, spoon),
      );
    });
  }

  test('K171: a number in the name is no amount', () {
    final flour = Ingredient.fromIngredientString('Mehl Type 405');

    expect(flour.quantity, isNull);
    expect(flour.name, 'Mehl Type 405');
  });

  test('K171: the size of an egg is no unit and stays in the name', () {
    final egg = Ingredient.fromIngredientString('3 große Ei(er), Größe L');

    expect(egg.quantity, 3);
    expect(egg.unit, isNull);
    expect(egg.name, 'große Ei(er), Größe L');
  });
}

// K62 (S92): the amount in g, kg, ml or l that stands before or after a food.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/application/typed_food_amount.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

void main() {
  // typed -> (name, amount, unit), or null when no amount is read
  final reads = <String, (String, double, TemplateIngredientUnit)?>{
    '200g apfel': ('apfel', 200, TemplateIngredientUnit.gram),
    'apfel 200 g': ('apfel', 200, TemplateIngredientUnit.gram),
    '200G apfel': ('apfel', 200, TemplateIngredientUnit.gram),
    'apfel 200G': ('apfel', 200, TemplateIngredientUnit.gram),
    'milch 400ml': ('milch', 400, TemplateIngredientUnit.milliliter),
    'milch 1,5 l': ('milch', 1500, TemplateIngredientUnit.milliliter),
    'mehl 1kg': ('mehl', 1000, TemplateIngredientUnit.gram),
    '2 dosen tomaten 400 g': (
      '2 dosen tomaten',
      400,
      TemplateIngredientUnit.gram,
    ),
    'kleine banane 120 g': ('kleine banane', 120, TemplateIngredientUnit.gram),
    '  200   g    apfel  ': ('apfel', 200, TemplateIngredientUnit.gram),
    'apfel     200    g': ('apfel', 200, TemplateIngredientUnit.gram),
    'nüsse 12,5 g': ('nüsse', 12.5, TemplateIngredientUnit.gram),
    '0,4 g salz': ('salz', 0.4, TemplateIngredientUnit.gram),
    '200 g': null,
    '200g': null,
    '2 eier': null,
    'milch 3,5 %': null,
    '2 EL Öl': null,
    'apfel 200 gramm': null,
    'milch 2 dl': null,
    'apfel': null,
    '': null,
  };
  for (final entry in reads.entries) {
    final expected = entry.value;
    test('"${entry.key}" reads ${expected ?? 'no amount'}', () {
      final read = readTypedFoodAmount(entry.key);
      if (expected == null) {
        expect(read, isNull);
      } else {
        expect(read, isNotNull);
        expect((read!.name, read.amount, read.unit), expected);
      }
    });
  }
}

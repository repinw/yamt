import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_guess_item.dart';
import 'package:yamt/features/recipes/application/ingredient_exact_quantity.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

import '../../inventory/support/generic_food_server_examples.dart';

GenericFood _food(Map<String, Object?> json) => GenericFood.fromJson(json);

bool _counts(String text) => recipeLineCountsPieces(
  text,
  parseIngredientExactly(const TemplateIngredientParser(), text),
);

void main() {
  group('recipeLineCountsPieces', () {
    for (final (text, expected) in const [
      ('2 Eier', true),
      ('2 große Eier', true),
      ('1 Zwiebel, fein gewürfelt', true),
      ('2 Äpfel', true),
      ('2 Scheiben Baguette', false),
      ('3 Zehen Knoblauch', false),
      ('1 Stange Lauch', false),
    ]) {
      test('"$text" ${expected ? 'counts pieces' : 'counts a measure'}', () {
        expect(_counts(text), expected);
      });
    }

    test('a line the parser cannot read counts pieces', () {
      expect(recipeLineCountsPieces('Salz', null), isTrue);
    });
  });

  group('recipePlainFoodAmount', () {
    test('grams and ml are the need itself', () {
      for (final unit in [
        InventoryAmountUnit.gram,
        InventoryAmountUnit.milliliter,
      ]) {
        final amount = recipePlainFoodAmount(
          food: _food(serverMilch),
          unit: unit,
          need: 200,
          countsPieces: false,
        );

        expect((amount! as GenericFoodMeasure).value, 200);
      }
    });

    test('pieces of a food with a counted portion weigh that portion', () {
      final amount = recipePlainFoodAmount(
        food: _food(serverEi),
        unit: InventoryAmountUnit.piece,
        need: 2,
        countsPieces: true,
      );

      final pieces = amount! as GenericFoodPieces;
      expect(pieces.count, 2);
      expect(pieces.pieceWeight, 55);
    });

    test('pieces take the medium counted portion', () {
      final amount = recipePlainFoodAmount(
        food: _food(serverApfel),
        unit: InventoryAmountUnit.piece,
        need: 2,
        countsPieces: true,
      );

      expect((amount! as GenericFoodPieces).pieceWeight, 125);
    });

    test('the weight of the recipe beats the counted portion', () {
      final amount = recipePlainFoodAmount(
        food: _food(serverZwiebel),
        unit: InventoryAmountUnit.piece,
        need: 1,
        countsPieces: true,
        pieceWeight: 80,
      );

      expect((amount! as GenericFoodPieces).pieceWeight, 80);
    });

    test('a measure never takes the counted portion: 2 Scheiben Baguette '
        'are not 2 x 300 g', () {
      final amount = recipePlainFoodAmount(
        food: _food(serverBaguette),
        unit: InventoryAmountUnit.piece,
        need: 2,
        countsPieces: false,
      );

      expect(amount, isNull);
    });

    test('a measure with the weight of the recipe takes it', () {
      final amount = recipePlainFoodAmount(
        food: _food(serverBaguette),
        unit: InventoryAmountUnit.piece,
        need: 2,
        countsPieces: false,
        pieceWeight: 30,
      );

      expect((amount! as GenericFoodPieces).pieceWeight, 30);
    });

    test('pieces of a food without a counted portion and without a weight '
        'are unknown', () {
      final amount = recipePlainFoodAmount(
        food: _food(serverKnoblauch),
        unit: InventoryAmountUnit.piece,
        need: 1,
        countsPieces: true,
      );

      expect(amount, isNull);
    });

    group('with the weight only estimated by the AI', () {
      GenericFoodAmount? amount(
        Map<String, Object?> food, {
        bool counts = true,
        bool estimated = true,
        int? weight = 50,
      }) => recipePlainFoodAmount(
        food: _food(food),
        unit: InventoryAmountUnit.piece,
        need: 2,
        countsPieces: counts,
        pieceWeight: weight,
        pieceWeightEstimated: estimated,
      );

      test('the counted portion goes before it', () {
        expect((amount(serverEi)! as GenericFoodPieces).pieceWeight, 55);
      });

      test('a food without a counted portion takes it', () {
        expect((amount(serverKnoblauch)! as GenericFoodPieces).pieceWeight, 50);
      });

      test('a measure takes it, not the counted portion', () {
        expect(
          (amount(serverBaguette, counts: false)! as GenericFoodPieces)
              .pieceWeight,
          50,
        );
      });

      test('a given weight stays first without the flag', () {
        expect(
          (amount(serverEi, estimated: false)! as GenericFoodPieces)
              .pieceWeight,
          50,
        );
      });
    });
  });

  group('recipePieceDescription', () {
    test('asks for one piece of the measure: "1 Scheiben Baguette"', () {
      final line = parseIngredientExactly(
        const TemplateIngredientParser(),
        '2 Scheiben Baguette',
      );

      expect(recipePieceDescription(line!), '1 Scheiben Baguette');
    });

    test('"3 Zehen Knoblauch" asks for "1 Zehen Knoblauch"', () {
      final line = parseIngredientExactly(
        const TemplateIngredientParser(),
        '3 Zehen Knoblauch',
      );

      expect(recipePieceDescription(line!), '1 Zehen Knoblauch');
    });

    test('a line without a measure asks for one of the food', () {
      final line = parseIngredientExactly(
        const TemplateIngredientParser(),
        '1 Knoblauch',
      );

      expect(recipePieceDescription(line!), '1 Knoblauch');
    });
  });
}

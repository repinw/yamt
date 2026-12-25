import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import 'recipe_difference_fixtures.dart';

// F4: what a Fassung changes against the Original, before it is worded.
void main() {
  final rest = [keep('800 g Spitzkohl'), keep('1 TL Kümmel')];

  group('portions', () {
    test('F4: null when they equal the Original, else the number', () {
      expect(
        differenceOf([keep('500 g Rinderhack'), ...rest]).portions,
        isNull,
      );
      final six = differenceOf([
        from('500 g Rinderhack', '750 g Rinderhack'),
        from('800 g Spitzkohl', '1200 g Spitzkohl'),
        from('1 TL Kümmel', '1,5 TL Kümmel'),
      ], portions: 6);
      expect(six.portions, 6);
      expect(six.parts, isEmpty);
      expect(six.isEmpty, isFalse);
    });
  });

  group('parts', () {
    test('F4: nothing differs is empty', () {
      final difference = differenceOf([keep('500 g Rinderhack'), ...rest]);
      expect(difference.isEmpty, isTrue);
      expect(difference.parts, isEmpty);
      expect(difference.stepsChanged, isFalse);
    });

    test('F4: a swap with the same amount says no amount', () {
      final difference = differenceOf([
        from('500 g Rinderhack', '500 g Hähnchenhack'),
        ...rest,
      ]);
      expect(difference.parts, [
        const RecipeFoodSwapped(
          food: 'Hähnchenhack',
          originalFood: 'Rinderhack',
        ),
      ]);
    });

    test('F4: a swap with another amount says both amounts', () {
      final difference = differenceOf([
        from('500 g Rinderhack', '400 g Hähnchenhack'),
        ...rest,
      ]);
      expect(difference.parts, [
        const RecipeFoodSwapped(
          food: 'Hähnchenhack',
          originalFood: 'Rinderhack',
          amount: '400 g',
          originalAmount: '500 g',
        ),
      ]);
    });

    test('F4: the unit is said once when both amounts have it', () {
      final difference = differenceOf([
        from('500 g Rinderhack', '400 g Rinderhack'),
        ...rest,
      ]);
      expect(difference.parts, [
        const RecipeAmountChanged(
          food: 'Rinderhack',
          amount: '400',
          originalAmount: '500',
          unit: 'g',
        ),
      ]);
    });

    test('F4: other units keep their own, numbers read as on the page', () {
      final difference = differenceOf([
        from('500 g Rinderhack', '1250 g Rinderhack'),
        ...rest,
      ]);
      expect(difference.parts, [
        const RecipeAmountChanged(
          food: 'Rinderhack',
          amount: '1,25 kg',
          originalAmount: '500 g',
          unit: null,
        ),
      ]);
    });

    test('F4: amounts compare at the portions of the Fassung', () {
      final same = differenceOf([
        from('500 g Rinderhack', '750 g Rinderhack'),
        from('800 g Spitzkohl', '1200 g Spitzkohl'),
        from('1 TL Kümmel', '1,5 TL Kümmel'),
      ], portions: 6);
      expect(same.parts, isEmpty);
      final other = differenceOf([
        from('500 g Rinderhack', '800 g Rinderhack'),
        ...rest,
      ], portions: 6);
      expect(
        other.parts.first,
        const RecipeAmountChanged(
          food: 'Rinderhack',
          amount: '800',
          originalAmount: '750',
          unit: 'g',
        ),
      );
    });

    test('F4: removed, added, in the order of the Original, added last', () {
      final difference = differenceOf([
        added('50 g Sahne'),
        from('800 g Spitzkohl', '800 g Chinakohl'),
        keep('500 g Rinderhack'),
      ]);
      expect(difference.parts, [
        const RecipeFoodSwapped(food: 'Chinakohl', originalFood: 'Spitzkohl'),
        const RecipeFoodRemoved('Kümmel'),
        const RecipeFoodAdded('Sahne'),
      ]);
    });
  });

  group('tolerance', () {
    test('F4: 0 reports every difference, 0,1 only from 10 % off', () {
      RecipeDifference atAmount(String amount, double tolerance) =>
          differenceOf([
            from('500 g Rinderhack', amount),
            ...rest,
          ], tolerance: tolerance);
      expect(atAmount('501 g Rinderhack', 0).parts, hasLength(1));
      expect(atAmount('520 g Rinderhack', 0.1).isEmpty, isTrue);
      expect(atAmount('455 g Rinderhack', 0.1).isEmpty, isTrue);
      expect(atAmount('450 g Rinderhack', 0.1).parts, hasLength(1));
      expect(atAmount('400 g Rinderhack', 0.1).parts, hasLength(1));
    });
  });

  group('steps', () {
    test('F4: stepsChanged when the steps differ from the Original', () {
      final lines = [keep('500 g Rinderhack'), ...rest];
      final changed = differenceOf(lines, steps: ['Neu.']);
      expect(changed.stepsChanged, isTrue);
      expect(changed.isEmpty, isFalse);
      expect(changed.parts, isEmpty);
      expect(differenceOf(lines).stepsChanged, isFalse);
    });
  });

  group('edge cases', () {
    test('F4: two Original lines with the same text, one removed', () {
      final difference = differenceOf(
        [keep('1 Zwiebel'), keep('500 g Rinderhack')],
        originalIngredients: ['1 Zwiebel', '500 g Rinderhack', '1 Zwiebel'],
      );
      expect(difference.parts, [const RecipeFoodRemoved('Zwiebel')]);
    });

    test('F4: a line without an amount, unchanged and removed', () {
      final lines = ['500 g Rinderhack', 'Salz'];
      final kept = differenceOf([
        keep('500 g Rinderhack'),
        keep('Salz'),
      ], originalIngredients: lines);
      expect(kept.isEmpty, isTrue);
      final removed = differenceOf([
        keep('500 g Rinderhack'),
      ], originalIngredients: lines);
      expect(removed.parts, [const RecipeFoodRemoved('Salz')]);
    });

    test('F4: a range scales with the portions (F9): no change', () {
      final difference = differenceOf(
        [from('2-3 Eier', '3-4,5 Eier')],
        portions: 6,
        originalIngredients: ['2-3 Eier'],
      );
      expect(difference.portions, 6);
      expect(difference.parts, isEmpty);
    });

    test('F4: a line whose original text is gone compares by its food', () {
      final difference = differenceOf(
        [from('500 g Rinderhack', '500 g Rinderhack'), ...rest],
        originalIngredients: [
          '600 g Rinderhack',
          '800 g Spitzkohl',
          '1 TL Kümmel',
        ],
      );
      expect(difference.parts, [
        const RecipeAmountChanged(
          food: 'Rinderhack',
          amount: '500',
          originalAmount: '600',
          unit: 'g',
        ),
      ]);
    });
  });

  group('a line with its own food and amount', () {
    RecipeDifferenceLine line(
      String text,
      String original, {
      String? food,
      double? grams,
    }) => RecipeDifferenceLine(
      text: text,
      original: original,
      food: food,
      amount: grams == null
          ? null
          : (quantity: grams, unit: TemplateIngredientUnit.gram),
    );

    test('F4: a food that took the place, the text unchanged', () {
      final difference = differenceOf([
        keep('500 g Rinderhack'),
        line('800 g Spitzkohl', '800 g Spitzkohl', food: 'Chinakohl'),
        keep('1 TL Kümmel'),
      ]);
      expect(difference.parts, [
        const RecipeFoodSwapped(food: 'Chinakohl', originalFood: 'Spitzkohl'),
      ]);
    });

    test('F4: an amount of its own, the text unchanged', () {
      final difference = differenceOf([
        line('500 g Rinderhack', '500 g Rinderhack', grams: 400),
        ...rest,
      ]);
      expect(difference.parts, [
        const RecipeAmountChanged(
          food: 'Rinderhack',
          amount: '400',
          originalAmount: '500',
          unit: 'g',
        ),
      ]);
    });

    test('F4: food and amount both set say both amounts', () {
      final difference = differenceOf([
        line(
          '500 g Rinderhack',
          '500 g Rinderhack',
          food: 'Hähnchenhack',
          grams: 400,
        ),
        ...rest,
      ]);
      expect(difference.parts, [
        const RecipeFoodSwapped(
          food: 'Hähnchenhack',
          originalFood: 'Rinderhack',
          amount: '400 g',
          originalAmount: '500 g',
        ),
      ]);
    });

    test('F4: its amount is what it takes at the portions, 10 % tolerance', () {
      final lines = [
        line('500 g Rinderhack', '500 g Rinderhack', grams: 520),
        ...rest,
      ];
      expect(differenceOf(lines, tolerance: 0.1).isEmpty, isTrue);
      expect(differenceOf(lines).parts, hasLength(1));
      final six = differenceOf([
        line('500 g Rinderhack', '500 g Rinderhack', grams: 750),
        from('800 g Spitzkohl', '1200 g Spitzkohl'),
        from('1 TL Kümmel', '1,5 TL Kümmel'),
      ], portions: 6);
      expect(six.parts, isEmpty);
    });
  });

  test('F4: differences have value equality', () {
    final lines = [from('500 g Rinderhack', '400 g Rinderhack'), ...rest];
    expect(differenceOf(lines), differenceOf(lines));
    expect(differenceOf(lines).hashCode, differenceOf(lines).hashCode);
    expect(
      differenceOf(lines),
      isNot(differenceOf([keep('500 g Rinderhack')])),
    );
  });
}

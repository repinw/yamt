import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_difference_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

// F4: the words of each part and how the parts are joined.
void main() {
  late AppLocalizations de;

  setUpAll(() async {
    de = await AppLocalizations.delegate.load(const Locale('de'));
  });

  String text(
    List<RecipeDifferencePart> parts, {
    int? portions,
    bool stepsChanged = false,
  }) => recipeDifferenceText(
    RecipeDifference(
      portions: portions,
      parts: parts,
      stepsChanged: stepsChanged,
    ),
    de,
  );

  test('F4: each part reads as the table says', () {
    expect(
      text([
        const RecipeFoodSwapped(food: 'Chinakohl', originalFood: 'Spitzkohl'),
      ]),
      'Chinakohl statt Spitzkohl',
    );
    expect(
      text([
        const RecipeFoodSwapped(
          food: 'Hähnchenhack',
          originalFood: 'Rinderhack',
          amount: '400 g',
          originalAmount: '500 g',
        ),
      ]),
      '400 g Hähnchenhack statt 500 g Rinderhack',
    );
    expect(text([const RecipeFoodRemoved('Kümmel')]), 'ohne Kümmel');
    expect(text([const RecipeFoodAdded('Sahne')]), '+ Sahne');
    expect(
      text([
        const RecipeAmountChanged(
          food: 'Rinderhack',
          amount: '400',
          originalAmount: '500',
          unit: 'g',
        ),
      ]),
      'Rinderhack 400 statt 500 g',
    );
    expect(
      text([
        const RecipeAmountChanged(
          food: 'Rinderhack',
          amount: '1,2 kg',
          originalAmount: '750 g',
          unit: null,
        ),
      ]),
      'Rinderhack 1,2 kg statt 750 g',
    );
  });

  test('F4: "Für N" first, steps last, joined by " · "', () {
    expect(
      text(
        [const RecipeFoodRemoved('Kümmel'), const RecipeFoodAdded('Sahne')],
        portions: 6,
        stepsChanged: true,
      ),
      'Für 6 · ohne Kümmel · + Sahne · Schritte geändert',
    );
  });

  test('F4: an empty difference reads "Wie das Original"', () {
    expect(text(const []), 'Wie das Original');
  });
}

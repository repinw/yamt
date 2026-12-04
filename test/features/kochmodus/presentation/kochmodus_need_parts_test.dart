import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations_de.dart';

TemplateIngredientRequirement _need(
  int amount,
  TemplateIngredientUnit unit,
  String name, {
  String? measure,
  double? exact,
}) => TemplateIngredientRequirement(
  amount: amount,
  unit: unit,
  name: name,
  countMeasureLabel: measure,
  exactQuantity: exact,
);

void main() {
  final l10n = AppLocalizationsDe();

  test('a weight splits into the amount and the food', () {
    expect(
      kochmodusNeedParts(l10n, _need(500, TemplateIngredientUnit.gram, 'Hack')),
      (amount: '500 g', name: 'Hack'),
    );
  });

  test('a spoon splits into the amount with its measure and the food', () {
    expect(
      kochmodusNeedParts(
        l10n,
        _need(2, TemplateIngredientUnit.piece, 'Mayonnaise', measure: 'EL'),
      ),
      (amount: '2 EL', name: 'Mayonnaise'),
    );
  });

  test('plain pieces are the amount without a measure', () {
    expect(
      kochmodusNeedParts(
        l10n,
        _need(3, TemplateIngredientUnit.piece, 'Zwiebeln'),
      ),
      (amount: '3', name: 'Zwiebeln'),
    );
  });

  test('a measure word the parser left in the name goes to the amount', () {
    expect(
      kochmodusNeedParts(
        l10n,
        _need(1, TemplateIngredientUnit.piece, 'Dose Mais'),
      ),
      (amount: '1 Dose', name: 'Mais'),
    );
  });

  test('a name that starts with no measure word stays whole', () {
    expect(
      kochmodusNeedParts(
        l10n,
        _need(1, TemplateIngredientUnit.piece, 'Zwiebel rot'),
      ),
      (amount: '1', name: 'Zwiebel rot'),
    );
  });

  test('a measure word on a weight stays in the name', () {
    expect(
      kochmodusNeedParts(
        l10n,
        _need(200, TemplateIngredientUnit.gram, 'Dose Mais'),
      ),
      (amount: '200 g', name: 'Dose Mais'),
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/ingredient_amount_labels.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

TemplateIngredientRequirement _req(
  int amount,
  TemplateIngredientUnit unit, {
  String? measure,
}) => TemplateIngredientRequirement(
  amount: amount,
  unit: unit,
  name: 'Mehl',
  countMeasureLabel: measure,
);

void main() {
  Future<AppLocalizations> l10n(WidgetTester tester, String locale) async {
    late AppLocalizations found;
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            found = AppLocalizations.of(context)!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return found;
  }

  testWidgets('grams under 1000 stay grams', (tester) async {
    final l = await l10n(tester, 'de');

    expect(
      ingredientAmountLabel(l, _req(500, TemplateIngredientUnit.gram)),
      '500 g',
    );
    expect(
      ingredientAmountLabel(l, _req(999, TemplateIngredientUnit.gram)),
      '999 g',
    );
  });

  testWidgets('1000 g and more read as kg, with a decimal comma in German', (
    tester,
  ) async {
    final l = await l10n(tester, 'de');

    expect(
      ingredientAmountLabel(l, _req(1000, TemplateIngredientUnit.gram)),
      '1 kg',
    );
    expect(
      ingredientAmountLabel(l, _req(1250, TemplateIngredientUnit.gram)),
      '1,25 kg',
    );
  });

  testWidgets('the same amount reads with a decimal point in English', (
    tester,
  ) async {
    final l = await l10n(tester, 'en');

    expect(
      ingredientAmountLabel(l, _req(1250, TemplateIngredientUnit.gram)),
      '1.25 kg',
    );
  });

  testWidgets('milliliters under 1000 stay ml, from 1000 they read as l', (
    tester,
  ) async {
    final l = await l10n(tester, 'de');

    expect(
      ingredientAmountLabel(l, _req(750, TemplateIngredientUnit.milliliter)),
      '750 ml',
    );
    expect(
      ingredientAmountLabel(l, _req(1000, TemplateIngredientUnit.milliliter)),
      '1 l',
    );
    expect(
      ingredientAmountLabel(l, _req(1500, TemplateIngredientUnit.milliliter)),
      '1,5 l',
    );
  });

  testWidgets('pieces and spoons never read as kg or l', (tester) async {
    final l = await l10n(tester, 'de');

    expect(
      ingredientAmountLabel(
        l,
        _req(1500, TemplateIngredientUnit.piece, measure: 'EL'),
      ),
      '1500 EL',
    );
  });

  testWidgets('no requirement has no label', (tester) async {
    final l = await l10n(tester, 'de');

    expect(ingredientAmountLabel(l, null), isNull);
  });
}

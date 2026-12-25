import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_values_strip.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/look_text_checks.dart';

// P43, R3: the strip of values with kcal that are unknown reads "– kcal", the
// known macros stay.

void main() {
  for (final estimated in [false, true]) {
    testWidgets('P43: the strip with unknown kcal reads "– kcal" '
        '(estimated: $estimated)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: RecipeValuesStrip(
              facts: const NutritionFacts(fat: 5, carbs: 20, protein: 10),
              estimated: estimated,
            ),
          ),
        ),
      );

      final texts = [
        for (final rich in tester.widgetList<RichText>(find.byType(RichText)))
          plainWords(rich.text.toPlainText()),
      ];
      expect(texts, contains('– kcal'));
      expect(texts.join(' '), isNot(contains('0 kcal')));
    });
  }
}

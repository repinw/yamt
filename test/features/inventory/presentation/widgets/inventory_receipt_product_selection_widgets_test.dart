import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_receipt_product_selection_widgets.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/look_text_checks.dart';

Widget _harness(Widget child) => MaterialApp(
  locale: const Locale('de'),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('nutrition chips show the label and one macro line', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const InventoryReceiptNutritionChips(
          leadingLabel: '  Verified  ',
          nutrition: GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 124,
            per100Carbs: 12,
            per100Protein: 7.5,
            per100Fat: 3.5,
            per100Salt: 0.2,
          ),
        ),
      ),
    );

    expect(find.text('Verified'), findsOneWidget);
    expect(find.byType(AppMacroLine), findsOneWidget);
    expect(paragraphOf('124 kcal · E 7,5 · K 12 · F 3,5'), findsOneWidget);
  });

  testWidgets('nutrition chips collapse when no value is available', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const InventoryReceiptNutritionChips(
          nutrition: GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.missing,
          ),
        ),
      ),
    );

    expect(find.byType(Wrap), findsNothing);
    expect(find.byType(AppMacroLine), findsNothing);
  });

  testWidgets('thumbnail falls back to icon without image url', (tester) async {
    await tester.pumpWidget(
      _harness(const InventoryReceiptSelectionThumbnail(imageUrl: null)),
    );

    expect(find.byIcon(Icons.inventory_2_rounded), findsOneWidget);
  });
}

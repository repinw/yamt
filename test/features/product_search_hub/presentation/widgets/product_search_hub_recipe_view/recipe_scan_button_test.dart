import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_rows.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  testWidgets('the barcode on the scan button has the button text color', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: RecipeScanButton(onPressed: () {})),
      ),
    );

    final barcode = tester.element(find.byType(BarcodeIcon));
    // Black bars on a dark accent once hid the barcode (review 2026-12-10).
    expect(IconTheme.of(barcode).color, FoodLabelColors.of(barcode).onAccent);
  });
}

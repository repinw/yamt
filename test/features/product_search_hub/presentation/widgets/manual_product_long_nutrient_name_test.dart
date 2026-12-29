// Theme F4: the long nutrient name "davon mehrfach ungesättigte Fettsäuren"
// next to its field, at text size 1.0 and 2.0 on 360 x 640, cut nowhere.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_state.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_state.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_form_field.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_form_details.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _name = 'davon mehrfach ungesättigte Fettsäuren';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('F4: "$_name" beside its field at text size $scale, 360 x '
        '640: whole, no overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ManualProductDetailsForm(
            state: const InventoryReceiptManualProductState(
              nameText: 'Haferflocken zart',
              weightAmount: '500',
              selectedWeightUnit: InventoryAmountUnit.gram,
              kcalText: '372',
              fatText: '7',
              carbsText: '58',
              proteinText: '13',
              showPolyunsaturatedFatField: true,
              polyunsaturatedFatText: '1,2',
            ),
            imageUrl: null,
            photoState: const ManualProductPhotoState(),
            canSave: true,
            errorText: null,
            showActionSelector: false,
            selectedAction: InventoryReceiptManualProductAction.addToInventory,
            onFieldChanged: (_, _) {},
            onWeightUnitChanged: (_) {},
            onNoBarcodeChanged: (_) {},
            onScanBarcode: () {},
            onTakeFrontPhoto: () {},
            onTakeNutritionTablePhoto: () {},
            onAddOptionalNutrition: (_) {},
            onActionChanged: (_) {},
            onSave: () {},
            onPickFrontServing: (_) {},
          ),
        ),
      );
      final field = find.byKey(ManualProductFormField.polyunsaturatedFat.key);
      await tester.ensureVisible(field);
      await tester.pump();

      final label = find.text(_name);
      expect(label, findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'no overflow');
      final labelRect = tester.getRect(label);
      final fieldRect = tester.getRect(field);
      expect(labelRect.left, greaterThanOrEqualTo(0));
      expect(labelRect.right, lessThanOrEqualTo(360));
      expect(fieldRect.right, lessThanOrEqualTo(360));
      expect(
        labelRect.overlaps(fieldRect),
        isFalse,
        reason: 'the name and the field do not cover each other',
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: label, matching: find.byType(RichText)),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: 'name not cut');
    });
  }
}

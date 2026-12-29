// K57 (Look) of lib/features/inventory/CRITERIA.md (phone test 2026-12-19;
// user 2026-12-17, "A: ganz zeigen"): in a Vorrat list row the package size
// "von 800 g" always stands right-aligned directly under the amount, in every
// row and at any text size. When the info line "Marke · 363 kcal/100 g" and
// the package size do not fit side by side, the info line wraps and the
// package size stays on the right under the amount. "von 800 g" never splits.
//
// The row stands at a phone width, at text scale 1.0, 1.3 and 2.0, with no
// brand, a short brand and a long brand. The amount "500 g" and the package
// size are found by their words; their edges are compared, no dp value is
// asserted.
//
// Red for the right reason today: when the info line leaves no room, the
// package size wraps onto a line of its own at the LEFT, under the info
// line, so its right edge is not the right edge of the amount.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/look_text_checks.dart';

const _longBrand = 'Alnatura Bio Superlangermarkenname Manufaktur GmbH';

InventoryItem _food({String? brand}) {
  return InventoryItem.create(
    id: 'food',
    name: 'Haferflocken',
    brand: brand,
    entryDate: DateTime(2026, 9),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 800,
    currentAmount: 500,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 363,
      per100Fat: 7,
      per100Carbs: 60,
      per100Sugar: 1,
      per100Protein: 13,
      per100Salt: 0.1,
    ),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required double scale,
  String? brand,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(extensions: const [FoodLabelColors.dark]),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: app!,
        ),
        home: Scaffold(
          body: InventoryEntryRow(
            entry: InventoryFoodEntry(_food(brand: brand)),
            pictureWidth: 64,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  for (final scale in [1.0, 1.3, 2.0]) {
    for (final (label, brand) in [
      ('no brand', null),
      ('a short brand', 'Kölln'),
      ('a long brand', _longBrand),
    ]) {
      testWidgets('K57: "von 800 g" stands right-aligned under the amount '
          'with $label (text scale $scale)', (tester) async {
        await _pump(tester, scale: scale, brand: brand);

        final amount = paragraphOf('500 g');
        final size = paragraphOf('von 800 g');
        expect(amount, findsOneWidget);
        expect(size, findsOneWidget);

        expect(
          tester.getTopRight(size).dx,
          closeTo(tester.getTopRight(amount).dx, 0.5),
          reason: 'the package size ends where the amount ends, on the right',
        );
        expect(
          tester.getTopLeft(size).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(amount).dy - 0.5),
          reason: 'the package size stands under the amount, not beside it',
        );
        // The package size itself never splits.
        expectPartsOnOneLine(tester, size, ['von 800 g']);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

// K97 of product_search_hub, seen from "Beleg prüfen": a tapped hit goes to
// the receipt line at once, with everything it knows.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_page.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import '../../product_search_hub/support/fake_product_search_sources.dart';
import 'scan_line_harness.dart';

const _code = '4012345678901';

const _oats = OffProductSearchResult(
  code: _code,
  name: 'Haferflocken zart',
  brand: 'Kölln',
  packageWeight: '500 g',
  servingSize: '40 g',
  servingQuantity: 40,
  servingQuantityUnit: 'g',
  score: 1,
  nutrition: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 372,
    per100Fat: 7,
    per100SaturatedFat: 1.3,
    per100PolyunsaturatedFat: 2.5,
    per100Carbs: 58.7,
    per100Sugar: 0.7,
    per100Fiber: 10,
    per100Protein: 13.5,
    per100Salt: 0.02,
  ),
);

Future<void> _searchLine(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('receipt_review_item_oats')));
  await settleLine(tester);
  await tester.tap(find.byTooltip('Produkt suchen'));
  await settleLine(tester);
}

void main() {
  testWidgets('K97: a hit with all four values goes to the receipt line at '
      'once, with every value it has', (tester) async {
    final app = await openReceiptLines(tester, const [
      oatsLine,
      skyrLine,
    ], off: FakeOffProductSearchRepository(results: const [_oats]));
    await _searchLine(tester);

    await tester.tap(find.byKey(const Key('search_row_hit_$_code')));
    await settleLine(tester);

    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    expect(find.text('Erstellen'), findsNothing);
    final line = app.line('oats');
    expect(line.status, ReceiptItemStatus.confirmed);
    expect((line.quantity, line.totalPrice), (2, 3.58));
    final product = line.matchedProduct!;
    expect(product.name, 'Haferflocken zart');
    expect(product.brand, 'Kölln');
    expect(product.barcode, _code);
    expect(product.packageSize, '500 g');
    expect((product.servingQuantity, product.servingQuantityUnit), (40, 'g'));
    expect(product.nutrition, _oats.nutrition);
    // As before for a hit of the search server: the save shares it (B11).
    expect(product.requiresPersistence, isTrue);
    expect(app.line('skyr').matchedProduct, isNull);
  });

  testWidgets('K97: a complete hit without a package size goes to the line as '
      'well; the search asked with what the line knows', (tester) async {
    const line = ReceiptLineItem(
      id: 'oats',
      rawName: 'KOELLN HAFERFL.',
      rawBrand: 'KOELLN',
      productName: 'Kölln Haferflocken',
      packageWeight: '500 g',
      totalPrice: 1.79,
    );
    final app = await openReceiptLines(
      tester,
      const [line],
      off: FakeOffProductSearchRepository(
        results: [
          OffProductSearchResult(
            code: _code,
            name: 'Haferflocken zart',
            score: 1,
            nutrition: _oats.nutrition,
          ),
        ],
      ),
    );
    await _searchLine(tester);
    final args = tester
        .widget<ProductSearchHubPage>(find.byType(ProductSearchHubPage))
        .args;
    expect(args.isReceiptLine, isTrue);
    expect(args.initialQuery, 'Kölln Haferflocken');
    final item = args.item!;
    expect(
      (item.ocrName, item.brand, item.weight, item.storeName),
      ('Kölln Haferflocken', 'KOELLN', '500 g', 'REWE'),
    );

    await tester.tap(find.byKey(const Key('search_row_hit_$_code')));
    await settleLine(tester);
    expect(app.line('oats').matchedProduct?.name, 'Haferflocken zart');
    expect(app.line('oats').packageWeight, '500 g');
  });

  testWidgets('K97: a hit that lacks a value opens the form', (tester) async {
    final app = await openReceiptLines(
      tester,
      const [oatsLine],
      off: FakeOffProductSearchRepository(
        results: const [
          OffProductSearchResult(
            code: _code,
            name: 'Haferflocken zart',
            score: 1,
            nutrition: GlobalFoodNutrition(
              qualityStatus: GlobalFoodNutritionQualityStatus.verified,
              per100Kcal: 372,
            ),
          ),
        ],
      ),
    );
    await _searchLine(tester);

    await tester.tap(find.byKey(const Key('search_row_hit_$_code')));
    await settleLine(tester);

    expect(find.text('Erstellen'), findsWidgets);
    expect(app.line('oats').matchedProduct, isNull);
  });
}

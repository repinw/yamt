// B15: a new product for a line does not take the old product's barcode. Seen
// in the search and in the form behind "Selbst eintragen", which would start
// with a barcode that was handed on.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';

import '../../../helpers/fake_mobile_scanner_platform.dart';
import '../../product_search_hub/support/fake_product_search_sources.dart';
import '../../product_search_hub/support/scan_under_field.dart';
import 'scan_line_harness.dart';

/// The barcode of the product the line had before (criterion example).
const _oldBarcode = '4015637019086';

/// The barcode of the package in the cook's hand.
const _newBarcode = '4012345678901';

const _line = ReceiptLineItem(
  id: 'mate',
  rawName: 'BOOSTER MATE MANGO',
  totalPrice: 1.29,
  status: ReceiptItemStatus.confirmed,
  matchedProduct: ProductCandidate(
    id: 'off-$_oldBarcode',
    name: 'Anderer Drink',
    barcode: _oldBarcode,
    requiresPersistence: true,
  ),
);

ProductSearchHubRouteArgs _search(WidgetTester tester) =>
    tester.widget<ProductSearchHubPage>(find.byType(ProductSearchHubPage)).args;

Future<void> _openOwnEntry(WidgetTester tester) async {
  await tester.tap(
    find.byKey(const Key('product_search_hub_search_create_own_action')),
  );
  await settleCamera(tester);
  expect(find.text('Erstellen'), findsWidgets);
}

void main() {
  for (final (label, button) in [
    ('"Produkt wechseln"', find.text('Produkt wechseln')),
    ('the search button', find.byTooltip('Produkt suchen')),
  ]) {
    testWidgets('B15: $label on a line whose product has a barcode starts '
        'without that barcode', (tester) async {
      await openReceiptLines(tester, const [
        _line,
      ], off: FakeOffProductSearchRepository());
      await openLineSheet(tester, 'mate');
      await tester.tap(button);
      await settleCamera(tester);

      expect(_search(tester).item!.barcode, anyOf(isNull, isEmpty));
      await _openOwnEntry(tester);
      expect(find.text(_oldBarcode), findsNothing);
    });
  }

  testWidgets('B15: a scanned code that nobody knows is the barcode of the '
      'form behind "Selbst eintragen"', (tester) async {
    FakeMobileScannerPlatform.install();
    await openReceiptLines(tester, const [
      _line,
    ], off: FakeOffProductSearchRepository());
    await openLineSheet(tester, 'mate');
    await tester.tap(find.byTooltip('Barcode scannen'));
    await settleCamera(tester);
    await scanUnderField(tester, _newBarcode);
    await _openOwnEntry(tester);

    expect(find.text(_newBarcode), findsWidgets);
    expect(find.text(_oldBarcode), findsNothing);
  });

  testWidgets('B15: a name typed over the scanned code: the form has no '
      'barcode', (tester) async {
    FakeMobileScannerPlatform.install();
    await openReceiptLines(tester, const [
      _line,
    ], off: FakeOffProductSearchRepository());
    await openLineSheet(tester, 'mate');
    await tester.tap(find.byTooltip('Barcode scannen'));
    await settleCamera(tester);
    await scanUnderField(tester, _newBarcode);
    await tester.enterText(find.byType(EditableText).first, 'Booster Mate');
    await settleCamera(tester);
    await _openOwnEntry(tester);

    expect(find.text(_newBarcode), findsNothing);
    expect(find.text(_oldBarcode), findsNothing);
  });
}

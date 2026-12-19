// B15: a new product for a line does not take the old product's barcode.
//
// The seam is the picker the review page opens ("Produkt wechseln" /
// "Produkt suchen" / the barcode button of the line). The editor behind it
// ("Erstellen", the barcode field) starts with the barcode that the page hands
// to the picker, so a test of that hand-over covers "the field starts empty".
// The camera is phone only; the barcode dialog that the page opens where no
// camera exists feeds the scanned value in.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_review_item_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../fakes/fake_receipt_manual_product_picker.dart';
import '../fakes/fake_receipt_product_resolver.dart';
import '../fakes/fake_receipt_storage_gateway.dart';
import '../fakes/in_memory_draft_repository.dart';

/// The barcode of the product the line had before (criterion example).
const _oldBarcode = '4015637019086';

/// The barcode of the package in the cook's hand.
const _newBarcode = '4260123456789';

void main() {
  late FakeReceiptManualProductPicker picker;

  ScannedReceipt receiptWith(ProductCandidate? product) => ScannedReceipt(
    id: 'receipt-b15',
    storeName: 'REWE',
    items: [
      ReceiptLineItem(
        id: 'l1',
        rawName: 'BOOSTER MATE MANGO',
        totalPrice: 1.29,
        status: product == null
            ? ReceiptItemStatus.unmatched
            : ReceiptItemStatus.confirmed,
        matchedProduct: product,
      ),
    ],
  );

  Future<void> pump(WidgetTester tester, ScannedReceipt receipt) async {
    picker = FakeReceiptManualProductPicker();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          receiptDraftRepositoryProvider.overrideWithValue(
            InMemoryDraftStore(),
          ),
          receiptProductResolverProvider.overrideWithValue(
            FakeReceiptProductResolver(),
          ),
          receiptStorageGatewayProvider.overrideWithValue(
            FakeReceiptStorageGateway(),
          ),
          receiptManualProductPickerProvider.overrideWithValue(picker),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReceiptReviewPage(initialReceipt: receipt),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openLine(WidgetTester tester) async {
    await tester.tap(find.byType(ReceiptReviewItemCard));
    await tester.pumpAndSettle();
  }

  /// The line's barcode button, with a scan that reads [barcode].
  Future<void> scanForLine(WidgetTester tester, String barcode) async {
    // Without a camera (desktop) the page opens the barcode input dialog.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await openLine(tester);
    await tester.tap(find.byTooltip('Barcode scannen'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), barcode);
    await tester.tap(find.text('Bestätigen'));
    await tester.pumpAndSettle();
  }

  const productWithBarcode = ProductCandidate(
    id: 'off-$_oldBarcode',
    name: 'Anderer Drink',
    barcode: _oldBarcode,
    requiresPersistence: true,
  );

  testWidgets('B15: "Produkt wechseln" on a line whose product has a barcode '
      'opens the picker without that barcode', (tester) async {
    await pump(tester, receiptWith(productWithBarcode));
    await openLine(tester);

    await tester.tap(find.text('Produkt wechseln'));
    await tester.pumpAndSettle();

    expect(picker.recordedBarcodes, hasLength(1));
    expect(picker.recordedBarcodes.single, isNull);
  });

  testWidgets('B15: the search button of the sheet on such a line also '
      'starts without the old barcode', (tester) async {
    await pump(tester, receiptWith(productWithBarcode));
    await openLine(tester);

    await tester.tap(find.byTooltip('Produkt suchen'));
    await tester.pumpAndSettle();

    expect(picker.recordedBarcodes, hasLength(1));
    expect(picker.recordedBarcodes.single, isNull);
  });

  testWidgets('B15: the barcode button of the line still hands on the '
      'scanned barcode', (tester) async {
    await pump(tester, receiptWith(productWithBarcode));

    await scanForLine(tester, _newBarcode);

    expect(picker.recordedBarcodes, [_newBarcode]);
  });

  testWidgets('B15: a product that came from a scan, then "Produkt wechseln": '
      'the picker starts without a barcode', (tester) async {
    await pump(tester, receiptWith(null));
    picker.nextResult = const ProductCandidate(
      id: 'scan-$_newBarcode',
      name: 'Booster Mate-Mango',
      barcode: _newBarcode,
      requiresPersistence: true,
    );
    await scanForLine(tester, _newBarcode);
    expect(picker.recordedBarcodes, [_newBarcode]);
    expect(find.text('Booster Mate-Mango'), findsWidgets);

    picker.nextResult = null;
    await openLine(tester);
    await tester.tap(find.text('Produkt wechseln'));
    await tester.pumpAndSettle();

    expect(picker.recordedBarcodes, hasLength(2));
    expect(picker.recordedBarcodes.last, isNull);
  });
}

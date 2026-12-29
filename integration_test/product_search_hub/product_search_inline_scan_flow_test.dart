// K92 to K94 and K97, B18 (#350): the camera under the search field, from the
// scan to the saved diary entry, and from an open receipt line to its product.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/barcode_scanner/inline_barcode_scanner.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import '../../test/features/product_search_hub/acceptance/collect_scenario.dart';
import '../../test/features/product_search_hub/acceptance/k51_code_support.dart';
import '../../test/features/product_search_hub/acceptance/search_hub_scenario.dart';
import '../../test/features/product_search_hub/support/scan_under_field.dart';
import '../../test/features/scanner/acceptance/scan_line_harness.dart';
import '../../test/helpers/fake_mobile_scanner_platform.dart';

const _scanKey = Key('product_search_hub_search_barcode_action');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Essen: "Scannen", the plus on the hit, the camera opens again, '
      'the "x" closes it, "Ins Tagebuch" saves', (tester) async {
    final phone = FakeMobileScannerPlatform.install();
    final app = await openForCode(
      tester,
      essen,
      hits: [codeHit('Skyr', brand: 'Milbona', nutrition: fullLabel(63))],
    );
    await tester.tap(find.byKey(_scanKey));
    await settleCamera(tester);
    phone.scan(scannedCode);
    await settleCamera(tester);
    await tester.tap(
      find.descendant(of: searchRows, matching: find.byType(IconButton)),
    );
    await settleCamera(tester);
    expect(find.byType(InlineBarcodeScanner), findsOneWidget);

    await tester.tap(find.byKey(_scanKey));
    await settleCamera(tester);
    expect(phone.isRunning, isFalse);
    await tester.tap(find.byKey(ProductSearchCollectionBar.saveKey));
    await settleCamera(tester);
    expect(app.diary.entries.map((entry) => entry.name), ['Skyr']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Beleg: the barcode button of an open line, the hit goes to '
      'the line', (tester) async {
    final phone = FakeMobileScannerPlatform.install();
    final app = await openReceiptLines(
      tester,
      const [oatsLine, skyrLine],
      off: CodeSource(
        hits: [
          codeHit('Haferflocken', brand: 'Kölln', nutrition: fullLabel(372)),
        ],
      ),
    );
    await tester.tap(find.byKey(const Key('receipt_item_scan_oats')));
    await settleCamera(tester);
    phone.scan(scannedCode);
    await settleCamera(tester);
    await tester.tap(searchRows);
    await settleCamera(tester);

    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    expect(app.line('oats').matchedProduct?.name, 'Haferflocken');
    expect(app.line('skyr').matchedProduct, isNull);
    expect(tester.takeException(), isNull);
  });
}

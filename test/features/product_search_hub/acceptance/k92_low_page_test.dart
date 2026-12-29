// K92: on a low page the whole search field stays, nothing overflows and the
// actions stay in reach: portrait and landscape, with and without the
// keyboard and the camera, with an empty field (its hint takes up to three
// lines) and with a word.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/barcode_scanner/inline_barcode_scanner.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_receipt_line.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_list_above_controls.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_mobile_scanner_platform.dart';
import '../support/scan_under_field.dart';
import 'collect_scenario.dart';
import 'round2_harness.dart';
import 'search_hub_scenario.dart';

ProductSearchHubRouteArgs _line(ProductSearchHubInitialIntent intent) =>
    ProductSearchHubRouteArgs.selection(
      item: beleg('Kölln Haferflocken').item!,
      initialIntent: intent,
      receiptLine: const ProductSearchReceiptLine(
        name: 'KOELLN HAFERFL. ZART KERNIG 500G',
        quantity: '2x',
        price: '3,58 €',
      ),
    );

void main() {
  setUpAll(loadAppFonts);

  final ways = {
    'Essen': essen,
    'a line, "Suchen"': _line(ProductSearchHubInitialIntent.search),
    'a line, barcode button': _line(ProductSearchHubInitialIntent.barcode),
  };
  for (final MapEntry(key: way, value: args) in ways.entries) {
    for (final (size, keyboards) in [
      (const Size(360, 640), [0.0, 300.0]),
      (const Size(640, 360), [0.0, 200.0, 240.0]),
    ]) {
      for (final keyboard in keyboards) {
        // An open keyboard closes the camera (K93).
        if (keyboard > 0 && args.startsWithCamera) continue;
        for (final scale in [1.0, 2.0]) {
          searchTest('K92 (Look): $way, ${size.width.round()} x '
              '${size.height.round()}, keyboard ${keyboard.round()}, text '
              'size $scale: the whole field, no overflow, actions in '
              'reach', (tester) async {
            FakeMobileScannerPlatform.install();
            await openCollecting(
              tester,
              args,
              width: size.width,
              textScale: scale,
              theme: AppTheme.light(),
            );
            tester.view
              ..devicePixelRatio = 1
              ..physicalSize = size
              ..padding = FakeViewPadding(
                top: 24,
                bottom: keyboard == 0 ? 24 : 0,
              )
              ..viewInsets = FakeViewPadding(bottom: keyboard);
            await settleCamera(tester);

            expect(
              find.byType(InlineBarcodeScanner),
              args.startsWithCamera ? findsOneWidget : findsNothing,
            );
            expect(tester.takeException(), isNull);
            final list = find.byType(ProductSearchListAboveControls);
            expect(
              tester.getRect(find.byKey(searchFieldKey)).bottom,
              lessThanOrEqualTo(tester.getRect(list).top),
            );
            if (keyboard > 0) return;
            for (final action in [aiActionKey, ownActionKey]) {
              await tester.ensureVisible(find.byKey(action));
              await tester.pump();
              expect(find.byKey(action).hitTestable(), findsOneWidget);
            }
          });
        }
      }
    }
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'search_hub_harness.dart';

const _recipeScan = Key('product_search_hub_recipe_scan_button');

/// Icons of a QR code (a square of dots).
final List<IconData> _qrIcons = <IconData>[
  Icons.qr_code,
  Icons.qr_code_rounded,
  Icons.qr_code_2,
  Icons.qr_code_2_rounded,
  Icons.qr_code_scanner,
  Icons.qr_code_scanner_rounded,
  Icons.qr_code_outlined,
  Icons.qr_code_sharp,
];

void _expectBarcode(Finder where) {
  expect(where, findsOneWidget);
  expect(
    find.descendant(of: where, matching: find.byType(BarcodeIcon)),
    findsOneWidget,
    reason: 'a barcode with vertical bars',
  );
  final icons = iconsIn(where);
  for (final qr in _qrIcons) {
    expect(icons, isNot(contains(qr)), reason: 'no QR code icon ($qr)');
  }
}

void main() {
  testWidgets('K2: the scan button "Scannen" shows a barcode, not a QR code', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openSearchHub(tester, const ProductSearchHubRouteArgs.inventory());
    expect(find.bySemanticsLabel('Scannen'), findsWidgets);
    expect(find.byType(BarcodeIcon), findsOneWidget);
    final icons = iconsIn(find.byType(Scaffold));
    for (final qr in _qrIcons) {
      expect(icons, isNot(contains(qr)), reason: 'no QR code icon ($qr)');
    }
    handle.dispose();
  });

  testWidgets('K2: the barcode row of the recipe search shows a barcode', (
    tester,
  ) async {
    await openSearchHub(
      tester,
      const ProductSearchHubRouteArgs(
        mode: ProductSearchHubMode.mealFood,
        ingredient: '250 g Mehl',
      ),
    );
    _expectBarcode(find.byKey(_recipeScan));
  });
}

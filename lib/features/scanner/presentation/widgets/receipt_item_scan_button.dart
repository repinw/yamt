import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The [price] of a receipt line with the button that scans its product
/// beside it, or below it at large text (B18).
class ReceiptItemScanButton extends StatelessWidget {
  /// Creates the button.
  const new({
    required this.itemId,
    required this.price,
    required this.onScan,
    super.key,
  });

  /// The id of the line.
  final String itemId;

  /// The price of the line.
  final Widget price;

  /// Scans the product.
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) => Flex(
    direction:
        MediaQuery.textScalerOf(context).scale(1) >
            AppProductSearch.largeTextScale
        ? Axis.vertical
        : Axis.horizontal,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.xs,
    children: [
      price,
      IconButton.filledTonal(
        key: Key('receipt_item_scan_$itemId'),
        tooltip: AppLocalizations.of(context)!.receiptReviewScanBarcode,
        onPressed: onScan,
        icon: const BarcodeIcon(),
      ),
    ],
  );
}

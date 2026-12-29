import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/domain/contracts/receipt_manual_product_picker.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

/// Test fake for [ReceiptManualProductPicker].
class FakeReceiptManualProductPicker implements ReceiptManualProductPicker {
  /// The canned candidate to return when [pickProduct] is called.
  ProductCandidate? nextResult;

  /// The picks asked for, in order.
  final List<({ScannedReceipt receipt, ReceiptLineItem line, bool scans})>
  picks = [];

  @override
  Future<ProductCandidate?> pickProduct(
    BuildContext context, {
    required ScannedReceipt receipt,
    required ReceiptLineItem line,
    bool scans = false,
  }) async {
    picks.add((receipt: receipt, line: line, scans: scans));
    return nextResult;
  }
}

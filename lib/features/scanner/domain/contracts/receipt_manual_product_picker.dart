import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

/// Contract for launching external product search, AI estimation, or custom
/// product creation.
///
/// Decouples scanner UI from the app-wide ProductSearchHub and related
/// inventory models.
abstract interface class ReceiptManualProductPicker {
  /// Opens the product search for [line] of [receipt] and returns the picked
  /// [ProductCandidate], or null if dismissed.
  ///
  /// With [scans] it opens with the camera and an empty field, else with the
  /// name of the line in the field. The barcode of the product the line had
  /// before is never handed on (B15).
  Future<ProductCandidate?> pickProduct(
    BuildContext context, {
    required ScannedReceipt receipt,
    required ReceiptLineItem line,
    bool scans = false,
  });
}

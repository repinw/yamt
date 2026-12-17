import 'package:meta/meta.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

/// One unfinished receipt on the phone: its own copies of the photos or PDF,
/// the analysis result once there is one, and every change made in the review.
@immutable
class ReceiptDraft {
  /// Creates a [ReceiptDraft].
  const new({
    required this.id,
    required this.takenAt,
    required this.filePaths,
    this.receipt,
    this.savedLineIds = const <String>{},
    this.aliasLineIds = const <String>{},
    this.sharedProducts = const <String, String>{},
    this.unreadable = false,
  });

  /// Unique ID of the draft.
  final String id;

  /// When the receipt was taken.
  final DateTime takenAt;

  /// The draft's own copies of the photos or the PDF, in order.
  final List<String> filePaths;

  /// The analysis result with the review changes; null before the analysis.
  final ScannedReceipt? receipt;

  /// The lines of [receipt] whose Vorrat item a save already wrote.
  final Set<String> savedLineIds;

  /// The lines of [receipt] whose alias a save already wrote.
  final Set<String> aliasLineIds;

  /// The ID of the product that a save already shared for a line of
  /// [receipt], by line ID: the catalog product and the barcode record. A
  /// line whose product changed since has another ID here.
  final Map<String, String> sharedProducts;

  /// Whether the stored state of the draft cannot be read. [receipt] is null
  /// then.
  final bool unreadable;
}

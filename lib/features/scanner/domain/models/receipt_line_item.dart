import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_unit_aliases.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';

part 'receipt_line_item.freezed.dart';
part 'receipt_line_item.g.dart';

/// The review status of a receipt line item.
enum ReceiptItemStatus {
  /// 🟢 Green: The cook chose the product: pre-filled from the cook's own
  /// earlier choice, accepted from a suggestion, or picked.
  confirmed,

  /// 🟡 Yellow: The first candidate is shown as a suggestion. No product is
  /// selected until the cook accepts or replaces it.
  suggested,

  /// ⚪ White/Gray: No matching product found yet.
  unmatched,

  /// ❌ Ignored: Line item will be skipped during save
  /// (e.g. deposit, discount line).
  ignored,
}

/// A single position extracted from the scanned receipt.
@freezed
abstract class ReceiptLineItem with _$ReceiptLineItem {
  /// Creates an instance of [ReceiptLineItem].
  const factory({
    /// Unique ID of this line within the receipt.
    required String id,

    /// Original raw text on the receipt (e.g. "JA! VOLLM 3.8% 1L").
    required String rawName,

    /// Printed total price on receipt before discounts.
    required double totalPrice,

    /// Readable product name derived from [rawName] (e.g. "Vollmilch 3,8%").
    String? productName,

    /// Line discount (e.g. 0.50 coupon or promotion).
    @JsonKey(required: true, disallowNullValue: true)
    @Default(0.0)
    double discount,

    /// Purchased quantity (e.g. 1.0 pieces or 0.450 kg).
    @JsonKey(required: true, disallowNullValue: true)
    @Default(1.0)
    double quantity,

    /// Unit price if printed on receipt.
    double? unitPrice,

    /// Unit (e.g. "kg", "g", "l", "pcs").
    String? unit,

    /// Store product category if listed on receipt.
    String? rawCategory,

    /// Brand name or abbreviated brand marker extracted from the receipt.
    String? rawBrand,

    /// Package content printed or inferred for this product (e.g. 200g, 1L).
    String? packageWeight,

    /// Whether this is a deposit line item.
    @JsonKey(required: true, disallowNullValue: true)
    @Default(false)
    bool isDeposit,

    /// Whether this is a discount / voucher line item.
    @JsonKey(required: true, disallowNullValue: true)
    @Default(false)
    bool isDiscount,

    /// Current review status.
    @JsonKey(required: true, disallowNullValue: true)
    @Default(ReceiptItemStatus.unmatched)
    ReceiptItemStatus status,

    /// Currently matched product candidate.
    ProductCandidate? matchedProduct,

    /// Whether [matchedProduct] was pre-filled from the cook's own exact
    /// alias and the cook has not picked a product on this receipt since.
    @JsonKey(required: true, disallowNullValue: true)
    @Default(false)
    bool isPrefilled,

    /// All product candidates for this line item, in listed order.
    @JsonKey(required: true, disallowNullValue: true)
    @Default(<ProductCandidate>[])
    List<ProductCandidate> candidates,

    /// Whether this line has no candidate because a source of suggestions
    /// failed.
    ///
    /// Temporary compatibility, added in 3.12.0: drafts saved before 3.12.0
    /// lack the key. From 3.15.0 on the key is required like the others.
    @JsonKey(disallowNullValue: true)
    @Default(false)
    bool suggestionsUnavailable,
  }) = _ReceiptLineItem;

  const new _();

  /// Reads a line from the JSON that [toJson] wrote.
  factory fromJson(Map<String, dynamic> json) =>
      _$ReceiptLineItemFromJson(json);

  /// Actually paid price for this item.
  ///
  /// For regular items: `totalPrice - discount`.
  /// For voucher/discount lines: `-totalPrice.abs()`.
  double get effectivePrice {
    if (isDiscount) {
      return -totalPrice.abs();
    }
    return totalPrice - discount;
  }

  /// Savings amount for this line item.
  double get lineSavings {
    if (isDiscount) {
      return totalPrice.abs();
    }
    return discount;
  }

  /// The amount of a line sold by weight or volume, such as "0.754kg"; null
  /// for every other line.
  String? get soldWeight {
    final trimmed = unit?.trim();
    final conversion = resolveInventoryAmountUnitAlias(trimmed);
    return conversion == null || conversion.base == InventoryAmountUnit.piece
        ? null
        : '$quantity$trimmed';
  }

  /// The package size of this line with its matched product, and the weight
  /// of one piece. Only a plain food takes the weight of a line sold by
  /// weight and has a rule of its own for a line without a weight (GF17).
  ReceiptLineSize get productSize {
    final printed = packageWeight?.trim();
    final lineWeight = printed == null || printed.isEmpty ? null : printed;
    final product = matchedProduct;
    if (product == null) {
      return (
        packageSize: lineWeight,
        servingQuantity: null,
        servingQuantityUnit: null,
      );
    }
    final sold = product.genericFood == null ? null : soldWeight;
    return product.sizeFor(sold ?? lineWeight);
  }

  /// Display name in the UI: matched product, readable name, or raw text.
  String get displayName => matchedProduct?.name ?? productName ?? rawName;

  /// Whether the cook still has to choose the product of this line.
  bool get isOpen =>
      status == ReceiptItemStatus.unmatched ||
      status == ReceiptItemStatus.suggested;

  /// Query for a manual product search: readable name or raw text.
  String get searchQuery => productName ?? rawName;

  /// Whether this item should be persisted into inventory.
  bool get shouldPersist =>
      status == ReceiptItemStatus.confirmed &&
      matchedProduct != null &&
      !isDeposit &&
      !isDiscount;

  /// Associates a concrete product with this receipt line item.
  ReceiptLineItem withSelectedProduct(ProductCandidate product) {
    return copyWith(
      matchedProduct: product,
      status: ReceiptItemStatus.confirmed,
      isPrefilled: false,
    );
  }

  /// Gives this line the [found] candidates. Only the cook's own earlier
  /// choice fills the line; any other first candidate is only a suggestion.
  ReceiptLineItem withCandidates(List<ProductCandidate> found) {
    if (found.isEmpty) return this;
    final best = found.first;
    final isOwnChoice = best.source == CandidateSource.aliasExact;
    return copyWith(
      matchedProduct: isOwnChoice ? best : null,
      isPrefilled: isOwnChoice,
      candidates: found,
      status: isOwnChoice
          ? ReceiptItemStatus.confirmed
          : ReceiptItemStatus.suggested,
    );
  }

  /// The first candidate while this line only suggests it.
  ProductCandidate? get suggestion =>
      status == ReceiptItemStatus.suggested ? candidates.firstOrNull : null;

  /// Clears the product association. A line with candidates goes back to
  /// suggesting the first one, any other line is unmatched.
  ReceiptLineItem clearProduct() {
    return copyWith(
      matchedProduct: null,
      isPrefilled: false,
      status: candidates.isEmpty
          ? ReceiptItemStatus.unmatched
          : ReceiptItemStatus.suggested,
    );
  }
}

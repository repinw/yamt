import 'dart:async';
import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/off_product_candidate_source.dart';
import 'package:yamt/features/inventory/data/off_selection_feedback_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_state.dart';

part 'receipt_review_controller.g.dart';

/// Controller managing the receipt review flow and modifications.
@riverpod
class ReceiptReviewController extends _$ReceiptReviewController {
  @override
  ReceiptReviewState build(ScannedReceipt initialReceipt) {
    return ReceiptReviewState(receipt: initialReceipt);
  }

  /// Updates store name (e.g. if OCR misidentified store header).
  void updateStoreName(String newStoreName) {
    _setReceipt(state.receipt.copyWith(storeName: newStoreName));
  }

  /// Updates receipt date and time.
  void updateDateTime(DateTime newDate) {
    _setReceipt(state.receipt.copyWith(dateTime: newDate));
  }

  /// Replaces an existing receipt line item completely
  /// (e.g. from item edit sheet).
  void updateItem(ReceiptLineItem updatedItem) {
    _setReceipt(state.receipt.updateItem(updatedItem));
  }

  /// Updates the quantity of a line item.
  void updateQuantity(String itemId, double newQuantity) {
    final item = _findItem(itemId);
    if (item == null) return;

    final updatedItem = item.copyWith(quantity: newQuantity);
    updateItem(updatedItem);
  }

  /// Updates the price of a line item.
  void updatePrice(String itemId, double newPrice) {
    final item = _findItem(itemId);
    if (item == null) return;

    final updatedItem = item.copyWith(totalPrice: newPrice);
    updateItem(updatedItem);
  }

  /// Assigns a specific product candidate to an item.
  void selectCandidate(String itemId, ProductCandidate candidate) {
    final item = _findItem(itemId);
    if (item == null) return;

    final updatedItem = item.withSelectedProduct(candidate);
    updateItem(updatedItem);
  }

  /// Clears the product mapping and resets item status to unmatched.
  void clearProduct(String itemId) {
    final item = _findItem(itemId);
    if (item == null) return;

    final updatedItem = item.clearProduct();
    updateItem(updatedItem);
  }

  /// Toggles whether an item is ignored.
  void toggleIgnore(String itemId) {
    final item = _findItem(itemId);
    if (item == null) return;

    final newStatus = item.status == ReceiptItemStatus.ignored
        ? (item.matchedProduct != null
              ? ReceiptItemStatus.confirmed
              : (item.candidates.isNotEmpty
                    ? ReceiptItemStatus.suggested
                    : ReceiptItemStatus.unmatched))
        : ReceiptItemStatus.ignored;

    final updatedItem = item.copyWith(status: newStatus);
    updateItem(updatedItem);
  }

  /// Removes an item completely from the receipt.
  void removeItem(String itemId) {
    _setReceipt(state.receipt.removeItem(itemId));
  }

  /// Adds a manually created item to the receipt.
  void addItem(ReceiptLineItem item) {
    _setReceipt(state.receipt.addItem(item));
  }

  /// Saves the entire receipt with all confirmed items to inventory.
  Future<bool> saveReceipt() async {
    if (!state.receipt.isReadyToSave) {
      state = state.copyWith(openItemsBlockSave: true);
      return false;
    }

    state = state.copyWith(isSaving: true, saveFailed: false);

    // The save ends the draft even when the cook leaves the page meanwhile,
    // so everything it needs is read before the first await.
    final gateway = ref.read(receiptStorageGatewayProvider);
    final drafts = ref.read(receiptDraftRepositoryProvider);
    final feedbackRepository = ref.read(offSelectionFeedbackRepositoryProvider);
    final receipt = state.receipt;
    final savable = receipt.savableItems;
    final feedback = _selectionFeedback(receipt.storeName, savable);
    final link = ref.keepAlive();
    try {
      await gateway.saveReceipt(receipt: receipt, items: savable);
      final draftId = receipt.draftId;
      if (draftId != null) await drafts.finish(draftId);
      unawaited(feedbackRepository.report(feedback));

      if (!ref.mounted) return true;
      state = state.copyWith(isSaving: false, saveSuccess: true);
      return true;
    } on Object catch (error, stackTrace) {
      developer.log(
        'Receipt save failed',
        name: 'ReceiptReviewController',
        error: error,
        stackTrace: stackTrace,
      );
      if (!ref.mounted) return false;
      state = state.copyWith(isSaving: false, saveFailed: true);
      return false;
    } finally {
      link.close();
    }
  }

  /// Shows [receipt] and keeps it in its draft, so a closed app loses no
  /// change.
  void _setReceipt(ScannedReceipt receipt) {
    state = state.copyWith(receipt: receipt);
    final draftId = receipt.draftId;
    if (draftId != null) unawaited(_keepDraft(draftId, receipt));
  }

  Future<void> _keepDraft(String draftId, ScannedReceipt receipt) async {
    try {
      await ref
          .read(receiptDraftRepositoryProvider)
          .saveReview(draftId, receipt);
    } on Object catch (error, stackTrace) {
      developer.log(
        'Receipt draft could not keep a change',
        name: 'ReceiptReviewController',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Clears the notice that open lines block the save.
  void clearError() {
    state = state.copyWith(openItemsBlockSave: false);
  }

  /// The products picked for [items], as the search saw each line.
  List<OffSelectionFeedback> _selectionFeedback(
    String? storeName,
    List<ReceiptLineItem> items,
  ) {
    final feedback = <OffSelectionFeedback>[];
    for (final item in items) {
      // Nothing of a plain food reaches other users, also not with a barcode
      // that the cook typed for it (inventory GF6).
      if (item.matchedProduct?.source == CandidateSource.plainFood) continue;
      final code = item.matchedProduct?.barcode?.trim() ?? '';
      final line = item.rawName.trim();
      if (!_isBarcode(code) || line.isEmpty) continue;
      final rank = item.candidates.indexWhere(
        (candidate) => candidate.barcode?.trim() == code,
      );
      feedback.add(
        OffSelectionFeedback(
          receiptLine: line,
          code: code,
          store: offSearchStoreFor(storeName: storeName, brand: item.rawBrand),
          brand: item.rawBrand?.trim(),
          weight: item.packageWeight?.trim(),
          rank: rank < 0 ? null : rank,
        ),
      );
    }
    return feedback;
  }

  static bool _isBarcode(String code) =>
      code.isNotEmpty && RegExp(r'^\d+$').hasMatch(code);

  ReceiptLineItem? _findItem(String itemId) {
    return state.receipt.items
        .where((element) => element.id == itemId)
        .firstOrNull;
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_controller.dart';
import 'package:yamt/features/scanner/presentation/widgets/product_candidate_thumbnail.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_add_item_dialog.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_item_edit_sheet.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_review_bottom_bar.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_review_header.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_review_item_card.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_save_error_banner.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_store_name_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Screen for reviewing and editing scanned receipt items before
/// inventory import.
class ReceiptReviewPage extends ConsumerStatefulWidget {
  /// Creates a [ReceiptReviewPage].
  const new({required this.initialReceipt, super.key});

  /// The initially parsed receipt.
  final ScannedReceipt initialReceipt;

  @override
  ConsumerState<ReceiptReviewPage> createState() => _ReceiptReviewPageState();
}

class _ReceiptReviewPageState extends ConsumerState<ReceiptReviewPage> {
  ReceiptReviewController get _notifier =>
      ref.read(receiptReviewControllerProvider(widget.initialReceipt).notifier);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(
      receiptReviewControllerProvider(widget.initialReceipt),
    );

    ref.listen(receiptReviewControllerProvider(widget.initialReceipt), (
      prev,
      next,
    ) {
      if (next.saveSuccess) {
        Navigator.of(context).pop(true);
      }
      if (next.openItemsBlockSave && !(prev?.openItemsBlockSave ?? false)) {
        ScaffoldMessenger.of(context).showAppSnackBar(
          AppLocalizations.of(context)!.receiptReviewResolveOpenItems,
          tone: AppSnackBarTone.error,
        );
        _notifier.clearError();
      }
    });

    final receipt = state.receipt;
    final l10n = AppLocalizations.of(context);
    final pictureWidth = ProductCandidateThumbnail.widthFor(context, [
      for (final item in receipt.items) ...[
        ?item.matchedProduct,
        ?item.suggestion,
      ],
    ]);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.receiptReviewTitle ?? 'Beleg prüfen'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: [
                ReceiptReviewHeader(
                  receipt: receipt,
                  onEditStore: () => _editStoreName(receipt.storeName),
                  onEditDate: () => _editDate(receipt.dateTime),
                ),
                const SizedBox(height: AppSpacing.xs),
                ...receipt.items.map((item) {
                  final suggestion = item.suggestion;
                  return ReceiptReviewItemCard(
                    key: Key('receipt_review_item_${item.id}'),
                    item: item,
                    currencyCode: receipt.currency,
                    pictureWidth: pictureWidth,
                    onTap: () => _openItemDetails(item),
                    onConfirmSuggestion: suggestion == null
                        ? null
                        : () => _notifier.selectCandidate(item.id, suggestion),
                    onToggleIgnore: () => _notifier.toggleIgnore(item.id),
                    onScan: item.isOpen
                        ? () => unawaited(_pickProduct(item, scans: true))
                        : null,
                  );
                }),
                const SizedBox(height: AppSpacing.xs),
                Center(
                  child: TextButton.icon(
                    key: const Key('add_item_button'),
                    icon: const Icon(Icons.add),
                    label: Text(
                      l10n?.receiptReviewAddItem ?? 'Position hinzufügen',
                    ),
                    onPressed: _addNewItem,
                  ),
                ),
              ],
            ),
          ),
          if (state.saveFailed)
            ReceiptSaveErrorBanner(
              onRetry: () => unawaited(_notifier.saveReceipt()),
            ),
          AppSnackBarFloor(
            child: ReceiptReviewBottomBar(
              receipt: receipt,
              isSaving: state.isSaving,
              onSave: () => unawaited(_notifier.saveReceipt()),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openItemDetails(ReceiptLineItem item) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (bottomSheetContext) => ReceiptItemEditSheet(
        item: item,
        onUpdateQuantity: (q) {
          _notifier.updateQuantity(item.id, q);
          Navigator.of(bottomSheetContext).pop();
        },
        onUpdatePrice: (p) {
          _notifier.updatePrice(item.id, p);
          Navigator.of(bottomSheetContext).pop();
        },
        onSelectCandidate: (c) {
          _notifier.selectCandidate(item.id, c);
          Navigator.of(bottomSheetContext).pop();
        },
        onClearProduct: () {
          _notifier.clearProduct(item.id);
          Navigator.of(bottomSheetContext).pop();
        },
        onToggleIgnore: () {
          _notifier.toggleIgnore(item.id);
          Navigator.of(bottomSheetContext).pop();
        },
        onRemove: () {
          _notifier.removeItem(item.id);
          Navigator.of(bottomSheetContext).pop();
        },
        onScanBarcode: () {
          Navigator.of(bottomSheetContext).pop();
          unawaited(_pickProduct(item, scans: true));
        },
        onSearchProduct: () {
          Navigator.of(bottomSheetContext).pop();
          unawaited(_pickProduct(item));
        },
      ),
    );
  }

  // The camera and the search are one page, the product search (B18).
  Future<void> _pickProduct(ReceiptLineItem item, {bool scans = false}) async {
    final candidate = await ref
        .read(receiptManualProductPickerProvider)
        .pickProduct(
          context,
          receipt: ref
              .read(receiptReviewControllerProvider(widget.initialReceipt))
              .receipt,
          line: item,
          scans: scans,
        );
    if (!mounted || candidate == null) return;
    _notifier.selectCandidate(item.id, candidate);
  }

  Future<void> _addNewItem() async {
    final newItem = await ReceiptAddItemDialog.show(context);
    if (mounted && newItem != null) _notifier.addItem(newItem);
  }

  Future<void> _editStoreName(String? currentName) async {
    final newName = await ReceiptStoreNameDialog.show(context, currentName);
    if (mounted && newName != null && newName.isNotEmpty) {
      _notifier.updateStoreName(newName);
    }
  }

  Future<void> _editDate(DateTime? currentDate) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate ?? now,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 1)),
    );
    if (mounted && pickedDate != null) _notifier.updateDateTime(pickedDate);
  }
}

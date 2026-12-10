import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_analysis_controller.dart';

part 'receipt_draft_controller.g.dart';

/// Actions on the unfinished receipts.
@riverpod
class ReceiptDraftController extends _$ReceiptDraftController {
  @override
  FutureOr<void> build() {}

  /// Deletes [draft] and its files. With [removeSavedItems] it first removes
  /// the Vorrat items that an earlier, partial save wrote for it.
  ///
  /// Returns whether the draft is gone. A failure keeps the draft.
  Future<bool> discard(
    ReceiptDraft draft, {
    required bool removeSavedItems,
  }) async {
    final drafts = ref.read(receiptDraftRepositoryProvider);
    final gateway = ref.read(receiptStorageGatewayProvider);
    final analyses = ref.read(receiptAnalysisControllerProvider.notifier);
    final link = ref.keepAlive();
    try {
      state = const AsyncLoading();
      final result = await AsyncValue.guard(() async {
        if (removeSavedItems) {
          await gateway.removeSavedLines(
            draftId: draft.id,
            lineIds: draft.savedLineIds,
          );
        }
        await drafts.discard(draft.id);
        // The analysis of a discarded draft is dropped, and so is its bar.
        analyses.forget(draft.id);
      });
      if (result.hasError) {
        developer.log(
          'Receipt draft could not be discarded',
          name: 'ReceiptDraftController',
          error: result.error,
          stackTrace: result.stackTrace,
        );
      }
      if (ref.mounted) state = result;
      return !result.hasError;
    } finally {
      link.close();
    }
  }
}

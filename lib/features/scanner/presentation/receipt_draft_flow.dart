import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_analysis_controller.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_draft_controller.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the cook does with an unfinished receipt.
enum ReceiptDraftAction {
  /// Open the review step where the cook left it.
  resume,

  /// Analyze the kept photos or PDF again.
  reanalyze,

  /// Delete the draft and its files, after asking.
  discard,
}

/// The cook's answer to the question that "Verwerfen" asks.
enum _DiscardAnswer { keepSavedItems, removeSavedItems, discard }

/// The UI flows of the unfinished receipts: continue, analyze again, discard.
abstract final class ReceiptDraftFlow {
  /// Does [action] with [draft].
  static Future<void> run(
    BuildContext context,
    WidgetRef ref,
    ReceiptDraftAction action,
    ReceiptDraft draft,
  ) => switch (action) {
    ReceiptDraftAction.resume => _resume(context, ref, draft),
    ReceiptDraftAction.reanalyze =>
      ref
          .read(receiptScanFlowCoordinatorProvider)
          .reanalyzeDraft(context, draft.id),
    ReceiptDraftAction.discard => _discard(context, ref, draft),
  };

  static Future<void> _resume(
    BuildContext context,
    WidgetRef ref,
    ReceiptDraft draft,
  ) async {
    ref.read(receiptAnalysisControllerProvider.notifier).forget(draft.id);
    await context.push<bool>(
      AppRoutes.homeInventoryReceiptReview,
      extra: draft.receipt,
    );
  }

  static Future<void> _discard(
    BuildContext context,
    WidgetRef ref,
    ReceiptDraft draft,
  ) async {
    final answer = await showDialog<_DiscardAnswer>(
      context: context,
      builder: (_) => _DiscardDialog(savedCount: draft.savedLineIds.length),
    );
    if (answer == null || !context.mounted) return;
    final discarded = await ref
        .read(receiptDraftControllerProvider.notifier)
        .discard(
          draft,
          removeSavedItems: answer == _DiscardAnswer.removeSavedItems,
        );
    if (discarded || !context.mounted) return;
    ScaffoldMessenger.of(context).showAppSnackBar(
      AppLocalizations.of(context)!.receiptDraftDiscardFailed,
      tone: AppSnackBarTone.error,
    );
  }
}

/// Asks before a draft is deleted, and what happens to the items that a
/// partial save already wrote to the Vorrat.
class _DiscardDialog extends StatelessWidget {
  const new({required this.savedCount});

  final int savedCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void answer(_DiscardAnswer value) => Navigator.of(context).pop(value);
    return AlertDialog(
      title: Text(l10n.receiptDraftDiscardTitle),
      content: Text(
        savedCount == 0
            ? l10n.receiptDraftDiscardMessage
            : l10n.receiptDraftDiscardSavedMessage(savedCount),
      ),
      actions: [
        TextButton(
          key: const Key('receipt_draft_discard_cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.inventoryReceiptReviewCancelAction),
        ),
        if (savedCount == 0)
          TextButton(
            key: const Key('receipt_draft_discard_confirm'),
            onPressed: () => answer(_DiscardAnswer.discard),
            child: Text(l10n.receiptDraftDiscard),
          )
        else ...[
          TextButton(
            key: const Key('receipt_draft_remove_saved_items'),
            onPressed: () => answer(_DiscardAnswer.removeSavedItems),
            child: Text(l10n.receiptDraftRemoveSaved),
          ),
          TextButton(
            key: const Key('receipt_draft_keep_saved_items'),
            onPressed: () => answer(_DiscardAnswer.keepSavedItems),
            child: Text(l10n.receiptDraftKeepSaved),
          ),
        ],
      ],
    );
  }
}

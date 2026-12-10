import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/presentation/receipt_draft_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One unfinished receipt with what the cook can do with it: continue it, or
/// analyze it again when there is no analysis to continue, and discard it.
class ReceiptDraftRow extends StatelessWidget {
  /// Creates a [ReceiptDraftRow].
  const new({required this.draft, required this.onAction, super.key});

  /// The unfinished receipt.
  final ReceiptDraft draft;

  /// Called with what the cook chose.
  final ValueChanged<ReceiptDraftAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final receipt = draft.receipt;
    final text = draft.unreadable
        ? l10n.receiptDraftUnreadable(draft.takenAt, draft.takenAt)
        : receipt == null
        ? l10n.receiptDraftNotAnalyzed(draft.takenAt, draft.takenAt)
        : l10n.receiptDraftUnfinished(
            receipt.storeName ?? l10n.receiptReviewUnknownStore,
            receipt.dateTime ?? draft.takenAt,
          );
    return Column(
      key: Key('receipt_draft_row_${draft.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            if (receipt == null)
              TextButton(
                key: Key('receipt_draft_reanalyze_${draft.id}'),
                onPressed: () => onAction(ReceiptDraftAction.reanalyze),
                child: Text(l10n.receiptDraftReanalyze),
              )
            else
              TextButton(
                key: Key('receipt_draft_resume_${draft.id}'),
                onPressed: () => onAction(ReceiptDraftAction.resume),
                child: Text(l10n.receiptDraftResume),
              ),
            TextButton(
              key: Key('receipt_draft_discard_${draft.id}'),
              onPressed: () => onAction(ReceiptDraftAction.discard),
              child: Text(l10n.receiptDraftDiscard),
            ),
          ],
        ),
      ],
    );
  }
}

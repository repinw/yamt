import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/presentation/receipt_draft_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One unfinished receipt with what the cook can do with it: continue it, or
/// analyze it again when there is no analysis to continue, and discard it.
/// While its analysis runs, or when it cannot be read after a partial save,
/// the cook can only discard it.
class ReceiptDraftRow extends StatelessWidget {
  /// Creates a [ReceiptDraftRow].
  const new({
    required this.draft,
    required this.analyzing,
    required this.onAction,
    super.key,
  });

  /// Key of the loading circle of a receipt that is being analysed.
  static const loadingKey = Key('receipt_draft_loading');

  /// The unfinished receipt.
  final ReceiptDraft draft;

  /// Whether the analysis of the receipt runs now.
  final bool analyzing;

  /// Called with what the cook chose.
  final ValueChanged<ReceiptDraftAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final receipt = draft.receipt;
    final text = analyzing
        ? l10n.receiptDraftAnalyzing(draft.takenAt, draft.takenAt)
        : draft.unreadable
        ? l10n.receiptDraftUnreadable(draft.takenAt, draft.takenAt)
        : receipt == null
        ? l10n.receiptDraftNotAnalyzed(draft.takenAt, draft.takenAt)
        : l10n.receiptDraftUnfinished(
            receipt.storeName ?? l10n.receiptReviewUnknownStore,
            receipt.dateTime ?? draft.takenAt,
          );
    // Analysing again would write the saved lines twice, and an unreadable
    // draft cannot continue: only discarding is left.
    final onlyDiscard =
        analyzing || (draft.unreadable && draft.savedLineIds.isNotEmpty);
    return Column(
      key: Key('receipt_draft_row_${draft.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Row(
            children: [
              if (analyzing) ...[
                const SizedBox.square(
                  dimension: AppSizes.smallProgressIndicator,
                  child: CircularProgressIndicator(
                    key: loadingKey,
                    strokeWidth: AppSizes.progressStrokeWidth,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            if (onlyDiscard)
              const SizedBox.shrink()
            else if (receipt == null)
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

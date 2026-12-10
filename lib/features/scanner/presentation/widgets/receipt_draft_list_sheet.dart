import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_analysis_controller.dart';
import 'package:yamt/features/scanner/presentation/receipt_draft_flow.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_draft_row.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_drafts_load_failed.dart';

/// What the cook chose in the list of unfinished receipts.
typedef ReceiptDraftChoice = ({ReceiptDraftAction action, ReceiptDraft draft});

/// The list of all unfinished receipts. Closes with the choice.
class ReceiptDraftListSheet extends ConsumerWidget {
  /// Creates a [ReceiptDraftListSheet].
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(
      receiptAnalysisControllerProvider.select((state) => state.running),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...ref
                .watch(receiptDraftsProvider)
                .when(
                  data: (drafts) => [
                    for (final draft in drafts)
                      ReceiptDraftRow(
                        draft: draft,
                        analyzing: running.contains(draft.id),
                        onAction: (action) => Navigator.of(context)
                            .pop<ReceiptDraftChoice>((
                              action: action,
                              draft: draft,
                            )),
                      ),
                  ],
                  loading: () => const <Widget>[],
                  error: (error, stackTrace) => const [
                    ReceiptDraftsLoadFailed(),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}

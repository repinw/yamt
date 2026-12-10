import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_analysis_controller.dart';
import 'package:yamt/features/scanner/presentation/receipt_draft_flow.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_draft_list_sheet.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_draft_row.dart';
import 'package:yamt/features/scanner/presentation/widgets/receipt_drafts_load_failed.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Offers to continue or discard the unfinished receipts of the signed-in
/// account: one hint for a single receipt, one line that opens a list for
/// several.
class ReceiptDraftResumeHint extends ConsumerWidget {
  /// Creates a [ReceiptDraftResumeHint].
  const new({super.key});

  /// Key of the loading circle in the line „N Belege noch nicht fertig“.
  static const loadingKey = Key('receipt_draft_count_loading');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(
      receiptAnalysisControllerProvider.select((state) => state.running),
    );
    return ref
        .watch(receiptDraftsProvider)
        .when(
          data: (drafts) {
            if (drafts.isEmpty) return const SizedBox.shrink();
            return _HintCard(
              key: drafts.length == 1 ? const Key('receipt_draft_hint') : null,
              child: drafts.length == 1
                  ? ReceiptDraftRow(
                      draft: drafts.single,
                      analyzing: running.contains(drafts.single.id),
                      onAction: (action) => unawaited(
                        ReceiptDraftFlow.run(
                          context,
                          ref,
                          action,
                          drafts.single,
                        ),
                      ),
                    )
                  : _CountLine(
                      count: drafts.length,
                      loading: drafts.any(
                        (draft) => running.contains(draft.id),
                      ),
                      onTap: () => unawaited(_openList(context, ref)),
                    ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (error, stackTrace) => const _HintCard(
            key: Key('receipt_draft_load_failed'),
            child: ReceiptDraftsLoadFailed(),
          ),
        );
  }

  Future<void> _openList(BuildContext context, WidgetRef ref) async {
    final choice = await showModalBottomSheet<ReceiptDraftChoice>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const ReceiptDraftListSheet(),
    );
    if (choice == null || !context.mounted) return;
    await ReceiptDraftFlow.run(context, ref, choice.action, choice.draft);
  }
}

class _HintCard extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: child,
      ),
    );
  }
}

class _CountLine extends StatelessWidget {
  const new({required this.count, required this.loading, required this.onTap});

  final int count;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppInkWell(
      key: const Key('receipt_draft_count_line'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Row(
          children: [
            if (loading) ...[
              const SizedBox.square(
                dimension: AppSizes.smallProgressIndicator,
                child: CircularProgressIndicator(
                  key: ReceiptDraftResumeHint.loadingKey,
                  strokeWidth: AppSizes.progressStrokeWidth,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.receiptDraftCount(count),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

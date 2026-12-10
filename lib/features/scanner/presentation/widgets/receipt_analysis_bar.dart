import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_analysis_controller.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Shows a bar at the bottom of the app when the analysis of a receipt
/// ended, wherever the cook is. One bar at a time, in the order the analyses
/// ended; it stays until the cook answers it or acts on its draft in the
/// Vorrat. Wraps the app below its `ScaffoldMessenger`, outside the
/// navigator, so the bar stays tappable over dialogs and sheets.
class ReceiptAnalysisBar extends ConsumerWidget {
  /// Creates the bar around [child].
  const new({required this.child, super.key});

  /// Key of the bar.
  static const barKey = Key('receipt_analysis_bar');

  /// Key of "Beleg öffnen", or of "Erneut analysieren" after a failure.
  static const primaryActionKey = Key('receipt_analysis_bar_primary');

  /// Key of "Später".
  static const laterKey = Key('receipt_analysis_bar_later');

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ended = ref.watch(
      receiptAnalysisControllerProvider.select((state) => state.ended),
    );
    final mediaQuery = MediaQuery.of(context);

    // Both states keep the app in the same place of the tree, so it keeps
    // its state when the bar comes and goes. The bar is painted after the
    // app: the modal barrier of a route hides from screen readers everything
    // painted before it.
    return Column(
      children: [
        Expanded(
          child: MediaQuery(
            // The bar lies at the bottom, so the app ends above it.
            data: ended.isEmpty
                ? mediaQuery
                : mediaQuery
                      .removePadding(removeBottom: true)
                      .removeViewPadding(removeBottom: true)
                      .removeViewInsets(removeBottom: true),
            child: child,
          ),
        ),
        if (ended.isEmpty)
          const SizedBox.shrink()
        else
          Padding(
            // Above the keyboard, which the app no longer reaches.
            padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
            child: _Bar(end: ended.first),
          ),
      ],
    );
  }
}

class _Bar extends ConsumerWidget {
  const new({required this.end});

  final ReceiptAnalysisEnd end;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final failed = end.receipt == null;
    final background = failed
        ? colors.errorContainer
        : colors.surfaceContainerHigh;
    final foreground = failed ? colors.onErrorContainer : colors.onSurface;
    return Material(
      key: ReceiptAnalysisBar.barKey,
      color: background,
      child: SafeArea(
        top: false,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xs,
            ),
            // Text left, actions right; with big text the actions go below it.
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  failed
                      ? l10n.receiptAnalysisFailed
                      : l10n.receiptAnalysisDone,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: foreground),
                ),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      key: ReceiptAnalysisBar.primaryActionKey,
                      onPressed: () =>
                          failed ? _reanalyze(context, ref) : _open(ref),
                      child: Text(
                        failed
                            ? l10n.receiptDraftReanalyze
                            : l10n.receiptAnalysisOpen,
                      ),
                    ),
                    TextButton(
                      key: ReceiptAnalysisBar.laterKey,
                      onPressed: () => ref
                          .read(receiptAnalysisControllerProvider.notifier)
                          .forget(end.draftId),
                      child: Text(l10n.receiptAnalysisLater),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Opens the review step on top of what is open; going back returns there.
  void _open(WidgetRef ref) {
    ref.read(receiptAnalysisControllerProvider.notifier).forget(end.draftId);
    unawaited(
      ref
          .read(appRouterProvider)
          .push<bool>(AppRoutes.homeInventoryReceiptReview, extra: end.receipt),
    );
  }

  void _reanalyze(BuildContext context, WidgetRef ref) {
    unawaited(
      ref
          .read(receiptScanFlowCoordinatorProvider)
          .reanalyzeDraft(context, end.draftId),
    );
  }
}

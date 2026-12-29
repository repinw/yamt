import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/diary_dashboard_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The bar of the dashboard's edit mode: "Zurücksetzen" and "Fertig". It
/// takes the place of the home bar at the bottom of the page, on the same
/// ground, and the back key ends edit mode like "Fertig".
class DiaryDashboardEditBar extends ConsumerWidget {
  /// Creates the bar with [bottomMargin] below it.
  const new({required this.bottomMargin, super.key});

  /// Gap between the bar and the system navigation below it; the system
  /// navigation's own height comes on top.
  final double bottomMargin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final colors = FoodLabelColors.of(context);
    void finish() =>
        ref.read(diaryDashboardEditControllerProvider.notifier).finish();
    final card = DecoratedBox(
      key: DiaryTileEditKeys.editBar,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.rule, width: AppFoodLabel.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        // Each button gets half the width at most, and its label shrinks
        // as a whole at large text instead of overflowing.
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: AppSpacing.xs,
          children: [
            Flexible(
              child: TextButton(
                key: DiaryDashboardKeys.reset,
                onPressed: () => unawaited(_reset(context, ref)),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l10n.diaryDashboardReset),
                ),
              ),
            ),
            Flexible(
              child: FilledButton(
                key: DiaryDashboardKeys.done,
                // Ink, because the accent marks only one thing per screen.
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.onSurface,
                  foregroundColor: colorScheme.surface,
                ),
                onPressed: finish,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l10n.diaryDashboardDone),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) => finish(),
      child: AppSnackBarFloor(
        gap: AppSpacing.xs,
        child: HomeBarBackdrop(
          key: DiaryDashboardKeys.editBar,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                bottomMargin,
              ),
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}

/// Resets the layout to the standard. An own layout asks first; the standard
/// has nothing to lose.
Future<void> _reset(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final isOwn =
      ref.read(diaryDashboardLayoutControllerProvider) !=
      DiaryDashboardLayout.initial(diaryDashboardTileSpecs);
  if (isOwn) {
    final confirmed = await askConfirmation(
      context,
      title: l10n.diaryDashboardResetQuestion,
      deed: l10n.diaryDashboardReset,
      consequence: l10n.diaryDashboardResetConsequence,
    );
    if (!confirmed || !context.mounted) return;
  }
  await changeDiaryDashboardFlow(context, ref, (layout) => layout.reset());
}

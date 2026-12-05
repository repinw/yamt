import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/app_spring_curve.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_after_plan_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_details_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_press_scale.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The last row of the budget card: "Nach Plan" at its start when the day has
/// open plans, and "Details" with an arrow at its end.
class DiaryBudgetLastRow extends ConsumerWidget {
  /// Creates the row.
  const new({required this.showAfterPlan, super.key});

  /// Whether the day has open plans, so "Nach Plan" can count them.
  final bool showAfterPlan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final detailsOpen = ref.watch(diaryBalanceDetailsControllerProvider);
    final afterPlanOn = ref.watch(diaryAfterPlanControllerProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Row(
      key: DiaryBudgetCardKeys.lastRow,
      children: [
        if (showAfterPlan)
          _RowButton(
            key: DiaryBudgetCardKeys.afterPlanChip,
            label: l10n.diaryBalanceAfterPlanChip,
            selected: afterPlanOn,
            color: afterPlanOn ? colors.plan : colors.muted,
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
            onTap: () =>
                ref.read(diaryAfterPlanControllerProvider.notifier).toggle(),
            leading: Icon(
              Icons.event_available_rounded,
              size: AppBudgetCard.lastRowPlanIcon,
              color: afterPlanOn ? colors.plan : colors.muted,
            ),
          ),
        const Spacer(),
        _RowButton(
          key: DiaryBudgetCardKeys.detailsChip,
          label: l10n.diaryBudgetDetailsButtonLabel,
          selected: detailsOpen,
          color: detailsOpen ? colors.ink : colors.muted,
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
          onTap: () =>
              ref.read(diaryBalanceDetailsControllerProvider.notifier).toggle(),
          trailing: AnimatedRotation(
            turns: detailsOpen ? 0.5 : 0,
            duration: reduceMotion ? Duration.zero : AppDurations.spring,
            curve: const AppSpringCurve(),
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              key: DiaryBudgetCardKeys.detailsArrow,
              size: AppBudgetCard.lastRowText,
              color: detailsOpen ? colors.ink : colors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// A plain text button of the last row with a [leading] icon or a [trailing]
/// arrow; [padding] widens its tap area to the side of the other button.
class _RowButton extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.color,
    required this.padding,
    required this.onTap,
    this.leading,
    this.trailing,
    super.key,
  });

  final String label;
  final bool selected;
  final Color color;
  final EdgeInsetsDirectional padding;
  final VoidCallback onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: DiaryBudgetPressScale(
        child: AppInkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Padding(
              padding: padding,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xxs,
                children: [
                  ?leading,
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontFamily: AppFonts.geist,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

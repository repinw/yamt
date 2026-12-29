import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_after_plan_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_press_scale.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Puts the button "Nach Plan" above [child], the kcal block of the card.
///
/// Only the button's words take room. The rest of its 48 high tap area lies
/// over the top of the big number, which takes no tap itself.
class DiaryBudgetBelowAfterPlan extends StatelessWidget {
  /// Creates the button above [child].
  const new({required this.child, super.key});

  /// The kcal block.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final words = measureTextHeight(
      context,
      AppLocalizations.of(context)!.diaryBalanceAfterPlanChip,
      _style(context),
    );
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(top: words + AppBudgetCard.afterPlanGap),
          child: child,
        ),
        const PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: _AfterPlanButton(),
          ),
        ),
      ],
    );
  }
}

TextStyle? _style(BuildContext context) =>
    Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontFamily: AppFonts.geist);

/// Counts the day's open plans in the card's numbers, or leaves them out.
class _AfterPlanButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = AppLocalizations.of(context)!.diaryBalanceAfterPlanChip;
    final colors = FoodLabelColors.of(context);
    final on = ref.watch(diaryAfterPlanControllerProvider);
    final color = on ? colors.plan : colors.muted;
    void toggle() =>
        ref.read(diaryAfterPlanControllerProvider.notifier).toggle();

    return Semantics(
      key: DiaryBudgetCardKeys.afterPlanChip,
      button: true,
      toggled: on,
      label: label,
      onTap: toggle,
      excludeSemantics: true,
      child: DiaryBudgetPressScale(
        child: AppInkWell(
          onTap: toggle,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              widthFactor: 1,
              // Very large text shrinks to the column.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xxs,
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      size: AppBudgetCard.afterPlanIcon,
                      color: color,
                    ),
                    Text(label, style: _style(context)?.copyWith(color: color)),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

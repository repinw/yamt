import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/app_spring_curve.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_details_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_press_scale.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The round arrow on the lower edge of the budget card that opens and closes
/// the details. Its tap area ends at the card's edge, so the part of the
/// button that reaches past the edge takes no tap.
class DiaryBudgetDetailsButton extends ConsumerWidget {
  /// Creates the button.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = FoodLabelColors.of(context);
    final open = ref.watch(diaryBalanceDetailsControllerProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    void toggle() =>
        ref.read(diaryBalanceDetailsControllerProvider.notifier).toggle();

    return Semantics(
      key: DiaryBudgetCardKeys.detailsChip,
      button: true,
      toggled: open,
      label: AppLocalizations.of(context)!.diaryBudgetDetailsButtonLabel,
      onTap: toggle,
      excludeSemantics: true,
      child: DiaryBudgetPressScale(
        child: AppInkWell(
          onTap: toggle,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: AppSizes.minTapTarget,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  bottom: -AppBudgetCard.detailsButtonOverhang,
                  child: DecoratedBox(
                    key: DiaryBudgetCardKeys.detailsCircle,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.track,
                      border: Border.all(
                        color: colors.paper,
                        width: AppBudgetCard.detailsButtonRing,
                      ),
                    ),
                    child: SizedBox.square(
                      dimension: AppBudgetCard.dayButton,
                      child: AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: reduceMotion
                            ? Duration.zero
                            : AppDurations.spring,
                        curve: const AppSpringCurve(),
                        child: Center(
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            key: DiaryBudgetCardKeys.detailsArrow,
                            size: AppBudgetCard.detailsArrow,
                            color: colors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

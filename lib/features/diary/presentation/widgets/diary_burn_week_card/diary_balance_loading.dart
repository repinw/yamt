import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// Loading state for the diary budget card.
class DiaryBalanceLoading extends StatelessWidget {
  /// Creates a loading card.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FoodLabelColors.of(context).card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: const _DiaryDailyBalanceSkeleton(),
    );
  }
}

/// The budget card's shape while it loads: the toggle row, the kcal column
/// with its line centered beside the three macros, and the last row.
class _DiaryDailyBalanceSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppBudgetCard.padding,
        AppBudgetCard.topPadding,
        AppBudgetCard.padding,
        AppBudgetCard.bottomPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: AppSizes.minTapTarget,
            child: Row(
              spacing: AppBudgetCard.dayTypeGap,
              children: [
                Flexible(
                  child: _SkeletonBlock(
                    width: 148,
                    height: AppBudgetCard.viewSwitch,
                  ),
                ),
                Spacer(),
                _SkeletonBlock(
                  width: AppBudgetCard.dayButton,
                  height: AppBudgetCard.dayButton,
                ),
                _SkeletonBlock(
                  width: AppBudgetCard.dayButton,
                  height: AppBudgetCard.dayButton,
                ),
              ],
            ),
          ),
          SizedBox(height: AppBudgetCard.toggleRowGap),
          Row(
            spacing: AppBudgetCard.columnGap,
            children: [
              Expanded(
                flex: AppBudgetCard.kcalColumnFlex,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    _SkeletonBlock(
                      width: 132,
                      height:
                          AppBudgetCard.bigNumber *
                          AppBudgetCard.bigNumberLineHeight,
                    ),
                    _SkeletonBlock(width: 96, height: 14),
                    _SkeletonBlock(height: AppBudgetCard.lineBar),
                  ],
                ),
              ),
              Expanded(
                flex: AppBudgetCard.macroColumnFlex,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppBudgetCard.macroGap,
                  children: [
                    _MacroRowSkeleton(),
                    _MacroRowSkeleton(),
                    _MacroRowSkeleton(),
                  ],
                ),
              ),
            ],
          ),
          // The row's 48 high tap area leaves the gap above it.
          SizedBox(
            height: AppSizes.minTapTarget,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _SkeletonBlock(
                width: 72,
                height: AppBudgetCard.lastRowText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroRowSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Row(
          children: [
            Flexible(child: _SkeletonBlock(width: 52, height: 14)),
            Spacer(),
            Flexible(
              child: _SkeletonBlock(
                width: 44,
                height: AppBudgetCard.macroValue,
              ),
            ),
          ],
        ),
        _SkeletonBlock(height: AppBudgetCard.macroLineBar),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const new({required this.height, this.width});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    // Round like the budget card's lines and buttons.
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}

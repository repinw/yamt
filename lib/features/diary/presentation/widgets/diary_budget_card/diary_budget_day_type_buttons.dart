import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/app_spring_curve.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_press_scale.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_type_labels.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The day type buttons with their tap padding: only [AppBudgetCard.dayTypeGap]
/// shows between them, the rest of each 48 wide tap reaches outward.
const List<(DiaryDayType, EdgeInsetsDirectional)> _dayTypeButtons = [
  (
    DiaryDayType.training,
    EdgeInsetsDirectional.only(
      start: AppBudgetCard.dayTypeHitOverhang,
      end: AppBudgetCard.dayTypeGap / 2,
    ),
  ),
  (
    DiaryDayType.pause,
    EdgeInsetsDirectional.only(
      start: AppBudgetCard.dayTypeGap / 2,
      end: AppBudgetCard.dayTypeHitOverhang,
    ),
  ),
];

/// The training and pause buttons; a tap on the pressed one goes back to a
/// normal day.
class DiaryBudgetDayTypeButtons extends StatelessWidget {
  /// Creates the buttons.
  const new({
    required this.selected,
    required this.onSelect,
    this.showWord = true,
    super.key,
  });

  /// Type of the day.
  final DiaryDayType selected;

  /// Called with the type the day becomes.
  final ValueChanged<DiaryDayType> onSelect;

  /// Whether the pressed button names its type beside the icon.
  final bool showWord;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (type, hitPadding) in _dayTypeButtons)
          _DayTypeButton(
            type: type,
            hitPadding: hitPadding,
            selected: selected == type,
            showWord: showWord,
            onTap: () =>
                onSelect(selected == type ? DiaryDayType.normal : type),
          ),
      ],
    );
  }
}

TextStyle? _wordStyle(BuildContext context) =>
    Theme.of(context).textTheme.labelMedium
        ?.copyWith(fontFamily: AppFonts.geist, fontWeight: FontWeight.w600);

/// Width of the [DiaryBudgetDayTypeButtons] on a day of [type], tap areas and
/// the word of the pressed button included.
double diaryBudgetDayTypeButtonsWidth(BuildContext context, DiaryDayType type) {
  const round = 2.0 * AppSizes.minTapTarget;
  if (type == DiaryDayType.normal) return round;
  final word = diaryDayTypeShortLabel(type, AppLocalizations.of(context)!);
  return round -
      AppBudgetCard.dayButton +
      AppSpacing.xs +
      AppBudgetCard.dayIcon +
      AppSpacing.xxs +
      measureTextWidth(context, word, _wordStyle(context)) +
      AppSpacing.md;
}

/// Round training or pause button; pressed, its word springs open at its
/// side unless [showWord] is off. [hitPadding] widens the tap area past the
/// visible button.
class _DayTypeButton extends StatelessWidget {
  const new({
    required this.type,
    required this.hitPadding,
    required this.selected,
    required this.showWord,
    required this.onTap,
  });

  final DiaryDayType type;
  final EdgeInsetsDirectional hitPadding;
  final bool selected;
  final bool showWord;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final foreground = selected ? colors.tile : colors.muted;

    // Pressed, the button opens from its round shape on a soft spring.
    Widget pill(double open) => DecoratedBox(
      decoration: ShapeDecoration(
        color: selected ? colors.ink : colors.paper,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: AppSpacing.xs * open),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppBudgetCard.dayButton,
            minHeight: AppBudgetCard.dayButton,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                diaryBudgetDayTypeIcon(type),
                size: AppBudgetCard.dayIcon,
                color: foreground,
              ),
              if (selected && showWord)
                ClipRect(
                  key: DiaryBudgetCardKeys.dayTypeWord(type),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: math.max(0, open),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.xxs,
                        end: AppSpacing.md,
                      ),
                      child: Text(
                        diaryDayTypeShortLabel(type, l10n),
                        style: _wordStyle(context)?.copyWith(color: foreground),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: diaryDayTypeLabel(type, l10n),
      onTap: onTap,
      excludeSemantics: true,
      child: DiaryBudgetPressScale(
        child: AppInkWell(
          key: DiaryBudgetCardKeys.dayTypeButton(type),
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: hitPadding,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTapTarget,
              ),
              child: Center(
                widthFactor: 1,
                child: selected && showWord
                    ? TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : AppDurations.spring,
                        curve: const AppSpringCurve(),
                        builder: (context, open, _) => pill(open),
                      )
                    : pill(0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon of a day type in the budget card.
IconData diaryBudgetDayTypeIcon(DiaryDayType type) => switch (type) {
  DiaryDayType.training => Icons.fitness_center_rounded,
  DiaryDayType.normal => Icons.radio_button_unchecked_rounded,
  DiaryDayType.pause => Icons.pause_rounded,
};

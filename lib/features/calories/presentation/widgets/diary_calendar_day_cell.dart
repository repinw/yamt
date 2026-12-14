import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';

const double _dayCircleSize = 38;
const double _dotSize = 4;

/// Localized weekday labels above the month grid, from Monday to Sunday or,
/// with [startsOnReference], starting on the weekday of the reference day.
class DiaryCalendarWeekdayRow extends StatelessWidget {
  /// Creates the weekday row.
  const new({
    required this.referenceDay,
    this.startsOnReference = false,
    super.key,
  });

  /// Any day; its calendar week provides the weekday names, or with
  /// [startsOnReference] its own weekday starts the row.
  final DateTime referenceDay;

  /// Whether the row starts on the weekday of [referenceDay] instead of on
  /// Monday.
  final bool startsOnReference;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final first = startsOnReference
        ? dateOnly(referenceDay)
        : startOfCalendarWeek(referenceDay);
    return Row(
      children: [
        for (var offset = 0; offset < DateTime.daysPerWeek; offset++)
          Expanded(
            child: Text(
              calendarWeekdayLabel(
                DateTime(first.year, first.month, first.day + offset),
                localeName,
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// The plans a calendar day holds.
enum DiaryCalendarDayPlan {
  /// Plans that are still to come.
  open,

  /// Plans of a day that is over and were never eaten.
  overdue,
}

/// One day of a diary calendar: its number in a circle that fills when
/// selected, and a dot for today and for days with plans.
class DiaryCalendarDayCell extends StatelessWidget {
  /// Creates the cell of [day].
  const new({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.plan,
    required this.onTap,
    this.ringsToday = false,
    super.key,
  });

  /// Key of the dot under [day], shown for today and for days with plans.
  static ValueKey<String> dotKey(DateTime day) =>
      ValueKey('diary-calendar-dot-${day.year}-${day.month}-${day.day}');

  /// The day.
  final DateTime day;

  /// Whether the day is picked.
  final bool isSelected;

  /// Whether the day is today.
  final bool isToday;

  /// The plans of the day, or null without plans.
  final DiaryCalendarDayPlan? plan;

  /// Called on a tap; null when the day cannot be picked.
  final VoidCallback? onTap;

  /// Whether today shows a ring instead of a tinted fill and a dot, so that
  /// it does not look picked.
  final bool ringsToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = MetricAccentColors.of(context).today;
    final textColor = isSelected
        ? colors.onPrimary
        : onTap != null
        ? colors.onSurface
        : colors.onSurface.withValues(alpha: AppOpacities.disabledContent);
    final dotColor = switch ((isSelected, plan)) {
      (true, null) => null,
      (true, _) => colors.onPrimary,
      (false, DiaryCalendarDayPlan.overdue) => colors.error,
      _ when isToday && ringsToday => null,
      // Today's own dot also stands for its plans.
      _ when isToday => accent,
      (false, DiaryCalendarDayPlan.open) => FoodLabelColors.of(context).plan,
      (false, null) => null,
    };

    return Center(
      child: Material(
        color: isSelected
            ? accent
            : isToday && !ringsToday
            ? accent.withValues(alpha: AppOpacities.strongTint)
            : Colors.transparent,
        shape: isToday && ringsToday
            ? CircleBorder(
                side: BorderSide(
                  color: accent,
                  width: AppFoodLabel.chipOutline,
                ),
              )
            : const CircleBorder(),
        child: AppInkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: _dayCircleSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
                ),
                if (dotColor != null)
                  Positioned(
                    bottom: AppSpacing.xxs * 2,
                    child: SizedBox.square(
                      key: dotKey(day),
                      dimension: _dotSize,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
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

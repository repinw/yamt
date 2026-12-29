import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_calendar_constants.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/holo_foil_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/holo_foil_painter.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_plan_ring.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_type_labels.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Keys of what a day of the diary calendar shows.
abstract final class DiaryCalendarMonthCellKeys {
  /// The day itself.
  static ValueKey<String> day(DateTime day) => _key('day', day);

  /// The number.
  static ValueKey<String> number(DateTime day) => _key('number', day);

  /// The gold disc of a day on target.
  static ValueKey<String> gold(DateTime day) => _key('gold', day);

  /// The dashed ring of a day with plans.
  static ValueKey<String> plan(DateTime day) => _key('plan', day);

  /// The ring of today.
  static ValueKey<String> today(DateTime day) => _key('today', day);

  /// The sign of a training or pause day.
  static ValueKey<String> sign(DateTime day) => _key('sign', day);

  static ValueKey<String> _key(String part, DateTime day) =>
      ValueKey('diary-calendar-$part-${day.year}-${day.month}-${day.day}');
}

/// One day of the diary calendar: its number, always at the same height, and
/// around and under it what stands on the day.
class DiaryCalendarMonthCell extends StatelessWidget {
  /// Creates the cell of [day].
  const new({
    required this.day,
    required this.today,
    required this.isSelected,
    required this.hitsTarget,
    required this.hasPlan,
    required this.type,
    required this.onTap,
    super.key,
  });

  /// The day.
  final DateTime day;

  /// Normalized current day.
  final DateTime today;

  /// Whether the diary shows this day.
  final bool isSelected;

  /// Whether the day hit its budget, which fills it with gold.
  final bool hitsTarget;

  /// Whether the day holds open plans.
  final bool hasPlan;

  /// The sign under the number; a normal day has none.
  final DiaryDayType type;

  /// Called on a tap; null when the day cannot be picked.
  final VoidCallback? onTap;

  bool get _isToday => day == today;

  bool get _missedPlan => hasPlan && day.isBefore(today);

  @override
  Widget build(BuildContext context) => Semantics(
    key: DiaryCalendarMonthCellKeys.day(day),
    container: true,
    button: true,
    enabled: onTap != null,
    selected: isSelected,
    label: _semanticsLabel(context),
    onTap: onTap,
    excludeSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: AppInkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Center(
          child: SizedBox.square(
            dimension: AppCalendar.day,
            child: _Face(cell: this, color: _color(context)),
          ),
        ),
      ),
    ),
  );

  Color _color(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    if (hitsTarget) return HoloFoilColors.onDisc;
    if (onTap == null) {
      return colors.muted.withValues(alpha: AppOpacities.disabledContent);
    }
    return day.isAfter(today) ? colors.muted : colors.ink;
  }

  String _semanticsLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    return [
      DateFormat.MMMMEEEEd(localeName).format(day),
      if (_isToday) l10n.diaryTodayTitle,
      if (hitsTarget) l10n.diaryCalendarOnTarget,
      if (type != DiaryDayType.normal) diaryDayTypeLabel(type, l10n),
      if (_missedPlan)
        l10n.diaryCalendarPlanMissed
      else if (hasPlan)
        l10n.diaryCalendarPlanned,
    ].join(', ');
  }
}

/// What [cell] shows: disc, ring, number and sign.
class _Face extends StatelessWidget {
  const new({required this.cell, required this.color});

  final DiaryCalendarMonthCell cell;

  /// Colour of number and sign.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final day = cell.day;
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(color: color);
    return Stack(
      alignment: Alignment.center,
      children: [
        if (cell.hitsTarget)
          Positioned.fill(
            child: CustomPaint(
              key: DiaryCalendarMonthCellKeys.gold(day),
              painter: HoloFoilDiscPainter(
                seed: day.day,
                isDark: Theme.of(context).brightness == Brightness.dark,
              ),
            ),
          ),
        if (cell._isToday)
          Positioned.fill(
            child: DecoratedBox(
              key: DiaryCalendarMonthCellKeys.today(day),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: FoodLabelColors.of(context).ink,
                  width: AppFoodLabel.outline,
                ),
              ),
            ),
          )
        else if (cell.hasPlan)
          DiaryCalendarPlanRing(
            key: DiaryCalendarMonthCellKeys.plan(day),
            size: AppCalendar.day,
            dashes: AppCalendar.dayRingDashes,
            isMissed: cell._missedPlan,
          ),
        // Also without a sign, so the numbers of a week stay level.
        Padding(
          padding: const EdgeInsets.only(bottom: AppCalendar.dayNumberBottom),
          child: Text(
            '${day.day}',
            key: DiaryCalendarMonthCellKeys.number(day),
            style: cell.hitsTarget || cell._isToday
                ? context.graphitNameOn(style)
                : context.graphitLabelOn(style),
          ),
        ),
        if (cell.type != DiaryDayType.normal)
          Positioned(
            bottom: AppCalendar.daySignBottom,
            child: Icon(
              diaryDayTypeIcon(cell.type),
              key: DiaryCalendarMonthCellKeys.sign(day),
              size: AppCalendar.daySign,
              color: color,
            ),
          ),
      ],
    );
  }
}

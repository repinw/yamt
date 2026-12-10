import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_calendar_day_cell.dart';
import 'package:yamt/features/diary/domain/diary_calendar_bounds.dart';

const double _cellHeight = 44;
const int _maxWeekRows = 6;

/// Month grid of selectable diary days, starting on Monday.
class DiaryCalendarMonthGrid extends StatelessWidget {
  /// Creates a month grid.
  const new({
    required this.month,
    required this.selectedDay,
    required this.today,
    required this.bounds,
    required this.onSelectDay,
    this.planDays = const {},
    super.key,
  });

  /// Fixed grid height so every month page has the same size.
  static const double height = _cellHeight * _maxWeekRows;

  /// Any day within the displayed month.
  final DateTime month;

  /// Selected day.
  final DateTime selectedDay;

  /// Normalized current day.
  final DateTime today;

  /// Selectable range.
  final DiaryCalendarBounds bounds;

  /// Days with open plans. They get a faint dot, or a warning dot once the
  /// day is over and the plan was never eaten.
  final Set<DateTime> planDays;

  /// Called when a selectable day is tapped.
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final leadingBlanks =
        DateTime(month.year, month.month).weekday - DateTime.monday;
    final dayCount = DateUtils.getDaysInMonth(month.year, month.month);
    final rowCount = ((leadingBlanks + dayCount) / DateTime.daysPerWeek).ceil();

    return Column(
      children: [
        for (var row = 0; row < rowCount; row++)
          SizedBox(
            height: _cellHeight,
            child: Row(
              children: [
                for (var column = 0; column < DateTime.daysPerWeek; column++)
                  Expanded(
                    child: _buildCell(
                      row * DateTime.daysPerWeek + column - leadingBlanks + 1,
                      dayCount,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCell(int dayNumber, int dayCount) {
    if (dayNumber < 1 || dayNumber > dayCount) {
      return const SizedBox.shrink();
    }
    final day = DateTime(month.year, month.month, dayNumber);
    return DiaryCalendarDayCell(
      day: day,
      isSelected: isSameCalendarDay(day, selectedDay),
      isToday: isSameCalendarDay(day, today),
      plan: !planDays.contains(day)
          ? null
          : day.isBefore(today)
          ? DiaryCalendarDayPlan.overdue
          : DiaryCalendarDayPlan.open,
      onTap: bounds.contains(day) ? () => onSelectDay(day) : null,
    );
  }
}

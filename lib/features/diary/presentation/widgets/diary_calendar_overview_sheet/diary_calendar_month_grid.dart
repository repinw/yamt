import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_calendar_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/diary/application/diary_calendar_month_provider.dart';
import 'package:yamt/features/diary/domain/diary_calendar_bounds.dart';
import 'package:yamt/features/diary/domain/diary_calendar_month.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_month_cell.dart';

/// Month grid of selectable diary days, starting on Monday.
class DiaryCalendarMonthGrid extends ConsumerWidget {
  /// Creates a month grid.
  const new({
    required this.month,
    required this.selectedDay,
    required this.today,
    required this.bounds,
    required this.planDays,
    required this.section,
    required this.onSelectDay,
    super.key,
  });

  /// Fixed grid height so every month page has the same size.
  static const double height = AppCalendar.weekHeight * AppCalendar.maxWeeks;

  /// Key of the surface behind the running section in the week of [monday].
  static ValueKey<String> sectionKey(DateTime monday) => ValueKey(
    'diary-calendar-section-${monday.year}-${monday.month}-${monday.day}',
  );

  /// First day of the displayed month.
  final DateTime month;

  /// Selected day.
  final DateTime selectedDay;

  /// Normalized current day.
  final DateTime today;

  /// Selectable range.
  final DiaryCalendarBounds bounds;

  /// Days with open plans.
  final Set<DateTime> planDays;

  /// The running section, or null while no goal counts.
  final DiaryRunningSection? section;

  /// Called when a selectable day is tapped.
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The signs only decorate the days; until they load and when they fail,
    // none show.
    final loaded = ref.watch(diaryCalendarMonthProvider(month));
    final signs = loaded.hasError || !loaded.hasValue
        ? const DiaryCalendarMonth()
        : loaded.requireValue;
    final weekCount =
        ((month.weekday -
                    DateTime.monday +
                    DateUtils.getDaysInMonth(month.year, month.month)) /
                DateTime.daysPerWeek)
            .ceil();
    final firstMonday = startOfCalendarWeek(month);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppCalendar.maxDayTextScale,
      child: Column(
        children: [
          for (var week = 0; week < weekCount; week++)
            SizedBox(
              height: AppCalendar.weekHeight,
              child: _Week(
                monday: DateTime(
                  firstMonday.year,
                  firstMonday.month,
                  firstMonday.day + week * DateTime.daysPerWeek,
                ),
                grid: this,
                signs: signs,
              ),
            ),
        ],
      ),
    );
  }

  bool _isInSection(DateTime day) => switch (section) {
    (:final start, :final end) =>
      day.month == month.month && !day.isBefore(start) && !day.isAfter(end),
    null => false,
  };
}

/// The days of [grid]'s month in the week of [monday].
class _Week extends StatelessWidget {
  const new({required this.monday, required this.grid, required this.signs});

  final DateTime monday;
  final DiaryCalendarMonthGrid grid;
  final DiaryCalendarMonth signs;

  @override
  Widget build(BuildContext context) {
    final days = [
      for (var offset = 0; offset < DateTime.daysPerWeek; offset++)
        DateTime(monday.year, monday.month, monday.day + offset),
    ];
    return Stack(
      children: [
        if (days.any(grid._isInSection))
          _SectionSurface(
            surfaceKey: DiaryCalendarMonthGrid.sectionKey(monday),
            before: days.takeWhile((day) => !grid._isInSection(day)).length,
            days: days.where(grid._isInSection).length,
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final day in days)
              Expanded(
                child: day.month == grid.month.month
                    ? DiaryCalendarMonthCell(
                        day: day,
                        today: grid.today,
                        isSelected: isSameCalendarDay(day, grid.selectedDay),
                        hitsTarget: signs.hitDays.contains(day),
                        hasPlan: grid.planDays.contains(day),
                        type: signs.typeOf(day),
                        onTap: grid.bounds.contains(day)
                            ? () => grid.onSelectDay(day)
                            : null,
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ],
    );
  }
}

/// The surface behind [days] days of a week that follow on [before] others.
class _SectionSurface extends StatelessWidget {
  const new({
    required this.surfaceKey,
    required this.before,
    required this.days,
  });

  final Key surfaceKey;
  final int before;
  final int days;

  @override
  Widget build(BuildContext context) => Align(
    alignment: days == DateTime.daysPerWeek
        ? Alignment.center
        : Alignment(before / (DateTime.daysPerWeek - days) * 2 - 1, 0),
    child: FractionallySizedBox(
      widthFactor: days / DateTime.daysPerWeek,
      heightFactor: 1,
      child: DecoratedBox(
        key: surfaceKey,
        decoration: ShapeDecoration(
          color: FoodLabelColors.of(context).tile,
          shape: const StadiumBorder(),
        ),
      ),
    ),
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/calories/application/diary_plan_days_provider.dart';
import 'package:yamt/features/calories/domain/diary_day_window.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_calendar_day_cell.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The days that can be planned, from the Monday of [today]'s week to the
/// last day that can be planned, to pick days in. Days that hold plans carry
/// a dot, unless the grid is [plain]. A [plain] grid starts on [today] and
/// shows today and the next 13 days.
class DiaryPlanDaysGrid extends ConsumerWidget {
  /// Creates the grid.
  const new({
    required this.today,
    required this.selected,
    required this.onToggle,
    this.cellKey = dayKey,
    this.title,
    this.plain = false,
    super.key,
  });

  /// Key of the cell of [day] in the diary's sheets.
  static Key dayKey(DateTime day) =>
      Key('diary_plan_days_${day.year}-${day.month}-${day.day}');

  /// The current day, the first one that can be picked.
  final DateTime today;

  /// The picked days.
  final Set<DateTime> selected;

  /// Picks or drops a day.
  final ValueChanged<DateTime> onToggle;

  /// Gives the key of the cell of a day.
  final Key Function(DateTime day) cellKey;

  /// The header above the grid, in place of the month and the range.
  final String? title;

  /// Whether the grid leaves out the dots of days with plans and their legend,
  /// marks today with a ring instead of a fill, and runs from today for
  /// [diaryPlanAheadDayCount] days, with the weekday labels starting at
  /// today's weekday, instead of from the Monday of today's week.
  final bool plain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final first = dateOnly(today);
    final last = addLocalDays(first, diaryPlanAheadDayCount);
    final planDays = plain
        ? const <DateTime>{}
        : ref.watch(diaryPlanDaysProvider(first, last)).value ??
              const <DateTime>{};
    final title = this.title;
    final start = plain ? first : startOfCalendarWeek(first);
    final dayCount = plain
        ? diaryPlanAheadDayCount
        : localDaysBetween(start, last) + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        // Wraps on a narrow screen or at large text instead of overflowing.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.md,
          children: [
            AppSectionHeader(
              title:
                  title ??
                  l10n.diaryPlanCopyRange(
                    DateFormat.MMMM(localeName).format(first),
                  ),
            ),
            if (!plain)
              AppSectionHeader(title: l10n.diaryPlanCopyPlannedLegend),
          ],
        ),
        Column(
          children: [
            DiaryCalendarWeekdayRow(
              referenceDay: first,
              startsOnReference: plain,
            ),
            GridView.count(
              crossAxisCount: DateTime.daysPerWeek,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var index = 0; index < dayCount; index++)
                  _DayCell(
                    day: addLocalDays(start, index),
                    today: first,
                    isSelected: selected.contains(addLocalDays(start, index)),
                    hasPlans: planDays.contains(addLocalDays(start, index)),
                    plain: plain,
                    cellKey: cellKey,
                    onToggle: onToggle,
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const new({
    required this.day,
    required this.today,
    required this.isSelected,
    required this.hasPlans,
    required this.plain,
    required this.cellKey,
    required this.onToggle,
  });

  final DateTime day;
  final DateTime today;
  final bool isSelected;
  final bool hasPlans;
  final bool plain;
  final Key Function(DateTime day) cellKey;
  final ValueChanged<DateTime> onToggle;

  @override
  Widget build(BuildContext context) {
    return DiaryCalendarDayCell(
      key: cellKey(day),
      day: day,
      isSelected: isSelected,
      isToday: isSameCalendarDay(day, today),
      plan: hasPlans ? DiaryCalendarDayPlan.open : null,
      ringsToday: plain,
      onTap: day.isBefore(today) ? null : () => onToggle(day),
    );
  }
}

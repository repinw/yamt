import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_overview_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Top row of the diary calendar: the month between its arrows, "Heute" and
/// the cross. With large text the right side moves below the month.
class DiaryCalendarHeader extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    super.key,
  });

  /// First day of the displayed month.
  final DateTime month;

  /// Shows the month before; null on the first one.
  final VoidCallback? onPrevious;

  /// Shows the month after; null on the last one.
  final VoidCallback? onNext;

  /// Opens today.
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final material = MaterialLocalizations.of(context);
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      overflowAlignment: OverflowBarAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: DiaryCalendarOverviewKeys.previousMonth,
              tooltip: material.previousMonthTooltip,
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Flexible(
              child: Text(
                DateFormat.yMMMM(localeName).format(month),
                key: DiaryCalendarOverviewKeys.month,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: DiaryCalendarOverviewKeys.nextMonth,
              tooltip: material.nextMonthTooltip,
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              key: DiaryCalendarOverviewKeys.today,
              onPressed: onToday,
              child: Text(AppLocalizations.of(context)!.diaryTodayTitle),
            ),
            IconButton(
              key: DiaryCalendarOverviewKeys.close,
              tooltip: material.closeButtonTooltip,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

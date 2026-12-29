import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/calories/application/diary_plan_days_provider.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_calendar_day_cell.dart';
import 'package:yamt/features/diary/application/diary_calendar_month_provider.dart';
import 'package:yamt/features/diary/domain/diary_calendar_bounds.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_header.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_headline.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_legend.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_month_grid.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_overview_keys.dart';

const Duration _monthPageDuration = Duration(milliseconds: 260);

/// Shows the month overview and resolves with the picked day, if any.
Future<DateTime?> showDiaryCalendarOverviewSheet({
  required BuildContext context,
  required DateTime selectedDay,
  required DateTime today,
  required DiaryCalendarBounds bounds,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (_) => DiaryCalendarOverview(
      selectedDay: selectedDay,
      today: today,
      bounds: bounds,
    ),
  );
}

/// Swipeable month overview used inside the calendar sheet: one line about
/// the month, its days, and what their signs mean.
class DiaryCalendarOverview extends ConsumerStatefulWidget {
  /// Creates the calendar overview.
  const new({
    required this.selectedDay,
    required this.today,
    required this.bounds,
    super.key,
  });

  /// Selected day.
  final DateTime selectedDay;

  /// Normalized current day.
  final DateTime today;

  /// Selectable range.
  final DiaryCalendarBounds bounds;

  @override
  ConsumerState<DiaryCalendarOverview> createState() =>
      _DiaryCalendarOverviewState();
}

class _DiaryCalendarOverviewState extends ConsumerState<DiaryCalendarOverview> {
  late final PageController _pageController;
  late int _pageIndex;

  DateTime get _firstMonth =>
      DateTime(widget.bounds.earliestDay.year, widget.bounds.earliestDay.month);

  int get _monthCount => _monthIndex(widget.bounds.latestDay) + 1;

  @override
  void initState() {
    super.initState();
    _pageIndex = _monthIndex(widget.bounds.clamp(widget.selectedDay));
    _pageController = PageController(initialPage: _pageIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int _monthIndex(DateTime day) {
    return (day.year - _firstMonth.year) * 12 + day.month - _firstMonth.month;
  }

  DateTime _monthForIndex(int index) {
    return DateTime(_firstMonth.year, _firstMonth.month + index);
  }

  @override
  Widget build(BuildContext context) {
    final bounds = widget.bounds;
    // The rings only decorate the days; until the plans load, none show.
    final planDays =
        ref
            .watch(diaryPlanDaysProvider(bounds.earliestDay, bounds.latestDay))
            .value ??
        const <DateTime>{};
    final section = ref.watch(diaryRunningSectionProvider);
    final month = _monthForIndex(_pageIndex);
    final showsSection =
        section != null &&
        _monthIndex(section.start) <= _pageIndex &&
        _monthIndex(section.end) >= _pageIndex;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DiaryCalendarHeader(
              month: month,
              onPrevious: _pageIndex > 0 ? () => _goToPage(-1) : null,
              onNext: _pageIndex < _monthCount - 1 ? () => _goToPage(1) : null,
              onToday: () => Navigator.of(context).pop(widget.today),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xxl,
              ),
              child: DiaryCalendarHeadline(month: month),
            ),
            DiaryCalendarWeekdayRow(referenceDay: widget.today),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: DiaryCalendarMonthGrid.height,
              child: PageView.builder(
                key: DiaryCalendarOverviewKeys.pageView,
                controller: _pageController,
                itemCount: _monthCount,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) => DiaryCalendarMonthGrid(
                  month: _monthForIndex(index),
                  selectedDay: widget.selectedDay,
                  today: widget.today,
                  bounds: bounds,
                  planDays: planDays,
                  section: section,
                  onSelectDay: (day) => Navigator.of(context).pop(day),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            DiaryCalendarLegend(sectionEnd: showsSection ? section.end : null),
          ],
        ),
      ),
    );
  }

  void _goToPage(int delta) {
    _pageController.animateToPage(
      (_pageIndex + delta).clamp(0, _monthCount - 1),
      duration: _monthPageDuration,
      curve: Curves.easeOutCubic,
    );
  }
}

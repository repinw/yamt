import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_calendar_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_plan_ring.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_label_text.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_type_labels.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The lines below the diary calendar: when the running section ends, and
/// what the rings and the pause sign mean.
class DiaryCalendarLegend extends StatelessWidget {
  /// Creates the legend.
  const new({required this.sectionEnd, super.key});

  /// Key of the line about the running section.
  static const sectionKey = ValueKey<String>('diary-calendar-section-end');

  /// Last day of the running section, or null when the shown month has no day
  /// of it; the line then keeps its room.
  final DateTime? sectionEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final sectionEnd = this.sectionEnd;
    return DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: colors.muted),
      child: Column(
        spacing: AppSpacing.tight,
        children: [
          if (sectionEnd == null)
            const Text('')
          else
            _Entry(
              key: sectionKey,
              sign: SizedBox(
                width: AppCalendar.legendSectionWidth,
                height: AppCalendar.legendRing,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.tile,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              text: l10n.diaryCalendarSectionEnd(
                diaryDateLineOf(context)(sectionEnd),
              ),
            ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xxl,
            runSpacing: AppSpacing.tight,
            children: [
              _Entry(
                sign: const DiaryCalendarPlanRing(
                  size: AppCalendar.legendRing,
                  dashes: AppCalendar.legendRingDashes,
                  isMissed: false,
                ),
                text: l10n.diaryCalendarPlanned,
              ),
              _Entry(
                sign: const DiaryCalendarPlanRing(
                  size: AppCalendar.legendRing,
                  dashes: AppCalendar.legendRingDashes,
                  isMissed: true,
                ),
                text: l10n.diaryCalendarPlanMissed,
              ),
              _Entry(
                sign: Icon(
                  diaryDayTypeIcon(DiaryDayType.pause),
                  size: AppCalendar.leadSign,
                  color: colors.ink,
                ),
                text: l10n.diaryDayTypePauseShort,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const new({required this.sign, required this.text, super.key});

  final Widget sign;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.xs,
    children: [
      sign,
      Flexible(child: Text(text)),
    ],
  );
}

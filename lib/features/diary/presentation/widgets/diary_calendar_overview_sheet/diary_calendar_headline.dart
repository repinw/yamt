import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_calendar_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/holo_foil_painter.dart';
import 'package:yamt/features/diary/application/diary_calendar_month_provider.dart';
import 'package:yamt/features/diary/domain/diary_calendar_month.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_type_labels.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Keys of the lines that lead the diary calendar.
abstract final class DiaryCalendarHeadlineKeys {
  /// The large line.
  static const lead = ValueKey<String>('diary-calendar-lead');

  /// The number of training days.
  static const training = ValueKey<String>('diary-calendar-training');

  /// The button that loads the month again.
  static const retry = ValueKey<String>('diary-calendar-retry');
}

/// What the diary calendar says about its month: how many days hit their
/// budget, and how many were training days.
class DiaryCalendarHeadline extends ConsumerWidget {
  /// Creates the lines of [month].
  const new({required this.month, super.key});

  /// First day of the displayed month.
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final provider = diaryCalendarMonthProvider(month);
    return ref
        .watch(provider)
        .when(
          // A new entry or budget keeps the last numbers until it is ready.
          skipLoadingOnReload: true,
          data: (data) => _Lines(data: data),
          // The empty lines keep the room, so the days do not jump.
          loading: () => const Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: _Lines(data: DiaryCalendarMonth()),
          ),
          error: (_, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.diaryCalendarLoadFailed,
                key: DiaryCalendarHeadlineKeys.lead,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton(
                key: DiaryCalendarHeadlineKeys.retry,
                onPressed: () => ref.read(provider.notifier).retry(),
                child: Text(l10n.caloriesRetryAction),
              ),
            ],
          ),
        );
  }
}

class _Lines extends StatelessWidget {
  const new({required this.data});

  final DiaryCalendarMonth data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);
    final large = theme.textTheme.headlineSmall?.copyWith(color: colors.muted);
    final number = context
        .graphitNumberOn(large)
        ?.copyWith(
          color: colors.ink,
          fontSize: AppCalendar.leadNumber,
          height: AppGraphit.displayLineHeight,
        );
    final signStyle = theme.textTheme.titleMedium?.copyWith(color: colors.ink);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The line keeps the height of the number in a month without one.
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                MediaQuery.textScalerOf(context).scale(AppCalendar.leadNumber) *
                AppGraphit.displayLineHeight,
          ),
          child: Align(
            alignment: Alignment.bottomLeft,
            heightFactor: 1,
            child: Text.rich(
              key: DiaryCalendarHeadlineKeys.lead,
              TextSpan(children: _leadSpans(l10n, number)),
              style: large,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.xxl,
          runSpacing: AppSpacing.tight,
          children: [
            _Sign(
              sign: CustomPaint(
                size: const Size.square(AppCalendar.leadSign),
                painter: HoloFoilDiscPainter(
                  seed: 0,
                  isDark: theme.brightness == Brightness.dark,
                ),
              ),
              child: Text(l10n.diaryCalendarOnTarget, style: signStyle),
            ),
            _Sign(
              sign: Icon(
                diaryDayTypeIcon(DiaryDayType.training),
                size: AppCalendar.leadSign,
                color: colors.ink,
              ),
              child: Text(
                l10n.diaryBudgetTrainingDayCount(data.trainingDays.length),
                key: DiaryCalendarHeadlineKeys.training,
                style: signStyle,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The large line, with the days on target in the style [number].
  List<TextSpan> _leadSpans(AppLocalizations l10n, TextStyle? number) {
    if (data.countedDayCount == 0) {
      return [TextSpan(text: l10n.diaryCalendarNoCountedDays)];
    }
    final hits = '${data.hitDays.length}';
    final line = l10n.diaryCalendarHitDays(hits, data.countedDayCount);
    final start = line.indexOf(hits);
    return [
      TextSpan(text: line.substring(0, start)),
      TextSpan(text: hits, style: number),
      TextSpan(text: line.substring(start + hits.length)),
    ];
  }
}

class _Sign extends StatelessWidget {
  const new({required this.sign, required this.child});

  final Widget sign;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.xs,
    children: [
      sign,
      Flexible(child: child),
    ],
  );
}

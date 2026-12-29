import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/progress/application/progress_intake_provider.dart';
import 'package:yamt/features/progress/domain/progress_intake.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_bar.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_head.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_detail_scaffold.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_week_average.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_detail/progress_week_days.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Page "Dieser Abschnitt": what is left of the week, each day against its
/// goal,
/// and the averages.
class ProgressWeekPage extends ConsumerWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProgressDetailScaffold(
      title: AppLocalizations.of(context)!.progressTileWeek,
      child: ref
          .watch(progressIntakeProvider(ProgressScope.goal))
          .when(
            skipLoadingOnReload: true,
            data: (intake) => _content(context, intake),
            loading: () => const ProgressSectionLoading(),
            error: (_, _) => const ProgressSectionError(),
          ),
    );
  }

  Widget _content(BuildContext context, ProgressIntake intake) {
    final l10n = AppLocalizations.of(context)!;
    final numbers = ProgressNumbers(context);
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    // From the numbers as they show, so left, eaten, and goal fit together.
    final eaten = intake.weekEatenKcal.roundToDouble();
    final goal = intake.weekGoalKcal.roundToDouble();
    final left = goal - eaten;
    final hasGoal = goal > 0;
    final days = intake.weekDays;
    final goals = {
      for (final day in days)
        if (!day.isPauseDay) day.goalKcal.round(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressDetailHead(
          value: numbers.whole(hasGoal ? left.abs() : eaten),
          unit: !hasGoal
              ? l10n.progressWeekEaten
              : left < 0
              ? l10n.progressWeekOver
              : l10n.progressWeekLeft,
          strong: _weekRange(
            context,
            days.first.day,
            days.last.day,
            today: intake.today,
          ),
          text: l10n.progressWeekDay(intake.weekDayNumber, days.length),
        ),
        if (hasGoal) ...[
          const SizedBox(height: AppSpacing.md),
          ProgressDetailBar(
            share: eaten / goal,
            goalShare: left < 0 ? goal / eaten : null,
            color: colors.accent,
            overColor: intake.isGaining ? null : colors.over,
          ),
          const SizedBox(height: AppSpacing.tight),
          ProgressTileText(
            l10n.progressWeekEatenOf(numbers.whole(eaten), numbers.whole(goal)),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Text(l10n.progressWeekDayByDay, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        ProgressWeekDays(intake: intake),
        if (hasGoal && goals.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          ProgressTileText(l10n.progressWeekWhyGoal),
        ],
        // Before the first full day the rows already say everything.
        if (!intake.isWeekToday) ...[
          const SizedBox(height: AppSpacing.xl),
          ProgressWeekAverage(average: intake.week),
        ],
      ],
    );
  }

  /// "25. – 31. Dez."; a week over two months names both.
  static String _weekRange(
    BuildContext context,
    DateTime first,
    DateTime last, {
    required DateTime today,
  }) {
    final numbers = ProgressNumbers(context);
    if (first.month != last.month) {
      return numbers.dayRange(first, last, today: today);
    }
    return AppLocalizations.of(context)!.progressWeekDays(
      '${first.day}',
      '${last.day}',
      numbers.day(first),
      numbers.day(last),
    );
  }
}

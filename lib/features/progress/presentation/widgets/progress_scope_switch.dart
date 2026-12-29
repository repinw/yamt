import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/calories/application/calorie_goal_archive_provider.dart';
import 'package:yamt/features/calories/domain/tdee_analytics_goal_cycle.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/controllers/progress_scope_controller.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_goal_title.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Chips that switch the Fortschritt tab between the current goal, all
/// goals, and, with more than one goal, one goal picked from a menu.
class ProgressScopeSwitch extends ConsumerWidget {
  /// Creates the scope switch.
  const new({super.key});

  /// Stable key of the chip for [scope].
  static ValueKey<String> chipKey(ProgressScope scope) =>
      ValueKey<String>('progress-scope-${scope.name}');

  /// Stable key of the chip that opens the goal menu.
  static const goalMenuKey = ValueKey<String>('progress-scope-goal-menu');

  /// Stable key of the menu entry of the goal with [number].
  static ValueKey<String> goalEntryKey(int number) =>
      ValueKey<String>('progress-scope-goal-entry-$number');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selected = ref.watch(progressScopeControllerProvider);
    final goals =
        ref.watch(calorieGoalArchiveProvider).value ??
        const <TdeeAnalyticsGoalCycle>[];
    void select(ProgressScope scope) =>
        ref.read(progressScopeControllerProvider.notifier).show(scope);
    Widget chip(ProgressScope scope, String label) => ChoiceChip(
      key: chipKey(scope),
      label: Text(label),
      selected: scope == selected,
      onSelected: (_) => select(scope),
    );
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: isLargeText(context) ? AppSpacing.xs : 0,
      children: [
        chip(ProgressScope.goal, l10n.progressScopeThisGoal),
        if (goals.length > 1)
          _GoalMenuChip(goals: goals, selected: selected, onSelected: select),
        chip(ProgressScope.all, l10n.progressScopeAll),
      ],
    );
  }
}

/// A chip that opens the list of the ended goals, newest first.
class _GoalMenuChip extends ConsumerWidget {
  const new({
    required this.goals,
    required this.selected,
    required this.onSelected,
  });

  /// All goals, newest first.
  final List<TdeeAnalyticsGoalCycle> goals;

  final ProgressScope selected;

  final ValueChanged<ProgressScope> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final numbers = ProgressNumbers(context);
    final thisYear = ref.watch(clockProvider)().year;
    return MenuAnchor(
      menuChildren: [
        for (final (index, goal) in goals.indexed.skip(1))
          if (goals.length - index case final number)
            MenuItemButton(
              key: ProgressScopeSwitch.goalEntryKey(number),
              onPressed: () => onSelected(ProgressPastGoalScope(number)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    progressGoalName(
                      context,
                      mode: goal.goalMode,
                      targetKg: goal.targetWeightKg,
                    ),
                    style: textTheme.titleSmall,
                  ),
                  Text(
                    _time(
                      l10n,
                      numbers,
                      from: goal.startDate,
                      // The last day the goal covers, as its tiles show it.
                      to: progressGoalLastDay(
                        start: goal.startDate,
                        end: goal.endDate ?? goals[index - 1].startDate,
                        nextStart: goals[index - 1].startDate,
                      ),
                      thisYear: thisYear,
                    ),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
      ],
      builder: (context, controller, _) => ChoiceChip(
        key: ProgressScopeSwitch.goalMenuKey,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xxs,
          children: [
            Text(l10n.progressScopeEarlier),
            Builder(
              builder: (context) => Icon(
                Icons.keyboard_arrow_down_rounded,
                size: AppSizes.iconSmall,
                color: DefaultTextStyle.of(context).style.color,
              ),
            ),
          ],
        ),
        selected: selected is ProgressPastGoalScope,
        onSelected: (_) =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  /// "Aug. bis Sept."; one month alone, and the years when one is not this
  /// year.
  String _time(
    AppLocalizations l10n,
    ProgressNumbers numbers, {
    required DateTime from,
    required DateTime to,
    required int thisYear,
  }) {
    final withYear = from.year != thisYear || to.year != thisYear;
    final start = numbers.month(from, withYear: from.year != to.year);
    final end = numbers.month(to, withYear: withYear);
    return from.year == to.year && from.month == to.month
        ? end
        : l10n.progressGoalTime(start, end);
  }
}

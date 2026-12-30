import 'dart:async' show unawaited;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_meals_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/diary_plan_accept_flow.dart';
import 'package:yamt/features/diary/presentation/diary_plan_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_portion_formatter.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plans_without_meal/diary_plans_without_meal_section.dart';
import 'package:yamt/features/inventory/application/inventory_plan_demand_provider.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The section "Geplant" of [day] with everything its rows do: a tap opens
/// the plan, the check asks for the meal and eats it.
class DiaryPlansWithoutMealScope extends ConsumerWidget {
  /// Creates the section of [day]; [bars] is the look of the view "Balken".
  const new({required this.day, required this.bars, super.key});

  /// Normalized diary day.
  final DateTime day;

  /// Whether the section shows as in the view "Balken".
  final bool bars;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(diaryDayDashboardControllerProvider(day)).data;
    if (data == null || data.plansWithoutMeal.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final planMeals = ref.watch(diaryPlanMealsProvider(day));
    final shortPlans = ref
        .watch(openPlanDemandProvider)
        .value
        ?.missingShareByPlanId;
    // A plan is eaten from its own day on.
    final canAccept = !ref.watch(
      diaryCalendarControllerProvider.select((state) => state.isFutureDay(day)),
    );
    void onPlan(DiaryMealEntry row, Future<void> Function(CalorieEntry) run) {
      final plan = data.plannedEntries.firstWhereOrNull(
        (entry) => entry.id == row.id,
      );
      if (plan != null) {
        unawaited(run(plan));
      }
    }

    return DiaryPlansWithoutMealSection(
      plans: data.plansWithoutMeal.withKnownIcons(ref.watch(itemIconsProvider)),
      bars: bars,
      shortPlanIds: {...?shortPlans?.keys},
      portionTexts: {
        for (final plan in data.plannedEntries)
          plan.id: ?diaryPlanPortionText(l10n, plan, planMeals[plan.id]),
      },
      onTap: (row) => onPlan(
        row,
        (plan) =>
            openDiaryPlanFlow(context, ref, plan: plan, canAccept: canAccept),
      ),
      onAccept: canAccept
          ? (row) =>
                onPlan(row, (plan) => acceptDiaryPlanFlow(context, plan: plan))
          : null,
    );
  }
}

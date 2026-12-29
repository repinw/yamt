import 'dart:async' show unawaited;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_after_plan_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_card_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_meal_targets_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_meals_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/diary_plan_accept_flow.dart';
import 'package:yamt/features/diary/presentation/diary_plan_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_portion_formatter.dart';
import 'package:yamt/features/inventory/application/inventory_plan_demand_provider.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Builds with the [DiaryMealGroup] of [section] on [day], which carries every
/// callback the diary wires to a meal time. The view "Liste", the view
/// "Balken" and the meal page all build their meal from it, so a tap does the
/// same in each of them. With [opensPage] a tap on the meal's heading opens
/// its page. A row without a stored icon shows that of a same-named item.
class DiaryMealGroupScope extends ConsumerWidget {
  /// Creates the scope of [section] on [day].
  const new({
    required this.day,
    required this.section,
    required this.builder,
    this.opensPage = false,
    super.key,
  });

  /// The diary day.
  final DateTime day;

  /// The meal time with its entries and plans.
  final DiaryMealSection section;

  /// Whether a tap on the meal's heading opens its page.
  final bool opensPage;

  /// Builds what shows the meal.
  final Widget Function(BuildContext context, DiaryMealGroup group) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      builder(context, _groupOf(context, ref));

  DiaryMealGroup _groupOf(BuildContext context, WidgetRef ref) {
    final data = ref.watch(diaryDayDashboardControllerProvider(day)).data;
    CalorieEntry? planOf(DiaryMealEntry row) =>
        data?.plannedEntries.firstWhereOrNull((entry) => entry.id == row.id);
    // A plan is eaten from its own day on.
    final canAccept = !ref.watch(
      diaryCalendarControllerProvider.select((state) => state.isFutureDay(day)),
    );
    return DiaryMealGroup(
      section: section.withKnownIcons(ref.watch(itemIconsProvider)),
      shortPlanIds:
          ref
              .watch(openPlanDemandProvider)
              .value
              ?.missingShareByPlanId
              .keys
              .toSet() ??
          const <String>{},
      planPortionTexts: _planPortionTexts(context, ref, data),
      countsOpenPlans: ref.watch(
        diaryDayPlansProvider(day).select((plans) => plans?.counted ?? false),
      ),
      targetKcal: ref.watch(diaryMealTargetsProvider(day))?[section.mealType],
      overIsMiss: ref.watch(diaryOverIsMissProvider(day)),
      onOpen: opensPage
          ? () => unawaited(
              context.push<void>(
                AppRoutes.homeDiaryMealPath(section.mealType.name),
              ),
            )
          : null,
      onCopy: data == null ? null : () => _copy(context, ref, data),
      onTapEntry: (entry) => unawaited(
        context.push<void>(AppRoutes.homeCaloriesEntryDetailsPath(entry.id)),
      ),
      onTapPlan: (row) {
        if (planOf(row) case final plan?) {
          unawaited(
            openDiaryPlanFlow(context, ref, plan: plan, canAccept: canAccept),
          );
        }
      },
      onAcceptAllPlans: canAccept
          ? () => unawaited(
              acceptAllDiaryPlansFlow(
                context,
                ref,
                // A reminder waits for its meal's values; one tap on its own
                // row says so.
                plans: [
                  for (final row in section.plannedEntries)
                    if (planOf(row) case final plan?
                        when !plan.nutritionPending)
                      plan,
                ],
              ),
            )
          : null,
      onAcceptPlan: canAccept
          ? (row) {
              if (planOf(row) case final plan?) {
                unawaited(acceptDiaryPlanFlow(context, ref, plan: plan));
              }
            }
          : null,
    );
  }

  Map<String, String> _planPortionTexts(
    BuildContext context,
    WidgetRef ref,
    DiaryDayDashboardData? data,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final planMeals = ref.watch(diaryPlanMealsProvider(day));
    return {
      for (final plan in data?.plannedEntries ?? const <CalorieEntry>[])
        plan.id: ?diaryPlanPortionText(l10n, plan, planMeals[plan.id]),
    };
  }

  void _copy(BuildContext context, WidgetRef ref, DiaryDayDashboardData data) =>
      unawaited(
        copyDiaryMealFlow(
          context,
          ref,
          day: day,
          mealType: section.mealType,
          entries: [...data.selectedDayEntries, ...data.plannedEntries],
        ),
      );
}

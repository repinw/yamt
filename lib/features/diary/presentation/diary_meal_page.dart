import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/diary/application/diary_day_plans.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_after_plan_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_eat_all_button.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group_scope.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_picture_width.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_kcal_line.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_frame.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_parts.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_plans_switch.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The page of one meal time of the selected diary day: its macros, what was
/// eaten, what is planned, and the nutrition table of both. It opens from the
/// view "Balken" and has no bottom bar; its fixed button adds food to this
/// meal time.
class DiaryMealPage extends ConsumerStatefulWidget {
  /// Creates the page of [meal].
  const new({required this.meal, super.key});

  /// The meal time of the page.
  final MealType meal;

  @override
  ConsumerState<DiaryMealPage> createState() => _DiaryMealPageState();
}

class _DiaryMealPageState extends ConsumerState<DiaryMealPage> {
  /// The user's side of the switch; until then the page follows "Nach Plan"
  /// of the diary.
  bool? _withPlanned;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meal = widget.meal;
    final day = normalizeLocalDay(
      ref.watch(
        diaryCalendarControllerProvider.select((state) => state.selectedDay),
      ),
    );
    final state = ref.watch(diaryDayDashboardControllerProvider(day));
    final data = state.data;
    if (data == null) {
      return DiaryMealPageFrame(
        meal: meal,
        body: state.showError
            ? AppErrorRetryView(
                message: l10n.diaryMealsLoadFailed,
                retryLabel: l10n.caloriesRetryAction,
                onRetry: () => ref
                    .read(diaryDayDashboardControllerProvider(day).notifier)
                    .retry(),
              )
            : const KeyedSubtree(
                key: DiaryMealPageKeys.loading,
                child: AppLoadingView(),
              ),
      );
    }
    final section = data.sectionOf(meal);
    final startsWithPlans = ref.watch(
      diaryDayPlansProvider(day)
          .select((plans) => plans.startsMealPageWithPlansOf(section)),
    );
    final withPlanned =
        section.plannedEntries.isNotEmpty && (_withPlanned ?? startsWithPlans);
    final isToday = day == ref.watch(diaryTodayProvider);
    return DiaryMealGroupScope(
      day: day,
      section: section,
      builder: (context, group) => DiaryMealPageFrame(
        meal: meal,
        day: isToday ? null : day,
        onCopy: section.isEmpty ? null : group.onCopy,
        body: DiaryPictureWidth(
          sections: [section],
          child: _MealBody(
            group: group,
            nutrition: data.mealNutrition(meal, withPlans: withPlanned),
            withPlanned: withPlanned,
            onSwitch: (value) => setState(() => _withPlanned = value),
          ),
        ),
      ),
    );
  }
}

class _MealBody extends StatelessWidget {
  const new({
    required this.group,
    required this.nutrition,
    required this.withPlanned,
    required this.onSwitch,
  });

  final DiaryMealGroup group;
  final EatMealNutrition nutrition;
  final bool withPlanned;
  final ValueChanged<bool> onSwitch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final section = group.section;
    final total = nutrition.total;
    final barKcal = section.barKcal(withOpenPlans: group.countsOpenPlans);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      children: [
        DiaryMealKcalLine(
          eaten: barKcal.eaten.round(),
          barPlanned: barKcal.planned.round(),
          openPlanned: section.barKcal(withOpenPlans: true).planned.round(),
          target: group.targetKcal?.round(),
          overIsMiss: group.overIsMiss,
        ),
        DiaryMealMacroTiles(
          protein: total.protein,
          carbs: total.carbs,
          fat: total.fat,
        ),
        const SizedBox(height: AppSpacing.xxl),
        if (section.isEmpty) ...[
          Text(
            l10n.diaryMealPageEmpty,
            key: DiaryMealPageKeys.emptyText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
        if (section.entries.isNotEmpty) ...[
          DiaryMealPageHeading(
            key: DiaryMealPageKeys.eatenHeading,
            label: l10n.diaryBalanceEatenLabel,
          ),
          const SizedBox(height: AppSpacing.xs),
          ...group.eatenRows(),
          const SizedBox(height: AppSpacing.xxl),
        ],
        if (section.plannedEntries.isNotEmpty) ...[
          DiaryMealPageHeading(
            key: DiaryMealPageKeys.plannedHeading,
            label: l10n.diaryBalancePlannedLabel,
            action: switch (group.onAcceptAllPlans) {
              final acceptAll? when group.hasSeveralPlansToEat =>
                DiaryEatAllButton(
                  key: DiaryMealPageKeys.eatAll,
                  onPressed: acceptAll,
                ),
              _ => null,
            },
          ),
          ...group.planRows(),
          const SizedBox(height: AppSpacing.xxl),
        ],
        if (section.plannedEntries.isNotEmpty)
          DiaryMealPlansSwitch(withPlanned: withPlanned, onChanged: onSwitch),
        if (!section.isEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          EatLabelTable(
            rows: nutritionFactsRows(
              context,
              eaten: total,
              listed: nutrition.listed,
              unknownEaten: l10n.eatPageMealUnknownValue,
              atLeast: nutrition.incomplete,
            ),
          ),
        ],
      ],
    );
  }
}

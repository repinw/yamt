import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/widgets/metric_card_helpers.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/diary_meal_move_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bars.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_card.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group_scope.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_meal_group/diary_meals_skeleton.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_picture_width.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_empty_state.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plans_without_meal/diary_plans_without_meal_scope.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_meal_drop_zone.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag_scope.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Meals logged on the selected diary day, as the view "Liste" or, with
/// [bars], as the view "Balken".
class DiaryMealsSection extends ConsumerWidget {
  /// Creates the diary meals section.
  const new({required this.selectedDay, this.bars = false, super.key});

  /// The selected diary day.
  final DateTime selectedDay;

  /// Whether the meal times show in one card, each as a block with a kcal
  /// bar, all of them, an empty one as a line, instead of the list of the
  /// meals that have rows.
  final bool bars;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalizedDay = normalizeLocalDay(selectedDay);
    final dashboardState = ref.watch(
      diaryDayDashboardControllerProvider(normalizedDay),
    );
    final data = dashboardState.data;
    final l10n = AppLocalizations.of(context)!;

    if (data == null) {
      if (!dashboardState.showError) {
        return const DiaryMealsSkeleton();
      }
      return MetricDetailCardShell(
        child: MetricErrorRetryContent(
          message: l10n.diaryMealsLoadFailed,
          retryLabel: l10n.caloriesRetryAction,
          retryButtonKey: DiaryMealsSectionKeys.retryButton,
          onRetry: () => unawaited(
            ref
                .read(
                  diaryDayDashboardControllerProvider(normalizedDay).notifier,
                )
                .retry(),
          ),
        ),
      );
    }

    final loggedSections = data.mealSections.where(
      (section) =>
          section.entries.isNotEmpty || section.plannedEntries.isNotEmpty,
    );

    if (!bars && loggedSections.isEmpty && data.plansWithoutMeal.isEmpty) {
      return DiaryMealsEmptyState(
        isFutureDay: ref.watch(
          diaryCalendarControllerProvider.select(
            (state) => state.isFutureDay(normalizedDay),
          ),
        ),
      );
    }

    return DiaryRowDragScope(
      onMove: (row, meal) => moveDiaryRow(context, data, row, meal),
      builder: (context, {required isDragging}) => DiaryPictureWidth(
        sections: data.mealSections,
        plansWithoutMeal: data.plansWithoutMeal,
        child: bars
            ? _Bars(day: normalizedDay, data: data)
            : _List(day: normalizedDay, data: data, showsAll: isDragging),
      ),
    );
  }
}

/// The view "Balken": the card of the plans without a meal, then all meal
/// times in one card.
class _Bars extends StatelessWidget {
  const new({required this.day, required this.data});

  final DateTime day;
  final DiaryDayDashboardData data;

  @override
  Widget build(BuildContext context) {
    final meals = DiaryMealCard(
      key: const ValueKey('meals'),
      children: [
        for (final (index, type) in MealType.sectionOrder.indexed) ...[
          DiaryMealDropZone(
            key: ValueKey<MealType>(type),
            meal: type,
            child: DiaryMealGroupScope(
              day: day,
              section: data.sectionOf(type),
              opensPage: true,
              // A block keeps its air towards a divider; an empty meal
              // time is a line of 48 dp between its dividers.
              builder: (context, group) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!group.section.isEmpty && index > 0)
                    const SizedBox(height: AppSpacing.xs),
                  DiaryMealBars(group: group),
                  if (!group.section.isEmpty &&
                      index < MealType.sectionOrder.length - 1)
                    const SizedBox(height: AppSpacing.xs),
                ],
              ),
            ),
          ),
          if (index < MealType.sectionOrder.length - 1)
            DiaryMealCard.divider(type),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDashboard.gap,
      children: [
        if (!data.plansWithoutMeal.isEmpty)
          DiaryPlansWithoutMealScope(day: day, bars: true),
        meals,
      ],
    );
  }
}

/// The view "Liste": the plans without a meal, then the meals that have rows,
/// or with [showsAll] every meal, so a dragged row can land on each.
class _List extends StatelessWidget {
  const new({required this.day, required this.data, required this.showsAll});

  final DateTime day;
  final DiaryDayDashboardData data;
  final bool showsAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxl,
      children: [
        if (!data.plansWithoutMeal.isEmpty)
          DiaryPlansWithoutMealScope(
            key: const ValueKey('open-plans'),
            day: day,
            bars: false,
          ),
        for (final type in MealType.sectionOrder)
          if (data.sectionOf(type) case final section
              when showsAll || !section.isEmpty)
            DiaryMealDropZone(
              key: ValueKey<MealType>(type),
              meal: type,
              child: section.isEmpty
                  ? _EmptyMeal(meal: type)
                  : DiaryMealGroupScope(
                      day: day,
                      section: section,
                      builder: (context, group) => group,
                    ),
            ),
      ],
    );
  }
}

/// A meal without rows during a drag: its name, as high as a row to hit.
class _EmptyMeal extends StatelessWidget {
  const new({required this.meal});

  final MealType meal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          meal.localizedName(AppLocalizations.of(context)!),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

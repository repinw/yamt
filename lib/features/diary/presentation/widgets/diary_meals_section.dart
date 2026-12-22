import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/metric_card_helpers.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bars.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_card.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group_scope.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_meal_group/diary_meals_skeleton.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_empty_state.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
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

    if (!bars && loggedSections.isEmpty) {
      return DiaryMealsEmptyState(
        isFutureDay: ref.watch(
          diaryCalendarControllerProvider.select(
            (state) => state.isFutureDay(normalizedDay),
          ),
        ),
      );
    }

    if (bars) {
      return Padding(
        // More air above the card, so the start of the food list is seen at
        // a glance, and one entry row of room below it.
        padding: const EdgeInsets.only(
          top: AppSpacing.xxxl,
          bottom: AppSizes.minTapTarget,
        ),
        child: DiaryMealCard(
          children: [
            for (final type in MealType.sectionOrder) ...[
              DiaryMealGroupScope(
                key: ValueKey<MealType>(type),
                day: normalizedDay,
                section: data.sectionOf(type),
                opensPage: true,
                builder: (context, group) => DiaryMealBars(group: group),
              ),
              if (type != MealType.sectionOrder.last)
                DiaryMealCard.divider(type),
            ],
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxl,
      children: [
        for (final section in loggedSections)
          DiaryMealGroupScope(
            day: normalizedDay,
            section: section,
            builder: (context, group) => group,
          ),
      ],
    );
  }
}

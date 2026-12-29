import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/domain/week_balance_mode.dart';
import 'package:yamt/features/calories/presentation/widgets/week_balance_menu.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_card_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_budget_card_data_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_menu.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_card.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_overdue_plans_hint.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_steps_card/diary_steps_card.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_steps_card/diary_steps_card_menu.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_week_card/diary_week_card.dart';
import 'package:yamt/features/health/application/daily_steps_provider.dart';
import 'package:yamt/features/health/application/health_steps_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _cardMode = [
  DiaryTileMode(
    id: DiaryTileModes.card,
    icon: Icons.view_agenda_rounded,
    label: _budgetLabel,
  ),
];

/// The full daily budget card as a wide tile.
const diaryBudgetTile = DiaryDashboardTile(
  spec: diaryBudgetTileSpec,
  icon: Icons.donut_large_rounded,
  label: _budgetLabel,
  modes: _cardMode,
  builder: _buildBudget,
  settings: _budgetSettings,
  buttonOnEdge: _budgetShowsArrow,
  isMain: true,
);

/// The week of the goal run as a tile across the grid, one row high.
const diaryWeekTile = DiaryDashboardTile(
  spec: diaryWeekTileSpec,
  icon: Icons.calendar_month_rounded,
  label: _weekLabel,
  modes: _cardMode,
  builder: _buildWeek,
  settings: _weekSettings,
  available: _weekAvailable,
  ownFrame: true,
  // The same side padding as the budget card's content (D36).
  sideInset: AppBudgetCard.padding,
);

/// The steps of the day as a tile across the grid, one row high.
const diaryStepsTile = DiaryDashboardTile(
  spec: diaryStepsTileSpec,
  icon: Icons.directions_walk_rounded,
  label: _stepsLabel,
  modes: _cardMode,
  builder: _buildSteps,
  settings: _stepsSettings,
  available: _stepsAvailable,
  ownFrame: true,
);

/// The foods of the day as a wide tile.
const diaryEntriesTile = DiaryDashboardTile(
  spec: diaryEntriesTileSpec,
  icon: Icons.restaurant_rounded,
  label: _entriesLabel,
  modes: _entriesModes,
  builder: _buildEntries,
  isMain: true,
);

const _entriesModes = [
  DiaryTileMode(
    id: DiaryTileModes.bars,
    icon: Icons.align_horizontal_left_rounded,
    label: _entriesBarsLabel,
  ),
  DiaryTileMode(
    id: DiaryTileModes.list,
    icon: Icons.view_list_rounded,
    label: _entriesListLabel,
  ),
];

String _entriesLabel(AppLocalizations l10n) => l10n.diaryDashboardTileEntries;
String _entriesBarsLabel(AppLocalizations l10n) =>
    l10n.diaryDashboardMealsModeBars;
String _entriesListLabel(AppLocalizations l10n) =>
    l10n.diaryDashboardMealsModeList;
Widget _buildEntries(DiaryTileArgs args) =>
    _EntriesTile(day: args.day, bars: args.mode == DiaryTileModes.bars);

String _budgetLabel(AppLocalizations l10n) => l10n.diaryDashboardTileBudget;
String _weekLabel(AppLocalizations l10n) => l10n.weekBalanceTitle;
String _stepsLabel(AppLocalizations l10n) => l10n.diaryStepsLabel;

Widget _buildBudget(DiaryTileArgs args) =>
    DiaryBalanceCard(selectedDay: args.day, background: args.background);
Widget _buildWeek(DiaryTileArgs args) =>
    DiaryWeekCard(day: args.day, background: args.background);
Widget _buildSteps(DiaryTileArgs args) =>
    _StepsTile(day: args.day, background: args.background);

Widget _budgetSettings(DiaryTileArgs args) => _BudgetSettings(day: args.day);
Widget _weekSettings(DiaryTileArgs args) =>
    const WeekBalanceMenu(showChangeLater: false, showHeading: false);
Widget _stepsSettings(DiaryTileArgs args) =>
    const DiaryStepsCardMenu(showHeading: false);

bool _budgetShowsArrow(WidgetRef ref, DateTime day) =>
    ref.watch(diaryBudgetCardDataProvider(day)) != null;

bool _weekAvailable(WidgetRef ref, DateTime day) {
  final balance = ref.watch(diaryWeekBalanceProvider(day));
  return balance != null && balance.mode != WeekBalanceMode.off;
}

bool _stepsAvailable(WidgetRef ref, DateTime day) {
  if (!ref.watch(healthStepsControllerProvider) ||
      day.isAfter(ref.watch(diaryTodayProvider))) {
    return false;
  }
  final steps = ref.watch(dailyStepsProvider(day));
  return steps.value != null || steps.hasError || steps.isLoading;
}

class _EntriesTile extends ConsumerWidget {
  const new({required this.day, required this.bars});

  final DateTime day;
  final bool bars;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The overdue plans tile replaces the hint, also on a stack.
    final showsOverdueTile = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (layout) => layout.placementOf(DiaryTileIds.overdue) != null,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!showsOverdueTile) DiaryOverduePlansHint(selectedDay: day),
        DiaryMealsSection(selectedDay: day, bars: bars),
      ],
    );
  }
}

class _StepsTile extends ConsumerWidget {
  const new({required this.day, required this.background});

  final DateTime day;
  final bool background;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DiaryStepsCard(
    day: day,
    background: background,
    weekStart: ref.watch(diaryRunWeekStartProvider(day)),
  );
}

class _BudgetSettings extends ConsumerWidget {
  const new({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(diaryBudgetCardDataProvider(day));
    if (data == null) return const SizedBox.shrink();
    return DiaryBudgetCardMenu(
      targetKcal: data.metrics.targetKcal,
      showHeading: false,
    );
  }
}

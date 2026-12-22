import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_all_macros_colored_controller.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_dashboard_sheet.dart';
import 'package:yamt/core/widgets/app_switch_list_tile.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_pace_marker_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_meal_shares_editor.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_pace_notification_switch.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the budget card's menu for a day with [targetKcal].
Future<void> showDiaryBudgetCardMenu(
  BuildContext context, {
  required double targetKcal,
}) => showAppDashboardSheet(
  context,
  (_) => DiaryBudgetCardMenu(targetKcal: targetKcal),
);

/// Content of the budget card's menu: whether today's kcal line marks where
/// the day should be by now, and while it does, the parts of the day that
/// set the marker and whether freed kcal send a notification; and whether
/// every macro shows its color, the one choice for every design.
class DiaryBudgetCardMenu extends ConsumerWidget {
  /// Creates the menu.
  const new({required this.targetKcal, this.showHeading = true, super.key});

  /// Whether the heading shows; a tile menu brings its own.
  final bool showHeading;

  /// The day's kcal target the split shows in kcal.
  final double targetKcal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final showPace = ref.watch(diaryPaceMarkerControllerProvider);
    final allMacrosColored = ref.watch(appAllMacrosColoredControllerProvider);

    return Column(
      key: DiaryBudgetCardKeys.menu,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (showHeading)
          AppDashboardSheetHeading(
            icon: Icons.donut_large_rounded,
            label: l10n.diaryBudgetMenuTitle,
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSwitchListTile(
              key: DiaryBudgetCardKeys.paceSwitch,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.diaryBudgetMenuPace),
              subtitle: Text(l10n.diaryBudgetMenuPaceHint),
              value: showPace,
              onChanged: (visible) => unawaited(
                ref
                    .read(diaryPaceMarkerControllerProvider.notifier)
                    .show(visible: visible),
              ),
            ),
            // What the switch does to the food list, on and off.
            Text(
              l10n.diaryBudgetMenuPaceOffNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        // The parts of the day only move the marker, so they come with it.
        AnimatedSize(
          duration: AppDurations.compactMetricExpansion,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: showPace
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    Text(
                      l10n.diaryMealSharesTitle,
                      style: context.graphitHeadingStyle,
                    ),
                    DiaryMealSharesEditor(targetKcal: targetKcal),
                    const DiaryPaceNotificationSwitch(),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
        AppSwitchListTile(
          key: DiaryBudgetCardKeys.allMacrosSwitch,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.diaryBudgetMenuAllMacros),
          subtitle: Text(l10n.diaryBudgetMenuAllMacrosHint),
          value: allMacrosColored,
          onChanged: (value) => unawaited(
            ref
                .read(appAllMacrosColoredControllerProvider.notifier)
                .select(value: value),
          ),
        ),
      ],
    );
  }
}

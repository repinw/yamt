import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/diary_dashboard_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The bar of the dashboard's edit mode: reset, add a hidden tile, and
/// "Fertig". It takes the place of the home bar at the bottom of the page.
class DiaryDashboardEditBar extends ConsumerWidget {
  /// Creates the bar of a dashboard with [tiles].
  const new({required this.tiles, super.key});

  /// The tiles the dashboard offers.
  final List<DiaryDashboardTile> tiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final hasHidden = ref.watch(
      diaryDashboardLayoutControllerProvider.select((l) => l.hidden.isNotEmpty),
    );

    final colors = FoodLabelColors.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppGraphit.navBarBottomMargin,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: colors.rule, width: AppFoodLabel.outline),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            children: [
              TextButton(
                key: DiaryDashboardKeys.reset,
                onPressed: () => unawaited(
                  changeDiaryDashboardFlow(
                    context,
                    ref,
                    (layout) => layout.reset(),
                  ),
                ),
                child: Text(l10n.diaryDashboardReset),
              ),
              const Spacer(),
              IconButton(
                key: DiaryDashboardKeys.add,
                tooltip: l10n.diaryDashboardAddTile,
                onPressed: hasHidden
                    ? () =>
                          unawaited(showDiaryDashboardAddSheet(context, tiles))
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
              FilledButton(
                key: DiaryDashboardKeys.done,
                // Ink, because the accent marks only one thing per screen.
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.onSurface,
                  foregroundColor: colorScheme.surface,
                ),
                onPressed: () => ref
                    .read(diaryDashboardEditControllerProvider.notifier)
                    .finish(),
                child: Text(l10n.diaryDashboardDone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

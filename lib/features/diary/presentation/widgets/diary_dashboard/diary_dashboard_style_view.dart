import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_grid_block.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_body.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the view that swaps the look of [tile]: the page goes dark, the
/// tile stands in front at its real size and shows each pick at once, and
/// the choices sit below it, so nothing covers the result.
Future<void> showDiaryDashboardStyleView(
  BuildContext context,
  DiaryDashboardTile tile,
  DateTime day,
  DiaryDashboardMetrics metrics,
) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Theme.of(context).colorScheme.scrim
      .withValues(alpha: AppDashboard.styleScrim),
  pageBuilder: (_, _, _) => _StyleView(tile: tile, day: day, metrics: metrics),
);

class _StyleView extends ConsumerWidget {
  const new({required this.tile, required this.day, required this.metrics});

  final DiaryDashboardTile tile;
  final DateTime day;
  final DiaryDashboardMetrics metrics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placement = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (l) => l.placementOf(tile.id),
      ),
    );
    if (placement == null) return const SizedBox.shrink();
    final body = DiaryDashboardTileBody(
      tile: tile,
      placement: placement,
      day: day,
    );
    void close() => Navigator.of(context).pop();

    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: close,
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: IgnorePointer(
                    child: switch (placement.size.isWide) {
                      false => AnimatedContainer(
                        duration: AppDashboard.reflow,
                        curve: Curves.easeOutCubic,
                        width: metrics.width(placement.size.columns),
                        height: metrics.heightOf(placement.size),
                        child: body,
                      ),
                      true => Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: tile.hasBackground
                            ? body
                            : _FoodListShown(
                                paintsCard: !tile.drawsCard(placement.mode),
                                child: body,
                              ),
                      ),
                    },
                  ),
                ),
              ),
            ),
          ),
          Material(
            key: DiaryTileEditKeys.viewSheet,
            color: Theme.of(context).colorScheme.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    DiaryDashboardTileSheet(
                      tile: tile,
                      day: day,
                      part: DiaryTileSheetPart.style,
                    ),
                    FilledButton(
                      onPressed: close,
                      child: Text(
                        AppLocalizations.of(context)!.diaryDashboardDone,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The tile that stands on the page, the food list, above the views. It can
/// be as high as its entries, so it is cut off below at the room above the
/// views, not scrollable. With [paintsCard] it gets an opaque card, or the
/// darkened page would show through it; a view that draws its own card has no
/// second one around it.
class _FoodListShown extends StatelessWidget {
  const new({required this.child, required this.paintsCard});

  final Widget child;
  final bool paintsCard;

  @override
  Widget build(BuildContext context) {
    final shown = KeyedSubtree(
      key: DiaryTileEditKeys.viewShownTile,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        // The dashed frame of a plan reaches past its row on both sides; the
        // room keeps it whole.
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: child,
      ),
    );
    if (!paintsCard) return shown;
    return DecoratedBox(
      key: DiaryTileEditKeys.viewShownBackground,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDashboard.tileRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDashboard.tilePadding - AppSpacing.xs,
          vertical: AppDashboard.tilePadding,
        ),
        child: shown,
      ),
    );
  }
}

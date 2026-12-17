import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_background.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_fit_height.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The visible tile: the card frame around a tile of fixed size, or a wide
/// tile as it builds itself. A tile whose background is off stands on the
/// page without card colour and border, at the same height and with its
/// content across the whole width.
class DiaryDashboardTileBody extends ConsumerWidget {
  /// Creates the body of [tile] at [placement].
  const new({
    required this.tile,
    required this.placement,
    required this.day,
    this.stacked = false,
    super.key,
  });

  /// The tile.
  final DiaryDashboardTile tile;

  /// Its size and mode.
  final DiaryTilePlacement placement;

  /// Normalized diary day.
  final DateTime day;

  /// Whether the tile is part of a stack; then it leaves room at the
  /// bottom for the stack's dots.
  final bool stacked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = FoodLabelColors.of(context);
    final background = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (layout) => layout.hasBackground(tile.id),
      ),
    );
    final key = background ? DiaryTileEditKeys.background : null;
    final card = BoxDecoration(
      color: background ? colors.card : null,
      borderRadius: BorderRadius.circular(AppDashboard.tileRadius),
    );
    // Only edit mode shows a tile with nothing to show: by its name.
    if (!(tile.available?.call(ref, day) ?? true)) {
      if (!ref.watch(diaryDashboardEditControllerProvider)) {
        return const SizedBox.shrink();
      }
      return DecoratedBox(
        key: key,
        decoration: card,
        child: Padding(
          padding: const EdgeInsets.all(AppDashboard.tilePadding * 2),
          child: Row(
            spacing: AppDashboard.gap,
            children: [
              Icon(tile.icon, color: colors.muted),
              Expanded(
                child: Text(
                  tile.label(AppLocalizations.of(context)!),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.muted),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final content = tile.builder(
      DiaryTileArgs(
        day: day,
        size: placement.size,
        mode: placement.mode,
        background: background,
      ),
    );
    if (placement.size.isWide) {
      return tile.hasBackground
          ? KeyedSubtree(key: key, child: content)
          : content;
    }
    if (tile.ownFrame) {
      return DecoratedBox(
        key: key,
        decoration: card,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: stacked ? AppDashboard.stackDotRoom : 0,
          ),
          child: Center(
            child: DiaryDashboardFitHeight(
              inset: background ? tile.sideInset : 0,
              child: content,
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      key: key,
      decoration: card,
      child: Padding(
        // A stacked tile leaves room for the stack's dots.
        // Without a card the content uses the whole width.
        padding:
            EdgeInsets.symmetric(
              horizontal: background ? AppDashboard.tilePadding : 0,
              vertical: AppDashboard.tilePadding,
            ).copyWith(
              bottom: stacked
                  ? AppDashboard.tilePadding + AppDashboard.stackDotPadding
                  : null,
            ),
        child: SizedBox.expand(child: content),
      ),
    );
  }
}

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';

/// [children] in equal columns, row by row: three, two at a large text, and
/// with [atStep] four on a wide enough phone at the normal text size.
class KochmodusTileGrid extends StatelessWidget {
  /// Creates the grid of [children].
  const new({required this.children, this.atStep = false, super.key});

  /// The tiles, in reading order.
  final List<Widget> children;

  /// Whether the tiles stand under a step of the guide.
  final bool atStep;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final columns = scale > kochmodusLargeText
        ? AppGraphit.stepTileColumnsLargeText
        : atStep &&
              scale <= 1 &&
              MediaQuery.sizeOf(context).width >= AppGraphit.fourColumnsMinWidth
        ? AppGraphit.stepTileColumnsAtStep
        : AppGraphit.stepTileColumns;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxs,
      children: [
        for (final row in children.slices(columns))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < columns; i++)
                Expanded(
                  child: i < row.length ? row[i] : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}

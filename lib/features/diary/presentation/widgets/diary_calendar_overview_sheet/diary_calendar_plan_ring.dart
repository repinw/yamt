import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_dashed_frame_painter.dart';

/// The dashed ring of a day with plans in the diary calendar.
class DiaryCalendarPlanRing extends StatelessWidget {
  /// Creates a ring of [dashes] evenly spaced dashes.
  const new({
    required this.size,
    required this.dashes,
    required this.isMissed,
    super.key,
  });

  /// Edge length of the ring.
  final double size;

  /// Number of dashes.
  final int dashes;

  /// Whether the day is over and its plan was never eaten, which is red.
  final bool isMissed;

  @override
  Widget build(BuildContext context) {
    final line = size - AppFoodLabel.outline;
    return CustomPaint(
      size: Size.square(size),
      painter: AppDashedFramePainter(
        color: isMissed
            ? Theme.of(context).colorScheme.error
            : FoodLabelColors.of(context).plan,
        radius: line / 2,
        dash: math.pi * line / (dashes * 2),
        width: AppFoodLabel.outline,
      ),
    );
  }
}

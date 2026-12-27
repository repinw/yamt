import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';

/// The picture of [line], round, in a ring. With [ticked] a circle at its
/// upper right says whether the line lies ready.
class KochmodusTilePicture extends StatelessWidget {
  /// Creates the picture of [line].
  const new({required this.line, this.ticked, super.key});

  /// The line.
  final KochmodusLineView line;

  /// Whether the line is ticked off; `null` for a tile without a circle.
  final bool? ticked;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final ticked = this.ticked;
    final on = ticked ?? false;
    final ring = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: on ? colors.accent : colors.rule,
          width: on ? AppGraphit.tileRingTickedWidth : AppGraphit.tileRingWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppGraphit.tileRingGap),
        // The circle is the frame; the picture brings no corners of its own.
        child: ClipOval(
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: KochmodusLinePicture(
              line: line,
              size: AppGraphit.tilePicture,
              fillsFrame: true,
            ),
          ),
        ),
      ),
    );
    if (ticked == null) return ring;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ring,
        Positioned(
          right: -AppGraphit.tileTickCircleOutset,
          top: -AppGraphit.tileTickCircleLift,
          child: Container(
            width: AppGraphit.tileTickCircle,
            height: AppGraphit.tileTickCircle,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? colors.accent : colors.paper,
              border: on
                  ? null
                  : Border.all(
                      color: colors.muted,
                      width: AppGraphit.tileTickCircleWidth,
                    ),
            ),
            child: on
                ? Icon(
                    Icons.check_rounded,
                    size: AppGraphit.tileTick,
                    color: colors.onAccent,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

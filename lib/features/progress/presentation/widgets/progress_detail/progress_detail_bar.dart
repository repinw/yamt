import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// A bar filled up to a share, with the part over a goal in its own color.
class ProgressDetailBar extends StatelessWidget {
  /// Creates the bar.
  const new({
    required this.share,
    required this.color,
    this.goalShare,
    this.overColor,
    this.hasGoalLine = false,
    this.hasTrack = true,
    super.key,
  });

  /// Filled share of the width; more than 1 fills it.
  final double share;

  /// Color up to [goalShare].
  final Color color;

  /// Where the goal lies, as a share of the width.
  final double? goalShare;

  /// Color past [goalShare] instead of [color].
  final Color? overColor;

  /// Whether a line marks the goal.
  final bool hasGoalLine;

  /// Whether the empty part shows.
  final bool hasTrack;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: hasGoalLine
            ? AppProgress.goalLineHeight
            : AppProgress.detailBarHeight,
        child: CustomPaint(
          size: Size.infinite,
          painter: _BarPainter(
            share: share.clamp(0, 1),
            color: color,
            goalShare: goalShare,
            overColor: overColor ?? color,
            track: hasTrack ? colors.track : null,
            line: hasGoalLine ? colors.ink : null,
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const new({
    required this.share,
    required this.color,
    required this.goalShare,
    required this.overColor,
    required this.track,
    required this.line,
  });

  final double share;
  final Color color;
  final double? goalShare;
  final Color overColor;
  final Color? track;
  final Color? line;

  @override
  void paint(Canvas canvas, Size size) {
    final top = (size.height - AppProgress.detailBarHeight) / 2;
    RRect bar(double share) => RRect.fromLTRBR(
      0,
      top,
      size.width * share,
      top + AppProgress.detailBarHeight,
      const Radius.circular(AppProgress.detailBarHeight / 2),
    );
    if (track case final track?) {
      canvas.drawRRect(bar(1), Paint()..color = track);
    }
    final goalShare = this.goalShare;
    if (share > 0) {
      canvas.drawRRect(bar(share), Paint()..color = color);
      if (goalShare != null && share > goalShare) {
        canvas
          ..save()
          ..clipRect(
            Rect.fromLTRB(size.width * goalShare, 0, size.width, size.height),
          )
          ..drawRRect(bar(share), Paint()..color = overColor)
          ..restore();
      }
    }
    if ((line, goalShare) case (final line?, final goalShare?)) {
      final x = size.width * goalShare;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..color = line
          ..strokeWidth = AppProgress.baseStroke,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) =>
      oldDelegate.share != share ||
      oldDelegate.color != color ||
      oldDelegate.goalShare != goalShare ||
      oldDelegate.overColor != overColor ||
      oldDelegate.track != track ||
      oldDelegate.line != line;
}

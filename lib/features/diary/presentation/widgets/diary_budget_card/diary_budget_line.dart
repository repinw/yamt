import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/app_spring_curve.dart';

/// Thin progress line of the budget card: the eaten part, the planned part
/// as its own rounded pill in the plan color, and the overage in the error
/// color, against a track that reaches 120 % of the target with a goal
/// marker at 100 %. A [pace] adds a notch where the day should be by now.
///
/// Without a [target] (a pause day) it only shows the eaten and the planned
/// part, measured against [scaleKcal]. The parts glide to new amounts on a
/// soft spring, unless the system asks for less motion.
class DiaryBudgetLine extends StatelessWidget {
  /// Creates a line.
  const new({
    required this.eaten,
    required this.target,
    this.planned = 0,
    this.compact = false,
    this.eatenColor,
    this.scaleKcal,
    this.pace,
    this.overColor,
    this.wrapPlanArea,
    this.partKeys,
    super.key,
  });

  /// Eaten amount.
  final double eaten;

  /// Target amount; null draws no goal marker and no overage.
  final double? target;

  /// Planned amount after the eaten part.
  final double planned;

  /// Whether this is the thinner macro line.
  final bool compact;

  /// Color of the eaten part; ink by default.
  final Color? eatenColor;

  /// Amount at the goal marker when [target] is null.
  final double? scaleKcal;

  /// Amount the day should be at by now; null draws no pace marker.
  final double? pace;

  /// Color of the part over the target; the error color by default.
  final Color? overColor;

  /// Wraps an empty box over the planned part, as high as the line, for
  /// example to give that part its own tap.
  final Widget Function(Widget area)? wrapPlanArea;

  /// Keys of the bar and of its eaten and over parts, for tests.
  final ({Key bar, Key eaten, Key over})? partKeys;

  /// Key of the pace marker, for tests.
  static const paceKey = ValueKey<String>('diary-budget-line-pace');

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final error = overColor ?? Theme.of(context).colorScheme.error;
    final height = compact ? AppBudgetCard.macroLine : AppBudgetCard.line;
    final bar = compact ? AppBudgetCard.macroLineBar : AppBudgetCard.lineBar;
    final marker = compact
        ? AppBudgetCard.macroGoalMarker
        : AppBudgetCard.goalMarker;
    final goal = target;
    final scale = math.max<double>(goal ?? scaleKcal ?? 0, 1);

    return SizedBox(
      height: height,
      child: TweenAnimationBuilder(
        tween: _PartsTween(end: (eaten: eaten, planned: planned)),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppDurations.spring,
        curve: const AppSpringCurve(),
        builder: (context, parts, _) => LayoutBuilder(
          builder: (context, constraints) {
            final (:eaten, :planned) = parts;
            final width = constraints.maxWidth;
            double at(double value) =>
                (math.max<double>(0, value) / scale / AppBudgetCard.lineScale)
                    .clamp(0.0, 1.0) *
                width;
            final total = eaten + planned;
            final eatenEnd = at(goal == null ? eaten : math.min(eaten, goal));
            final planEnd = at(goal == null ? total : math.min(total, goal));
            final goalAt = at(scale);
            final overEnd = goal != null && total > goal ? at(total) : goalAt;
            final top = (height - bar) / 2;
            final radius = Radius.circular(bar / 2);
            final paceAt = pace == null ? null : at(pace!);

            // The parts lie in the bar's box, which starts where the line
            // does.
            Widget part(
              double left,
              double right,
              Color color,
              BorderRadius r, {
              Key? key,
            }) => Positioned(
              left: left,
              top: 0,
              width: math.max(0, right - left),
              height: bar,
              child: DecoratedBox(
                key: key,
                decoration: BoxDecoration(color: color, borderRadius: r),
              ),
            );

            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: top,
                  height: bar,
                  child: Stack(
                    key: partKeys?.bar,
                    children: [
                      part(0, width, colors.track, BorderRadius.all(radius)),
                      part(
                        0,
                        eatenEnd,
                        eatenColor ?? colors.ink,
                        BorderRadius.all(radius),
                        key: partKeys?.eaten,
                      ),
                      part(
                        eatenEnd,
                        planEnd,
                        colors.plan,
                        BorderRadius.all(radius),
                      ),
                      if (goal != null)
                        part(
                          goalAt,
                          overEnd,
                          error,
                          BorderRadius.horizontal(right: radius),
                          key: partKeys?.over,
                        ),
                    ],
                  ),
                ),
                if (goal != null)
                  Positioned(
                    left: goalAt - marker / 2,
                    top: 0,
                    width: marker,
                    height: height,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.accentText,
                        borderRadius: BorderRadius.circular(marker / 2),
                      ),
                    ),
                  ),
                if (paceAt != null)
                  Positioned(
                    // At 0 % the triangle stays whole at the edge.
                    left: (paceAt - AppBudgetCard.paceMarker / 2).clamp(
                      0,
                      math.max(0, width - AppBudgetCard.paceMarker),
                    ),
                    top: 0,
                    width: AppBudgetCard.paceMarker,
                    height: top + bar,
                    child: CustomPaint(
                      key: paceKey,
                      painter: _PaceMarkerPainter(color: colors.ink, bar: bar),
                    ),
                  ),
                if (wrapPlanArea case final wrap? when planEnd > eatenEnd)
                  Positioned(
                    left: eatenEnd,
                    top: 0,
                    width: planEnd - eatenEnd,
                    height: height,
                    child: wrap(const SizedBox.expand()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Eaten and planned amount of a line, eased together.
class _PartsTween extends Tween<({double eaten, double planned})> {
  new({super.end});

  @override
  ({double eaten, double planned}) lerp(double t) => (
    eaten: begin!.eaten + (end!.eaten - begin!.eaten) * t,
    planned: begin!.planned + (end!.planned - begin!.planned) * t,
  );
}

/// The pace marker: a small triangle above the bar that points down at the
/// spot, and a thin stroke through the bar.
class _PaceMarkerPainter extends CustomPainter {
  const new({required this.color, required this.bar});

  final Color color;
  final double bar;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final tip = size.height - bar;
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width / 2, tip)
          ..close(),
        paint,
      )
      ..drawRect(
        Rect.fromLTWH(
          (size.width - AppBudgetCard.paceStroke) / 2,
          tip,
          AppBudgetCard.paceStroke,
          bar,
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(_PaceMarkerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.bar != bar;
}

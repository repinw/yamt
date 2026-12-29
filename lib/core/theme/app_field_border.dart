import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// The line all round an input field. An [OutlineInputBorder] puts the label
/// on the line and leaves a gap for it; here the label stays inside.
class AppFieldBorder extends OutlineInputBorder {
  /// Creates the line.
  const new({
    super.borderSide,
    super.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.md)),
  });

  @override
  bool get isOutline => false;

  // The field still asks for a gap where the label would sit on the line.
  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);

  @override
  AppFieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => AppFieldBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  AppFieldBorder scale(double t) => AppFieldBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  // The line stays of this kind while it changes from one state to the next.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is AppFieldBorder
      ? AppFieldBorder(
          borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
          borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
        )
      : super.lerpFrom(a, t);
}

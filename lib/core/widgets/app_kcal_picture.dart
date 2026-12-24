import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// A picture with its kcal in a bar directly below, both in one shape with
/// round outer corners.
///
/// Without [kcal] the picture takes the room of the bar too, so the piece
/// lines up with those that have one. Larger text makes the bar higher and,
/// where [width] is too small for the text, the piece wider.
class AppKcalPicture extends StatelessWidget {
  /// Creates the piece around [picture].
  const new({
    required this.picture,
    required this.width,
    required this.pictureHeight,
    required this.barHeight,
    required this.radius,
    this.kcal,
    this.readsKcal = true,
    super.key,
  });

  /// The key of the bar.
  static const barKey = Key('app_kcal_picture_bar');

  /// Font size of the kcal text as a share of the bar height.
  static const double _fontShare = 0.6;

  /// What fills the picture area. It is never read out. The piece has the
  /// round corners, so it must have none of its own: give AppItemPicture
  /// `fillsFrame: true`.
  final Widget picture;

  /// The kcal with their unit, or null if they are unknown.
  final String? kcal;

  /// Width of the piece; see [widthFor] for the pieces of a list.
  final double width;

  /// Height of the picture above the bar.
  final double pictureHeight;

  /// Height of the bar at the default text size.
  final double barHeight;

  /// Radius of the outer corners.
  final double radius;

  /// Whether the screen reader reads [kcal] here; false where the caller reads
  /// it as part of its row.
  final bool readsKcal;

  /// The one width for the pieces of a list: the longest of [kcalTexts] with
  /// room on both sides, at the text size of the user, and at least twice the
  /// [barHeight].
  static double widthFor(
    BuildContext context,
    Iterable<String> kcalTexts, {
    required double barHeight,
  }) {
    final style = _style(context, barHeight);
    return kcalTexts.fold(
      barHeight * 2,
      (width, kcal) => math.max(
        width,
        measureTextWidth(context, kcal, style) + AppSpacing.tight * 2,
      ),
    );
  }

  static TextStyle _style(BuildContext context, double barHeight) {
    final theme = Theme.of(context);
    return context
        .graphitNumberOn(theme.textTheme.labelSmall)!
        .copyWith(
          color: theme.colorScheme.surface,
          fontSize: barHeight * _fontShare,
          letterSpacing: 0,
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = _style(context, barHeight);
    final fontSize = style.fontSize!;
    final textGrowth =
        MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
    final shownBarHeight = barHeight * math.max(1.0, textGrowth);
    final kcal = this.kcal;
    final shownWidth = kcal == null
        ? width
        // The least room beside the text before the piece grows wider.
        : math.max(
            width,
            measureTextWidth(context, kcal, style) + AppSpacing.xxs * 2,
          );
    final line = BorderSide(color: colors.outlineVariant);
    final corner = Radius.circular(radius);
    return ClipRRect(
      borderRadius: BorderRadius.all(corner),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The hairline of the calm surface along the outer shape, also over
          // a photo, so light pictures have an edge on a light page. None
          // towards the bar.
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(
                top: line,
                left: line,
                right: line,
                bottom: kcal == null ? line : BorderSide.none,
              ),
              borderRadius: BorderRadius.vertical(
                top: corner,
                bottom: kcal == null ? corner : Radius.zero,
              ),
            ),
            // A photo that still loads draws almost nothing, so the piece keeps
            // its shape on the surface colour.
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: SizedBox(
                width: shownWidth,
                height: kcal == null
                    ? pictureHeight + shownBarHeight
                    : pictureHeight,
                child: ExcludeSemantics(child: picture),
              ),
            ),
          ),
          if (kcal != null)
            ColoredBox(
              key: barKey,
              color: colors.onSurface,
              child: SizedBox(
                width: shownWidth,
                height: shownBarHeight,
                child: Center(
                  child: ExcludeSemantics(
                    excluding: !readsKcal,
                    child: Text(
                      kcal,
                      maxLines: 1,
                      softWrap: false,
                      style: style,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

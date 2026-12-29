import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/kcal_bar_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A picture with its kcal in a bar directly below, both in one shape with
/// round outer corners.
///
/// The bar is an amount bar, the [kcal] of the amount the row means, or with a
/// [reference] ("je 100 g") a comparison bar in a calm grey. Only the colour
/// shows which one it is; the screen reader reads the [reference].
///
/// Without [kcal] the picture takes the room of the bar too, so the piece
/// lines up with those that have one. Larger text makes the bar higher and,
/// where [width] is too small for the text, the piece wider; where the parent
/// allows no wider piece, the text scales down.
///
/// [AppKcalPicture.fillsFrame] is the piece at the side of a card: it fills
/// the height it is given and leaves corners and hairline to the card.
class AppKcalPicture extends StatelessWidget {
  /// Creates the piece around [picture].
  const new({
    required this.picture,
    required this.width,
    required double this.pictureHeight,
    required this.barHeight,
    required this.radius,
    this.kcal,
    this.reference,
    this.readsKcal = true,
    super.key,
  });

  /// Creates the piece at the side of a frame with its own corners and
  /// hairline, such as a card. It takes the height it is given, which must be
  /// bounded, the bar at its bottom edge, and has no round corners and no
  /// hairline of its own.
  const new fillsFrame({
    required this.picture,
    required this.width,
    required this.barHeight,
    this.kcal,
    this.reference,
    this.readsKcal = true,
    super.key,
  }) : pictureHeight = null,
       radius = 0;

  /// The key of the bar.
  static const barKey = Key('app_kcal_picture_bar');

  /// Font size of the kcal text as a share of the bar height.
  static const double _fontShare = 0.6;

  /// What fills the picture area. It is never read out. The piece has the
  /// round corners, so it must have none of its own: give AppItemPicture
  /// `fillsFrame: true`.
  final Widget picture;

  /// The kcal with their unit, "≈" before estimated ones ([appKcalText]), or
  /// null if they are unknown.
  final String? kcal;

  /// What the [kcal] hold for, such as "je 100 g", for the screen reader; null
  /// for an amount bar.
  final String? reference;

  /// Width of the piece; see [widthFor] for the pieces of a list.
  final double width;

  /// Height of the picture above the bar; null where the picture takes the
  /// height the bar leaves of the given one.
  final double? pictureHeight;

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
    return kcalTexts.toSet().fold(
      barHeight * 2,
      (width, kcal) => math.max(
        width,
        measureTextWidth(context, kcal, style) + AppSpacing.tight * 2,
      ),
    );
  }

  /// How high the bar shows: [barHeight], grown with the text size of the
  /// user.
  static double shownBarHeight(
    BuildContext context, {
    required double barHeight,
  }) {
    final fontSize = barHeight * _fontShare;
    final growth = MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
    return barHeight * math.max(1.0, growth);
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
    final reference = this.reference;
    final kcal = this.kcal;
    final style = _style(
      context,
      barHeight,
    ).copyWith(color: reference == null ? null : colors.onSurface);
    final shownBarHeight = AppKcalPicture.shownBarHeight(
      context,
      barHeight: barHeight,
    );
    final shownWidth = kcal == null
        ? width
        // The least room beside the text before the piece grows wider.
        : math.max(
            width,
            measureTextWidth(context, kcal, style) + AppSpacing.xxs * 2,
          );
    final line = BorderSide(color: colors.outlineVariant);
    final corner = Radius.circular(radius);
    // A photo that still loads draws almost nothing, so the piece keeps its
    // shape on the surface colour.
    final area = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: SizedBox(
        width: shownWidth,
        height: switch (pictureHeight) {
          null => null,
          final height when kcal == null => height + shownBarHeight,
          final height => height,
        },
        child: ExcludeSemantics(child: picture),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.all(corner),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pictureHeight == null)
            Expanded(child: area)
          else
            // The hairline of the calm surface along the outer shape, also
            // over a photo, so light pictures have an edge on a light page.
            // None towards the bar.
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
              child: area,
            ),
          if (kcal != null)
            ColoredBox(
              key: barKey,
              color: reference == null
                  ? colors.onSurface
                  : kcalComparisonBarColor(colors),
              child: SizedBox(
                width: shownWidth,
                height: shownBarHeight,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxs,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Semantics(
                        label: readsKcal
                            ? spokenKcalText(
                                AppLocalizations.of(context)!,
                                [kcal, ?reference].join(' '),
                              )
                            : null,
                        excludeSemantics: true,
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
              ),
            ),
        ],
      ),
    );
  }
}

/// What a comparison bar gets: the kcal, null while unknown, and what they
/// hold for.
typedef AppKcalComparison = ({String? kcal, String reference});

/// The text of [kcal] for the bar and beside it: "228 kcal", with "≈" before
/// an [estimated] one. The number and its signs never split.
String appKcalText(
  AppLocalizations l10n,
  double kcal, {
  bool estimated = false,
}) => estimated
    ? l10n.commonKcalEstimated(kcal.round())
    : l10n.commonKcalValue(kcal.round());

/// [text] as a screen reader says it: "≈" is "ungefähr".
String spokenKcalText(AppLocalizations l10n, String text) =>
    text.replaceAll('≈', l10n.commonApproximately);

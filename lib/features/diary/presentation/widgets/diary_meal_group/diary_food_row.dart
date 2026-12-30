import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_food_row_text.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_picture_width.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

/// Layout of one diary food row: the picture over the kcal of its amount, and
/// the name over the macros with the amount at the right end. Used by logged
/// entries and by the foods of a combined one.
class DiaryFoodRow extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.picture,
    required this.name,
    required this.kcal,
    required this.onTap,
    this.macros,
    this.kcalOpen,
    this.tag,
    this.amount,
    this.count = 1,
    this.countLabel,
    this.expanded,
    super.key,
  });

  /// Picture of the food; it fills the frame it gets.
  final Widget picture;

  /// Food name.
  final String name;

  /// The kcal of the amount, such as "190 kcal"; null while unknown, and the
  /// row has no bar.
  final String? kcal;

  /// Called when the row is tapped.
  final VoidCallback onTap;

  /// Macros under the name.
  final DiaryMacroSummary? macros;

  /// Says that the values are still to come; stands in place of the macros.
  final String? kcalOpen;

  /// Shown under the macros or the name, such as the tag "Vorgekocht".
  final Widget? tag;

  /// The amount at the right end.
  final String? amount;

  /// How many entries or foods the row stands for; above one, the count
  /// shows as a badge on the picture.
  final int count;

  /// What the count badge reads aloud; needed when [count] is above one.
  final String? countLabel;

  /// Expansion state of a row that opens to more rows; `null` shows no
  /// arrow.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nameStyle = theme.textTheme.titleSmall?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    final pieceWidth = DiaryPictureWidth.of(context, kcal);
    final piece = AppKcalPicture(
      picture: picture,
      kcal: kcal,
      width: pieceWidth,
      pictureHeight: AppFoodLabel.rowPicture,
      barHeight: AppFoodLabel.rowKcalBar,
      radius: AppFoodLabel.rowPictureRadius,
    );

    final macros = this.macros;
    final values = macros == null && kcalOpen == null && amount == null
        ? null
        : DiaryFoodRowValues(
            macros: macros,
            kcalOpen: kcalOpen,
            amount: amount,
          );

    return AppInkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
          child: LayoutBuilder(
            builder: (context, box) {
              // Macros never shrink (L3): without room beside the picture they
              // take the whole width under it.
              final isUnder =
                  macros != null &&
                  macros.naturalWidth(context) >
                      box.maxWidth - pieceWidth - AppSpacing.md;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (count > 1)
                        _CountBadge(
                          count: count,
                          label: countLabel!,
                          child: piece,
                        )
                      else
                        piece,
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: DiaryFoodRowText(
                          details: _Name(
                            name: name,
                            style: nameStyle,
                            expanded: expanded,
                          ),
                          values: isUnder ? null : values,
                          tag: isUnder ? null : tag,
                        ),
                      ),
                    ],
                  ),
                  if (isUnder) ...[?values, ?tag],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The name in full, over as many lines as it needs, with the open arrow
/// right after its last line.
///
/// The arrow stands where the last line ends, and the text leaves room for it
/// when the last line is full.
class _Name extends StatelessWidget {
  const new({required this.name, required this.style, required this.expanded});

  final String name;
  final TextStyle? style;

  /// Expansion state; `null` shows no arrow.
  final bool? expanded;

  /// The room the open arrow takes after the last line.
  static const double arrowSpace = AppSpacing.xxs + AppSizes.rowOpenArrow;

  /// Lays out [name] in [maxWidth] and returns the box of its last line.
  static Rect _lastLine(TextPainter painter, String name, double maxWidth) {
    painter.layout(maxWidth: maxWidth);
    final metrics = painter.computeLineMetrics().last;
    final top = metrics.baseline - metrics.ascent;
    final boxes = painter
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: name.length),
        )
        .where((box) => box.top >= top - 0.5);
    final right = boxes.fold<double>(0, (right, box) => max(right, box.right));
    return Rect.fromLTRB(0, top, right, top + metrics.height);
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(name, style: style);
    final expanded = this.expanded;
    if (expanded == null) return text;

    final colors = Theme.of(context).colorScheme;
    const arrowSpace = _Name.arrowSpace;
    final base = DefaultTextStyle.of(context).style.merge(style);
    final span = TextSpan(
      text: name,
      style: MediaQuery.boldTextOf(context)
          ? base.copyWith(fontWeight: FontWeight.bold)
          : base,
    );
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: span,
          textDirection: direction,
          textScaler: scaler,
        );
        var line = _lastLine(painter, name, constraints.maxWidth);
        var reserve = 0.0;
        if (line.right + arrowSpace > constraints.maxWidth) {
          reserve = arrowSpace;
          final width = max<double>(0, constraints.maxWidth - reserve);
          line = _lastLine(painter, name, width);
        }
        painter.dispose();
        final arrowLeft = line.right + AppSpacing.xxs;
        final arrowTop = line.top + (line.height - AppSizes.rowOpenArrow) / 2;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: EdgeInsets.only(right: reserve),
              child: text,
            ),
            Positioned(
              left: arrowLeft,
              top: arrowTop,
              child: AnimatedRotation(
                turns: expanded ? 0.5 : 0,
                duration: AppDurations.compactMetricExpansion,
                child: Icon(
                  Icons.expand_more_rounded,
                  size: AppSizes.rowOpenArrow,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Shows how many entries or foods a row stands for, on the picture and never
/// on its kcal.
class _CountBadge extends StatelessWidget {
  const new({required this.count, required this.label, required this.child});

  final int count;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      label: label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned(
            right: -AppSpacing.xxs,
            top: -AppSpacing.xxs,
            child: ExcludeSemantics(
              child: DecoratedBox(
                key: DiaryMealsSectionKeys.entryCountBadge,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: colors.surface,
                    width: AppSizes.badgeBorderWidth,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Text(
                    '$count',
                    style: context.graphitNumberOn(
                      theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimary,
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

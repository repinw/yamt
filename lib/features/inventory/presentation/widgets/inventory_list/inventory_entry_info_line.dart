import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// The line under a Vorrat row's name: the brand of the food, then what is
/// left of the pack.
///
/// What is left of the pack is never cut: a long brand gives way with "…". It
/// stands beside the brand when both fit, else right-aligned on the line
/// below, under the amount.
class InventoryEntryInfoLine extends StatelessWidget {
  /// Creates the line.
  const new({
    required this.info,
    required this.infoStyle,
    required this.ofFull,
    required this.ofFullStyle,
    super.key,
  });

  /// The brand, or the portions of a meal; may be cut.
  final String info;

  /// Style of [info].
  final TextStyle? infoStyle;

  /// What is left of the pack, or what plans take.
  final String ofFull;

  /// Style of [ofFull].
  final TextStyle? ofFullStyle;

  @override
  Widget build(BuildContext context) {
    // A number stays with its unit: "von 800 g" never splits there.
    final full = keepNumbersWithUnits(ofFull);
    return LayoutBuilder(
      builder: (context, constraints) {
        final infoWidth = info.isEmpty
            ? 0
            : measureTextWidth(context, info, infoStyle);
        final fullWidth = measureTextWidth(context, full, ofFullStyle);
        final fullText = Text(
          full,
          style: ofFullStyle,
          textAlign: TextAlign.end,
        );
        final infoLine = Text(
          info,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: infoStyle,
        );
        // Side by side when both fit; else the rest of the pack stays right,
        // under the amount.
        if (infoWidth + AppSpacing.xs + fullWidth <= constraints.maxWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [infoLine, fullText],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [infoLine, fullText],
        );
      },
    );
  }
}

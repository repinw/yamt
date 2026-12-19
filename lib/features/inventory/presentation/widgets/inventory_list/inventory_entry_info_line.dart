import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The line under a Vorrat row's name: the brand and the energy of the food,
/// then what is left of the pack.
///
/// The energy and the rest of the pack are never cut: a long brand gives way
/// with "…". The rest of the pack stands beside the brand and the energy when
/// all fit, else the brand and energy take the whole width and the rest of the
/// pack stays right-aligned on the line below, under the amount. The energy
/// wraps only between its groups.
class InventoryEntryInfoLine extends StatelessWidget {
  /// Creates the line.
  const new({
    required this.info,
    required this.infoEnd,
    required this.infoStyle,
    required this.ofFull,
    required this.ofFullStyle,
    super.key,
  });

  /// The brand, or the portions of a meal; may be cut.
  final String info;

  /// The energy of a food; never cut. Empty for none.
  final String infoEnd;

  /// Style of [info] and [infoEnd].
  final TextStyle? infoStyle;

  /// What is left of the pack, or what plans take.
  final String ofFull;

  /// Style of [ofFull].
  final TextStyle? ofFullStyle;

  @override
  Widget build(BuildContext context) {
    final end = _end(context);
    // A number stays with its unit: "von 800 g" never splits there.
    final full = keepNumbersWithUnits(ofFull);
    return LayoutBuilder(
      builder: (context, constraints) {
        final infoWidth =
            (info.isEmpty ? 0 : measureTextWidth(context, info, infoStyle)) +
            (infoEnd.isEmpty ? 0 : measureTextWidth(context, end, infoStyle));
        final fullWidth = measureTextWidth(context, full, ofFullStyle);
        final fullText = Text(
          full,
          style: ofFullStyle,
          textAlign: TextAlign.end,
        );
        final infoLine = _infoLine(constraints.maxWidth, end);
        // Side by side when both fit; else the info line wraps in the whole
        // width and the rest of the pack stays right, under the amount.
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

  // The energy with the dot that joins it to the brand, which never splits:
  // the dot stays with the energy, never alone at a line's end or start.
  String _end(BuildContext context) {
    if (infoEnd.isEmpty || info.isEmpty) return keepTogether(infoEnd);
    // The sentence puts the brand where the marker stands; what follows it
    // belongs to the energy.
    const marker = '\u0000';
    final joined = AppLocalizations.of(context)!
        .inventoryRowInfo(marker, infoEnd);
    return keepTogether(joined.split(marker).last);
  }

  // The brand gives way with "…", the energy never; both left-aligned.
  Widget _infoLine(double maxWidth, String end) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (info.isNotEmpty)
        Flexible(
          child: Text(
            info,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: infoStyle,
          ),
        ),
      // Laid out first, so the brand takes what is left of the line. Never
      // wider than the line: the energy wraps between its groups instead.
      if (infoEnd.isNotEmpty)
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Text(end, style: infoStyle),
        ),
    ],
  );
}

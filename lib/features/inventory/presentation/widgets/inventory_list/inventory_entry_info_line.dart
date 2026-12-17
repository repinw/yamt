import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The line under a Vorrat row's name: the brand and the energy of the food,
/// then what is left of the pack.
///
/// The energy and the rest of the pack are never cut: a long brand gives way
/// with "…", and the rest of the pack moves to a line of its own when the
/// line is too narrow. The energy wraps only between its groups.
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
    // The dot stays with the energy behind it, never alone at a line's end or
    // start.
    final separator = keepTogether(
      AppLocalizations.of(context)!.inventoryRowInfoSeparator,
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: AppSpacing.xs,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Row(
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
              // Laid out first, so the brand takes what is left of the line.
              // Never wider than the line: the energy wraps between its
              // groups instead.
              if (infoEnd.isNotEmpty)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                  child: Text(
                    info.isEmpty
                        ? keepTogether(infoEnd)
                        : '$separator${keepTogether(infoEnd)}',
                    style: infoStyle,
                  ),
                ),
            ],
          ),
        ),
        Text(ofFull, style: ofFullStyle),
      ],
    );
  }
}

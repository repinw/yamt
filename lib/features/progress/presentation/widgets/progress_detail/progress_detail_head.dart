import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_number.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';

/// The large number of a page or of the tile "Gewicht" with up to two lines
/// beside it.
class ProgressDetailHead extends StatelessWidget {
  /// Creates the head.
  const new({
    required this.value,
    required this.unit,
    this.strong,
    this.strongColor,
    this.text,
    super.key,
  });

  /// The large number.
  final String value;

  /// Unit after the number.
  final String unit;

  /// First line beside the number.
  final String? strong;

  /// Color of [strong] instead of the text color.
  final Color? strongColor;

  /// Muted second line.
  final String? text;

  @override
  Widget build(BuildContext context) {
    final strong = this.strong;
    final text = this.text;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: AppSpacing.md,
      children: [
        ProgressTileNumber(value: value, unit: unit, isLead: true),
        Column(
          // Large text puts the lines below the number.
          crossAxisAlignment: isLargeText(context)
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (strong != null)
              Text(
                strong,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: strongColor ?? FoodLabelColors.of(context).ink,
                ),
              ),
            if (text != null) ProgressTileText(text),
          ],
        ),
      ],
    );
  }
}

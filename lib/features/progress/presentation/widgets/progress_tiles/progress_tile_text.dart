import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

/// A short muted line of a tile.
class ProgressTileText extends StatelessWidget {
  /// Creates the line.
  const new(this.text, {this.color, super.key});

  /// The words.
  final String text;

  /// Color instead of the muted one, for a value over its goal.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Text(
      text,
      style: (color == null ? style : context.graphitNameOn(style))?.copyWith(
        color: color ?? FoodLabelColors.of(context).muted,
      ),
    );
  }
}

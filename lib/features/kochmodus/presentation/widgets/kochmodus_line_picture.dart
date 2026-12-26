import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';

/// The picture of a line: that of the Vorrat item the cook chose for it, else
/// the drawn icon of the line's food ([RecipeLinePicture]).
class KochmodusLinePicture extends StatelessWidget {
  /// Creates the picture of [line].
  const new({
    required this.line,
    this.size = AppGraphit.rowTile,
    this.fillsFrame = false,
    super.key,
  });

  /// The line.
  final KochmodusLineView line;

  /// Edge length of the picture.
  final double size;

  /// Passed on to [RecipeLinePicture.fillsFrame].
  final bool fillsFrame;

  @override
  Widget build(BuildContext context) => RecipeLinePicture(
    line: line.namedText,
    icon: line.icon,
    chosen: line.pictureItem,
    size: size,
    fillsFrame: fillsFrame,
  );
}

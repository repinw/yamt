import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';

/// The picture of a line: the image of the Vorrat item the cook chose for it,
/// turned slightly, else the symbol the AI gave the line (the general symbol
/// without one). A food the cook did not choose never shows its photo.
class KochmodusLinePicture extends StatelessWidget {
  /// Creates the picture of [line].
  const new({required this.line, super.key});

  /// The line.
  final KochmodusLineView line;

  @override
  Widget build(BuildContext context) => RecipeLinePicture(
    symbol: line.symbol,
    imageUrl: line.pictureItem?.imageUrl,
  );
}

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The pot of the utensils as a line icon on a grid of 24: the body, the two
/// side handles, the line of the lid and its knob. The stroke colour is
/// replaced by the one of the place.
const _potDrawing =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
    'fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" '
    'stroke-linejoin="round">'
    '<path d="M5 10h14v7a3 3 0 0 1-3 3H8a3 3 0 0 1-3-3z M2 11h3 M19 11h3 '
    'M4 7h16 M10 7V5h4v2"/></svg>';

/// The drawn pot of the utensils, sized and colored like an icon.
class KitchenUtensilPotIcon extends StatelessWidget {
  /// Creates the icon.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final size = iconTheme.size!;
    // A square box like an icon's, which keeps the drawing at its size also
    // in a larger tile.
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: SvgPicture.string(
          _potDrawing,
          width: size,
          height: size,
          excludeFromSemantics: true,
          colorFilter: ColorFilter.mode(iconTheme.color!, BlendMode.srcIn),
        ),
      ),
    );
  }
}

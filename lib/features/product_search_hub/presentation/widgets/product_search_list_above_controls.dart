import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';

/// [list] over [controls], which take the height they need. A page too low for
/// them, as with very large text, scrolls them instead of overflowing; the
/// last one stays in view. The list fades out above them (K78).
class ProductSearchListAboveControls extends StatelessWidget {
  /// Creates the layout.
  const new({required this.list, required this.controls, super.key});

  /// Takes the height the controls leave.
  final Widget list;

  /// Stand below the list, from top to bottom.
  final List<Widget> controls;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          Expanded(child: list),
          AppSnackBarFloor(
            child: HomeBarBackdrop(
              // No higher than a row's padding, so a whole last row stays
              // clear.
              fadeHeight: AppSpacing.xs,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                child: SingleChildScrollView(
                  reverse: true,
                  child: Column(children: controls),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

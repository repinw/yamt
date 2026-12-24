import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';

/// [list] under the search field (K83): it fades out under its top edge, over
/// the room it keeps free at its start.
class ProductSearchListTopFade extends StatelessWidget {
  /// Creates the fade over [list].
  const new({required this.list, super.key});

  /// A list that starts with [AppSpacing.xs] of room, or a heading that has
  /// it.
  final Widget list;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        list,
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: HomeBarBackdrop(
            fadeHeight: AppSpacing.xs,
            fadesBelow: true,
            child: SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

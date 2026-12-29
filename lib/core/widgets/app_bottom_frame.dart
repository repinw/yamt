import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// The ground of the menu at the bottom of the screen: a solid surface with
/// round corners at the top and a soft shadow above it. The snack bar sits on
/// its top edge in the same colour, so both look like one surface.
class AppBottomFrame extends StatelessWidget {
  /// Creates the frame around [child].
  const new({required this.child, super.key});

  /// The menu, with its own margins.
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: FoodLabelColors.of(context).tile,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
      boxShadow: appBottomShadow(context),
    ),
    child: Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: child,
    ),
  );
}

/// The soft shadow around the menu's frame and the snack bar. It lies outside
/// the surface only, so it never darkens one that lets the page through. It
/// has no offset, which would leave a bright rim beside the surface.
List<BoxShadow> appBottomShadow(BuildContext context) {
  final theme = Theme.of(context);
  return [
    BoxShadow(
      color: theme.colorScheme.shadow.withValues(
        alpha: theme.brightness == Brightness.dark
            ? AppOpacities.bottomShadowDark
            : AppOpacities.bottomShadowLight,
      ),
      blurRadius: AppSpacing.xl,
      blurStyle: BlurStyle.outer,
    ),
  ];
}

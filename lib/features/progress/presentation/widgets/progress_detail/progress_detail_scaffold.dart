import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';

/// Frame of a page behind a Fortschritt tile: title, back arrow, and one
/// scrolling column.
class ProgressDetailScaffold extends StatelessWidget {
  /// Creates the frame.
  const new({required this.title, required this.child, super.key});

  /// Title of the page, the same as on its tile.
  final String title;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: responsivePagePadding(
          context,
          top: AppSpacing.xs,
          bottom: AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.narrowContentMaxWidth,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// [list] over [controls], which take the height they need. A page too low for
/// them, as with very large text, scrolls them instead of overflowing; the
/// last one stays in view.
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
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight),
            child: SingleChildScrollView(
              reverse: true,
              child: Column(children: controls),
            ),
          ),
        ],
      ),
    );
  }
}

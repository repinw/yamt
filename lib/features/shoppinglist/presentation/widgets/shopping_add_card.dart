import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// The soft rounded surface the parts of the add line sit on.
class ShoppingAddCard extends StatelessWidget {
  /// Creates the card around [child].
  const new({required this.child, super.key});

  /// What sits on the card.
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.secondaryContainer,
    borderRadius: BorderRadius.circular(AppRadius.md),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

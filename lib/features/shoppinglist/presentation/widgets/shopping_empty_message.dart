import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';

/// A short text in the middle of an empty tab, with an icon over it.
class ShoppingEmptyMessage extends StatelessWidget {
  /// Creates the message.
  const new({required this.message, this.icon, super.key});

  /// What the tab says.
  final String message;

  /// The icon over the text, if any.
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
    child: Column(
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: AppShopping.emptyIcon,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}

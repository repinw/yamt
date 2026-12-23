import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_line_cut.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The switch between "Zuhause" and "Im Laden".
class ShoppingStateSwitch extends StatelessWidget {
  /// Creates the switch.
  const new({required this.isInShop, required this.onChanged, super.key});

  /// Whether "Im Laden" is picked.
  final bool isInShop;

  /// Called with whether the user is in the shop now.
  final ValueChanged<bool> onChanged;

  /// How high the switch is at the text size of the phone.
  static double heightOf(BuildContext context) {
    final measure = shoppingMeasure(
      context,
      Theme.of(context).textTheme.labelLarge,
    );
    final l10n = AppLocalizations.of(context)!;
    final line = measure.height(l10n.shoppingListInShop);
    measure.dispose();
    return math.max(AppShopping.stateSwitchHeight, line) +
        AppShopping.stateSwitchInset * 2;
  }

  /// How wide the switch is at the text size of the phone.
  static double widthOf(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final measure = shoppingMeasure(
      context,
      Theme.of(context).textTheme.labelLarge,
    );
    final words =
        measure.width(l10n.shoppingListAtHome) +
        measure.width(l10n.shoppingListInShop);
    measure.dispose();
    return words + AppSpacing.xl * 4 + AppShopping.stateSwitchInset * 2;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppShopping.stateSwitchInset),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _side(context, l10n.shoppingListAtHome, isShop: false),
          _side(context, l10n.shoppingListInShop, isShop: true),
        ],
      ),
    );
  }

  Widget _side(BuildContext context, String label, {required bool isShop}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isPicked = isShop == isInShop;
    return Semantics(
      button: true,
      selected: isPicked,
      child: Material(
        color: isPicked ? colors.onSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        clipBehavior: Clip.antiAlias,
        child: AppInkWell(
          key: isShop
              ? ShoppingListPageKeys.stateShop
              : ShoppingListPageKeys.stateHome,
          onTap: () => onChanged(isShop),
          child: ConstrainedBox(
            // At least this high; large text makes it higher.
            constraints: const BoxConstraints(
              minHeight: AppShopping.stateSwitchHeight,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isPicked ? colors.surface : colors.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
